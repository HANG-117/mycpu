#!/usr/bin/env python3

import tempfile
import unittest
from pathlib import Path

from sim.prune_dataset_reports import prune


class PruneDatasetReportsTest(unittest.TestCase):
    def test_keeps_complete_pairs_for_two_newest_runs_per_mode(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            report_dir = Path(temporary)
            for mode in ("run_core_diff", "run_dataset"):
                for timestamp in (
                    "20260730_100000",
                    "20260730_110000",
                    "20260730_120000",
                ):
                    (report_dir / f"{mode}_{timestamp}.log").touch()
                    (report_dir / f"{mode}_{timestamp}.summary.txt").touch()

            unknown = report_dir / "keep-me.txt"
            unknown.touch()
            removed = prune(report_dir, keep=2)

            self.assertEqual(len(removed), 4)
            self.assertTrue(unknown.exists())
            self.assertFalse(
                (report_dir / "run_core_diff_20260730_100000.log").exists()
            )
            self.assertTrue(
                (report_dir / "run_dataset_20260730_120000.summary.txt").exists()
            )

    def test_dry_run_does_not_delete(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            report_dir = Path(temporary)
            old_log = report_dir / "run_dataset_20260730_100000.log"
            new_log = report_dir / "run_dataset_20260730_110000.log"
            old_log.touch()
            new_log.touch()

            removed = prune(report_dir, keep=1, dry_run=True)

            self.assertEqual(removed, [old_log])
            self.assertTrue(old_log.exists())


if __name__ == "__main__":
    unittest.main()
