#!/usr/bin/env python3
"""Bounded, streaming process execution for MyCPU verification runners.

The executor deliberately does not decide PASS or FAIL.  It persists the complete
combined stdout/stderr stream to a caller-selected raw log, scans configured
markers over the *entire* stream, and retains only a bounded tail in memory.
Callers can therefore keep ``result.tail`` for passing cases or compress
``result.raw_log_path`` for failing cases without re-running the command.

On POSIX systems every command starts in a new session.  A wall-clock timeout
terminates the complete process group, so a timed-out ``make`` invocation cannot
leave its simulator child running in the background.
"""

from __future__ import annotations

import os
import signal
import subprocess
import threading
import time
from dataclasses import dataclass
from pathlib import Path
from typing import Iterable, Mapping, Sequence


DEFAULT_TAIL_BYTES = 1024 * 1024
DEFAULT_SCAN_CHUNK_BYTES = 64 * 1024
DEFAULT_TERMINATION_GRACE_SECONDS = 1.0


@dataclass(frozen=True)
class MarkerHit:
    """The first byte position at which one configured marker was observed."""

    marker: str
    first_byte_offset: int


@dataclass(frozen=True)
class ExecutionResult:
    """Metadata and bounded output retained after one command invocation."""

    command: tuple[str, ...]
    exit_code: int | None
    timed_out: bool
    elapsed_seconds: float
    raw_log_path: Path
    output_bytes: int
    tail: bytes
    tail_truncated: bool
    marker_hits: tuple[MarkerHit, ...]
    spawn_error: str | None = None

    @property
    def markers_seen(self) -> frozenset[str]:
        """Return configured marker spellings that occurred anywhere in output."""

        return frozenset(hit.marker for hit in self.marker_hits)

    @property
    def marker_offsets(self) -> dict[str, int]:
        """Return first byte offsets in a JSON-friendly mapping."""

        return {
            hit.marker: hit.first_byte_offset
            for hit in self.marker_hits
        }

    def saw(self, marker: str) -> bool:
        """Return whether ``marker`` was observed anywhere in the full stream."""

        return marker in self.markers_seen

    def tail_text(self, encoding: str = "utf-8") -> str:
        """Decode the retained tail for verdict parsing or a compact PASS log."""

        return self.tail.decode(encoding, errors="replace")


class _StreamMonitor:
    """Scan complete byte streams while retaining a fixed-size tail."""

    def __init__(
        self,
        markers: Iterable[str],
        *,
        tail_bytes: int,
        case_sensitive: bool,
    ) -> None:
        if tail_bytes < 0:
            raise ValueError("tail_bytes must be zero or greater")

        marker_list = tuple(markers)
        if any(not isinstance(marker, str) for marker in marker_list):
            raise TypeError("markers must contain only strings")
        if any(not marker for marker in marker_list):
            raise ValueError("markers must not contain empty strings")
        if len(set(marker_list)) != len(marker_list):
            raise ValueError("markers must not contain duplicate strings")

        self._tail_limit = tail_bytes
        self._case_sensitive = case_sensitive
        self._markers = tuple(
            (
                marker,
                marker.encode("utf-8")
                if case_sensitive
                else marker.encode("utf-8").lower(),
            )
            for marker in marker_list
        )
        self._max_marker_bytes = max(
            (len(encoded) for _marker, encoded in self._markers),
            default=0,
        )
        self._overlap = b""
        self._tail = bytearray()
        self._first_offsets: dict[str, int] = {}
        self.output_bytes = 0

    def feed(self, data: bytes) -> None:
        """Consume one consecutive output chunk."""

        if not data:
            return

        prior_output_bytes = self.output_bytes
        scan = self._overlap + data
        comparable_scan = scan if self._case_sensitive else scan.lower()
        scan_start_offset = prior_output_bytes - len(self._overlap)

        for marker, encoded in self._markers:
            if marker in self._first_offsets:
                continue
            relative_offset = comparable_scan.find(encoded)
            if relative_offset >= 0:
                self._first_offsets[marker] = scan_start_offset + relative_offset

        self.output_bytes += len(data)
        if self._max_marker_bytes > 1:
            self._overlap = scan[-(self._max_marker_bytes - 1):]
        else:
            self._overlap = b""

        if self._tail_limit:
            self._tail.extend(data)
            if len(self._tail) > self._tail_limit:
                del self._tail[:-self._tail_limit]

    @property
    def tail(self) -> bytes:
        return bytes(self._tail)

    @property
    def marker_hits(self) -> tuple[MarkerHit, ...]:
        return tuple(
            MarkerHit(marker=marker, first_byte_offset=self._first_offsets[marker])
            for marker, _encoded in self._markers
            if marker in self._first_offsets
        )


def _terminate_process_group(
    process: subprocess.Popen[bytes],
    grace_seconds: float,
) -> None:
    """Terminate a command and its descendants, escalating to SIGKILL if needed."""

    if os.name == "posix":
        process_group_id = process.pid

        def group_exists() -> bool:
            try:
                os.killpg(process_group_id, 0)
            except ProcessLookupError:
                return False
            except PermissionError:
                return True
            return True

        if not group_exists():
            process.poll()
            return

        try:
            os.killpg(process_group_id, signal.SIGTERM)
        except ProcessLookupError:
            return

        deadline = time.monotonic() + grace_seconds
        while group_exists() and time.monotonic() < deadline:
            time.sleep(min(0.02, max(0.0, deadline - time.monotonic())))

        if group_exists():
            try:
                os.killpg(process_group_id, signal.SIGKILL)
            except ProcessLookupError:
                pass

        try:
            process.wait(timeout=max(grace_seconds, 0.1))
        except subprocess.TimeoutExpired:
            # Avoid converting timeout cleanup into an unbounded verification
            # wait.  SIGKILL has already been sent to the complete group.
            pass
        return

    if process.poll() is not None:
        return
    process.terminate()
    try:
        process.wait(timeout=grace_seconds)
    except subprocess.TimeoutExpired:
        process.kill()
        try:
            process.wait(timeout=max(grace_seconds, 0.1))
        except subprocess.TimeoutExpired:
            pass


def execute_streaming(
    command: Sequence[str | os.PathLike[str]],
    *,
    raw_log_path: str | os.PathLike[str],
    markers: Iterable[str] = (),
    timeout_seconds: float | None = None,
    cwd: str | os.PathLike[str] | None = None,
    env: Mapping[str, str] | None = None,
    tail_bytes: int = DEFAULT_TAIL_BYTES,
    scan_chunk_bytes: int = DEFAULT_SCAN_CHUNK_BYTES,
    termination_grace_seconds: float = DEFAULT_TERMINATION_GRACE_SECONDS,
    case_sensitive_markers: bool = False,
) -> ExecutionResult:
    """Execute ``command`` with bounded memory and full-stream marker scanning.

    The complete combined stdout/stderr stream is written to ``raw_log_path``.
    ``ExecutionResult.tail`` contains at most ``tail_bytes`` bytes, while
    ``marker_hits`` records markers found even when they no longer occur in that
    tail.  The raw log is intentionally left uncompressed: verdict and retention
    policy belong to the caller.
    """

    normalized_command = tuple(os.fspath(part) for part in command)
    if not normalized_command:
        raise ValueError("command must contain at least one argument")
    if scan_chunk_bytes <= 0:
        raise ValueError("scan_chunk_bytes must be greater than zero")
    if timeout_seconds is not None and timeout_seconds <= 0:
        raise ValueError("timeout_seconds must be greater than zero")
    if termination_grace_seconds < 0:
        raise ValueError("termination_grace_seconds must be zero or greater")

    monitor = _StreamMonitor(
        markers,
        tail_bytes=tail_bytes,
        case_sensitive=case_sensitive_markers,
    )
    path = Path(raw_log_path)
    path.parent.mkdir(parents=True, exist_ok=True)
    started = time.monotonic()

    popen_arguments: dict[str, object] = {}
    if os.name == "posix":
        popen_arguments["start_new_session"] = True
    elif os.name == "nt":
        popen_arguments["creationflags"] = subprocess.CREATE_NEW_PROCESS_GROUP

    with path.open("wb") as raw_log:
        try:
            process = subprocess.Popen(
                normalized_command,
                cwd=os.fspath(cwd) if cwd is not None else None,
                env=dict(env) if env is not None else None,
                stdin=subprocess.DEVNULL,
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                bufsize=0,
                **popen_arguments,
            )
        except OSError as exc:
            message = (
                f"INFRA_ERROR: unable to start command "
                f"{normalized_command[0]!r}: {exc}\n"
            ).encode("utf-8", errors="replace")
            raw_log.write(message)
            raw_log.flush()
            monitor.feed(message)
            return ExecutionResult(
                command=normalized_command,
                exit_code=None,
                timed_out=False,
                elapsed_seconds=time.monotonic() - started,
                raw_log_path=path,
                output_bytes=monitor.output_bytes,
                tail=monitor.tail,
                tail_truncated=monitor.output_bytes > len(monitor.tail),
                marker_hits=monitor.marker_hits,
                spawn_error=str(exc),
            )

        assert process.stdout is not None
        reader_errors: list[BaseException] = []

        def drain_output() -> None:
            try:
                while True:
                    chunk = process.stdout.read(scan_chunk_bytes)
                    if not chunk:
                        break
                    raw_log.write(chunk)
                    raw_log.flush()
                    monitor.feed(chunk)
            except BaseException as exc:  # propagate reader or filesystem errors
                reader_errors.append(exc)

        reader = threading.Thread(
            target=drain_output,
            name="verification-output-reader",
            daemon=True,
        )
        reader.start()

        timed_out = False
        deadline = (
            started + timeout_seconds
            if timeout_seconds is not None
            else None
        )
        while process.poll() is None:
            if reader_errors:
                _terminate_process_group(process, termination_grace_seconds)
                break

            wait_seconds = 0.1
            if deadline is not None:
                remaining = deadline - time.monotonic()
                if remaining <= 0:
                    timed_out = True
                    _terminate_process_group(process, termination_grace_seconds)
                    break
                wait_seconds = min(wait_seconds, remaining)

            try:
                process.wait(timeout=wait_seconds)
            except subprocess.TimeoutExpired:
                pass

        # Termination closes the process group's pipe promptly.  The bounded
        # fallback prevents a descendant that escaped the group but inherited
        # stdout from hanging the caller forever.
        reader.join(timeout=max(termination_grace_seconds, 1.0) + 5.0)
        if reader.is_alive():
            _terminate_process_group(process, termination_grace_seconds)
            process.stdout.close()
            reader.join(timeout=max(termination_grace_seconds, 1.0))
        elif not process.stdout.closed:
            process.stdout.close()

        if process.poll() is None:
            _terminate_process_group(process, termination_grace_seconds)
        exit_code = process.poll()

        if reader_errors:
            raise RuntimeError(
                f"failed while streaming command output: {reader_errors[0]}"
            ) from reader_errors[0]

    return ExecutionResult(
        command=normalized_command,
        exit_code=exit_code,
        timed_out=timed_out,
        elapsed_seconds=time.monotonic() - started,
        raw_log_path=path,
        output_bytes=monitor.output_bytes,
        tail=monitor.tail,
        tail_truncated=monitor.output_bytes > len(monitor.tail),
        marker_hits=monitor.marker_hits,
    )


__all__ = [
    "DEFAULT_SCAN_CHUNK_BYTES",
    "DEFAULT_TAIL_BYTES",
    "DEFAULT_TERMINATION_GRACE_SECONDS",
    "ExecutionResult",
    "MarkerHit",
    "execute_streaming",
]
