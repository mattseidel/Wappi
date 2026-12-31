"""Wappi's own 8-bit sounds: square-wave jingles for every file in Wappi/Media/sound.
Run from the repository root (needs ffmpeg): python tools/chip_sounds.py"""
import glob
import struct
import subprocess
import zlib

RATE = 44100
SCALE = [523, 587, 659, 784, 880, 1047, 1175, 1319]  # C major pentatonic and friends
# name: notes as SCALE steps; a name not listed gets three notes picked from its name
TUNES = {"error": [2, 0], "tap": [5], "paid": [3, 5, 7], "driver_yes": [2, 5], "ride_request": [5, 3, 5],
         "milestone": [0, 2, 3, 5], "wappi_hour": [0, 3, 5, 3, 7]}


def tone(freq, seconds):
    n = int(RATE * seconds)
    return [(1 if (i * freq / RATE) % 1 < 0.5 else -1) * 0.22 * (1 - i / n) for i in range(n)]


for path in glob.glob("Wappi/Media/sound/*.ogg"):
    name = path.replace("\\", "/").split("/")[-1][:-4]
    h = zlib.crc32(name.encode())
    notes = TUNES.get(name, [h % 8, (h >> 3) % 8, (h >> 6) % 8])
    length = 0.05 if name == "tap" else 0.11
    wave = [s for k, note in enumerate(notes) for s in tone(SCALE[note], length * (2 if k == len(notes) - 1 else 1))]
    pcm = struct.pack("<%dh" % len(wave), *(int(s * 32767) for s in wave))
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(RATE), "-ac", "1", "-i", "-",
                    "-c:a", "libvorbis", "-q:a", "3", path], input=pcm, check=True)
    print(name, len(wave) / RATE)
