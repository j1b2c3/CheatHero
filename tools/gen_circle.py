# Added: C-582 — 소환 마법진 두 겹 (assets/ui/circle_out.png · circle_in.png). 흰색이라 게임에서 등급 색을 입힘.
# 실행: python tools/gen_circle.py   (빛살 rays.png 도 만듦 — C-583)
from math import cos, sin, tau
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

S, OUT = 1600, 640   # 크게 그려 줄임
C, R = S / 2, S / 2 * 0.86   # 둘레는 번지는 빛 자리
RUNES = [   # 룬 문자처럼 보이는 지어낸 글자 (0~1 칸 안의 선). 오달·소윌루 룬 모양은 극단주의 상징으로도 쓰여 넣지 않음
    [(0.2, 0, 0.2, 1), (0.2, 0.1, 0.8, 0.35), (0.2, 0.4, 0.8, 0.65)], [(0.2, 0, 0.2, 1), (0.2, 0, 0.8, 0.3), (0.8, 0.3, 0.8, 1)],
    [(0.3, 0, 0.3, 1), (0.3, 0.2, 0.8, 0.5), (0.8, 0.5, 0.3, 0.8)], [(0.2, 0, 0.2, 1), (0.2, 0.05, 0.75, 0.25), (0.75, 0.25, 0.2, 0.5), (0.2, 0.5, 0.8, 1)],
    [(0.75, 0.1, 0.25, 0.5), (0.25, 0.5, 0.75, 0.9)], [(0.15, 0, 0.85, 1), (0.85, 0, 0.15, 1)], [(0.2, 0, 0.2, 1), (0.8, 0, 0.8, 1), (0.2, 0.35, 0.8, 0.65)],
    [(0.5, 0, 0.5, 1), (0.25, 0.35, 0.75, 0.65)], [(0.5, 0, 0.5, 1), (0.5, 0, 0.15, 0.35), (0.5, 0, 0.85, 0.35)],
    [(0.5, 0, 0.85, 0.3), (0.85, 0.3, 0.5, 0.6), (0.5, 0.6, 0.15, 0.3), (0.15, 0.3, 0.5, 0), (0.5, 0.6, 0.5, 1)],
    [(0.15, 0.9, 0.5, 0.1), (0.5, 0.1, 0.85, 0.9), (0.3, 0.6, 0.7, 0.6)], [(0.2, 0, 0.8, 0), (0.5, 0, 0.5, 1), (0.3, 1, 0.7, 1)],
]


def pt(a, r):
    return C + cos(a) * r, C + sin(a) * r


def new():
    im = Image.new("L", (S, S), 0)
    return im, ImageDraw.Draw(im)


def ring(d, r, w, v=255):
    d.ellipse([C - r - w / 2, C - r - w / 2, C + r + w / 2, C + r + w / 2], outline=v, width=int(w))


def line(d, a, b, w, v=255):
    d.line([a, b], fill=v, width=int(w))
    for p in (a, b):
        d.ellipse([p[0] - w / 2, p[1] - w / 2, p[0] + w / 2, p[1] + w / 2], fill=v)


def star(d, n, step, r, w, v=255, off=0.0):
    p = [pt(off + tau * k / n, r) for k in range(n)]
    for k in range(n):
        line(d, p[k], p[(k + step) % n], w, v)


def gem(d, a, r, h, wd):   # 뾰족한 보석 장식
    d.polygon([pt(a, r + h), pt(a + wd, r), pt(a, r - h * 0.7), pt(a - wd, r)], fill=255)


def runes(d, n, r, size, w):
    for k in range(n):
        a = tau * k / n
        for x0, y0, x1, y1 in RUNES[(k * 7) % len(RUNES)]:
            pp = []
            for x, y in ((x0, y0), (x1, y1)):
                rr = r + (0.5 - y) * size
                aa = a + (x - 0.5) * size * 0.62 / r
                pp.append(pt(aa, rr))
            line(d, pp[0], pp[1], w)


def save(im, name):
    a = np.asarray(im, float) / 255
    glow = sum(np.asarray(im.filter(ImageFilter.GaussianBlur(b)), float) / 255 * g for b, g in ((7, 0.55), (22, 0.5), (55, 0.45)))
    al = np.clip(a + glow, 0, 1)
    px = np.zeros((S, S, 4), np.uint8)
    px[..., :3] = 255
    px[..., 3] = (al * 255).astype(np.uint8)
    p = Path(__file__).parent.parent / "assets/ui" / name
    Image.fromarray(px).resize((OUT, OUT), Image.LANCZOS).save(p, optimize=True)
    print(p.name, p.stat().st_size // 1024, "KB")


im, d = new()   # 바깥: 룬 띠와 보석
ring(d, R, 9); ring(d, R * 0.965, 3, 200); ring(d, R * 0.80, 6); ring(d, R * 0.775, 2, 170)
runes(d, 24, R * 0.883, R * 0.115, 7)
for k in range(24):
    a = tau * (k + 0.5) / 24
    d.ellipse([pt(a, R * 0.883)[0] - 5, pt(a, R * 0.883)[1] - 5, pt(a, R * 0.883)[0] + 5, pt(a, R * 0.883)[1] + 5], fill=220)
for k in range(8):
    gem(d, tau * k / 8, R * 1.0, R * 0.085, 0.032)
for k in range(72):
    line(d, pt(tau * k / 72, R * 0.755), pt(tau * k / 72, R * (0.735 if k % 3 else 0.715)), 3, 190)
save(im, "circle_out.png")

im, d = new()   # 안쪽: 별과 작은 원
ring(d, R * 0.70, 6)
star(d, 7, 3, R * 0.70, 5, 235)
star(d, 7, 2, R * 0.70, 2, 120, tau / 14)
ring(d, R * 0.40, 5); ring(d, R * 0.375, 2, 170)
for k in range(7):
    a = tau * k / 7
    x, y = pt(a, R * 0.70)
    q = R * 0.072
    d.ellipse([x - q, y - q, x + q, y + q], fill=0, outline=255, width=6)
    d.ellipse([x - q * 0.6, y - q * 0.6, x + q * 0.6, y + q * 0.6], outline=200, width=3)
    d.ellipse([x - q * 0.25, y - q * 0.25, x + q * 0.25, y + q * 0.25], fill=255)
runes(d, 14, R * 0.31, R * 0.085, 5)
ring(d, R * 0.245, 4)
for k in range(14):
    gem(d, tau * (k + 0.5) / 14, R * 0.43, R * 0.045, 0.045)
save(im, "circle_in.png")


# Added: C-583 — 보상·소환 뒤에서 도는 빛살 (assets/ui/rays.png). 굵기·길이·밝기가 제각각이고 가장자리가 부드러움
N = 512
rng = np.random.default_rng(7)
y, x = np.mgrid[0:N, 0:N] - (N - 1) / 2
rho = np.hypot(x, y) / (N / 2)
th = np.arctan2(y, x)
al = np.zeros((N, N))
K = 22
for k in range(K):
    a = tau * (k + rng.uniform(-0.28, 0.28)) / K
    wd = rng.uniform(0.035, 0.12)
    ln = rng.uniform(0.7, 1.0)
    dv = np.abs((th - a + np.pi) % tau - np.pi)
    al = np.maximum(al, np.exp(-(dv / wd) ** 2 * 1.6) * np.clip(1 - rho / ln, 0, 1) ** 0.9 * rng.uniform(0.55, 1.0))
al = np.clip(al + np.exp(-(rho / 0.16) ** 2) * 0.8, 0, 1)   # 가운데 빛덩이
px = np.full((N, N, 4), 255, np.uint8)
px[..., 3] = (al * 255).astype(np.uint8)
p = Path(__file__).parent.parent / "assets/ui/rays.png"
Image.fromarray(px).save(p, optimize=True)
print(p.name, p.stat().st_size // 1024, "KB")
