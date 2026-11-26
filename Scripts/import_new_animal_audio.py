#!/usr/bin/env python3
"""Import four CC0 recordings as short, quiet, offline WAV files.
Uses curl and afconvert on macOS; preserves existing recording credits.
"""
from datetime import date
import hashlib
import json
from pathlib import Path
import re
import struct
import subprocess
import tempfile
import wave
from import_animal_audio import import_sound, fetch

ROOT = Path(__file__).resolve().parents[1]
SOURCES = [('donkey', 'donkey-braying-1-s1549.html', 1549, 5.5),
           ('dog', 'barking-dog-3-s2955.html', 2955, 4),
           ('cat', 'meow-cat-2-s1890.html', 1890, 3)]


def import_bigsoundbank(animal, page, identifier, duration):
    url = 'https://bigsoundbank.com/' + page
    with tempfile.TemporaryDirectory(prefix='farm-new-audio-') as directory:
        temp = Path(directory)
        fetch(url, temp / 'page.html')
        markup = (temp / 'page.html').read_text()
        if 'CC0' not in markup:
            raise ValueError('Missing CC0 declaration: ' + url)
        match = re.search(r'https://bigsoundbank.com/UPLOAD/mp3/[^"<>\s]+\.mp3', markup)
        if not match:
            raise ValueError('Missing preview URL: ' + url)
        preview = match.group(0)
        fetch(preview, temp / 'source.mp3')
        subprocess.run(['afconvert', '-f', 'WAVE', '-d', 'LEI16@44100', '-c', '1',
                        str(temp / 'source.mp3'), str(temp / 'decoded.wav')], check=True)
        with wave.open(str(temp / 'decoded.wav')) as source:
            pcm = source.readframes(round(duration * 44100))
        samples = struct.unpack('<' + 'h' * (len(pcm) // 2), pcm)
        peak = max(abs(v) for v in samples)
        if peak < 100:
            raise ValueError('Silent recording: ' + animal)
        output = [round(v * (.5 * 32767 / peak) * min(1, i / 1102, (len(samples)-1-i) / 1102))
                  for i, v in enumerate(samples)]
        destination = ROOT / 'Content' / 'Audio' / (animal + '.wav')
        with wave.open(str(destination), 'wb') as wav:
            wav.setparams((1, 2, 44100, 0, 'NONE', 'not compressed'))
            wav.writeframes(struct.pack('<' + 'h' * len(output), *output))
        return dict(file=destination.name, creator='Joseph SARDIN', title=page.removesuffix('.html'),
                    sourceURL=url, previewURL=preview, license='CC0 1.0',
                    licenseURL='https://creativecommons.org/publicdomain/zero/1.0/',
                    retrieved=date.today().isoformat(), offsetSeconds=0,
                    durationSeconds=round(len(output)/44100, 4),
                    modifications='MP3 preview decoded to 44.1kHz mono PCM16; excerpt; -6dBFS peak; 25ms fades.',
                    sha256=hashlib.sha256(destination.read_bytes()).hexdigest())


if __name__ == '__main__':
    credits = [import_sound(('goose', 'jahjahjahjah', 805297, 'goose honk', 0, 3))]
    credits += [import_bigsoundbank(*source) for source in SOURCES]
    manifest = ROOT / 'Content' / 'audio-sources.json'
    old = json.loads(manifest.read_text())
    names = {credit['file'] for credit in credits}
    manifest.write_text(json.dumps([credit for credit in old if credit['file'] not in names] + credits,
                                   ensure_ascii=False, indent=2) + '\n')
