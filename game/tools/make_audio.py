import math
import os
import struct
import wave

SFX_DIR = os.path.join("game", "assets", "audio", "sfx")
MUSIC_DIR = os.path.join("game", "assets", "audio", "music")
os.makedirs(SFX_DIR, exist_ok=True)
os.makedirs(MUSIC_DIR, exist_ok=True)

SAMPLE_RATE = 22050


def write_tone(path: str, freqs: list[float], dur: float, amp: float = 0.25) -> None:
    n = int(SAMPLE_RATE * dur)
    with wave.open(path, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SAMPLE_RATE)
        frames = bytearray()
        seg = max(1, n // max(1, len(freqs)))
        for i in range(n):
            f = freqs[min(len(freqs) - 1, i // seg)]
            env = 1.0 - (i / max(1, n)) * 0.4
            val = int(32767 * amp * env * math.sin(2.0 * math.pi * f * (i / SAMPLE_RATE)))
            frames.extend(struct.pack("<h", max(-32768, min(32767, val))))
        wf.writeframes(bytes(frames))


def main() -> None:
    write_tone(os.path.join(SFX_DIR, "hit.wav"), [220.0, 130.0], 0.12)
    write_tone(os.path.join(SFX_DIR, "jump.wav"), [330.0, 490.0], 0.14)
    write_tone(os.path.join(SFX_DIR, "save.wav"), [440.0, 554.37, 659.25], 0.28)
    write_tone(os.path.join(MUSIC_DIR, "music_grove.wav"), [261.63, 329.63, 392.0, 329.63], 1.6, 0.14)
    write_tone(os.path.join(MUSIC_DIR, "music_boss.wav"), [196.0, 233.08, 261.63, 220.0], 1.2, 0.16)


if __name__ == "__main__":
    main()
