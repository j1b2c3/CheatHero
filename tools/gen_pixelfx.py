# pixelfx(https://github.com/patch-gg/pixelfx, MIT) 이펙트를 전투용 시트로 굽는 도구
# 사용: python tools/gen_pixelfx.py <pixelfx 받은 폴더> [이름 하나만]   → assets/fx/px_*.png (가로 20칸, 가운데 = 맞는 자리, 아래 12줄 = 바닥)
import json
import os
import subprocess
import sys

import numpy as np
from PIL import Image, ImageFilter

N, FOOT = 20, 12
RED = ["#1a0408", "#4a0a14", "#8f1420", "#d92b30", "#ff7a5c", "#ffe0c8"]
# 이름: [pixelfx 이름, 색(없으면 원래 색), 첫 장면, 끝 장면] (30fps 장면 번호. 준비와 연기만 남는 뒤쪽은 자름)
FX = {
    # 끝 장면을 연기만 남기 전으로 (fire 66, shadow 78, steel 40 이었음)
    "fire": ["fire/meteor", None, 4, 44], "ice": ["ice/ice-spikes", None, 2, 67], "bolt": ["lightning/lightning-strike", None, 14, 50],
    "shadow": ["shadow/dark-explosion", None, 2, 60], "moon": ["arcane/magic-circle-cast", None, 34, 95], "sun": ["fire/flame-pillar", None, 7, 80],
    "blood": ["shadow/shadow-tendrils", RED, 1, 86], "poison": ["nature/acid-splash", None, 0, 60], "steel": ["impacts/ground-slam", None, 0, 14],
    "boom": ["explosions/small-explosion", None, 0, 27],
}


def no_smoke(im):   # 반투명하거나 색이 죽은 연기 점을 지움
    a = np.asarray(im).copy()
    c = a[..., :3].astype(int)
    a[(a[..., 3] < 250) | ((c.max(-1) - c.min(-1) < 70) & (c.max(-1) < 200))] = 0
    return Image.fromarray(a)


def no_halo(im):
    a = np.asarray(im).copy()
    al = a[..., 3].astype(float)
    a[..., 3] = np.where(al < 250, al * (a[..., :3].max(-1) / 255.0) ** 2, al).astype(np.uint8)
    return Image.fromarray(a)


def dark_orb(im, k):   # 어둠 시트의 한 칸(246x195): 새까만 점은 비치는 보라 그러데이션으로, 점점이 끊긴 1px 고리는 지움
    a = np.asarray(im).copy()
    y, x = np.mgrid[:im.height, :im.width]
    dx, r = x - 122.0, np.hypot(x - 122.0, y - 128.0)   # 원의 가운데
    lum = a[..., :3].max(-1)
    if k not in (4, 5):   # 터지는 순간(4, 5)의 굵은 고리와 6의 안쪽 고리는 남김
        line = (a[..., 3] == 255) & (lum > 60)
        gone = np.zeros_like(line)
        for d in (r, np.hypot(dx, (y - 183.0) / 0.16)):   # 퍼지는 원, 바닥에 눕힌 원
            q = d.round().astype(int)
            turn = ((np.arctan2(y - (128.0 if d is r else 183.0), dx) + np.pi) * 11.4).astype(int)   # 둘레를 72칸으로
            for n in range(36 if k < 4 or k == 19 else 54 if k == 6 else 50, 130):
                at = q == n
                if len(set(turn[at & line])) > 0.28 * len(set(turn[at])):
                    gone |= (abs(q - n) <= (1 if d is r else 4)) & line
        a[gone] = np.asarray(im.filter(ImageFilter.MedianFilter(9)))[gone]
        if k in (6, 7, 8):   # 큰 고리가 남긴 둘레의 흐린 번짐은 서서히 걷음
            a[..., 3] = np.where(a[..., 3] < np.where(y < 165, 70, 45), a[..., 3] * np.clip((70 - r) / 35.0, 0, 1), a[..., 3])
    black = (a[..., 3] == 255) & ((lum < 30) | (lum <= 80) & (r < 32))
    t = (np.minimum(r / 17.0, 1.0) * 5).round()[..., None] / 5   # 다섯 단으로 끊어 도트 느낌을 지킴
    a[black] = (np.array([42, 20, 96, 205]) * (1 - t) + np.array([122, 60, 224, 195]) * t).astype(np.uint8)[black]
    return Image.fromarray(a)


def main(src, only=None):
    tmp = os.path.join(src, "records_cheathero")
    for name, (fid, pal, a, b) in FX.items():
        if only and name != only:
            continue
        cmd = ["node", "tools/render.mjs", fid, "--sheet", "--no-actor", "--max", "2", "--out", tmp]
        if pal:
            cmd += ["--opts", json.dumps({"palette": pal})]
        subprocess.run(cmd, cwd=src, check=True, stdout=subprocess.DEVNULL)
        base = os.path.join(tmp, fid, fid.split("/")[1])
        meta = json.load(open(base + ".json"))
        sheet = Image.open(base + ".png").convert("RGBA")
        fr = meta["frames"]
        fr = list(fr.values()) if isinstance(fr, dict) else fr
        ims = [sheet.crop((r["x"], r["y"], r["x"] + r["w"], r["y"] + r["h"])) for r in (f["frame"] for f in fr)]
        b = min(b, len(ims) - 1)
        ims = [ims[round(a + (b - a) * k / (N - 1))] for k in range(N)]
        ims = [no_smoke(im) if name in ("boom", "fire", "sun") else im if name == "shadow" else no_halo(im) for im in ims]
        px, py = meta["meta"]["pixelfx"]["pivot"].values() if isinstance(meta["meta"]["pixelfx"]["pivot"], dict) else meta["meta"]["pixelfx"]["pivot"]
        boxes = [im.point(lambda v: 255 if v > 24 else 0).getchannel("A").getbbox() for im in ims]
        boxes = [q for q in boxes if q]
        px = (min(q[0] for q in boxes) + max(q[2] for q in boxes)) // 2 if name == "ice" else px   # 옆으로 자라는 모양은 가운데를 맞춤
        half = int(max(max(px - q[0], q[2] - px) for q in boxes))
        y0, y1 = min(q[1] for q in boxes), int(py) + FOOT
        out = Image.new("RGBA", (half * 2 * N, y1 - y0))
        for k, im in enumerate(ims):
            im = im.crop((int(px) - half, y0, int(px) + half, y1))
            out.paste(dark_orb(im, k) if name == "shadow" else im, (k * half * 2, 0))
        out.save("assets/fx/px_%s.png" % name, optimize=True)
        if name == "boom":   # 얼음(빨강↔파랑)·풀(빨강↔초록) 색
            r, g, bl, al = out.split()
            Image.merge("RGBA", (bl, g, r, al)).save("assets/fx/px_boomice.png", optimize=True)
            Image.merge("RGBA", (g, r, bl, al)).save("assets/fx/px_boomleaf.png", optimize=True)
        print(name, fid, "장면 %d~%d / %d" % (a, b, len(fr)), out.size, os.path.getsize("assets/fx/px_%s.png" % name) // 1024, "KB")


if __name__ == "__main__":
    main(*sys.argv[1:3])
