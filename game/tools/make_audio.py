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
            t = i / SAMPLE_RATE
            attack = min(1.0, i / max(1, int(SAMPLE_RATE * 0.015)))
            decay = 1.0 - (i / max(1, n)) * 0.45
            val = int(32767 * amp * attack * decay * math.sin(2.0 * math.pi * f * t))
            frames.extend(struct.pack("<h", max(-32768, min(32767, val))))
        wf.writeframes(bytes(frames))


def main() -> None:
    write_tone(os.path.join(SFX_DIR, "hit.wav"), [240.0, 140.0, 95.0], 0.13, 0.28)
    write_tone(os.path.join(SFX_DIR, "jump.wav"), [300.0, 440.0, 560.0], 0.14, 0.22)
    write_tone(os.path.join(SFX_DIR, "save.wav"), [440.0, 554.37, 659.25, 880.0], 0.34, 0.22)
    write_tone(os.path.join(SFX_DIR, "step.wav"), [135.0, 95.0], 0.06, 0.12)
    write_tone(os.path.join(SFX_DIR, "dash.wav"), [480.0, 320.0, 210.0], 0.14, 0.2)
    write_tone(os.path.join(SFX_DIR, "unlock.wav"), [523.25, 659.25, 783.99, 1046.5], 0.42, 0.24)
    write_tone(os.path.join(SFX_DIR, "ui_click.wav"), [620.0, 780.0], 0.05, 0.15)
    write_tone(os.path.join(MUSIC_DIR, "music_grove.wav"), [220.0, 261.63, 329.63, 293.66, 261.63, 220.0], 2.4, 0.13)
    write_tone(os.path.join(MUSIC_DIR, "music_boss.wav"), [164.81, 196.0, 220.0, 185.0, 164.81], 1.6, 0.15)
    write_tone(os.path.join(MUSIC_DIR, "ambience_forest.wav"), [110.0, 116.54, 110.0], 2.0, 0.04)


if __name__ == "__main__":
    main()
