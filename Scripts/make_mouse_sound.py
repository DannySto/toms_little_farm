"""Generate an original short, softly faded cartoon mouse squeak."""
from pathlib import Path
import math
import struct
import wave

rate = 44100
samples = bytearray()
phase = 0
for i in range(int(rate * 0.5)):
    t = i / rate
    local = t if t < 0.2 else t - 0.27
    value = 0
    if 0 <= local < 0.18:
        frequency = 2100 + 1100 * math.sin(math.pi * local / 0.18)
        phase += 2 * math.pi * frequency / rate
        envelope = math.sin(math.pi * local / 0.18) ** 2
        value = 0.24 * envelope * (math.sin(phase) + 0.18 * math.sin(2 * phase))
    samples.extend(struct.pack('<h', int(value * 32767)))
with wave.open(str(Path(__file__).resolve().parents[1] / 'Content/Audio/mouse-squeak.wav'), 'wb') as sound:
    sound.setnchannels(1)
    sound.setsampwidth(2)
    sound.setframerate(rate)
    sound.writeframes(samples)
