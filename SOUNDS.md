# Sounds

Daisy's moos live in `Moo/Resources/Moos`. Every clip comes from a recording released into the public domain under [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) on [Freesound](https://freesound.org). Credit is not required; it is given here with thanks.

| Clips | Source |
| --- | --- |
| cow-01 to cow-04, cow-11 | [Cow moos](https://freesound.org/s/177253/) |
| cow-05, cow-12 | [z-moo01.wav](https://freesound.org/s/59245/) |
| cow-06, cow-07 | [cow.wav](https://freesound.org/s/53255/) |
| cow-08 | [Cow moo #5](https://freesound.org/s/513563/) |
| cow-09 | [Cow moo #2](https://freesound.org/s/513558/) |
| cow-10 | [Moo.wav](https://freesound.org/s/275154/) |

Each clip is trimmed to under 2.3 seconds, high-passed at 70 Hz, low-passed at 7 kHz, faded in and out, and loudness-matched at -18 LUFS. cow-11 and cow-12 are cow-01 and cow-05 raised by four and three semitones for a younger, sweeter moo. The app picks one at random, never the same twice in a row.

## Dinner bell

`Moo/Resources/dinner-bell.caf` is the bell that rings at the feed times set in the Dinner bell sheet. It is not a recording: it is synthesized, made for Moo, and released with the repo under the [MIT license](LICENSE).

The sound is a hand bell rung twice in a roll of six strikes, then struck once more, with a long ring-out. Nine inharmonic partials, a short-lived bloom of high partials on each strike, and a decay per partial that shortens as the pitch rises.

The generator is Python 3 with nothing outside the standard library, so it runs anywhere ffmpeg does. It writes 16-bit, 44.1 kHz mono already at -14 LUFS and -1.5 dBTP; ffmpeg only repacks the WAV into CAF.

```python
#!/usr/bin/env python3
"""Synthesize Moo's dinner bell: a hand bell rung twice in six-strike rolls, then once.

Requires only the Python 3 standard library. Writes a 16-bit, 44.1 kHz mono WAV
that is already at -14 LUFS and -1.5 dBTP, so a converter has nothing to fix.
"""

import math
import wave

SR = 44100
DUR = 6.6
N = int(SR * DUR)

# (frequency Hz, weight, decay time constant in seconds)
PARTIALS = [
    (393.3, 0.236, 0.46),
    (784.0, 1.000, 0.68),
    (1181.0, 0.391, 0.43),
    (1575.5, 0.346, 0.32),
    (2158.5, 0.239, 0.25),
    (2682.0, 0.246, 0.19),
    (3276.0, 0.190, 0.13),
    (4200.0, 0.020, 0.09),
    (5350.0, 0.010, 0.06),
]
PHASES = [0.71, 2.13, 4.02, 5.51, 1.34, 3.77, 0.19, 5.90, 2.64]

# The strike itself: a bloom of short-lived high partials that gives the clank.
TRANSIENT = [
    (1642.0, 0.10), (1817.0, 0.09), (2043.0, 0.11), (2263.0, 0.08),
    (2411.0, 0.09), (2599.0, 0.10), (2781.0, 0.08), (2947.0, 0.09),
    (3131.0, 0.07), (3343.0, 0.08), (3517.0, 0.07), (3727.0, 0.06),
    (3911.0, 0.05), (4099.0, 0.04), (4283.0, 0.03), (4463.0, 0.03),
    (4657.0, 0.02), (4831.0, 0.02), (5011.0, 0.02), (5179.0, 0.01),
]
TRANSIENT_PHASES = [0.31, 1.77, 3.05, 4.42, 5.68, 0.93, 2.41, 3.83,
                    5.11, 0.15, 1.53, 2.97, 4.26, 5.52, 0.67, 2.05,
                    3.51, 4.79, 0.41, 1.91]
TRANSIENT_TAU = 0.055
TRANSIENT_LEVEL = 0.30

ROLL1 = 0.060
ROLL2 = 2.250
STRIKE_STEP = 0.165
GAINS = [1.00, 0.80, 0.86, 0.82, 0.87, 0.84]

STRIKES = [(ROLL1 + i * STRIKE_STEP, g) for i, g in enumerate(GAINS)]
STRIKES += [(ROLL2 + i * STRIKE_STEP, g) for i, g in enumerate(GAINS)]
STRIKES += [(3.950, 0.92)]

ATTACK = 0.0015
DRIVE = 0.15
PEAK = 0.84


def rise(t):
    return 0.5 - 0.5 * math.cos(math.pi * t / ATTACK) if t < ATTACK else 1.0


def ring(buf, i0, freq, phase, amp, tau, hang):
    """Add one exponentially decaying partial to the buffer."""
    end = min(N, i0 + int(hang * tau * SR))
    step = 2 * math.pi * freq / SR
    for i in range(i0, end):
        t = (i - i0) / SR
        buf[i] += amp * math.exp(-t / tau) * rise(t) * math.sin(step * (i - i0) + phase)


def synth():
    buf = [0.0] * N
    for t0, gain in STRIKES:
        i0 = int(t0 * SR)
        for (freq, weight, tau), phase in zip(PARTIALS, PHASES):
            ring(buf, i0, freq, phase, gain * weight, tau, 6.5)
        for (freq, weight), phase in zip(TRANSIENT, TRANSIENT_PHASES):
            ring(buf, i0, freq, phase, gain * TRANSIENT_LEVEL * weight,
                 TRANSIENT_TAU, 5.0)
    return buf


def biquad(buf, cutoff, kind, q=0.7071):
    w0 = 2 * math.pi * cutoff / SR
    alpha = math.sin(w0) / (2 * q)
    if kind == "low":
        b0 = (1 - math.cos(w0)) / 2
        b1 = 1 - math.cos(w0)
        b2 = b0
    else:
        b0 = (1 + math.cos(w0)) / 2
        b1 = -(1 + math.cos(w0))
        b2 = b0
    a0, a1, a2 = 1 + alpha, -2 * math.cos(w0), 1 - alpha
    x1 = x2 = y1 = y2 = 0.0
    out = []
    for v in buf:
        y = (b0 * v + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2) / a0
        x2, x1 = x1, v
        y2, y1 = y1, y
        out.append(y)
    return out


def shape(buf):
    """Soften peaks, keep everything below 8 kHz, normalize, and fade the tail."""
    for _ in range(2):
        buf = biquad(buf, 170.0, "high")
    peak = max(abs(v) for v in buf)
    buf = [math.tanh(DRIVE * v / peak) for v in buf]
    for _ in range(2):
        buf = biquad(buf, 6800.0, "low")

    fade = int(0.15 * SR)
    for i in range(fade):
        buf[i] *= 0.5 - 0.5 * math.cos(math.pi * i / fade)
    for i in range(N - fade, N):
        buf[i] *= 0.5 + 0.5 * math.cos(math.pi * (i - (N - fade)) / fade)

    peak = max(abs(v) for v in buf)
    return [v / peak * PEAK for v in buf]


def write(path, samples):
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(b"".join(
            int(round(max(-1.0, min(1.0, v)) * 32767)).to_bytes(2, "little", signed=True)
            for v in samples))


if __name__ == "__main__":
    write("dinner-bell.wav", shape(synth()))
```

Save it as `make_dinner_bell.py` and rebuild the sound from the repo root:

```sh
python3 make_dinner_bell.py
ffmpeg -y -i dinner-bell.wav -c:a pcm_s16le Moo/Resources/dinner-bell.caf
rm dinner-bell.wav
```

`Moo/Resources/dinner-bell-quiet.caf` is ten seconds of silence, for bells set to Vibrate. The system vibrates with every alarm, so a silent sound leaves only the vibration:

```sh
ffmpeg -y -f lavfi -i anullsrc=r=8000:cl=mono -t 10 -c:a pcm_s16le Moo/Resources/dinner-bell-quiet.caf
```

The bell's output is 6.6 s, 44.1 kHz, mono, 16-bit PCM: -14.0 LUFS integrated, true peak -1.5 dBTP, and nothing meaningful above 8 kHz. To check it and see it:

```sh
ffmpeg -i Moo/Resources/dinner-bell.caf -filter_complex ebur128=peak=true -f null -
ffmpeg -y -i Moo/Resources/dinner-bell.caf -lavfi "showspectrumpic=s=1479x696:legend=1:scale=log:color=intensity:stop=12000" dinner-bell.png
```
