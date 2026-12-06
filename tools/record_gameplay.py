#!/usr/bin/env python3
"""Record the real controller bot with Godot Movie Maker; never upload footage."""
import argparse
from fractions import Fraction
import json
import math
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]


def validate_media(info, peak_db):
    video = [s for s in info["streams"] if s["codec_type"] == "video"]
    audio = [s for s in info["streams"] if s["codec_type"] == "audio"]
    if len(video) != 1 or len(audio) != 1:
        raise ValueError("Exactly one video and one audio stream required")
    v, a = video[0], audio[0]
    duration = float(info["format"]["duration"])
    if not 30 <= duration <= 60:
        raise ValueError("Gameplay must be 30–60 seconds")
    if (v["width"], v["height"], Fraction(v["avg_frame_rate"]), v["codec_name"]) != (1280, 800, 30, "h264"):
        raise ValueError("Expected H.264, 1280x800 at 30 FPS")
    if (a["codec_name"], a["channels"], int(a["sample_rate"])) != ("aac", 2, 48000):
        raise ValueError("Expected stereo AAC at 48 kHz")
    for stream in (v, a):
        if not math.isfinite(float(stream["duration"])) or abs(float(stream["duration"]) - duration) > 0.25:
            raise ValueError("Audio/video duration mismatch")
    if not math.isfinite(peak_db) or peak_db < -50:
        raise ValueError("Audio missing or effectively silent")


def run(command, **kwargs):
    return subprocess.run(command, check=True, timeout=900, **kwargs)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", required=True, type=Path, help="New MP4 outside the repository, on a restricted local filesystem")
    parser.add_argument("--renderer", choices=("forward_plus", "gl_compatibility"), default="forward_plus")
    args = parser.parse_args()
    output = args.output.expanduser().resolve()
    if output.suffix.lower() != ".mp4" or output.is_relative_to(ROOT) or output.exists() or not output.parent.is_dir():
        parser.error("Use a new .mp4 outside the checkout in an existing restricted directory")
    if os.environ.get("GITHUB_ACTIONS") == "true":
        parser.error("Recording is restricted to owner-controlled local execution; public CI is not a delivery channel")
    godot = shutil.which(os.environ.get("GODOT_BIN", "godot"))
    ffmpeg, ffprobe = shutil.which("ffmpeg"), shutil.which("ffprobe")
    if not all((godot, ffmpeg, ffprobe)):
        parser.error("Godot 4.4.1, ffmpeg and ffprobe are required")
    version = run([godot, "--version"], capture_output=True, text=True).stdout.strip()
    if not version.startswith("4.4.1.stable"):
        parser.error("Godot 4.4.1 stable required")
    display = []
    if not os.environ.get("DISPLAY") and not os.environ.get("WAYLAND_DISPLAY"):
        if not shutil.which("xvfb-run"):
            parser.error("A graphical display or xvfb-run is required; no headless capture")
        display = ["xvfb-run", "-a", "-s", "-screen 0 1600x1000x24"]
    os.umask(0o077)
    with tempfile.TemporaryDirectory(prefix=".defiled-record-", dir=output.parent) as tmp:
        folder = Path(tmp)
        raw, encoded = folder / "capture.avi", folder / "capture.mp4"
        env = dict(os.environ, DEFILED_RECORD_GAMEPLAY="1",
                   XDG_DATA_HOME=str(folder / "data"), XDG_CONFIG_HOME=str(folder / "config"),
                   XDG_CACHE_HOME=str(folder / "cache"))
        for key in ("XDG_DATA_HOME", "XDG_CONFIG_HOME", "XDG_CACHE_HOME"):
            Path(env[key]).mkdir()
        guard = ["python3", str(ROOT / "tools/checked_godot.py")]
        run(guard + ["--", godot, "--headless", "--path", str(ROOT), "--editor", "--import"], env=env)
        run(guard + ["--require-marker", "BOT SUCCESS test_corridor", "--"] + display +
            [godot, "--path", str(ROOT), "--rendering-method", args.renderer,
             "--resolution", "1280x800", "--write-movie", str(raw), "--fixed-fps", "60",
             "--quit-after", "3600", "--", "--bot", "--level=test_corridor"], env=env)
        run([ffmpeg, "-nostdin", "-v", "error", "-i", str(raw),
             "-map", "0:v:0", "-map", "0:a:0", "-vf", "fps=30",
             "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "19",
             "-c:a", "aac", "-ar", "48000", "-ac", "2", "-b:a", "192k",
             "-movflags", "+faststart", str(encoded)])
        info = json.loads(run([ffprobe, "-v", "error", "-show_streams", "-show_format",
                               "-of", "json", str(encoded)], capture_output=True, text=True).stdout)
        levels = run([ffmpeg, "-nostdin", "-i", str(encoded), "-vn", "-af", "volumedetect",
                      "-f", "null", "-"], capture_output=True, text=True).stderr
        match = re.search(r"max_volume:\s*(-?[\d.]+) dB", levels)
        validate_media(info, float(match.group(1)) if match else float("-inf"))
        # Atomic, no-clobber handoff; the private temporary directory is removed on failure.
        os.link(encoded, output)
        print(f"Recording validated: {output} ({info['format']['duration']} seconds).")
        print("Mixed audio is non-silent; independent visual/listening review still required.")
        print("No upload performed. Software capture is not hardware FPS evidence.")


if __name__ == "__main__":
    main()
