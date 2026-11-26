"""Generate soft, deterministic, original offline gameplay effects (mono PCM)."""
from pathlib import Path
import math, random, wave, struct
ROOT = Path(__file__).resolve().parent.parent / 'Content' / 'Audio'
ROOT.mkdir(exist_ok=True)
RATE = 22050
rng = random.Random(42)
def save(name, duration, sample):
    samples = []
    low = 0
    for i in range(int(duration * RATE)):
        t = i / RATE
        low = low * .8 + rng.uniform(-1, 1) * .2
        envelope = min(1, t / .025, (duration - t) / .08)
        value = max(-.45, min(.45, sample(t, low) * envelope))
        samples.append(struct.pack('<h', int(value * 32767)))
    with wave.open(str(ROOT / (name + '.wav')), 'wb') as f:
        f.setparams((1, 2, RATE, 0, 'NONE', 'not compressed'))
        f.writeframes(b''.join(samples))
def tone(t, frequency): return math.sin(2 * math.pi * frequency * t)
def bell(t, start, duration, frequency):
    progress = (t - start) / duration
    if not 0 < progress < 1:
        return 0
    window = math.sin(math.pi * progress) ** 2
    return window * (tone(t - start, frequency) + .12 * tone(t - start, frequency * 2))


save('success', .55, lambda t, n: .19 * sum(
    bell(t, start, .29, pitch) for start, pitch in [(0, 523.25), (.10, 659.25), (.22, 783.99)]))
save('error', .42, lambda t, n: .16 * (bell(t, 0, .24, 349.23) + bell(t, .13, .28, 293.66)))
# swipe.wav is imported separately with import_swipe_sound.py.
save('growth', 1.0, lambda t,n: .18 * math.sin(2*math.pi*(340*t+380*t*t)) + .05*n)
save('munch', .75, lambda t,n: (.35*n + .08*tone(t,150)) * max(0,math.sin(2*math.pi*5*t))**3)
save('care-sponge', .6, lambda t,n: n * .7 * (.5+.5*math.sin(2*math.pi*7*t)))
save('care-brush', .7, lambda t,n: n * .80 * (.25 + .75 * max(0, math.sin(2*math.pi*6*t))))
# care-shower.wav is imported with make_watering_sound.py.
save('apple-pop', .16, lambda t,n: .40 * math.sin(math.tau * (390*t + 670*t*t)) * math.exp(-16*t))
save('fly-buzz', .43, lambda t,n: .20 * tone(t, 195) + .10 * tone(t, 390)
     + .055 * tone(t, 585) + .026 * tone(t, 719))
