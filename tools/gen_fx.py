# Added: C-453 — 전투 이펙트 도트 — python tools/gen_fx.py → assets/fx/<모양>_<색>.png (가로로 8칸)
#   동료의 색·날아가는 모양·맞는 모양은 data/companions.csv 의 fx 칸 ("fire wave flame"). 바꾸면 다시 실행.
#   모양마다 밝기(0~1)를 그린 뒤 흰색 → 밝은 색 → 고유 색 → 짙은 색 다섯 단계로만 칠함.
import csv, os
import numpy as np
from PIL import Image

ROOT = os.path.join(os.path.dirname(__file__), "..")
OUT = os.path.join(ROOT, "assets", "fx")
N = 8
PAL = {   # 밝은 색, 고유 색, 짙은 색, 테두리
    "steel": "eef6ff a9cdf0 5f8fd0 2f4a90", "hero": "dff6ff 7fd4ff 2f8cf0 1c3fa8", "gold": "fff3b0 ffd040 e08a18 8a4310", "fire": "ffe9a0 ff9a2a e8401c 8a1420",
    "ice": "e6ffff 9be8ff 4aa8ee 2a50b0", "bolt": "fffbc0 ffe84a a86af0 4a2a9c", "water": "d8f4ff 5cc4f8 2470dc 1a3590", "leaf": "eaffb0 9be84a 3aa848 14603a",
    "wind": "e0fff0 7af0c8 22b0a0 10606c", "shadow": "e8c8ff a060f0 5a2cb8 2a1460", "moon": "f0ecff c0b8ff 7c78e0 3c3a98", "holy": "fffbe0 ffe898 f0b848 a86828",
    "poison": "e8ffb0 b0e030 6a9a28 5a2a80", "rose": "ffe0f4 ff8cd0 d84aa8 7a2078", "time": "f6dcff d080ff 8a3ce0 3c1a80", "sun": "fff6b8 ffb830 f06818 a02818",
    "earth": "fff0c8 e0b060 a06a30 583418", "blood": "ffd0c0 ff5a4a c82030 6a1028", "heal": "e0ffd8 7cf08c 2cb860 106048", "guard": "e0f2ff 74bcff 3478e8 1c3a98",
}
BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0 - 0.47


class C:   # 한 칸: 밝기를 최댓값으로 겹쳐 쌓음
    def __init__(s, w, h, seed=0):
        s.w, s.h = w, h
        s.y, s.x = np.mgrid[0:h, 0:w] + 0.5
        s.a = np.zeros((h, w))
        s.rng = np.random.default_rng(seed)

    def add(s, v):
        s.a = np.maximum(s.a, v)

    def seg(s, x0, y0, x1, y1, w0, w1=None, k=1.0):   # 굵기가 변하는 선
        w1 = w0 if w1 is None else w1
        dx, dy = x1 - x0, y1 - y0
        t = np.clip(((s.x - x0) * dx + (s.y - y0) * dy) / max(dx * dx + dy * dy, 1e-6), 0, 1)
        s.add(k * (1.12 - np.hypot(s.x - x0 - t * dx, s.y - y0 - t * dy) / np.maximum(w0 + (w1 - w0) * t, 0.01)))

    def blade(s, x0, y0, x1, y1, w, k=1.0):   # 가운데가 굵고 양 끝이 뾰족
        mx, my = x0 + (x1 - x0) * 0.6, y0 + (y1 - y0) * 0.6
        s.seg(mx, my, x0, y0, w, 0.0, k)
        s.seg(mx, my, x1, y1, w, 0.0, k)

    def ball(s, cx, cy, r, k=1.0):
        if r > 0.2:
            s.add(k * (1.15 - np.hypot(s.x - cx, s.y - cy) / r))

    def ring(s, cx, cy, r, w, k=1.0, sq=1.0):
        s.add(k * (1.0 - abs(np.hypot(s.x - cx, (s.y - cy) / sq) - r) / max(w, 0.01)))

    def star(s, cx, cy, l, w=None, k=1.0):   # 네 갈래 별빛
        if l < 0.8:
            return
        w = max(l * 0.2, 0.9) if w is None else w
        ax, ay = abs(s.x - cx), abs(s.y - cy)
        s.add(k * (1.25 - np.minimum(ax / l + ay / w, ax / w + ay / l)))

    def moon(s, cx, cy, r, a0, a1, th, k=1.0, pw=0.8):   # 초승달: 바깥이 밝고 안쪽으로 갈수록 짙은 색
        an = np.arctan2(s.y - cy, s.x - cx)
        q = (an - a0) / max(a1 - a0, 1e-6)
        rr = np.hypot(s.x - cx, s.y - cy)
        t = th * np.sin(np.clip(q, 0, 1) * np.pi) ** pw
        u = (r - rr) / np.maximum(t, 0.01)
        g = np.random.default_rng(int(r)).random(64)   # 안쪽이 여러 가닥으로 풀림
        m = np.clip(q, 0, 0.999) * 7 + u * 1.3
        i = np.floor(m).astype(int); f = m - i
        st = g[i % 64] * (1 - f) + g[(i + 1) % 64] * f
        s.add(np.where((q > 0) & (q < 1) & (u > -0.1) & (u < 0.55 + 0.6 * st), k * (1.12 - 1.05 * np.abs(u - 0.06) ** 0.75), 0))

    def noise(s, sx, sy, dx=0.0, dy=0.0, seed=0):   # 불꽃·연기 결
        g = np.random.default_rng(seed).random((32, 32))
        u, v = s.x / sx + dx, s.y / sy + dy
        i, j = np.floor(u).astype(int), np.floor(v).astype(int)
        f, e = u - i, v - j
        f, e = f * f * (3 - 2 * f), e * e * (3 - 2 * e)
        at = lambda a, b: g[b % 32, a % 32]
        return (at(i, j) * (1 - f) + at(i + 1, j) * f) * (1 - e) + (at(i, j + 1) * (1 - f) + at(i + 1, j + 1) * f) * e

    def chips(s, cx, cy, n, p, far, size, up=0.0, k=1.0, a=(0, 6.283)):   # 튀는 조각
        for _ in range(n):
            an, v, z = s.rng.uniform(*a), s.rng.uniform(0.45, 1.0), s.rng.uniform(0.6, 1.0)
            d = far * v * (1 - (1 - p) ** 2)
            x, y = cx + np.cos(an) * d, cy + np.sin(an) * d + up * p * p
            l = size * z * (1 - p) ** 0.7
            s.blade(x - np.cos(an) * l, y - np.sin(an) * l, x + np.cos(an) * l, y + np.sin(an) * l, max(l * 0.42, 0.5), k)


# ── 날아가는 것 (8칸이 되풀이) ──
def wave(f):
    c = C(48, 48, f)
    c.moon(12, 24, 23 + (f % 2), -1.3, 1.3, 14)
    for i in range(4):   # 뒤로 풀리는 결
        y = 8 + i * 10.5 + (f * 3 + i * 5) % 4
        c.blade(6 + (f * 5 + i * 7) % 9, y, 27, y + (24 - y) * 0.12, 1.5, 0.6)
    return c


def arrow(f):
    c = C(56, 24, f)
    c.seg(4, 12, 44, 12, 0.5, 3.2, 0.95)
    c.blade(36, 2, 55, 12, 3.4); c.blade(36, 22, 55, 12, 3.4); c.seg(40, 12, 54, 12, 5.0, 0.5)
    for i, y in enumerate((8, 16)):
        x = (f * 6 + i * 11) % 22
        c.blade(x, y, x + 13, y, 1.3, 0.6)
    return c


def orb(f):
    c = C(52, 32, f)
    n = c.noise(7, 5, f * 0.75, 0, 3)
    t = np.clip((c.x - 4) / 34, 0, 1)
    c.add(np.where(c.x < 40, (t * 1.25 - np.abs(c.y - 16) / (1.5 + 7.5 * t)) * (0.45 + 0.75 * n), 0))
    c.ball(38, 16, 9.5 + 0.8 * (f % 2))
    c.star(38, 16, 12 if f % 4 < 2 else 9, 1.6, 0.9)
    return c


def star(f):
    c = C(44, 40, f)
    c.star(29, 20, [14, 15, 16, 15, 14, 12, 11, 12][f], 3.6)
    c.ball(29, 20, 5.5)
    for i in range(4):
        q = ((f + i * 2) % 8) / 8
        c.star(24 - q * 21, 20 + (i - 1.5) * 6.5 + 2 * np.sin(i * 2 + q * 5), 4.6 * (1 - q), 1.1, 0.85)
    return c


def spear(f):
    c = C(68, 28, f)
    c.seg(6, 14, 46, 14, 0.3, 2.4, 0.9)
    c.seg(48, 14, 66, 14, 5.2, 0.2); c.seg(48, 14, 40, 14, 5.2, 0.4)
    c.ring(42, 14, 7 + f % 3, 1.5, 0.62, 1.4)
    for i in range(3):
        x = (f * 7 + i * 13) % 30
        c.blade(x, 7 + i * 7, x + 15, 7 + i * 7, 1.2, 0.55)
    return c


def shuri(f):
    c = C(30, 30, f)
    for i in range(4):
        a = i * np.pi / 2 + f * np.pi / 16
        x, y = np.cos(a), np.sin(a)
        c.seg(15 + x * 2 - y * 1.5, 15 + y * 2 + x * 1.5, 15 + x * 13, 15 + y * 13, 4.0, 0.3)
    c.ring(15, 15, 11, 1.1, 0.45)
    c.a[14:16, 14:16] = 0.2
    return c


def note(f):
    c = C(32, 34, f)
    b = [0, 1, 2, 2, 1, 0, -1, -1][f]
    c.add(1.1 - np.hypot((c.x - 12) / 6.0, (c.y - 24 - b) / 4.6) * 0.75)
    c.seg(17, 24 + b, 17, 6 + b, 1.7); c.seg(17, 6 + b, 26, 12 + b, 2.6, 1.0)
    c.a[c.a < 0.35] = 0
    c.star(5, 8 + (f % 4), 4 - f % 3, 1, 0.8); c.star(28, 27 - (f % 5), 3.5 - f % 2, 1, 0.8)
    return c


def coin(f):   # Modified: C-637 — 꼬리 없이 동그라미 하나이던 것 → 도는 금화 셋과 빛줄기
    c = C(56, 32, f)
    c.seg(4, 18, 34, 17, 0.2, 5.0, 0.36)
    for cx, cy, r, d in ((12, 21, 5.5, 5), (24, 11, 7.5, 3), (41, 16, 11.5, 0)):
        w = max(abs(np.cos((f + d) * np.pi / 8)), 0.2)
        e = np.hypot((c.x - cx) / w, c.y - cy) / r
        c.a = np.where(e < 1, np.where(e > 0.76, 0.42, np.where((c.x < cx - 0.35 * r * w) & (c.y < cy), 0.95, np.where(e < 0.36, 0.44, 0.6))), c.a)
    c.star(47, 9, (7, 9, 7, 4)[f % 4], 1.3)
    return c


def card(f):   # Modified: C-637 — 세워 둔 흰 네모가 동료 몸을 가리던 것 → 돌며 날아가는 카드 셋과 붉은 꼬리
    c = C(60, 36, f)
    c.seg(3, 18, 40, 18, 0.3, 5.0, 0.55); c.seg(8, 10, 36, 14, 0.2, 1.3, 0.7); c.seg(6, 27, 36, 22, 0.2, 1.3, 0.7)
    for cx, cy, z, d in ((14, 23, 0.55, 5), (27, 12, 0.75, 2), (43, 18, 1.0, 0)):
        an = (f + d) * np.pi / 8
        u = abs((c.x - cx) * np.cos(an) + (c.y - cy) * np.sin(an)) / z
        v = abs((c.y - cy) * np.cos(an) - (c.x - cx) * np.sin(an)) / z
        c.a = np.where((u < 7.5) & (v < 10.5), np.where((u > 6) | (v > 9), 0.42, np.where(u / 3.6 + v / 5.4 < 1, 0.5, 1.0)), c.a)
    c.star(52, 9, (6, 9, 6, 3)[f % 4], 1.3)
    return c


# Removed: def coin(f):
# Removed:     c = C(28, 28, f)
# Removed:     w = max(abs(np.cos(f * np.pi / 8)), 0.18)
# Removed:     d = np.hypot((c.x - 14) / w, c.y - 14)
# Removed:     c.a = np.where(d < 11.5, np.where(d > 8.8, 0.42, 0.62), 0)
# Removed:     c.a[(d < 11.5) & (c.x < 14 - 5 * w) & (c.y < 14)] = 0.9
# Removed:     c.a[(d < 4.4)] = 0.42
# Removed:     if f % 4 == 1:
# Removed:         c.star(20, 8, 6, 1.2)
# Removed:     return c
# Removed: def card(f):
# Removed:     c = C(30, 34, f)
# Removed:     w = max(abs(np.cos(f * np.pi / 8)), 0.14)
# Removed:     ax, ay = abs(c.x - 15) / w, abs(c.y - 17)
# Removed:     c.a = np.where((ax < 10) & (ay < 13), np.where((ax > 8.2) | (ay > 11.4), 0.42, 0.98), 0)
# Removed:     c.a[(ax / 5.5 + ay / 7.5) < 1] = 0.45
# Removed:     if f % 4 == 2:
# Removed:         c.star(24, 6, 6, 1.2)
# Removed:     return c


# ── 맞는 순간 (8칸 한 번) ──
def cut(f):
    p = f / 7; c = C(72, 72, 5)
    for i, a in enumerate((-0.75, 0.75)):
        q = np.clip(p * 2.2 - i * 0.45, 0, 1)
        if q > 0:
            d = np.array([np.cos(a), np.sin(a)]) * 33
            s, e = 36 - d, 36 - d + 2 * d * min(1, q * 2.2)
            c.blade(*s, *e, 8.0 * (1 - max(0, p - 0.3) / 0.75), 1.05 - 0.4 * p)
    c.chips(36, 36, 9, p, 34, 5)
    return c


def burst(f):
    p = f / 7; c = C(72, 72, 7)
    c.star(36, 36, 30 * (1 - p) ** 0.6, 7 * (1 - p), 1.1)
    c.ring(36, 36, 6 + 26 * p ** 0.6, 4.2 * (1 - p) + 0.4, 0.95 - 0.35 * p)
    c.chips(36, 36, 12, p, 36, 6)
    return c


def flame(f):
    p = f / 7; c = C(72, 80, 9)
    n = c.noise(9, 11, 0.3, p * 3.2, 11) * 0.6 + c.noise(4.5, 6, 0.1, p * 4.5, 12) * 0.4
    y0 = 58 - 22 * p; r = 12 + 18 * p ** 0.5
    d = np.hypot((c.x - 36) / r, (c.y - y0) / np.where(c.y < y0, r * 1.45, r * 0.75))
    c.add((1.35 - d) * (0.35 + 1.15 * n) * (1.15 - 0.55 * p) - 0.55 * p * (1 - n))
    if f < 3:
        c.ball(36, 54, 14 - 4 * f, 1.0)
    c.chips(36, 50, 10, p, 34, 3.4, -10, 0.9, (3.4, 6.0))
    return c


def ice(f):
    p = f / 7; c = C(76, 76, 13)
    g = min(1, p * 3.5)
    for i in range(9):
        a = i * 0.698 + 0.25 * (i % 2)
        l = (31 if i % 2 else 22) * g
        x, y = 38 + np.cos(a) * (3 + 12 * p * p), 40 + np.sin(a) * (3 + 12 * p * p)
        if p < 0.75:
            c.seg(x, y, x + np.cos(a) * l * 0.35, y + np.sin(a) * l * 0.35, 1.5, 4.6 * (1 - 0.5 * p), 0.95 - 0.25 * p)
            c.seg(x + np.cos(a) * l * 0.35, y + np.sin(a) * l * 0.35, x + np.cos(a) * l, y + np.sin(a) * l, 4.6 * (1 - 0.5 * p), 0.2, 0.95 - 0.25 * p)
    c.chips(38, 38, 12, p, 37, 5, 10)
    if 1 < f < 6:
        c.star(52, 22, 9 - f, 1.2); c.star(22, 52, f + 1, 1.1)
    return c


def zig(c, x, y0, y1, w, amp, k=1.0, n=7):
    pts = [(x + (c.rng.uniform(-amp, amp) if 0 < i < n else 0), y0 + (y1 - y0) * i / n) for i in range(n + 1)]
    for i, ((a, b), (d, e)) in enumerate(zip(pts, pts[1:])):
        c.seg(a, b, d, e, w * min(1, 0.12 + i * 0.22), w * min(1, 0.34 + i * 0.22), k)   # 위는 가늘게 사라짐
    return pts


def bolt(f):
    p = f / 7; c = C(72, 200, 17 + f // 2)
    if f < 6:
        q = zig(c, 36, 0, 172, [2.6, 4.6, 3.8, 2.6, 1.7, 1.0][f], 11, 1.05 - 0.4 * p, 11)
        for i in (3, 5, 8):
            c.seg(*q[i], q[i][0] + c.rng.uniform(-20, 20), q[i][1] + 16, 1.7 * (1 - p), 0.3, 0.8)
    c.ring(36, 173, 8 + 24 * p, 5 * (1 - p) + 0.3, 0.9 - 0.3 * p, 0.32)
    c.star(36, 170, 24 * (1 - p), 6 * (1 - p))
    c.rng = np.random.default_rng(4)
    c.chips(36, 170, 10, p, 34, 5, 0, 1.0, (3.3, 6.1))
    return c


def splash(f):
    p = f / 7; c = C(76, 72, 19)
    c.ring(38, 54, 6 + 28 * p, 8 * (1 - p) + 0.6, 0.95 - 0.35 * p, 0.32)
    for i in range(20):
        a = c.rng.uniform(3.5, 5.95); v = c.rng.uniform(22, 48)
        x, y = 38 + np.cos(a) * v * p, 52 + np.sin(a) * v * p * 1.5 + 52 * p * p
        c.ball(x, y, (5.5 if i % 3 else 8) * (1 - p) ** 0.5, 0.95); c.seg(x, y, x - np.cos(a) * 3, y - np.sin(a) * 6 * (1 - 2 * p), 2 * (1 - p), 0.2, 0.75)
    if f < 4:
        c.ball(38, 50, 13 - 3 * f, 1.0)
    return c


def pillar(f):
    p = f / 7; c = C(56, 90, 23)
    g = np.sin(np.pi * min(1, p * 0.85 + 0.15)) ** 0.6
    for x, w, k in ((28, 7, 1.0), (17, 2.0, 0.75), (39, 2.0, 0.75)):
        top = np.clip((c.y - 2) / 56, 0, 1) ** 0.7
        c.add(np.where(c.y < 76, k * g * (1.15 - np.abs(c.x - x) / (w * g * (0.25 + 0.75 * top) + 0.01)) * (0.3 + 0.7 * top), 0))
    c.ring(28, 76, 11 + 12 * p, 3.4 * g + 0.2, 0.95 * g, 0.3)
    c.seg(28, 26 - 8 * p, 28, 56 - 8 * p, 2.4 * g, 2.4 * g, 1.1 * g); c.seg(19, 36 - 8 * p, 37, 36 - 8 * p, 2.4 * g, 2.4 * g, 1.1 * g)   # 십자
    for i in range(7):
        q = (p + i * 0.29) % 1
        c.star(7 + i * 7, 74 - q * 58, 5 * np.sin(np.pi * q) * g, 1.0, 0.9)
    return c


def leaf(f):
    p = f / 7; c = C(72, 72, 29)
    for i in range(3):
        a = i * 2.094 + p * 4.2
        an = (np.arctan2(c.y - 36, c.x - 36) - a) % 6.283
        r = np.hypot(c.x - 36, c.y - 36); R = 10 + 21 * p ** 0.6 + 2 * i
        c.add(np.where(an < 1.7, (1 - abs(r - R) / (7.5 * (1 - p) * np.sin(np.clip(an / 1.7, 0, 1) * np.pi) + 0.4)) * 0.95, 0))
    for i in range(9):
        a = i * 0.698 + p * 3.4; R = 8 + 26 * p ** 0.7 * (0.75 + 0.25 * (i % 2)); t = a + 1.1
        x, y = 36 + np.cos(a) * R, 36 + np.sin(a) * R
        l = 7.5 * (1 - 0.55 * p)
        c.blade(x - np.cos(t) * l, y - np.sin(t) * l, x + np.cos(t) * l, y + np.sin(t) * l, 4.0 * (1 - 0.6 * p), 1.05 - 0.3 * p)
    return c


def rock(f):
    p = f / 7; c = C(76, 72, 31)
    c.ring(38, 56, 8 + 27 * p, 6 * (1 - p) + 0.4, 0.75 - 0.25 * p, 0.3)
    n = c.noise(6, 6, 0, p, 8)
    c.add((1 - np.hypot((c.x - 38) / (14 + 20 * p), (c.y - 54 + 6 * p) / (6 + 9 * p))) * (0.5 + 0.8 * n) * (1 - p) * 1.2)
    for i in range(11):
        a = c.rng.uniform(3.5, 5.9); v = c.rng.uniform(20, 46); z = c.rng.uniform(2.2, 4.8) * (1 - 0.6 * p)
        x, y = 38 + np.cos(a) * v * p, 54 + np.sin(a) * v * p * 1.5 + 48 * p * p
        t = i + p * 6
        u, w = (c.x - x) * np.cos(t) + (c.y - y) * np.sin(t), (c.y - y) * np.cos(t) - (c.x - x) * np.sin(t)
        c.add(np.where((abs(u) < z) & (abs(w) < z * 0.8), np.where(u + w < 0, 0.75, 0.42), 0) * (p < 0.97))
    c.star(38, 46, 26 * (1 - p) ** 2, 6 * (1 - p))
    return c


def dark(f):
    p = f / 7; c = C(72, 72, 37)
    an, r = np.arctan2(c.y - 36, c.x - 36), np.hypot(c.x - 36, c.y - 36)
    R = 32 * (1 - p) ** 0.5
    s = 0.5 + 0.5 * np.cos(3 * an + r * 0.32 + p * 9)
    c.add(np.where(r < R + 1, s * 0.95 * (1 - (r / max(R, 1)) ** 3) + 0.12, 0))
    c.ring(36, 36, 9 + 24 * p, 2.6 * (1 - p) + 0.6, 0.9)
    for i in range(12):   # 시계 눈금
        a = i * 0.5236; q = 9 + 24 * p
        c.seg(36 + np.cos(a) * (q - 3), 36 + np.sin(a) * (q - 3), 36 + np.cos(a) * (q + 1), 36 + np.sin(a) * (q + 1), 1.3, k=1.0 - 0.4 * p)
    c.star(36, 36, 16 * np.sin(np.pi * p), 3)
    return c


def spark(f):
    p = f / 7; c = C(72, 72, 41)
    c.star(36, 36, 26 * (1 - p) ** 0.7, 5 * (1 - p))
    for i in range(9):
        a = i * 0.698 + 0.3; d = (14 + 18 * (i % 3) / 2) * p ** 0.55
        c.star(36 + np.cos(a) * d, 36 + np.sin(a) * d, (8 - i % 3 * 1.5) * np.sin(np.pi * np.clip(p * 1.15 + 0.12 - (i % 3) * 0.07, 0, 1)), 1.5, 1.05)
    c.ring(36, 36, 5 + 24 * p, 1.8 * (1 - p) + 0.2, 0.7)
    return c


# ── 용사와 스킬 ──
def slash(f):   # 기본 공격: 앞을 가르는 큰 초승달. 앞 끝이 먼저 지나가고 꼬리가 따라 사라짐
    p = f / 7.6; c = C(104, 104, 43)
    a0, a1 = -1.75 + 2.6 * max(0, p * 1.5 - 0.5), -1.75 + 3.2 * min(1, p * 1.9 + 0.22)
    c.moon(40, 52, 47, a0, a1, 27 * (1 - 0.5 * p), 1.05, 0.7)
    for i in range(5):   # 결에서 튀는 불꽃 가닥
        a = a0 + (a1 - a0) * (0.25 + 0.15 * i); r = 44 + 3 * (i % 2)
        c.blade(40 + np.cos(a - 0.22) * (r - 6), 52 + np.sin(a - 0.22) * (r - 6), 40 + np.cos(a) * (r + 7), 52 + np.sin(a) * (r + 7), 1.7 * (1 - p) + 0.4, 0.8)
    if f < 6:
        c.star(40 + np.cos(a1) * 45, 52 + np.sin(a1) * 45, 13 - 1.6 * f, 2.2)
    return c


def bigcut(f):   # 베기 스킬·딜러 스킬: 비스듬히 크게
    p = f / 7; c = C(150, 110, 47)
    q = min(1, p * 3 + 0.25); z = 1 - max(0, p - 0.25) / 0.78
    x1, y1 = 8 + 134 * q, 98 - 86 * q
    c.blade(8, 98, x1, y1, 10 * z, 1.1 - 0.3 * p)
    c.blade(20, 100, 20 + 112 * q, 100 - 74 * q, 3 * z, 0.62); c.blade(12, 82, 12 + 108 * q, 82 - 70 * q, 2.4 * z, 0.62)
    c.star(75, 55, 28 * (1 - p) * (p > 0.1), 5)
    c.chips(75, 55, 14, p, 58, 7)
    return c


def whirl(f):   # 회전: 용사 둘레를 도는 칼바람 (납작한 타원)
    p = f / 7; c = C(150, 84, 53)
    e = 0.42; r = np.hypot(c.x - 75, (c.y - 42) / e); an = np.arctan2((c.y - 42) / e, c.x - 75)
    R = 42 + 28 * p; z = 1 - 0.75 * p
    for j, (dr, w) in enumerate(((0, 9), (-15, 5))):
        q = ((an - p * 7.5 - j) % 2.0944) / 2.0944   # 세 갈래
        c.add((1.05 - abs(r - R - dr) / (w * z * q ** 0.8 + 0.3)) * (0.35 + 0.7 * q) * (1 - 0.25 * p))
    for i in range(8):
        a = i * 0.785 + p * 6
        c.star(75 + np.cos(a) * (R + 4), 42 + np.sin(a) * (R + 4) * e - 8 * p, 6 * z, 1.2, 0.9)
    return c


def pierce(f):   # 찌르기: 앞으로 뻗는 창빛
    p = f / 7; c = C(170, 40, 59)
    q = min(1, p * 2.6 + 0.3); z = 1 - max(0, p - 0.35) / 0.7
    x = 6 + 158 * q
    c.seg(6 + 60 * p, 20, x - 20, 20, 0.6, 9 * z, 1.05); c.seg(x - 20, 20, x, 20, 13 * z, 0.2, 1.1)
    for i, y in enumerate((7, 33, 12, 28)):   # 곁을 따르는 바람 줄기
        c.blade(x - 90 - 9 * i, y, x - 24 - 7 * i, y, 1.9 * z, 0.62)
    c.chips(x - 12, 20, 8, p, 26, 4)
    return c


def blast(f):   # 폭발
    p = f / 7; c = C(136, 136, 61)
    n = c.noise(13, 13, 0, p * 1.4, 21) * 0.6 + c.noise(6, 6, 0, p * 2, 22) * 0.4
    r = np.hypot(c.x - 68, c.y - 68); R = 20 + 42 * p ** 0.5
    c.add((1.25 - r / R) * (0.45 + 1.0 * n) * (1.25 - 0.5 * p) - 0.75 * p * (1.15 - n) * (r < R * 1.3))
    c.ring(68, 68, 16 + 48 * p ** 0.6, 6 * (1 - p) + 0.4, 0.9 - 0.3 * p)
    c.chips(68, 68, 18, p, 66, 9)
    if f < 3:
        c.ball(68, 68, 26 - 5 * f, 1.2)
    return c


def guard(f):   # 탱커 스킬: 일행 앞의 방패막
    p = f / 7; c = C(120, 128, 67)
    g = min(1, p * 4 + 0.3) * (1 - max(0, p - 0.7) / 0.32)
    R = 66 + 26 * min(1, p * 3); an = np.arctan2(c.y - 74, c.x - 16); r = np.hypot(c.x - 16, c.y - 74)
    on = (an > -0.86) & (an < 0.6)
    c.add(np.where(on, (1.05 - abs(r - R) / 5) * g, 0)); c.add(np.where(on, (1 - abs(r - R + 11) / 2.2) * 0.6 * g, 0))
    hx = np.minimum(abs((r / 13 + np.floor(an * 6) * 0.5) % 1 - 0.5) * 1.4, abs((an * 6) % 1 - 0.5) * 1.6)   # 벽돌 무늬
    c.add(np.where(on & (r < R) & (r > R - 40), np.where(hx < 0.1, 0.5, 0.0) * g * np.clip((r - R + 40) / 30, 0, 1), 0))
    a = -0.8 + 1.35 * p
    c.star(16 + np.cos(a) * R, 74 + np.sin(a) * R, 15 * g, 2.6)
    return c


def heal(f):   # 힐러 스킬: 발밑 빛기둥과 떠오르는 십자 (일행마다 하나)
    p = f / 7; c = C(56, 104, 71)
    g = np.sin(np.pi * min(1, p * 0.8 + 0.2)) ** 0.6
    for x, w in ((14, 1.6), (28, 3), (42, 1.6)):
        c.add(np.where(c.y < 92, 0.6 * g * (1.1 - abs(c.x - x) / (w * g + 0.01)) * np.clip((c.y - 20) / 60, 0, 1), 0))
    c.ring(28, 91, 12 + 11 * p, 3 * g + 0.2, 0.85 * g, 0.3)
    for i, x in enumerate((12, 30, 44, 22)):
        q = (p * 0.9 + i * 0.27) % 1; y = 86 - 70 * q; z = (6 if i % 2 else 4.4) * np.sin(np.pi * q)
        if z > 1.4:
            c.seg(x, y - z, x, y + z, z * 0.42, k=1.05); c.seg(x - z, y, x + z, y, z * 0.42, k=1.05)
    return c


def buff(f):   # 지원 스킬: 발밑 고리와 솟는 화살표 (일행마다 하나)
    p = f / 7; c = C(60, 104, 73)
    g = 1 - max(0, p - 0.6) / 0.45
    c.ring(30, 90, 9 + 17 * p, 3.4 * g, 0.95 * g, 0.3); c.ring(30, 90, 3 + 14 * p, 1.6 * g, 0.65 * g, 0.3)
    for i, x in enumerate((15, 31, 46)):
        q = (p * 0.9 + i * 0.31) % 1; y = 82 - 64 * q; z = 1.9 * np.sin(np.pi * q)
        c.seg(x - 7, y + 6, x, y, z); c.seg(x + 7, y + 6, x, y, z); c.seg(x, y, x, y + 13, z, 0.2, 0.8)
    return c


def paint(c, col):
    pal = [(255, 255, 255)] + [tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) for h in PAL[col].split()]
    v = c.a + BAYER[np.arange(c.h)[:, None] % 4, np.arange(c.w) % 4] * 0.07
    out = np.zeros((c.h, c.w, 4), np.uint8)
    for lo, rgb, al in zip((0.1, 0.24, 0.44, 0.64, 0.84), pal[::-1], (110, 215, 255, 255, 255)):   # 바깥 두 단계는 비쳐 보이게 (밝은 배경에서 무겁지 않게)
        out[v > lo] = (*rgb, al)
    return out


def jobs():
    out = {("slash", "hero"), ("bigcut", "sun"), ("bolt", "ice"), ("whirl", "gold"), ("pierce", "time"), ("blast", "fire"), ("guard", "guard"), ("heal", "heal"), ("buff", "gold"),
           ("star", "wind"), ("spark", "wind")}   # 용사, 스킬 다섯 갈래, 역할 스킬, 펫
    out |= {(k, c) for k in ("bigcut", "bolt", "whirl", "pierce") for c in ("moon", "water", "fire", "leaf", "ice", "time")}   # Added: C-548 — 용사 스킬은 등급마다 도감 그림과 같은 색
    for r in csv.DictReader(open(os.path.join(ROOT, "data", "companions.csv"), encoding="utf-8-sig")):
        col, shot, hit = r["fx"].split()
        out |= {(shot, col), (hit, col)} | ({("bigcut", col)} if r["role"] == "딜러" else set())
    return sorted(out)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    js = jobs()
    for kind, col in js:
        Image.fromarray(np.hstack([paint(globals()[kind](f), col) for f in range(N)]), "RGBA").save(f"{OUT}/{kind}_{col}.png", optimize=True)
    boom = np.array(Image.open(f"{OUT}/px_boom.png").convert("RGBA"))   # Added: C-548 — 폭발(pixelfx 시트)의 불색만 팔레트로 바꿈, 연기는 그대로
    hi, lo = boom[..., :3].max(2).astype(int), boom[..., :3].min(2).astype(int)
    for col in ("leaf", "ice"):
        pal = np.array([[int(h[i:i + 2], 16) for i in (0, 2, 4)] for h in PAL[col].split()[::-1]] + [[255, 255, 255]])
        im = boom.copy()
        step = np.clip((boom[..., :3] @ [0.3, 0.6, 0.1]) / 52, 0, 4).astype(int)
        hot = (hi - lo > 40) & (boom[..., 0] > boom[..., 2])
        im[..., :3] = np.where(hot[..., None], pal[step], im[..., :3])
        Image.fromarray(im, "RGBA").save(f"{OUT}/px_boom{col}.png", optimize=True)
    print("ok", len(js))
