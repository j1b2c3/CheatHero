# Added: 일러스트 → 전투용 픽셀아트 — python tools/illust_to_pixel.py
#   assets/hero/hero_illust.png 를 잘라 높이 HEIGHT 도트로 줄이고, 색을 COLORS 개로 줄이고, 바깥 테두리를 그림.
#   → assets/pixel/hero_px.png (서 있기), hero_px_2.png (걷기: 1도트 내려감), hero_px_atk.png (공격: 앞으로 기울임)
import os
from PIL import Image

ROOT = os.path.join(os.path.dirname(__file__), "..")
SRC = os.path.join(ROOT, "assets", "hero", "hero_illust.png")
OUT = os.path.join(ROOT, "assets", "pixel")
HEIGHT = 36
COLORS = 24
OUTL = (30, 22, 36, 255)


def pixelate(src):
    src = src.crop(src.getbbox())
    w = max(1, round(src.width * HEIGHT / src.height))
    # Modified: 평균(BOX)으로 줄이면 테두리 선이 섞여 탁해짐 → 색을 먼저 줄이고 칸마다 가장 많은 색(최빈값)을 고름 (선명한 도트)
    q = src.convert("RGB").quantize(COLORS, method=Image.Quantize.MEDIANCUT).convert("RGB")
    a = src.getchannel("A")
    body = Image.new("RGBA", (w, HEIGHT), (0, 0, 0, 0))
    bw, bh = src.width / w, src.height / HEIGHT
    for ty in range(HEIGHT):
        for tx in range(w):
            cnt, opaque, tot = {}, 0, 0
            for sy in range(int(ty * bh), max(int(ty * bh) + 1, int((ty + 1) * bh))):
                for sx in range(int(tx * bw), max(int(tx * bw) + 1, int((tx + 1) * bw))):
                    tot += 1
                    if a.getpixel((sx, sy)) >= 128:
                        opaque += 1
                        c = q.getpixel((sx, sy))
                        if sum(c) > 150:   # 검은 테두리 선은 뒤로 (테두리는 마지막에 다시 그림)
                            cnt[c] = cnt.get(c, 0) + 1
            if opaque * 100 >= tot * 45:
                c = max(cnt, key=cnt.get) if cnt else OUTL[:3]
                body.putpixel((tx, ty), c + (255,))
    px = Image.new("RGBA", (w + 2, HEIGHT + 2), (0, 0, 0, 0))
    px.paste(body, (1, 1), body)
    out = px.copy()
    for y in range(px.height):
        for x in range(px.width):
            if px.getpixel((x, y))[3] == 0 and any(0 <= x + dx < px.width and 0 <= y + dy < px.height and px.getpixel((x + dx, y + dy))[3] for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                out.putpixel((x, y), OUTL)
    return out


# Added: C-340 — 전투 화면용: assets/art 의 일러스트를 도트로 (메뉴는 일러스트 그대로) → assets/pixel/px_<이름>.png
#   python tools/illust_to_pixel.py battle [이름 일부...]
#   높이(도트 수)는 전투 화면에서 그려지는 크기에 맞춰 도트 크기가 모두 비슷함. 몬스터는 크게 나오는 보스용(_big)도 만듦
DOTS = {"hero": 72, "comp_c": 66, "mon_": 42, "boss_": 100, "zone_boss_": 100, "raid_boss_": 100, "p": 34, "chest": 40, "cos_wings": 54, "cos_crown": 11}


def battle_px(im, h, colors=64):
    import numpy as np
    from PIL import ImageEnhance, ImageFilter
    from scipy import ndimage as nd
    im = im.convert("RGBA")
    im = im.crop(im.getbbox())
    w = max(1, round(im.width * h / im.height))
    a = np.asarray(im).astype(float)
    al = a[..., 3:] / 255
    pm = Image.fromarray(np.dstack([a[..., :3] * al, al * 255]).round().astype("uint8"), "RGBA")
    box = np.asarray(pm.resize((w, h), Image.BOX)).astype(float)
    m = box[..., 3] > 110
    rgb = np.clip(box[..., :3] / np.maximum(box[..., 3:] / 255, 0.01), 0, 255)
    ix = nd.distance_transform_edt(~m, return_distances=False, return_indices=True)   # 빈칸은 가까운 색으로 (선명하게 할 때 가장자리가 안 물들게)
    r = Image.fromarray(rgb[ix[0], ix[1]].astype("uint8")).filter(ImageFilter.UnsharpMask(1, 55, 0))
    r = ImageEnhance.Color(r).enhance(1.12).quantize(colors, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).convert("RGB")
    o = np.zeros((h + 2, w + 2, 4), "uint8")
    o[1:-1, 1:-1, :3] = np.asarray(r) * m[..., None]
    o[1:-1, 1:-1, 3] = m * 255
    body = o[..., 3] > 0
    o[nd.binary_dilation(body) & ~body] = (26, 20, 34, 255)
    return Image.fromarray(o, "RGBA")


def redraw(name, art, seed=77, dn=0.55, h=96):   # 줄이기만 한 도트를 밑그림으로 깔고 픽셀 버전을 새로 그림 (gen_art.py 의 ComfyUI). 8px = 한 도트
    import json, sys, time, urllib.request
    import numpy as np
    from scipy import ndimage as nd
    sys.path.insert(0, os.path.dirname(__file__))
    import gen_art as G
    cw, ch = 88, 104
    h = min(h, int((cw - 6) * art.height / art.width))
    q = battle_px(art, h)
    at = ((cw - q.width) // 2, ch - q.height - 2)
    base = Image.new("RGB", (cw, ch), "white")
    base.paste(q, at, q)
    base.resize((cw * 8, ch * 8), Image.NEAREST).save(os.path.join(os.environ["COMFY_IN"], "px_%s.png" % name))
    pos, neg = G.JOBS[name][:2]
    pos = pos.replace(G.STYLE3, PX_STYLE).replace(G.POSE3, "solo, full body, simple background, plain white background, ")
    r = G.post("/prompt", {"prompt": G.graph(pos, "smooth, blurry, high resolution, " + neg.replace("limited palette, ", ""), cw * 8, ch * 8, seed, "px_%s.png" % name, dn)})["prompt_id"]
    while True:
        time.sleep(0.3)
        k = json.loads(urllib.request.urlopen(G.URL + "/history/" + r).read())
        if r in k:
            break
    i = [i for o in k[r]["outputs"].values() for i in o.get("images", [])][0]
    u = "%s/view?filename=%s&subfolder=%s&type=%s" % (G.URL, i["filename"], i["subfolder"], i["type"])
    a = np.asarray(Image.open(urllib.request.urlopen(u)).convert("RGB")).reshape(ch, 8, cw, 8, 3)[:, 2:6, :, 2:6].transpose(0, 2, 1, 3, 4).reshape(ch, cw, 16, 3)
    a = np.median(a, axis=2).astype("uint8")
    was = Image.new("L", (cw, ch), 0)
    was.paste(q.getchannel("A"), at)
    white = a.min(axis=2) > 222
    lab, _ = nd.label(white)
    edge = np.isin(lab, np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) & white
    m = ~(edge & (np.asarray(was) == 0) | white & (np.asarray(was) == 0))
    m = nd.binary_opening(m, iterations=1) | m & nd.binary_dilation(np.asarray(was) > 0)
    lab, n = nd.label(m, np.ones((3, 3)))
    if n > 1:   # 떠 있는 부스러기 버림
        sz = nd.sum(m, lab, range(1, n + 1))
        m = np.isin(lab, [j + 1 for j in range(n) if sz[j] > 24])
    return rim(Image.fromarray(np.dstack([a, m * 255]).astype("uint8"), "RGBA"))


def rim(im):   # 가장자리에 남은 흰 점을 걷어 내고 테두리를 두름 (여러 번 해도 같음)
    import numpy as np
    from PIL import ImageOps
    from scipy import ndimage as nd
    o = np.asarray(ImageOps.expand(im, 2)).copy()
    m = (o[..., 3] > 0) & ~(o[..., :3] == (26, 20, 34)).all(axis=2)
    for _ in range(2):
        m &= ~(m & ~nd.binary_erosion(m) & (o[..., :3].min(axis=2) > 150))
    lab, n = nd.label(m, np.ones((3, 3)))
    if n > 1:
        sz = nd.sum(m, lab, range(1, n + 1))
        m = np.isin(lab, [j + 1 for j in range(n) if sz[j] > 24])
    o[~m] = 0
    o[nd.binary_dilation(m) & ~m] = (26, 20, 34, 255)
    im = Image.fromarray(o, "RGBA")
    return im.crop(im.getbbox())


PX_STYLE = "(pixel art:1.5), (pixelated:1.2), low resolution retro game sprite, 16-bit rpg battle sprite, chunky square pixels, dark outline, clear readable face, visible eyes, "


def battle(pick):
    import re
    art = os.path.join(ROOT, "assets", "art")
    n = 0
    for f in sorted(os.listdir(art)):
        name = f[:-4]
        if not f.endswith(".png") or name == "hero_big" or (name.startswith("p") and not re.fullmatch(r"p\d\d", name)) or name == "cos_mount" or (pick and not any(q in name for q in pick)):
            continue
        for key, h in DOTS.items():
            if name.startswith(key):
                im = Image.open(os.path.join(art, f))
                if key in ("hero", "comp_c"):   # 용사와 동료는 새로 그림
                    dst = os.path.join(OUT, "px_%s.png" % name)
                    if not pick and os.path.exists(dst) and os.path.getmtime(dst) > os.path.getmtime(os.path.join(art, f)):
                        break
                    redraw(name, im.convert("RGBA"), int(os.environ.get("SEED", "77")), float(os.environ.get("DN", "0.55"))).save(dst, optimize=True)
                    n += 1
                    break
                battle_px(im, h).save(os.path.join(OUT, "px_%s.png" % name), optimize=True)
                if key == "mon_":
                    battle_px(im, 94).save(os.path.join(OUT, "px_%s_big.png" % name), optimize=True)
                n += 1
                break
    print("battle", n)


if __name__ == "__main__" and "battle" in __import__("sys").argv:   # Added: C-340
    battle(__import__("sys").argv[2:])
elif __name__ == "__main__":   # Modified: 다른 도구(gen_comp_illust.py)가 pixelate 를 가져다 씀
    base = pixelate(Image.open(SRC).convert("RGBA"))
    base.save(os.path.join(OUT, "hero_px.png"))
    walk = Image.new("RGBA", (base.width, base.height + 1), (0, 0, 0, 0))
    walk.paste(base, (0, 1))
    walk.crop((0, 0, base.width, base.height)).save(os.path.join(OUT, "hero_px_2.png"))
    atk = base.rotate(-10, resample=Image.NEAREST, expand=True)
    atk.crop(atk.getbbox()).save(os.path.join(OUT, "hero_px_atk.png"))
    print("hero_px", base.size, "atk", atk.size)
