# Added: 효과음 합성 (numpy+wave) → assets/sfx/*.wav
import numpy as np, wave, os
R = 22050
def tone(freqs, dur, vol=0.4, decay=6.0, wave_kind="sq"):
    out = np.zeros(int(R * dur))
    seg = len(out) // len(freqs)
    for i, f in enumerate(freqs):
        t = np.arange(seg) / R
        w = np.sign(np.sin(2 * np.pi * f * t)) if wave_kind == "sq" else np.sin(2 * np.pi * f * t)
        out[i * seg:(i + 1) * seg] = w * np.exp(-decay * t)
    return out * vol
def save(name, x):
    os.makedirs("assets/sfx", exist_ok=True)
    with wave.open(f"assets/sfx/{name}.wav", "wb") as f:
        f.setnchannels(1); f.setsampwidth(2); f.setframerate(R)
        f.writeframes((np.clip(x, -1, 1) * 32767).astype("<i2").tobytes())
save("click", tone([880], 0.05, 0.25, 40))
save("summon", tone([523, 659, 784], 0.3, 0.3, 8, "sin"))
save("enhance", tone([523, 659, 784, 1047], 0.45, 0.3, 5))
save("world", tone([392, 523, 659, 784, 1047], 0.9, 0.3, 3, "sin"))
