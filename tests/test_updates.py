import io
import json
import unittest
from unittest.mock import patch
import src.updates as updates


class TestUpdates(unittest.TestCase):
    def test_parse_version(self):
        self.assertEqual(updates.parse_version("v1.2.3"), (1, 2, 3))
        self.assertEqual(updates.parse_version("0.9.0"), (0, 9, 0))
        self.assertIsNone(updates.parse_version("public preview"))
        self.assertIsNone(updates.parse_version("v1.0-beta"))

    def test_is_newer(self):
        self.assertTrue(updates.is_newer("1.0.0", "0.9.0"))
        self.assertTrue(updates.is_newer("0.10.0", "0.9.0"))
        self.assertFalse(updates.is_newer("0.9.0", "0.9.0"))
        self.assertFalse(updates.is_newer("1.0", "1.0.0"))
        self.assertFalse(updates.is_newer("0.8.5", "0.9.0"))
        self.assertFalse(updates.is_newer("garbage", "0.9.0"))

    @patch("urllib.request.urlopen")
    def test_fetch_latest_release(self, mock_urlopen):
        payload = {"tag_name": "v1.0.0", "html_url": "https://example.com/v1.0.0"}
        mock_urlopen.return_value.__enter__.return_value = io.BytesIO(json.dumps(payload).encode())
        self.assertEqual(updates.fetch_latest_release(), ("1.0.0", "https://example.com/v1.0.0"))

    @patch("urllib.request.urlopen")
    def test_fetch_latest_release_bad_tag(self, mock_urlopen):
        payload = {"tag_name": "nightly"}
        mock_urlopen.return_value.__enter__.return_value = io.BytesIO(json.dumps(payload).encode())
        with self.assertRaises(ValueError):
            updates.fetch_latest_release()


if __name__ == "__main__":
    unittest.main()
