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


if __name__ == "__main__":   # Modified: 다른 도구(gen_comp_illust.py)가 pixelate 를 가져다 씀
    base = pixelate(Image.open(SRC).convert("RGBA"))
    base.save(os.path.join(OUT, "hero_px.png"))
    walk = Image.new("RGBA", (base.width, base.height + 1), (0, 0, 0, 0))
    walk.paste(base, (0, 1))
    walk.crop((0, 0, base.width, base.height)).save(os.path.join(OUT, "hero_px_2.png"))
    atk = base.rotate(-10, resample=Image.NEAREST, expand=True)
    atk.crop(atk.getbbox()).save(os.path.join(OUT, "hero_px_atk.png"))
    print("hero_px", base.size, "atk", atk.size)
