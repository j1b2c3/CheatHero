# Added: C-461 — pixelfx(https://github.com/patch-gg/pixelfx, MIT) 이펙트를 전투용 시트로 굽는 도구
# 사용: python tools/gen_pixelfx.py <pixelfx 받은 폴더>   → assets/fx/px_*.png (가로 20칸, 가운데 = 맞는 자리, 아래 12줄 = 바닥)
import json
import os
import subprocess
import sys

from PIL import Image

N, FOOT = 20, 12
RED = ["#1a0408", "#4a0a14", "#8f1420", "#d92b30", "#ff7a5c", "#ffe0c8"]
# 이름: [pixelfx 이름, 색(없으면 원래 색), 첫 장면, 끝 장면] (30fps 장면 번호. 준비와 연기만 남는 뒤쪽은 자름)
FX = {
    "fire": ["fire/meteor", None, 4, 66], "ice": ["ice/ice-spikes", None, 2, 67], "bolt": ["lightning/lightning-strike", None, 14, 50],
    "shadow": ["shadow/dark-explosion", None, 2, 78], "moon": ["arcane/magic-circle-cast", None, 34, 95], "sun": ["fire/flame-pillar", None, 7, 80],
    "blood": ["shadow/shadow-tendrils", RED, 1, 86], "poison": ["nature/acid-splash", None, 0, 60], "steel": ["impacts/ground-slam", None, 0, 40],
    "boom": ["explosions/small-explosion", None, 0, 46],
}


def main(src):
    tmp = os.path.join(src, "records_cheathero")
    for name, (fid, pal, a, b) in FX.items():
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
        print(name, fid, "장면 %d~%d / %d" % (a, b, len(fr)), out.size, os.path.getsize("assets/fx/px_%s.png" % name) // 1024, "KB")


main(sys.argv[1])
