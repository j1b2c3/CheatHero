# Added: C-456 — 월드 2~10 배경 음악 → assets/sfx/bgm_<월드>.ogg  (월드 1 은 gen_sfx.py 의 bgm.wav 그대로)
# 실행: python tools/gen_bgm.py   (numpy, ffmpeg 필요)
# 가락은 "화음 근음에서 몇 음 위" 로 적은 마디 무늬. '-' 이어짐, '.' 쉼. 음과 잔향을 곡 끝에서 앞으로 돌려 이음매가 없음
import numpy as np, wave, os, subprocess, sys
from concurrent.futures import ProcessPoolExecutor
R = 44100
# 악기: (배음 세기, 여는 시간, 줄어드는 빠르기, 떨림)
INST = {
    "marimba": ([1, 0, 0, .35, 0, 0, 0, 0, .05], .004, 7, 0), "harp": ([1, .5, .28, .14, .08, .04], .004, 3.2, 0),
    "box": ([1, .1, .02, .3, 0, 0, .08], .003, 3.5, 0), "flute": ([1, .22, .1, .03], .06, .5, .005),
    "reed": ([.5, .8, .6, .5, .3, .2, .1], .03, .8, .007), "strings": ([1, .55, .38, .25, .17, .11, .07, .04], .12, .25, .004),
    "brass": ([.8, 1, .75, .5, .3, .18, .1], .05, .9, .002), "organ": ([1, .7, .1, .5, 0, .2, 0, .25], .03, .1, .001),
    "choir": ([1, .3, .45, .15, .05], .25, .15, .006), "bass": ([1, .5, .2, .1], .01, 1.8, 0),
}
MAJ, MIN, DOR = [0,2,4,5,7,9,11], [0,2,3,5,7,8,10], [0,2,3,5,7,9,10]
HMIN, PHD, PHR, LYD = [0,2,3,5,7,8,11], [0,1,4,5,7,8,10], [0,1,3,5,7,8,10], [0,2,4,6,7,9,11]
# a, b: (화음 넷, 마디 무늬 넷). form 의 글자마다 네 마디. arp: 반주 무늬, drum: k 큰북 t 작은북 h 잔박
W = {
    2: dict(bpm=108, root=62, sc=DOR, lead="marimba", alt="flute", pad="choir", arp="0 . 4 . 2 . 4 7", drum="k . t k . k t h", form="AABAAB",
        a=([0, 3, 0, 4], ["0 . 2 4 . 2 0 .", "2 . 4 2 . 0 - .", "0 . 2 4 . 5 4 2", "4 . 2 0 - - . ."]),
        b=([2, 3, 6, 4], ["4 - - 2 4 - 2 -", "4 - 5 - 4 - - .", "4 - - 2 4 - 6 -", "4 - 2 - 0 - - ."])),
    3: dict(bpm=92, root=64, sc=PHD, lead="reed", alt="harp", pad="strings", arp="0 . 4 0 . 4 0 4", drum="k . h t k . t h", form="AABAB",
        a=([0, 0, 1, 0], ["4 - 5 4 3 2 1 -", "0 - - 1 2 - . .", "2 - 3 2 1 0 - 1", "0 - - - . . 1 2"]),
        b=([3, 1, 6, 0], ["4 - - 3 2 - 1 2", "4 3 2 1 2 - - .", "2 - 4 - 5 4 3 2", "1 - 0 - - - . ."])),
    4: dict(bpm=84, root=69, sc=MIN, lead="box", alt="flute", pad="choir", arp="0 4 7 4 9 7 4 7", drum=". . . h . . . h", form="AABAB",
        a=([0, 5, 2, 6], ["4 . 2 . 0 - - .", "4 . 2 . 6 - 4 .", "4 . 2 . 0 - 1 2", "4 - - - 2 - . ."]),
        b=([3, 5, 0, 4], ["2 - 4 - 7 - 6 4", "4 - - - 2 - . .", "2 - 4 - 7 - 9 7", "4 - - - - - . ."])),
    5: dict(bpm=72, root=61, sc=LYD, lead="flute", alt="box", pad="choir", arp="0 2 4 7 9 7 4 2", drum=". . . . . . . .", form="AABA",
        a=([0, 1, 5, 4], ["4 - - - 2 - 1 -", "2 - - - 4 - - -", "4 - - 5 4 - 2 -", "1 - - - 0 - . ."]),
        b=([1, 4, 2, 5], ["4 - 6 - 7 - - -", "6 - 4 - 2 - - -", "4 - 6 - 7 - 9 -", "7 - - - 4 - . ."])),
    6: dict(bpm=132, root=60, sc=PHR, lead="brass", alt="strings", pad="strings", arp="0 0 . 0 0 . 0 1", drum="k h t h k k t h", form="AABAABB",
        a=([0, 0, 1, 0], ["0 - . 0 2 - 1 -", "0 - - . 4 - 2 -", "0 - . 0 2 - 4 -", "1 - 0 - - - . ."]),
        b=([5, 6, 3, 1], ["4 - - - 2 - 4 -", "4 - - - 5 - 4 -", "4 - 2 - 4 - 6 -", "4 - - - - - 2 1"])),
    7: dict(bpm=118, root=67, sc=MAJ, lead="strings", alt="flute", pad="choir", arp="0 2 4 7 4 2 4 7", drum="k . h . t . h .", form="AABAAB",
        a=([0, 4, 5, 3], ["4 - - 2 4 - 7 -", "4 - - - 2 - 1 -", "2 - - 0 2 - 4 -", "4 - - - 2 - 4 5"]),
        b=([3, 4, 2, 5], ["7 - 6 - 4 - 2 -", "4 - - 5 6 - - -", "7 - 6 - 4 - 6 -", "7 - - - - - 4 2"])),
    8: dict(bpm=126, root=59, sc=HMIN, lead="organ", alt="box", pad="choir", arp="0 . 2 4 . 2", drum="k . . h . h", form="AABBAABB",
        a=([0, 3, 4, 0], ["4 - - 2 - 0", "2 - - 4 - -", "2 - 1 0 - 2", "0 - - - . ."]),
        b=([5, 3, 1, 4], ["4 - 2 4 - 6", "4 - - 2 - -", "4 - 2 4 - 5", "4 - - 2 1 0"])),
    9: dict(bpm=96, root=54, sc=PHR, lead="strings", alt="brass", pad="organ", arp="0 0 4 0 5 0 4 1", drum="k . . k t . k .", form="AABAB",
        a=([0, 1, 0, 6], ["7 - - - 8 - 7 -", "4 - - - - - 5 -", "7 - - 6 4 - 2 -", "4 - - - - - . ."]),
        b=([5, 3, 1, 4], ["7 - 6 - 7 - 9 -", "7 - - - 4 - - -", "7 - 6 - 7 - 8 9", "8 - - - 7 - - ."])),
    10: dict(bpm=144, root=62, sc=HMIN, lead="brass", alt="strings", pad="organ", arp="0 2 4 2 7 4 2 4", drum="k h k h t h k t", form="AABBAABB",
        a=([0, 5, 3, 4], ["0 - 2 - 4 - - 5", "4 - - - 2 - 0 -", "2 - 4 - 7 - - 6", "4 - - - 2 1 0 -"]),
        b=([0, 6, 5, 4], ["7 - - 8 7 - 4 -", "6 - - 4 6 - - -", "7 - - 6 4 - 7 -", "9 - 7 - 6 - 4 -"])),
}


# Added: C-617 — 한 월드에 몇 주씩 머무는데 50초마다 되풀이되던 것 → 같은 가락으로 뒷부분을 늘림
# C: B 가락을 반 마디씩 길게 풀고 북을 뺌 (쉬어 가는 부분)   D: A 가락에 3도 아래 화음을 다른 악기로 얹음 (절정)
TAIL, SRC = "CCADBD", {"C": "b", "D": "a"}


def make(w):
    c = dict(W[w])
    c["form"] += TAIL   # Added: C-617
    rng = np.random.default_rng(w)
    step = 30.0 / c["bpm"]
    per = len(c["arp"].split())
    n = int(R * step * per * 4 * len(c["form"]))
    dry = np.zeros(n)
    hz = lambda deg: 440.0 * 2 ** ((c["root"] + 12 * (deg // 7) + c["sc"][deg % 7] - 69) / 12)

    def put(at, x):   # 곡 끝을 넘으면 앞으로 돌아감
        i = int(at * R)
        np.add.at(dry, (i + np.arange(len(x))) % n, x)

    def note(at, f, dur, inst, vol):
        h, atk, dec, vib = INST[inst]
        t = np.arange(int(R * (dur + .12))) / R
        ph = 2 * np.pi * f * t + vib * f * np.sin(2 * np.pi * 5.2 * t) / 5.2 * np.minimum(1, t / .3)
        x = sum(a * np.sin((k + 1) * ph) * np.exp(-dec * k * .25 * t) for k, a in enumerate(h) if a and (k + 1) * f < 9000)
        env = np.minimum(1, t / atk) * np.exp(-dec * t) * np.clip((dur + .12 - t) / .12, 0, 1)
        put(at, x * env * vol / sum(h))

    def drum(at, k):
        t = np.arange(int(R * .3)) / R
        if k == "k": x = np.sin(2 * np.pi * (52 * t + 3.5 * (1 - np.exp(-22 * t)))) * np.exp(-13 * t) * .30
        elif k == "t": x = np.sin(2 * np.pi * (140 * t + 1.5 * (1 - np.exp(-30 * t)))) * np.exp(-17 * t) * .13 + np.convolve(rng.normal(0, 1, len(t)), np.ones(9) / 9, "same") * np.exp(-28 * t) * .07
        else: x = np.convolve(rng.normal(0, 1, len(t)), [.5, -.5], "same") * np.exp(-75 * t) * .022
        put(at, x * np.minimum(1, t / .002))

    seen = {"A": 0, "B": 0, "C": 1, "D": 0}   # Modified: C-617
    for si, s in enumerate(c["form"]):
        chords, bars = c[SRC.get(s, s.lower())]   # Modified: C-617
        # 같은 부분이 다시 나오면 악기를 바꿔 같은 소리가 되풀이되지 않게
        lead = c["lead"] if (seen[s] + (s == "B")) % 2 == 0 else c["alt"]
        seen[s] += 1
        for b in range(4):
            t0 = (si * 4 + b) * per * step
            deg = chords[b] if chords[b] < 4 else chords[b] - 7
            tok = bars[b].split()
            if s == "C":   # Added: C-617 — 반 마디마다 그때 울리던 음만 길게
                half = per // 2
                keep = [next((x for x in reversed(tok[:q + 1]) if x.isdigit()), "4") for q in (0, half)]
                tok = [keep[0]] + ["-"] * (half - 1) + [keep[1]] + ["-"] * (per - half - 1)
            for i, k in enumerate(tok):
                if k.lstrip().isdigit():
                    ln = 1
                    while i + ln < per and tok[i + ln] == "-": ln += 1
                    f = hz(deg + int(k)) * (2 if c["root"] < 58 else 1)
                    note(t0 + i * step, f, ln * step, lead, .30)
                    if s == "D":   # Added: C-617
                        note(t0 + i * step, hz(deg + int(k) - 2) * (2 if c["root"] < 58 else 1), ln * step, c["alt"], .17)
            for d in (0, 2, 4): note(t0, hz(deg + d) / (1 if c["root"] < 58 else 2), per * step, c["pad"], .065)
            note(t0, hz(deg) / 4 * (2 if c["root"] < 58 else 1), step * per * .6, "bass", .30)
            note(t0 + step * (per // 2 + 1), hz(deg + 4) / 4 * (2 if c["root"] < 58 else 1), step * 2, "bass", .20)
            if si > 0:   # 첫 네 마디는 반주와 북 없이 시작
                for i, k in enumerate(c["arp"].split()):
                    if k != ".": note(t0 + i * step, hz(deg + int(k)) / (1 if c["root"] < 58 else 2), step * 1.6, "harp", .10)
                for i, k in enumerate(c["drum"].split()):
                    if k != "." and s != "C": drum(t0 + i * step, k)   # Modified: C-617
    # 잔향: 좌우가 조금 다른 소리로 넓게. 원형 합성곱이라 끝의 울림이 앞으로 이어짐
    m = int(R * 1.8)
    t = np.arange(m) / R
    out = []
    F = np.fft.rfft(dry)
    fr = np.fft.rfftfreq(n, 1 / R)
    for ch in range(2):
        ir = np.zeros(n)
        ir[:m] = rng.normal(0, 1, m) * np.exp(-3.2 * t) * np.minimum(1, t / .015)
        H = np.fft.rfft(ir)
        H *= 1 / (1 + (fr / 2500) ** 2) / np.sqrt(np.sum(ir ** 2))
        out.append(np.fft.irfft(F * (1 + .38 * H) / np.sqrt(1 + (fr / 6500) ** 4) * (fr > 30), n))
    x = np.stack(out, 1)
    x *= RMS / np.sqrt(np.mean(x ** 2))
    pk = np.abs(x).max()
    x = np.tanh(x / .7) * .7   # 튀는 봉우리만 부드럽게 누름
    tmp = f"assets/sfx/_bgm_{w}.wav"
    with wave.open(tmp, "wb") as f:
        f.setnchannels(2); f.setsampwidth(2); f.setframerate(R)
        f.writeframes((x * 32767).astype("<i2").tobytes())
    subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", tmp, "-af", "volume=%.2fdB" % (LOUD - lufs(tmp)), "-c:a", "libvorbis", "-q:a", "3", f"assets/sfx/bgm_{w}.ogg"], check=True)
    os.remove(tmp)
    sp = np.abs(np.fft.rfft(x[:, 0])) ** 2
    return "월드 %d  %.0f초  봉우리 %.2f  이음매 %.4f (보통 %.4f)  4kHz 이상 %.2f%%  무게중심 %dHz  %dKB" % (w, n / R, pk, np.abs(x[0] - x[-1]).max(), np.abs(np.diff(x[:, 0])).mean(),
        100 * sp[fr > 4000].sum() / sp.sum(), (sp * fr).sum() / sp.sum(), os.path.getsize(f"assets/sfx/bgm_{w}.ogg") // 1024)


def rms_ref():   # 월드 1 곡과 같은 크기로
    with wave.open("assets/sfx/bgm.wav") as f:
        return float(np.sqrt(np.mean((np.frombuffer(f.readframes(f.getnframes()), "<i2") / 32768.0) ** 2)))


def lufs(path):   # 귀에 들리는 크기 (낮은 음이 많은 월드 1 곡과 크기 값만 맞추면 새 곡이 더 시끄럽게 들림)
    e = subprocess.run(["ffmpeg", "-hide_banner", "-i", path, "-af", "ebur128", "-f", "null", "-"], capture_output=True, text=True, encoding="utf-8").stderr
    return float(e[e.rindex("I:") + 2:].split()[0])


RMS = rms_ref()
LOUD = lufs("assets/sfx/bgm.wav")
if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    for c in W.values():   # 마디 무늬 길이가 어긋나면 바로 멈춤
        for s in (c["a"], c["b"]):
            assert all(len(b.split()) == len(c["arp"].split()) == len(c["drum"].split()) for b in s[1]), c
    print("기준 크기 %.3f  %.1f LUFS" % (RMS, LOUD))
    with ProcessPoolExecutor(4) as ex:
        print("\n".join(ex.map(make, W)))
