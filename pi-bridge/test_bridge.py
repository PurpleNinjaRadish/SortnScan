from pathlib import Path
import unittest

from bridge import ActivityMarker, LineBuffer, advertised_name, chunks


class LineBufferTest(unittest.TestCase):
    def test_reassembles_lines_split_across_writes(self):
        buffer = LineBuffer()
        self.assertEqual(buffer.feed(b'{"route":{"mod'), [])
        self.assertEqual(buffer.feed(b'ule":2,"direction":"left"}}\n{"getSta'), [b'{"route":{"module":2,"direction":"left"}}'])
        self.assertEqual(buffer.feed(b'tus":true}\r\n'), [b'{"getStatus":true}'])

    def test_skips_blank_lines(self):
        self.assertEqual(LineBuffer().feed(b"\n\r\n  \n"), [])

    def test_rejects_overlong_line_without_forwarding_it(self):
        buffer = LineBuffer(max_line_bytes=8)
        self.assertEqual(buffer.feed(b"0123456789\n"), [b'{"error":"command too long"}'])
        self.assertEqual(buffer.feed(b'{"a":1}\n'), [b'{"a":1}'])


class ChunkTest(unittest.TestCase):
    def test_chunks_cover_line_and_newline(self):
        line = b'{"status":"routed","module":2,"direction":"left","seq":7}'
        parts = chunks(line, 20)
        self.assertTrue(all(len(part) <= 20 for part in parts))
        self.assertEqual(b"".join(parts), line + b"\n")

    def test_name_is_stable(self):
        self.assertEqual(advertised_name("abc"), advertised_name("abc"))
        self.assertTrue(advertised_name("abc").startswith("SortScan Pi "))



class ActivityMarkerTest(unittest.TestCase):
    def test_touches_at_most_every_thirty_seconds(self):
        import tempfile
        with tempfile.TemporaryDirectory() as directory:
            now = [100.0]
            marker = ActivityMarker(Path(directory) / "activity", clock=lambda: now[0])
            self.assertTrue(marker.touch())
            self.assertTrue((Path(directory) / "activity").exists())
            now[0] += 10
            self.assertFalse(marker.touch())
            now[0] += 25
            self.assertTrue(marker.touch())

    def test_without_a_path_does_nothing(self):
        self.assertFalse(ActivityMarker(None).touch())

if __name__ == "__main__":
    unittest.main()
