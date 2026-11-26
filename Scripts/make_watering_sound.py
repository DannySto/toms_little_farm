"""Import short water effects from the locally supplied shower recording."""
from array import array
from pathlib import Path
import subprocess
import tempfile
import wave

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / 'grafics-examples' / 'douche.mp3'
AUDIO = ROOT / 'Content' / 'Audio'

with tempfile.TemporaryDirectory() as directory:
    converted = Path(directory) / 'shower.wav'
    subprocess.run(['afconvert', '-f', 'WAVE', '-d', 'LEI16', str(SOURCE), str(converted)], check=True)
    with wave.open(str(converted), 'rb') as recording:
        rate = recording.getframerate()
        if recording.getnchannels() != 1 or recording.getsampwidth() != 2:
            raise ValueError('Expected a mono PCM16 recording')
        samples = array('h', recording.readframes(recording.getnframes()))

start = round(0.5 * rate)
for name, duration in [('care-shower', 0.65), ('watering', 2.2), ('orchard-watering', 5)]:
    excerpt = samples[start:start + round(duration * rate)]
    if len(excerpt) != round(duration * rate):
        raise ValueError('The recording is too short for ' + name)
    gain = 0.36 * 32767 / max(1, max(map(abs, excerpt)))
    fade = round(min(0.065, duration / 5) * rate)
    pcm = array('h', (round(value * gain * min(1, i / fade, (len(excerpt) - i - 1) / fade))
                      for i, value in enumerate(excerpt)))
    with wave.open(str(AUDIO / (name + '.wav')), 'wb') as sound:
        sound.setparams((1, 2, rate, 0, 'NONE', 'not compressed'))
        sound.writeframes(pcm.tobytes())
