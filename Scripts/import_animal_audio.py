#!/usr/bin/env python3
"""Fetch publicly licensed field-recording previews; create short offline WAV assets.
Run on macOS. Requires curl and Apple's afconvert; no Python dependencies.
"""
import concurrent.futures
from datetime import date
import hashlib
import html
import json
from pathlib import Path
import re
import struct
import subprocess
import tempfile
import wave

ROOT = Path(__file__).resolve().parent.parent
SOURCES = [
    ('cow', 'calebmills99', 867553, 'COW_MOO', 0, 5.5),
    ('pig', 'JarredGibb', 233169, 'Pig - Grunt 1 - 96kHz.wav', 0, 2),
    ('sheep', 'michaelperfect', 710296, 'Sheep baaing 1 - Norwegian sheep expressing itself concisely', 0, 2),
    ('chicken', 'D4XX', 607245, 'Chicken', 0, 2.5),
    ('horse', 'Salsero_classic', 826753, 'Renill de cavall / Horse Neigh', 0, 3),
    ('rabbit', 'BeeProductive', 380890, 'rabbit eating.wav', 0, 4),
    ('goat', 'TheKingOfGeeks360', 777755, 'Goats - Goat Bleat; Close Perspective', 0, 2),
    ('duck', 'gibarroule', 365133, 'Duck Quack', 0, 4),
    ('bird', 'swiftoid', 182507, 'Bird Chirp', 0, 3),
]


def fetch(url, target):
    subprocess.run(['curl', '--fail', '--location', '--silent', '--show-error',
                    '--retry', '2', '--max-time', '60', url, '--output', str(target)], check=True)


def import_sound(source):
    animal, creator, sound_id, title, offset, duration = source
    page_url = f'https://freesound.org/people/{creator}/sounds/{sound_id}/'
    with tempfile.TemporaryDirectory(prefix='farm-audio-') as directory:
        temp = Path(directory)
        page = temp / 'source.html'
        fetch(page_url, page)
        markup = page.read_text()
        if 'creativecommons.org/publicdomain/zero/1.0/' not in markup:
            raise ValueError(f'CC0 license not found on {page_url}')
        match = re.search(r'https://cdn\.freesound\.org/previews/[^"<>\s]+-hq\.mp3', markup)
        if not match:
            raise ValueError(f'No public HQ preview on {page_url}')
        preview_url = html.unescape(match.group(0))
        preview = temp / 'source.mp3'
        fetch(preview_url, preview)
        decoded = temp / 'decoded.wav'
        subprocess.run(['afconvert', '-f', 'WAVE', '-d', 'LEI16@44100', '-c', '1',
                        str(preview), str(decoded)], check=True)
        with wave.open(str(decoded)) as wav:
            assert wav.getnchannels() == 1 and wav.getsampwidth() == 2
            rate = wav.getframerate()
            wav.setpos(min(wav.getnframes(), int(offset * rate)))
            data = wav.readframes(int(duration * rate))
        samples = list(struct.unpack('<' + 'h' * (len(data) // 2), data))
        peak = max(abs(sample) for sample in samples)
        if peak < 100:
            raise ValueError(f'Silent source: {animal}')
        # Match conservative peak levels, with a short fade to avoid clicks.
        gain = 0.5 * 32767 / peak
        fade = min(int(rate * 0.025), len(samples) // 2)
        output = [int(sample * gain * min(1, i / fade, (len(samples) - 1 - i) / fade))
                  for i, sample in enumerate(samples)]
        file = f'{animal}.wav'
        destination = ROOT / 'Content' / 'Audio' / file
        with wave.open(str(destination), 'wb') as wav:
            wav.setparams((1, 2, rate, 0, 'NONE', 'not compressed'))
            wav.writeframes(struct.pack('<' + 'h' * len(output), *output))
        print(f'{animal}: {len(output) / rate:.2f}s, {destination.stat().st_size} bytes', flush=True)
        return dict(file=file, creator=creator, title=title, sourceURL=page_url,
                    previewURL=preview_url, license='CC0 1.0',
                    licenseURL='https://creativecommons.org/publicdomain/zero/1.0/',
                    retrieved=date.today().isoformat(), offsetSeconds=offset,
                    durationSeconds=round(len(output) / rate, 4),
                    modifications='HQ preview decoded to 44.1 kHz mono PCM16; excerpt; peak normalized to -6 dBFS; 25ms fades.',
                    sha256=hashlib.sha256(destination.read_bytes()).hexdigest())


if __name__ == '__main__':
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        credits = list(pool.map(import_sound, SOURCES))
    (ROOT / 'Content' / 'audio-sources.json').write_text(json.dumps(credits, ensure_ascii=False, indent=2) + '\n')
