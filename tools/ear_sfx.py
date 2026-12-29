# earshot(github.com/Leonxlnx/earshot, MIT)으로 만드는 효과음 → assets/sfx/*.wav. 녹음에서 배운 소리라 합성으로는 안 나는 유리·천둥·폭발에 씀
# 실행: EARSHOT_OFFLINE=1 <earshot을 설치한 python> tools/ear_sfx.py
import os, tempfile, wave
import numpy as np, soundfile, soxr
from earshot import api
R = 44100
OUT = os.environ.get("SFX_OUT", "assets/sfx/")


def take(ask, sound, seed, start, dur, fade):   # 가장 큰 순간 start 초 앞에서 dur 초만 잘라 끝을 줄임
    with tempfile.TemporaryDirectory() as d:
        api.make(ask, d + "/a.wav", sound=sound, seed=seed)
        x, r = soundfile.read(d + "/a.wav")
    x = soxr.resample(x.mean(1) if x.ndim > 1 else x, r, R)
    i = max(0, int(np.abs(x).argmax() - start * R))
    x = x[i:i + int(dur * R)].copy()
    n = int(fade * len(x)); x[-n:] *= np.linspace(1, 0, n) ** 2
    m = int(.002 * R); x[:m] *= np.linspace(0, 1, m)
    return x / np.abs(x).max()


def loud(x):   # 휴대폰 스피커에서 들리는 350Hz 위의 크기 (gen_sfx.py 와 같은 기준)
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / R) + 1e-3
    x = np.fft.irfft(X / (1 + (350 / f) ** 4), len(x))
    k = int(R * .05); return 20 * np.log10(np.percentile([np.sqrt((x[i:i + k] ** 2).mean()) for i in range(0, max(len(x) - k, 1), k)], 95) + 1e-9)


def cuts():   # 동료 스킬 앞부분의 베기 두 번
    with wave.open("assets/sfx/s_cut.wav") as f:
        x = np.frombuffer(f.readframes(f.getnframes()), "<i2") / 32768.0; r = f.getframerate()
    x = soxr.resample(x, r, R)[:int(.36 * R)]
    n = int(.03 * R); x[-n:] *= np.linspace(1, 0, n)
    return x / np.abs(x).max()


def save(name, x, want):   # want: 들리는 크기(dB). 봉우리는 -3dB 를 넘지 않게
    x = x * 10 ** ((want - loud(x)) / 20)
    x = np.tanh(x / .7) * .7
    with wave.open(f"{OUT}{name}.wav", "wb") as f:
        f.setnchannels(1); f.setsampwidth(2); f.setframerate(R)
        f.writeframes((x * 32767).astype("<i2").tobytes())


def after_cuts(hit):   # 마지막 한 방은 0.34초
    out = np.zeros(int(.34 * R) + len(hit)); c = cuts()
    out[:len(c)] += c * .22; out[-len(hit):] += hit
    return out


HITS = {"bolt": ("lightning", "thunder/crack", 1, .01, .75, .7), "fire": ("a fireball whoosh", None, 8, .12, .9, .5), "ice": ("glass breaking", "glass/break", 1, .01, .7, .5)}
if __name__ == "__main__":
    save("click", take("a soft key press", "keyboard/mechanical", 8, .006, .09, .7), -29)
    save("boss_kill", take("explosion", "explosion/big", 1, .01, 1.1, .8), -20)
    save("s_sk_bolt", take("lightning", "thunder/crack", 8, .01, .7, .7), -24)
    for k, h in HITS.items():
        save("s_" + k, after_cuts(take(*h)), -25)
