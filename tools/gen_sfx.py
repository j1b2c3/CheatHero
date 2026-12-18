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

# Added: 배경 음악 — 칩튠 루프 (C-Am-F-G, 4마디 x2, 120BPM). 사각파 멜로디 + 삼각파 베이스 + 짧은 노이즈 박자
def bgm():
    beat = 0.5; n8 = beat / 2
    hz = lambda m: 440.0 * 2 ** ((m - 69) / 12)
    chords = [60, 57, 53, 55]   # C Am F G 근음
    mel = [[72,76,79,76,74,76,72,67],[69,72,76,72,71,72,69,64],[65,69,72,69,67,69,72,74],[67,71,74,71,72,74,76,79],
           [72,79,76,72,74,76,79,84],[69,76,72,69,71,72,76,72],[65,72,69,65,67,69,72,77],[74,71,67,71,74,77,76,74]]
    out = []
    rng = np.random.default_rng(1)
    for bar in range(8):
        root = chords[bar % 4]
        for i in range(8):
            t = np.arange(int(R * n8)) / R
            env = np.exp(-4 * t) * np.minimum(1.0, t / 0.01) * np.minimum(1.0, (n8 - t) / 0.01)   # Modified: 음 앞뒤 10ms 페이드 (딸깍·삑 소리 제거)
            ph = 2*np.pi*hz(mel[bar][i])*t
            lead = (np.sin(ph) + 0.3*np.sin(3*ph)) * 0.07 * env   # Modified: 날카로운 사각파 → 부드러운 음색, 음량 낮춤
            bf = hz(root - 12 + (7 if i % 4 == 2 else 0))
            bass = (2/np.pi) * np.arcsin(np.sin(2*np.pi*bf*t)) * 0.16 * np.minimum(1.0, t / 0.01) * np.minimum(1.0, (n8 - t) / 0.01)   # Modified: 페이드
            hat = rng.uniform(-1, 1, len(t)) * np.exp(-60 * t) * (0.06 if i % 2 else 0.03)
            out.append(lead + bass + hat)
    return np.concatenate(out)
save("bgm", bgm())

# Added: 타격음(낮고 짧은 '툭') · 보스 처치음(낮은 '쿵' + 짧은 상승음). 삑 소리가 나지 않게 고음·사각파는 쓰지 않음
def hit():
    t = np.arange(int(R * 0.06)) / R
    rng = np.random.default_rng(2)
    body = np.sin(2*np.pi*(180 - 900*t)*t) * np.exp(-50 * t)
    noise = rng.uniform(-1, 1, len(t)) * np.exp(-90 * t) * 0.3
    return (body + noise) * 0.35 * np.minimum(1.0, t / 0.002)
def boss_kill():
    t = np.arange(int(R * 0.35)) / R
    thump = np.sin(2*np.pi*(110 - 120*t)*t) * np.exp(-9 * t)
    rise = np.sin(2*np.pi*(330 + 400*t)*t) * np.exp(-8 * t) * 0.25
    return (thump + rise) * 0.45 * np.minimum(1.0, t / 0.003)
save("hit", hit())
save("boss_kill", boss_kill())
