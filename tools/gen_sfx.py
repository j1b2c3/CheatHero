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
    n = int(R * 0.008); out[-n:] *= np.linspace(1, 0, n)   # Added: C-451 — 끝이 툭 끊기던 것
    return out * vol
# Added: C-551 — 휴대폰 스피커는 350Hz 아래를 거의 못 냄. 낮은 소리에 배음(350~1600Hz)을 얹어 그 위에서 들리는 크기(dB)를 맞춤
PHONE = {"boss_kill": -20, "hit": -27, "hit_2": -28, "hit_3": -28, "fail": -21, "s_shadow": -25, "s_bolt": -25, "s_blood": -25, "s_fire": -24, "s_sk_bolt": -24, "s_sk_blast": -23}
def band(x, lo, hi):   # 경계가 부드러운 거르개
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / R) + 1e-3
    return np.fft.irfft(X / (1 + (lo / f) ** 4) / (1 + (f / hi) ** 6), len(x))
def loud(x):   # 0.05초 토막 가운데 큰 쪽의 크기
    k = int(R * 0.05); return 20 * np.log10(np.percentile([np.sqrt((x[i:i + k] ** 2).mean()) for i in range(0, max(len(x) - k, 1), k)], 95) + 1e-9)
def phone(x, want):
    lo = band(x, 1, 350); h = band(np.tanh(5 * lo / np.abs(lo).max() + 0.8), 350, 1600) * np.minimum(1, np.arange(len(x)) / (R * 0.004)) * np.minimum(1, (len(x) - np.arange(len(x))) / (R * 0.01))
    k = 1.0
    for _ in range(8):   # 저음은 그만큼 줄여 이어폰·PC 에서의 크기는 그대로
        a, b = 0.0, 2.0
        for _ in range(16):
            g = (a + b) / 2
            a, b = (g, b) if loud(band(k * x + g * h, 350, 1e5)) < want else (a, g)
        y = k * x + a * h
        k *= 10 ** ((loud(x) - loud(y)) / 20)
    return y
def save(name, x):
    if name in PHONE:   # Added: C-551
        x = phone(x, PHONE[name])
    os.makedirs("assets/sfx", exist_ok=True)
    with wave.open(f"assets/sfx/{name}.wav", "wb") as f:
        f.setnchannels(1); f.setsampwidth(2); f.setframerate(R)
        f.writeframes((np.clip(x, -1, 1) * 32767).astype("<i2").tobytes())
save("click", tone([880], 0.05, 0.25, 40))
# Removed: save("summon", tone([523, 659, 784], 0.3, 0.3, 8, "sin"))
# Removed: save("enhance", tone([523, 659, 784, 1047], 0.45, 0.3, 5))
def bell(notes, dur, vol=0.2, decay=5.0):   # Added: C-451 — 부드러운 종소리. notes = [(시작 초, 주파수, 세기)]
    out = np.zeros(int(R * dur))
    for at, f, k in notes:
        i = int(R * at); t = np.arange(len(out) - i) / R
        w = np.sin(2*np.pi*f*t) + 0.25*np.sin(2*np.pi*2*f*t)*np.exp(-4*t) + 0.08*np.sin(2*np.pi*3.01*f*t)*np.exp(-9*t)
        out[i:] += w * k * np.exp(-decay * t) * np.minimum(1.0, t / 0.006)
    n = int(R * 0.03); out[-n:] *= np.linspace(1, 0, n)   # 끝이 툭 끊기지 않게
    return out * vol
save("enhance", bell([(0, 523, 1), (0.06, 659, 1), (0.12, 1047, 1)], 0.45, 0.2, 9))   # Modified: C-451 — 가장 자주 나는 소리가 가장 크고 날카롭던 것 (사각파)
save("tier", bell([(0, 659, 1), (0, 988, 0.5)], 0.5, 0.22, 8))   # Added: C-451 — 소환 등급이 오를 때 (오를수록 높게 재생)
save("rare", bell([(0, 523, .8), (.09, 659, .8), (.18, 784, .8), (.27, 1047, 1), (.27, 659, .7), (.27, 784, .7), (.55, 1319, .5), (.68, 1568, .4)], 1.6, 0.2, 2.6))   # Added: C-451 — SSR 이상 등장
save("reward", bell([(0, 784, 1), (.08, 988, .9), (.16, 1175, .9), (.16, 784, .5)], 0.7, 0.18, 7))   # Added: C-451 — 보상 창
save("fail", bell([(0, 294, 1), (.18, 233, 1), (.18, 175, .7)], 0.8, 0.24, 5))   # Added: C-451 — 보스를 못 잡았을 때
# Removed: save("world", tone([392, 523, 659, 784, 1047], 0.9, 0.3, 3, "sin"))
save("summon", bell([(0, 523, .8), (.05, 784, .9), (.1, 1047, .7)], 0.4, 0.15, 10))   # Modified: C-613 — 일반 소환이 SSR 등장(rare)보다 크던 것
# Modified: C-613 — 새 월드·엔딩. 0.9초 삐 소리 → 빠르게 오르는 음 뒤에 화음이 길게 울림
save("world", bell([(0, 392, .7), (.12, 523, .7), (.24, 659, .7), (.36, 784, .8)] + [(.55, f, k) for f, k in [(262, .6), (392, .6), (523, 1), (659, .8), (784, .8), (1047, .7)]]
    + [(.95, 1319, .35), (1.1, 1568, .3), (1.25, 2093, .2)], 2.6, 0.15, 1.7))

# Added: 배경 음악 — 칩튠 루프 (C-Am-F-G, 4마디 x2, 120BPM). 사각파 멜로디 + 삼각파 베이스 + 짧은 노이즈 박자
# Modified: C-451 — 16초 하나만 반복되던 것 → 네 부분 64초. 앞 16초는 그대로
AM, F, C, G, DM, EM = 57, 53, 60, 55, 50, 52
PARTS = [
    None,   # 원래 곡
    ([AM, F, C, G, AM, F, DM, EM], [[69,0,72,0,76,0,72,0],[69,0,72,0,77,0,76,72],[67,0,72,0,76,0,79,0],[74,0,71,0,67,0,71,0],
        [69,0,72,0,76,0,81,0],[77,0,76,0,72,0,69,0],[74,0,77,0,76,0,74,0],[71,0,68,0,71,0,76,0]], 0.9),   # 단조, 음이 드문드문
    ([F, G, EM, AM, F, G, C, C], [[72,0,0,69,72,0,74,0],[74,0,0,71,74,0,76,0],[76,0,0,71,67,0,71,0],[72,0,0,69,64,0,69,0],
        [72,0,0,69,72,0,77,0],[79,0,0,77,74,0,71,0],[72,0,0,76,79,0,76,0],[72,0,0,0,67,0,0,0]], 0.75),   # 잔잔한 부분
    ([C, AM, F, G, C, EM, F, G], [[84,79,76,79,84,79,76,72],[81,76,72,76,81,76,72,69],[77,72,69,72,77,76,74,72],[74,79,83,79,74,71,74,79],
        [84,83,84,79,76,79,72,76],[83,79,76,71,76,79,83,79],[81,77,72,77,81,84,81,77],[79,74,71,74,79,77,76,74]], 0.8),   # 밝은 마무리
]
def bgm(part=0):
    beat = 0.5; n8 = beat / 2
    hz = lambda m: 440.0 * 2 ** ((m - 69) / 12)
    chords = [60, 57, 53, 55]   # C Am F G 근음
    mel = [[72,76,79,76,74,76,72,67],[69,72,76,72,71,72,69,64],[65,69,72,69,67,69,72,74],[67,71,74,71,72,74,76,79],
           [72,79,76,72,74,76,79,84],[69,76,72,69,71,72,76,72],[65,72,69,65,67,69,72,77],[74,71,67,71,74,77,76,74]]
    k = 1.0
    if part:
        chords, mel, k = PARTS[part]
    out = []
    rng = np.random.default_rng(1)
    for bar in range(8):
        root = chords[bar % len(chords)]
        for i in range(8):
            t = np.arange(int(R * n8)) / R
            env = np.exp(-4 * t) * np.minimum(1.0, t / 0.01) * np.minimum(1.0, (n8 - t) / 0.01)   # Modified: 음 앞뒤 10ms 페이드 (딸깍·삑 소리 제거)
            ph = 2*np.pi*hz(mel[bar][i])*t
            lead = (np.sin(ph) + 0.35*np.sin(2*ph) + 0.12*np.sin(3*ph)) * 0.13 * k * (mel[bar][i] > 0) * env   # Modified: C-551 — 휴대폰에서 베이스만 남아 거의 안 들리던 것 → 멜로디를 키우고 셋째 배음은 줄임 (0.07) / 날카로운 사각파 → 부드러운 음색, 음량 낮춤
            bf = hz(root - 12 + (7 if i % 4 == 2 else 0))
            bass = (2/np.pi) * np.arcsin(np.sin(2*np.pi*bf*t)) * 0.13 * np.minimum(1.0, t / 0.01) * np.minimum(1.0, (n8 - t) / 0.01)   # Modified: C-551 (0.16) / 페이드
            hat = rng.uniform(-1, 1, len(t)) * np.exp(-60 * t) * (0.06 if i % 2 else 0.03)
            out.append(lead + bass + hat)
    return np.concatenate(out)
# Removed: save("bgm", bgm())
save("bgm", np.concatenate([bgm(i) for i in range(4)]))

# Added: 타격음(낮고 짧은 '툭') · 보스 처치음(낮은 '쿵' + 짧은 상승음). 삑 소리가 나지 않게 고음·사각파는 쓰지 않음
def hit(f=180, nd=90, nk=0.3, seed=2):   # Modified: C-615 — 낮은 울림 f, 바람 소리 길이 nd·세기 nk
    t = np.arange(int(R * 0.06)) / R
    rng = np.random.default_rng(seed)
    body = np.sin(2*np.pi*(f - 900*t)*t) * np.exp(-50 * t)
    noise = rng.uniform(-1, 1, len(t)) * np.exp(-nd * t) * nk
    return (body + noise) * 0.35 * np.minimum(1.0, t / 0.002)
def boss_kill():
    t = np.arange(int(R * 0.35)) / R
    thump = np.sin(2*np.pi*(110 - 120*t)*t) * np.exp(-9 * t)
    rise = np.sin(2*np.pi*(330 + 400*t)*t) * np.exp(-8 * t) * 0.25
    return (thump + rise) * 0.45 * np.minimum(1.0, t / 0.003)
save("hit", hit())
save("hit_2", hit(150, 60, 0.45, 3))   # Added: C-615 — 같은 타격음이 0.55초마다 되풀이되던 것
save("hit_3", hit(215, 130, 0.35, 4))
save("boss_kill", boss_kill())

# Added: C-468 — 스킬 소리 (s_*.wav). 자주 나므로 타격음보다 작고 짧게, 고음은 여리게
def noise(dur, f0, f1, q=0.5, seed=3):   # 가운데 주파수가 f0→f1 로 옮겨 가는 바람 소리
    n = int(R * dur); x = np.random.default_rng(seed).normal(0, 1, n); X = np.fft.rfft(x); fr = np.fft.rfftfreq(n, 1 / R) + 1
    a, b = [np.fft.irfft(X * np.exp(-(np.log(fr / f) / q) ** 2), n) for f in (f0, f1)]
    k = np.linspace(0, 1, n); y = a / np.abs(a).max() * (1 - k) + b / np.abs(b).max() * k
    return y
def fall(dur, f0, f1, dec):   # 주파수가 미끄러지는 울림
    t = np.arange(int(R * dur)) / R
    return np.sin(2 * np.pi * np.cumsum(f1 + (f0 - f1) * np.exp(-8 * t)) / R) * np.exp(-dec * t) * np.minimum(1, t / 0.004)
def ring(freqs, dur, dec):   # 금속·얼음 울림
    t = np.arange(int(R * dur)) / R
    return sum(np.sin(2 * np.pi * f * t) * np.exp(-dec * (1 + i * 0.4) * t) / (1 + i) for i, f in enumerate(freqs)) * np.minimum(1, t / 0.003)
def dec(x, k):
    t = np.arange(len(x)) / R
    return x * np.exp(-k * t) * np.minimum(1, t / 0.005)
def whoosh(dur=0.2, f0=900, f1=2600, seed=3):
    return noise(dur, f0, f1, 0.45, seed) * np.sin(np.pi * np.linspace(0, 1, int(R * dur))) ** 2
def mix(parts, peak):   # parts = [(시작 초, 소리, 세기)]
    out = np.zeros(max(int(R * at) + len(x) for at, x, _ in parts))
    for at, x, k in parts:
        i = int(R * at); out[i:i + len(x)] += x * k
    n = int(R * 0.05); out[-n:] *= np.linspace(1, 0, n)
    return out / np.abs(out).max() * peak
CUTS = [(0, whoosh(), 0.5), (0.18, whoosh(seed=4), 0.5)]   # 동료 스킬 앞부분의 베기 두 번. 마지막 한 방은 0.34초
rg = np.random.default_rng(5)
crack = np.repeat(rg.uniform(0, 1, 60) > 0.55, R // 120)[:int(R * 0.45)].astype(float)
END = {
    "fire": [(0.34, dec(noise(0.7, 500, 160, 0.8), 4), 1), (0.34, fall(0.5, 130, 45, 7), 0.9)],
    "ice": [(0.34, ring([1568, 2349, 3322], 0.5, 9), 0.5), (0.41, ring([2093, 3136], 0.45, 9), 0.4), (0.34, dec(noise(0.25, 5000, 3000), 16), 0.5)],
    "bolt": [(0.34, dec(noise(0.45, 3000, 900, 1.0)[:len(crack)] * crack, 6), 1), (0.34, fall(0.4, 160, 50, 8), 0.7)],
    "shadow": [(0.30, fall(0.7, 220, 48, 4), 1), (0.30, dec(noise(0.6, 250, 120), 5), 0.6)],
    "moon": [(0.34, bell([(0, 784, 1), (0.05, 1175, .7), (0.1, 1568, .4)], 0.75, 1, 5), 0.7)],
    "sun": [(0.34, bell([(0, 523, 1), (0.04, 784, .8), (0.08, 1047, .6)], 0.7, 1, 6), 0.6), (0.34, dec(noise(0.5, 700, 300), 6), 0.6)],
    "blood": [(0.34, dec(noise(0.3, 700, 250, 0.7), 11), 1), (0.34, fall(0.35, 110, 50, 9), 0.9)],
    "poison": [(0.34 + i * 0.07, fall(0.1, f, f * 1.7, 22), 0.8) for i, f in enumerate([300, 420, 260, 500, 360])],
    "steel": [(0.34, ring([1244, 2010, 2930], 0.5, 9), 0.7), (0.34, dec(noise(0.12, 4000, 2500), 30), 0.6)],
}
for k, v in END.items():
    save("s_" + k, mix(CUTS + v, 0.24))
save("s_cut", mix(CUTS + [(0.34, whoosh(0.26, 1200, 3000, 6), 0.8)], 0.22))
save("s_guard", mix([(0, ring([392, 622, 1010], 0.6, 6), 1), (0, dec(noise(0.1, 1800, 900), 30), 0.5)], 0.22))
save("s_heal", bell([(0, 659, 1), (.09, 880, .8), (.18, 1319, .5)], 0.8, 0.14, 5))
save("s_buff", bell([(0, 392, 1), (.08, 523, .9), (.16, 784, .7)], 0.7, 0.15, 6))
save("s_sk_slash", mix([(0, whoosh(0.28, 700, 2600), 1), (0.12, dec(noise(0.2, 1500, 500), 14), 0.7)], 0.26))   # 용사 스킬: 바로 터짐
save("s_sk_bolt", mix([(0, dec(noise(0.45, 3000, 900, 1.0)[:len(crack)] * crack, 6), 1), (0, fall(0.4, 160, 50, 8), 0.7)], 0.26))
save("s_sk_whirl", mix([(i * 0.13, whoosh(0.2, 700, 1900, 7 + i), 1) for i in range(4)], 0.22))
save("s_sk_pierce", mix([(i * 0.13, whoosh(0.13, 1800, 4000, 11 + i), 1) for i in range(3)], 0.22))
save("s_sk_blast", mix([(0, dec(noise(0.7, 600, 140, 0.8), 5), 1), (0, fall(0.5, 140, 42, 6), 1)], 0.3))
# Added: C-614 — 환생·승급이 장비 강화와 같은 소리였던 것
# 환생: 화면이 어두워지는 0.4초 동안 바람이 차오르고, 용사가 나타날 때 화음이 울림 (연출 2.2초)
save("rebirth", mix([(0, noise(0.55, 300, 2400, 0.6, 8) * np.linspace(0, 1, int(R * 0.55)) ** 2 * np.minimum(1, np.linspace(0.55, 0, int(R * 0.55)) / 0.12), 1.6),
    (0.42, bell([(0, 294, .8), (0, 440, .7), (0, 587, 1), (0, 740, .7), (0, 880, .7), (.22, 1175, .4), (.36, 1480, .35), (.5, 1760, .3)], 1.7, 1, 2.3), 0.3)], 0.6))
save("promote", bell([(0, 587, .8), (0, 740, .5), (.13, 880, 1), (.13, 1175, .8), (.13, 587, .7), (.13, 740, .5)], 1.0, 0.17, 4.5))   # 승급: 짧은 두 박자
