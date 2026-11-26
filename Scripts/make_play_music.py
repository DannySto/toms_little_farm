"""Original playful farm melody; no samples or melodies from television shows.

Rebuilds ambience from source calls; barn contains music only, coop keeps its hens.
Python standard library only. The eight-bar melody loops at 108 beats/minute.
"""
from array import array
from pathlib import Path
import math
import random
import runpy
import sys
import wave

AUDIO = Path(__file__).resolve().parents[1] / 'Content' / 'Audio'
RATE = 44100
BEAT = 60 / 108
DURATION = 32 * BEAT
# Original call-and-response tune in C major, with small pauses to leave room for voices.
NOTES = [72, 76, 79, None, 77, 76, 74, None,
         74, 77, 81, 79, 76, None, 74, None,
         72, 76, 79, 84, 83, 79, 77, None,
         76, 74, 72, None, 67, 71, 72, None]
melody = array('f', [0]) * round(RATE * DURATION)


def note(midi, start, duration, gain, harmonics=(1, .22)):
    frequency = 440 * 2 ** ((midi - 69) / 12)
    for i in range(round(duration * RATE)):
        t = i / RATE
        phase = math.tau * frequency * t
        envelope = min(1, t / .018) * max(0, 1 - t / duration) ** 2
        value = sum(level * math.sin((partial + 1) * phase)
                    for partial, level in enumerate(harmonics))
        melody[(round(start * RATE) + i) % len(melody)] += gain * envelope * value


for beat, midi in enumerate(NOTES):
    if midi is not None:
        note(midi, beat * BEAT, BEAT * .82, .15)
        note(midi - 12, (beat + .20) * BEAT, BEAT * .68, .033, (1, .42, .12))
for bar, (root, third) in enumerate([(48, 4), (53, 4), (50, 3), (55, 4),
                                      (48, 4), (53, 4), (55, 4), (48, 4)]):
    start = bar * 4 * BEAT
    note(root, start, BEAT * 1.65, .10, (1, .38, .14))
    note(root + 7, start + 2 * BEAT, BEAT * 1.5, .08, (1, .38, .14))
    for beat in [1, 3]:
        note(root - 12, start + beat * BEAT, BEAT * .30, .045, (1, .22, .12))
    for beat in [.5, 1.5, 2.5, 3.5]:
        for interval in [0, third, 7]:
            note(root + 12 + interval, start + beat * BEAT, BEAT * .60,
                 .025, (1, .35, .17, .08))


# Light hand percussion accents the offbeats between the melody and animal calls.
percussion = random.Random(24)
for beat in range(32):
    for offset, gain in [(0.0, .017), (0.52, .030)]:
        start = round((beat + offset) * BEAT * RATE)
        previous = 0
        for sample in range(round(.074 * RATE)):
            noise = percussion.uniform(-1, 1)
            time = sample / RATE
            envelope = min(1, time / .004) * (1 - time / .074) ** 2
            melody[(start + sample) % len(melody)] += gain * envelope * (noise - previous)
            previous = noise


def write(name, samples):
    pcm = array('h', (round(max(-.48, min(.48, value)) * 32767) for value in samples))
    if sys.byteorder != 'little':
        pcm.byteswap()
    with wave.open(str(AUDIO / (name + '.wav')), 'wb') as output:
        output.setparams((1, 2, RATE, 0, 'NONE', 'not compressed'))
        output.writeframes(pcm.tobytes())


write('barn-music', melody)
runpy.run_path(str(Path(__file__).with_name('make_farm_ambience.py')))
with wave.open(str(AUDIO / 'chicken.wav'), 'rb') as source:
    params = source.getparams()
    call = source.readframes(source.getnframes())
with wave.open(str(AUDIO / 'coop-ambience.wav'), 'wb') as output:
    output.setparams(params)
    silence = bytes(params.framerate * params.nchannels * params.sampwidth)
    output.writeframes(silence * 9 + call + silence * 13 + call + silence * 8)
for name in ['ambience', 'coop-ambience']:
    with wave.open(str(AUDIO / (name + '.wav')), 'rb') as source:
        assert source.getframerate() == RATE and source.getnchannels() == 1
        pcm = array('h', source.readframes(source.getnframes()))
    if sys.byteorder != 'little':
        pcm.byteswap()
    # Whole melody cycles keep both the tune and animal bed seamless.
    length = len(melody) * max(1, round(len(pcm) / len(melody)))
    bed = array('f', (.55 * pcm[i % len(pcm)] / 32768 for i in range(length)))
    result = array('f', (melody[i % len(melody)] + .55 * pcm[i % len(pcm)] / 32768
                         for i in range(length)))
    # Smooth the bed wrap; the final note already decays to silence.
    fade = round(.025 * RATE)
    for i in range(fade):
        for track in (bed, result):
            track[i] *= i / fade
            track[-1-i] *= i / fade
    write('coop-animals' if name == 'coop-ambience' else 'farm-animals', bed)
    write(name, result)
