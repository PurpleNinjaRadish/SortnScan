import os
import tempfile
import unittest
from pathlib import Path
from types import SimpleNamespace

import updater
from updater import Source, recently_active, update


class FakeRunner:
    def __init__(self, heads, latest, failing=(), healthy=True):
        self.heads = dict(heads)
        self.latest = dict(latest)
        self.failing = set(failing)
        self.healthy = healthy
        self.commands = []

    def run(self, command, cwd=None, check=True):
        self.commands.append(tuple(command))
        output, code = "", 0
        if command[0] == "git":
            name, action = command[2], command[3]
            if action == "rev-parse":
                output = self.heads[name] if command[4] == "HEAD" else self.latest[name]
            elif action == "checkout":
                self.heads[name] = command[-1]
        elif command[0] == "systemctl" and command[1] == "is-active":
            code = 0 if self.healthy else 3
        elif tuple(command) in self.failing:
            code = 1
        if check and code:
            raise RuntimeError(f"{command} failed")
        return SimpleNamespace(stdout=output + "\n", stderr="", returncode=code)

    def sleep(self, seconds):
        pass


def sources():
    return [
        Source("bridge", Path("bridge"), "main", ".", ("test-bridge",), changes_units=True),
        Source("controller", Path("controller"), "master", ".", ("test-controller",)),
    ]


class UpdaterTest(unittest.TestCase):
    def setUp(self):
        self.directory = tempfile.TemporaryDirectory()
        self.activity = Path(self.directory.name) / "activity"
        self.original_state = updater.STATE
        updater.STATE = Path(self.directory.name) / "missing"

    def tearDown(self):
        updater.STATE = self.original_state
        self.directory.cleanup()

    def run_update(self, runner, **options):
        return update(runner, sources(), Path("/opt/sortnscan"), now=10_000, activity_file=self.activity, **options)

    def test_nothing_new_is_up_to_date(self):
        runner = FakeRunner({"bridge": "a", "controller": "b"}, {"bridge": "a", "controller": "b"})
        self.assertEqual(self.run_update(runner)["result"], "up-to-date")
        self.assertFalse(any(command[0] == "systemctl" for command in runner.commands))

    def test_updates_tests_and_restarts(self):
        runner = FakeRunner({"bridge": "a", "controller": "b"}, {"bridge": "a2", "controller": "b2"})
        status = self.run_update(runner)
        self.assertEqual(status["result"], "updated")
        self.assertEqual(runner.heads, {"bridge": "a2", "controller": "b2"})
        self.assertIn(("test-bridge",), runner.commands)
        self.assertIn(("test-controller",), runner.commands)
        self.assertTrue(any(command[:2] == ("bash", "/opt/sortnscan/SortnScan/pi-bridge/install.sh") for command in runner.commands))

    def test_failed_tests_roll_back_every_source(self):
        runner = FakeRunner({"bridge": "a", "controller": "b"}, {"bridge": "a2", "controller": "b2"}, failing={("test-controller",)})
        status = self.run_update(runner)
        self.assertEqual(status["result"], "rolled-back")
        self.assertEqual(runner.heads, {"bridge": "a", "controller": "b"})

    def test_unhealthy_services_roll_back(self):
        runner = FakeRunner({"bridge": "a", "controller": "b"}, {"bridge": "a", "controller": "b2"}, healthy=False)
        self.assertEqual(self.run_update(runner)["result"], "rolled-back")
        self.assertEqual(runner.heads["controller"], "b")

    def test_recent_activity_skips_unless_forced(self):
        self.activity.touch()
        os.utime(self.activity, (10_000 - 60, 10_000 - 60))
        runner = FakeRunner({"bridge": "a", "controller": "b"}, {"bridge": "a2", "controller": "b"})
        self.assertEqual(self.run_update(runner)["result"], "skipped")
        self.assertEqual(runner.commands, [])
        self.assertEqual(self.run_update(runner, force=True)["result"], "updated")

    def test_old_activity_does_not_block(self):
        self.activity.touch()
        os.utime(self.activity, (10_000 - 3600, 10_000 - 3600))
        self.assertFalse(recently_active(self.activity, 10_000))

    def test_check_only_changes_nothing(self):
        runner = FakeRunner({"bridge": "a", "controller": "b"}, {"bridge": "a2", "controller": "b"})
        status = self.run_update(runner, check_only=True)
        self.assertEqual(status, {"result": "available", "sources": ["bridge"]})
        self.assertEqual(runner.heads["bridge"], "a")


if __name__ == "__main__":
    unittest.main()
