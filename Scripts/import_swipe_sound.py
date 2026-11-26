"""Import a user-provided local effect, preserving a gentle volume.
Requires macOS afconvert. Pass the source audio path as the only argument.
"""
from pathlib import Path
import array
import subprocess
import tempfile
import argparse
import wave

def install(source_wav):
    with wave.open(str(source_wav), 'rb') as audio:
        rate = audio.getframerate()
        samples = array.array('h', audio.readframes(audio.getnframes()))
    gain = .35 * 32767 / max(1, max(abs(value) for value in samples))
    fade = int(rate * .01)
    samples = array.array('h', (int(value * gain * min(1, i / fade, (len(samples)-1-i) / fade))
                               for i, value in enumerate(samples)))
    target = Path(__file__).resolve().parent.parent / 'Content/Audio/swipe.wav'
    with wave.open(str(target), 'wb') as audio:
        audio.setparams((1, 2, rate, 0, 'NONE', 'not compressed'))
        audio.writeframes(samples.tobytes())

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('source', type=Path)
    args = parser.parse_args()
    if not args.source.is_file():
        parser.error('Source audio file does not exist')
    with tempfile.TemporaryDirectory() as directory:
        wav = Path(directory) / 'converted.wav'
        subprocess.run(['afconvert', '-f', 'WAVE', '-d', 'LEI16@22050', '-c', '1', str(args.source), str(wav)], check=True)
        install(wav)
