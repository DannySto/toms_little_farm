"""Rebuild the tractor engine and import a local horn recording."""
from array import array
from pathlib import Path
import argparse
import math
import random
import struct
import subprocess
import tempfile
import wave

AUDIO = Path(__file__).resolve().parents[1] / 'Content/Audio'
RATE = 44100


def write(name, pcm, rate=RATE):
    with wave.open(str(AUDIO / (name + '.wav')), 'wb') as sound:
        sound.setparams((1, 2, rate, 0, 'NONE', 'not compressed'))
        sound.writeframes(pcm)


def make_engine():
    rng = random.Random(91)
    samples = bytearray()
    for i in range(RATE * 2):
        t = i / RATE
        pulse = (.5 + .5 * math.cos(math.tau * 30 * t)) ** 5
        value = .35 * math.sin(math.tau * 60 * t) + .18 * math.sin(math.tau * 120 * t)
        value += .30 * pulse * rng.uniform(-1, 1)
        value *= min(1, t / .005, (2 - t) / .005)
        samples.extend(struct.pack('<h', int(value * 26000)))
    write('tractor-engine', samples)


def make_idle():
    samples = array('h')
    # A slow diesel lope with alternating strong and weak combustion strokes.
    pulses_per_second = 7
    accents = (1.0, 0.76, 0.93, 0.72, 0.97, 0.8, 0.89)
    for i in range(2 * RATE):
        stroke = i * pulses_per_second / RATE
        pulse = int(stroke)
        age = (stroke - pulse) / pulses_per_second
        attack = min(1, age / 0.009)
        decay = math.exp(-41 * age) * min(1, (1 / pulses_per_second - age) / 0.015)
        body = 12500 * math.sin(math.tau * 43 * age) + 4400 * math.sin(math.tau * 86 * age)
        grit = 2200 * math.sin(math.tau * 153 * age) * math.exp(-36 * age)
        samples.append(round(accents[pulse % len(accents)] * attack * decay * (body + grit)))
    write('tractor-idle', samples.tobytes())


def import_horn(source):
    with tempfile.TemporaryDirectory() as directory:
        pcm = Path(directory) / 'horn.wav'
        subprocess.run(['afconvert', '-f', 'WAVE', '-d', 'LEI16', str(source), str(pcm)], check=True)
        with wave.open(str(pcm), 'rb') as decoded:
            channels = decoded.getnchannels()
            rate = decoded.getframerate()
            values = array('h', decoded.readframes(decoded.getnframes()))
    mono = [sum(values[i:i + channels]) / channels for i in range(0, len(values), channels)]
    gain = .40 * 32767 / max(1, max(map(abs, mono)))
    fade = round(.018 * rate)
    samples = array('h', (round(value * gain * min(1, i / fade, (len(mono)-1-i) / fade))
                          for i, value in enumerate(mono)))
    write('tractor-horn', samples.tobytes(), rate)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--horn', type=Path)
    args = parser.parse_args()
    if args.horn:
        import_horn(args.horn)
    else:
        make_engine()
        make_idle()
