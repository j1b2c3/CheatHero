# Added: gen_art.py 가 그린 원본(흰 배경) → 배경을 지우고 크기를 맞춰 assets/art/<이름>.png 로 저장
# 사용: python tools/cut_art.py <raw 폴더> [이름 일부 ...]
import os, sys
from multiprocessing import Pool
import numpy as np
from PIL import Image
from scipy import ndimage as nd

OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "art")
# 화면에 그릴 높이(논리 px, 720 폭 기준)의 2배로 저장 — 고해상도 폰에서도 또렷하게. battle_view 는 높이 / 10 을 옛 도트 높이처럼 씀
HEIGHT = {"mon_": 180, "boss_": 250, "raid_": 250, "hero_atk": 205, "hero": 240, "comp_": 480, "pet_": 160, "item_": 128, "ic_": 96}
FLIP = {"mon_bee_1", "hero_atk", "mon_goblin_2", "mon_maneater_2", "mon_rabbit_1"}     # 왼쪽을 보고 그려진 그림 (게임은 오른쪽을 보는 원본을 기준으로 함)
KEEP_WHITE = ("rabbit", "seal", "cloud", "skybird", "bat_7", "snowman", "penguin")   # 몸이 흰색이라 안쪽 흰 곳을 배경으로 보지 않음


def cut(im, keep_white=False):
    a = np.asarray(im.convert("RGB")).astype(np.int16)
    white = 255 - a.min(axis=2)          # 0 = 완전한 흰색
    near = white < 14
    lab, n = nd.label(near)
    edge = np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))
    back = np.isin(lab, edge[edge > 0])
    if not keep_white and n:             # 팔·다리 사이에 갇힌 흰 배경
        idx = np.arange(1, n + 1)
        size = nd.sum(near, lab, idx)
        worst = nd.mean(white, lab, idx)
        back |= np.isin(lab, idx[(size > 1500) & (worst < 2.5)])
    fg = nd.binary_opening(~back, iterations=1)
    lab, n = nd.label(fg)
    if n > 1:                            # 떨어져 나온 잎·반짝이 버리고 몸통만
        size = nd.sum(fg, lab, np.arange(1, n + 1))
        fg = np.isin(lab, np.arange(1, n + 1)[size >= size.max() * 0.04])
    fg = nd.binary_erosion(fg, iterations=2)   # 흰 테두리 제거
    al = np.clip(nd.gaussian_filter(fg.astype(np.float32), 0.8), 0, 1)
    rgba = np.dstack([a.astype(np.uint8), (al * 255).astype(np.uint8)])
    ys, xs = np.where(al > 0.05)
    return Image.fromarray(rgba, "RGBA").crop((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1))


def shrink(im, h):   # 투명한 곳의 흰색이 번지지 않게 알파를 곱해 줄임
    p = np.asarray(im).astype(np.float32)
    p[..., :3] *= p[..., 3:] / 255
    w = max(1, round(im.width * h / im.height))
    q = np.dstack([np.asarray(Image.fromarray(p[..., c]).resize((w, h), Image.LANCZOS)) for c in range(4)])
    q[..., :3] = q[..., :3] * 255 / np.maximum(q[..., 3:], 1)
    return Image.fromarray(np.clip(q, 0, 255).astype(np.uint8), "RGBA")


def one(job):
    src, name = job
    im = Image.open(src)
    if name.startswith("bg_"):
        im.resize((1536, 640), Image.LANCZOS).save(f"{OUT}/{name}.jpg", quality=90)
        return name
    im = cut(im, any(k in name for k in KEEP_WHITE))
    if name in FLIP:
        im = im.transpose(Image.FLIP_LEFT_RIGHT)
    h = next(v for k, v in HEIGHT.items() if name.startswith(k))
    if im.width > im.height * 1.3:   # 옆으로 긴 그림은 폭 기준으로 (너무 커지지 않게)
        h = round(h * 1.3 * im.height / im.width)
    shrink(im, h).save(f"{OUT}/{name}.png", optimize=True)
    return name


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    pick = sys.argv[2:]
    jobs = [(os.path.join(sys.argv[1], f), f[:-4]) for f in sorted(os.listdir(sys.argv[1])) if f.endswith(".png") and (not pick or any(p in f for p in pick))]
    with Pool(4) as p:
        print("ok", len(p.map(one, jobs)))
