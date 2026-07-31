#!/usr/bin/env python3

from __future__ import annotations

import gzip
import os
import sys
import tempfile
import time
import unittest
from pathlib import Path

from regression.scripts.executor import execute_streaming


class VerificationExecutorTest(unittest.TestCase):
    def test_scans_full_stream_but_retains_only_bounded_tail(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            raw_log = Path(temporary) / "case.raw.log"
            payload_bytes = 4096
            script = (
                "import sys\n"
                "sys.stdout.write('EARLY_PASS\\n')\n"
                "sys.stdout.write('x' * %d)\n"
                "sys.stdout.flush()\n"
                "sys.stderr.write('\\nFINAL_ERROR_STREAM\\n')\n"
                % payload_bytes
            )

            result = execute_streaming(
                [sys.executable, "-c", script],
                raw_log_path=raw_log,
                markers=("early_pass", "FINAL_ERROR_STREAM", "not-present"),
                tail_bytes=64,
                scan_chunk_bytes=17,
            )

            complete_output = raw_log.read_bytes()
            self.assertEqual(result.exit_code, 0)
            self.assertFalse(result.timed_out)
            self.assertTrue(result.saw("early_pass"))
            self.assertTrue(result.saw("FINAL_ERROR_STREAM"))
            self.assertFalse(result.saw("not-present"))
            self.assertNotIn(b"EARLY_PASS", result.tail)
            self.assertEqual(result.tail, complete_output[-64:])
            self.assertEqual(result.output_bytes, len(complete_output))
            self.assertEqual(len(result.tail), 64)
            self.assertTrue(result.tail_truncated)
            self.assertEqual(result.marker_offsets["early_pass"], 0)

    def test_detects_marker_split_across_process_writes(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            raw_log = Path(temporary) / "split.raw.log"
            script = (
                "import os, time\n"
                "os.write(1, b'prefix-MAR')\n"
                "time.sleep(0.1)\n"
                "os.write(1, b'KER-suffix')\n"
            )

            result = execute_streaming(
                [sys.executable, "-c", script],
                raw_log_path=raw_log,
                markers=("marker",),
                tail_bytes=128,
                scan_chunk_bytes=4,
            )

            self.assertTrue(result.saw("marker"))
            self.assertEqual(result.marker_offsets["marker"], len("prefix-"))

    @unittest.skipUnless(os.name == "posix", "process-group test requires POSIX")
    def test_wall_timeout_terminates_descendant_process_group(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            temporary_path = Path(temporary)
            raw_log = temporary_path / "timeout.raw.log"
            heartbeat = temporary_path / "child.heartbeat"
            child_script = (
                "import os, signal, sys, time\n"
                "signal.signal(signal.SIGTERM, signal.SIG_IGN)\n"
                "fd = os.open(sys.argv[1], os.O_WRONLY | os.O_CREAT | os.O_APPEND, 0o600)\n"
                "while True:\n"
                "    os.write(fd, b'x')\n"
                "    os.fsync(fd)\n"
                "    time.sleep(0.02)\n"
            )
            parent_script = (
                "import os, subprocess, sys, time\n"
                f"child = subprocess.Popen([sys.executable, '-c', {child_script!r}, sys.argv[1]])\n"
                "while not os.path.exists(sys.argv[1]):\n"
                "    time.sleep(0.01)\n"
                "print(f'PARENT_READY child={child.pid}', flush=True)\n"
                "while True:\n"
                "    time.sleep(1)\n"
            )

            result = execute_streaming(
                [sys.executable, "-c", parent_script, str(heartbeat)],
                raw_log_path=raw_log,
                markers=("PARENT_READY",),
                timeout_seconds=0.35,
                tail_bytes=256,
                termination_grace_seconds=0.2,
            )

            self.assertTrue(result.timed_out)
            self.assertTrue(result.saw("PARENT_READY"))
            self.assertIsNotNone(result.exit_code)
            self.assertLess(result.elapsed_seconds, 2.0)
            self.assertTrue(heartbeat.exists())
            size_after_timeout = heartbeat.stat().st_size
            self.assertGreater(size_after_timeout, 0)
            time.sleep(0.2)
            self.assertEqual(heartbeat.stat().st_size, size_after_timeout)

    def test_spawn_error_is_persisted_and_returned_as_metadata(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            raw_log = Path(temporary) / "spawn-error.raw.log"

            result = execute_streaming(
                [str(Path(temporary) / "definitely-not-a-command")],
                raw_log_path=raw_log,
                markers=("INFRA_ERROR",),
                tail_bytes=256,
            )

            self.assertIsNone(result.exit_code)
            self.assertFalse(result.timed_out)
            self.assertIsNotNone(result.spawn_error)
            self.assertTrue(result.saw("INFRA_ERROR"))
            self.assertIn(b"unable to start command", raw_log.read_bytes())

    def test_result_supports_caller_selected_tail_or_gzip_retention(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            temporary_path = Path(temporary)
            raw_log = temporary_path / "retention.raw.log"

            result = execute_streaming(
                [sys.executable, "-c", "print('PASS-MARKER'); print('detail' * 100)"],
                raw_log_path=raw_log,
                markers=("PASS-MARKER",),
                tail_bytes=32,
            )

            pass_tail = temporary_path / "pass.tail.log"
            pass_tail.write_bytes(result.tail)
            failed_log = temporary_path / "failure.log.gz"
            with raw_log.open("rb") as source, gzip.open(failed_log, "wb") as target:
                target.write(source.read())

            self.assertEqual(pass_tail.read_bytes(), raw_log.read_bytes()[-32:])
            with gzip.open(failed_log, "rb") as compressed:
                self.assertEqual(compressed.read(), raw_log.read_bytes())
            self.assertEqual(result.raw_log_path, raw_log)
            self.assertEqual(result.output_bytes, raw_log.stat().st_size)


if __name__ == "__main__":
    unittest.main()
