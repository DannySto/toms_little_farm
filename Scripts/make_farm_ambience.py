"""Build a seamless, quiet farm bed from the bundled CC0 animal recordings.

Attribution and original recording hashes are in Content/audio-sources.json.
Run from any directory; uses only Python's standard library.
"""
from array import array
from pathlib import Path
import sys
import wave

ROOT = Path(__file__).resolve().parents[1]
AUDIO = ROOT / 'Content' / 'Audio'
RATE = 44100
DURATION = 89
mix = array('f', [0]) * (RATE * DURATION)


def overlay(name, start, gain):
    with wave.open(str(AUDIO / (name + '.wav')), 'rb') as source:
        assert source.getframerate() == RATE
        assert source.getnchannels() == 1 and source.getsampwidth() == 2
        samples = array('h', source.readframes(source.getnframes()))
    if sys.byteorder != 'little':
        samples.byteswap()
    for i, sample in enumerate(samples):
        # Fade each excerpt and wrap across the loop boundary without a click.
        fade = min(1, i / 2205, (len(samples) - 1 - i) / 2205)
        mix[(int(start * RATE) + i) % len(mix)] += sample * gain * fade


# One distant bird call per 89-second bed.
overlay('bird', 24, 0.24)
for name, start, gain in [('cow', 5, .25), ('chicken', 12, .24),
                           ('sheep', 20, .20), ('duck', 28, .18),
                           ('horse', 39, .18), ('chicken', 55, .20), ('sheep', 66, .17), ('goat', 78, .17)]:
    overlay(name, start, gain)
output = array('h', (int(max(-32767, min(32767, sample))) for sample in mix))
if sys.byteorder != 'little':
    output.byteswap()
with wave.open(str(AUDIO / 'ambience.wav'), 'wb') as destination:
    destination.setnchannels(1)
    destination.setsampwidth(2)
    destination.setframerate(RATE)
    destination.writeframes(output.tobytes())
