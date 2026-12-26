# Added: C-461 — pixelfx(https://github.com/patch-gg/pixelfx, MIT) 이펙트를 전투용 시트로 굽는 도구
# 사용: python tools/gen_pixelfx.py <pixelfx 받은 폴더> [이름 하나만]   → assets/fx/px_*.png (가로 20칸, 가운데 = 맞는 자리, 아래 12줄 = 바닥)
import json
import os
import subprocess
import sys

import numpy as np
from PIL import Image

N, FOOT = 20, 12
RED = ["#1a0408", "#4a0a14", "#8f1420", "#d92b30", "#ff7a5c", "#ffe0c8"]
# 이름: [pixelfx 이름, 색(없으면 원래 색), 첫 장면, 끝 장면] (30fps 장면 번호. 준비와 연기만 남는 뒤쪽은 자름)
FX = {
    # Modified: C-585 — 끝 장면을 연기만 남기 전으로 (fire 66, shadow 78, steel 40 이었음)
    "fire": ["fire/meteor", None, 4, 44], "ice": ["ice/ice-spikes", None, 2, 67], "bolt": ["lightning/lightning-strike", None, 14, 50],
    "shadow": ["shadow/dark-explosion", None, 2, 60], "moon": ["arcane/magic-circle-cast", None, 34, 95], "sun": ["fire/flame-pillar", None, 7, 80],
    "blood": ["shadow/shadow-tendrils", RED, 1, 86], "poison": ["nature/acid-splash", None, 0, 60], "steel": ["impacts/ground-slam", None, 0, 14],
    # Removed: "boom": ["explosions/small-explosion", None, 0, 46],
    "boom": ["explosions/small-explosion", None, 0, 27],   # Modified: C-584 — 불꽃만 (연기는 no_smoke 로 걷음)
}


def no_smoke(im):   # Added: C-584 — 반투명하거나 색이 죽은 연기 점을 지움
    a = np.asarray(im).copy()
    c = a[..., :3].astype(int)
    a[(a[..., 3] < 250) | ((c.max(-1) - c.min(-1) < 70) & (c.max(-1) < 200))] = 0
    return Image.fromarray(a)


def no_halo(im):   # Added: C-585 — 더하기 합성용 어두운 번짐이 검은 얼룩(네모로 잘림)으로 보이던 것: 어두울수록 더 투명하게
    a = np.asarray(im).copy()
    al = a[..., 3].astype(float)
    a[..., 3] = np.where(al < 250, al * (a[..., :3].max(-1) / 255.0) ** 2, al).astype(np.uint8)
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
        # Removed: if name == "boom":
        ims = [no_smoke(im) if name in ("boom", "fire", "sun") else im if name == "shadow" else no_halo(im) for im in ims]   # Modified: C-585 — 어둠은 보랏빛 구름이 몸통이라 그대로
        px, py = meta["meta"]["pixelfx"]["pivot"].values() if isinstance(meta["meta"]["pixelfx"]["pivot"], dict) else meta["meta"]["pixelfx"]["pivot"]
        boxes = [im.point(lambda v: 255 if v > 24 else 0).getchannel("A").getbbox() for im in ims]
        boxes = [q for q in boxes if q]
        px = (min(q[0] for q in boxes) + max(q[2] for q in boxes)) // 2 if name == "ice" else px   # 옆으로 자라는 모양은 가운데를 맞춤
        half = int(max(max(px - q[0], q[2] - px) for q in boxes))
        y0, y1 = min(q[1] for q in boxes), int(py) + FOOT
        out = Image.new("RGBA", (half * 2 * N, y1 - y0))
        for k, im in enumerate(ims):
            out.paste(im.crop((int(px) - half, y0, int(px) + half, y1)), (k * half * 2, 0))
        out.save("assets/fx/px_%s.png" % name, optimize=True)
        if name == "boom":   # Added: C-584 — 얼음(빨강↔파랑)·풀(빨강↔초록) 색
            r, g, bl, al = out.split()
            Image.merge("RGBA", (bl, g, r, al)).save("assets/fx/px_boomice.png", optimize=True)
            Image.merge("RGBA", (g, r, bl, al)).save("assets/fx/px_boomleaf.png", optimize=True)
        print(name, fid, "장면 %d~%d / %d" % (a, b, len(fr)), out.size, os.path.getsize("assets/fx/px_%s.png" % name) // 1024, "KB")


main(*sys.argv[1:3])
