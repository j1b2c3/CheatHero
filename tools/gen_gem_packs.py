# Added: C-80 — 상점 다이아 상품 그림 (assets/art/gem_pack_1~5.png): 이미 있는 보석·상자 그림을 양에 맞게 쌓음
# 쓰는 법: python tools/gen_gem_packs.py
from PIL import Image

ART = "assets/art/"
# Removed: gem = Image.open(ART + "cur_gem.png").convert("RGBA").crop((22, 2, 105, 126))
gem = Image.open(ART + "cur_gem.png").convert("RGBA")
gem = gem.crop(gem.getbbox())   # Modified: C-427


def put(im, x, y, h, rot):   # 가운데 아래 (x, y) 에 높이 h 보석
    g = gem.resize((round(h * gem.width / gem.height), h), Image.LANCZOS).rotate(rot, Image.BICUBIC, expand=True)
    im.alpha_composite(g, (round(x - g.width / 2), round(y - g.height)))


def pile(gems, chest=None, chest_w=0):
    im = Image.new("RGBA", (240, 200))
    back, front = [g for g in gems if g[1] < 160], [g for g in gems if g[1] >= 160]
    for g in back:
        put(im, *g)
    if chest:
        c = Image.open(ART + chest).convert("RGBA")
        c = c.resize((chest_w, round(chest_w * c.height / c.width)), Image.LANCZOS)
        im.alpha_composite(c, (120 - chest_w // 2, 190 - c.height))
    for g in front:
        put(im, *g)
    return im


packs = [
    pile([(120, 180, 130, 0)]),
    pile([(120, 150, 125, 0), (75, 185, 110, 18), (165, 185, 110, -18)]),
    pile([(90, 130, 105, 12), (150, 130, 105, -12), (120, 158, 120, 0), (55, 188, 100, 24), (185, 188, 100, -24), (120, 192, 95, 0)]),
    pile([(50, 192, 80, 20), (192, 192, 80, -20)], "chest_open.png", 180),
    pile([(60, 110, 90, 16), (120, 95, 95, 0), (180, 110, 90, -16), (35, 194, 90, 22), (205, 194, 90, -22), (85, 197, 65, 10), (155, 197, 65, -10)], "chest_open.png", 200),
]
for i, im in enumerate(packs):
    im.crop(im.getbbox()).save(ART + "gem_pack_%d.png" % (i + 1))
