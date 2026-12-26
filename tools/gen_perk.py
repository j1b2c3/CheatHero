# Added: C-496 — 배속·광고 제거 상품 그림 (그림 모델 없이 도형을 입체 금속으로 깎음). 실행: python tools/gen_perk.py
import math
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
from scipy import ndimage as nd

S = 1024
GOLD = [(96, 46, 12), (186, 104, 24), (244, 172, 44), (255, 222, 110), (255, 250, 214)]
RED = [(70, 8, 12), (150, 20, 24), (222, 48, 40), (255, 120, 84), (255, 224, 206)]
CREAM = [(120, 92, 70), (196, 168, 132), (240, 222, 188), (252, 242, 220), (255, 255, 250)]
DARK = [(24, 14, 34), (48, 32, 66), (76, 54, 100), (112, 88, 140), (190, 170, 214)]


def blank():
    return Image.new("L", (S, S), 0)


def bevel(mask, ramp, width, flat=0.62):
    """흰 도형 → 모서리를 둥글게 깎은 입체. width: 깎는 폭, flat: 윗면 밝기"""
    m = nd.gaussian_filter(np.asarray(mask, float) / 255, 7) > 0.5   # 뾰족한 끝을 살짝 둥글게
    d = nd.distance_transform_edt(m)
    h = np.sqrt(np.clip(1 - (1 - np.clip(d / width, 0, 1)) ** 2, 0, 1)) * width
    h = nd.gaussian_filter(h, 5)
    gy, gx = np.gradient(h)
    n = np.dstack([-gx, -gy, np.ones_like(h)])
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    li = np.array([-0.45, -0.72, 0.53])
    dif = (n @ li) - li[2]
    yy = np.linspace(0, 1, S)[:, None]
    v = np.clip(flat + dif * 0.62 - (yy - 0.5) * 0.34, 0, 1)
    half = np.array([-0.24, -0.39, 0.89])
    v = np.clip(v + 0.5 * np.clip(n @ half, 0, 1) ** 60 * (np.clip(d / width, 0, 1) < 0.98), 0, 1)
    q = v * 4
    i = np.clip(q.astype(int), 0, 3)
    c = np.array(ramp, float)
    rgb = c[i] * (1 - (q - i)[..., None]) + c[i + 1] * (q - i)[..., None]
    a = np.clip(nd.gaussian_filter(m.astype(float), 1.5) * 255, 0, 255)
    return Image.fromarray(np.dstack([rgb, a]).astype(np.uint8), "RGBA"), m


def stack(im, layer, m, edge=(52, 24, 10), w=11, shade=26):
    """그림자와 어두운 테두리를 두르고 겹침"""
    out = nd.binary_dilation(m, iterations=w)
    sh = nd.gaussian_filter(np.roll(out, (shade // 2, shade // 3), (0, 1)).astype(float), 12) * (np.asarray(im)[..., 3] > 0)
    im.alpha_composite(Image.fromarray(np.dstack([np.zeros((S, S, 3)), sh * 130]).astype(np.uint8), "RGBA"))
    a = np.clip(nd.gaussian_filter(out.astype(float), 1.5) * 255, 0, 255)
    im.alpha_composite(Image.fromarray(np.dstack([np.ones((S, S, 3)) * edge, a]).astype(np.uint8), "RGBA"))
    im.alpha_composite(layer)


def save(im, name):
    a = np.asarray(im)[..., 3] > 128
    out = nd.gaussian_filter(nd.binary_dilation(a, iterations=14).astype(float), 2)
    base = Image.fromarray(np.dstack([np.ones((S, S, 3)) * (34, 20, 44), out * 235]).astype(np.uint8), "RGBA")
    base.alpha_composite(im)
    base.resize((256, 256), Image.LANCZOS).save("assets/art/%s.png" % name)


def speed():
    im = Image.new("RGBA", (S, S))
    for x in (90, 440):   # 겹친 화살촉 둘
        k = blank()
        ImageDraw.Draw(k).polygon([(x, 170), (x + 190, 170), (x + 480, 512), (x + 190, 854), (x, 854), (x + 270, 512)], fill=255)
        lay, m = bevel(k, GOLD, 62)
        stack(im, lay, m)
    save(im, "perk_speed")


def ad():
    im = Image.new("RGBA", (S, S))
    k = blank()
    ImageDraw.Draw(k).rounded_rectangle([110, 250, 914, 774], 70, fill=255)
    lay, m = bevel(k, GOLD, 40)
    stack(im, lay, m)
    k = blank()
    ImageDraw.Draw(k).rounded_rectangle([166, 306, 858, 718], 40, fill=255)
    lay, m = bevel(k, CREAM, 22, 0.7)
    stack(im, lay, m, w=7)
    k = blank()
    f = ImageFont.truetype("assets/fonts/NotoSansKR-ExtraBold.ttf", 350)
    ImageDraw.Draw(k).text((512, 512), "AD", 255, f, "mm")
    lay, m = bevel(k, DARK, 22, 0.5)
    stack(im, lay, m, w=4, shade=14)
    k = blank()
    g = ImageDraw.Draw(k)
    g.ellipse([92, 92, 932, 932], fill=255)
    g.ellipse([182, 182, 842, 842], fill=0)
    a = math.radians(45)
    p, q = (math.cos(a), math.sin(a)), (-math.sin(a), math.cos(a))
    g.polygon([(512 + s * 370 * p[0] + t * 45 * q[0], 512 + s * 370 * p[1] + t * 45 * q[1]) for s, t in ((-1, -1), (1, -1), (1, 1), (-1, 1))], fill=255)
    lay, m = bevel(k, RED, 45, 0.56)
    stack(im, lay, m, (58, 6, 14))
    save(im, "perk_ad")


speed()
ad()
