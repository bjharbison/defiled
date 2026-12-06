"""Unit checks for the recording acceptance gate (not a gameplay render)."""
import importlib.util
from pathlib import Path
import unittest

spec = importlib.util.spec_from_file_location("record_gameplay", Path(__file__).resolve().parents[1] / "tools/record_gameplay.py")
record = importlib.util.module_from_spec(spec)
spec.loader.exec_module(record)


def media():
    return {"format": {"duration": "35.0"}, "streams": [
        {"codec_type": "video", "codec_name": "h264", "width": 1280, "height": 800, "avg_frame_rate": "30/1", "duration": "35.0"},
        {"codec_type": "audio", "codec_name": "aac", "channels": 2, "sample_rate": "48000", "duration": "35.0"},
    ]}


class RecordingGate(unittest.TestCase):
    def test_valid(self):
        record.validate_media(media(), -25.0)

    def test_missing_audio(self):
        data = media()
        data["streams"].pop()
        with self.assertRaises(ValueError):
            record.validate_media(data, -25.0)

    def test_silence(self):
        with self.assertRaises(ValueError):
            record.validate_media(media(), -91.0)

    def test_wrong_video_or_duration(self):
        for key, val in [("width", 640), ("avg_frame_rate", "60/1"), ("duration", "15.0")]:
            data = media()
            data["streams"][0][key] = val
            with self.assertRaises(ValueError):
                record.validate_media(data, -25.0)
        data = media()
        data["format"]["duration"] = "61"
        with self.assertRaises(ValueError):
            record.validate_media(data, -25.0)

    def test_audio_truncated(self):
        data = media()
        data["streams"][1]["duration"] = "1.0"
        with self.assertRaises(ValueError):
            record.validate_media(data, -25.0)


if __name__ == "__main__":
    unittest.main()
