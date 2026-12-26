# Added: C-462 — 전투 도트에 숨 쉬는 동작을 구움 (sprite-gen 의 Breathe, https://github.com/aldegad/sprite-gen, Apache-2.0)
# 사용: python tools/gen_breathe.py <sprite-gen 받은 폴더>  → assets/pixel/idle/<이름>.png (가로 6장, 원래 그림보다 양옆 6·위 8 넓음)
import glob
import os
import sys
from PIL import Image

sys.path.insert(0, sys.argv[1])
from sprite_gen.effects import breathe as B  # noqa: E402

N, MX, MT = 6, 6, 8   # battle_view.gd 의 IDLE_* 와 같아야 함

os.makedirs("assets/pixel/idle", exist_ok=True)
total = 0
for f in sorted(glob.glob("assets/pixel/px_*.png")):
    name = os.path.basename(f)[3:-4]
    if name.startswith(("chest", "hero_atk")):
        continue
    im = Image.open(f).convert("RGBA")
    w, h = im.size
    c = Image.new("RGBA", (w + MX * 2, h + MT))
    c.paste(im, (MX, MT))
    raw = {"mode": "pixel", "breaths": 1}
    a = B.resolve_anatomy(c, B._cli_breathe(raw))
    if not h * 0.3 <= a.rigid_row <= h * 0.65:   # 어깨 위의 무기나 치마 끝을 목으로 잘못 잡은 그림
        raw["rigid_row"] = MT + h // 2
    for depth in (None, 0.03, 0.02, 0.012):   # 많이 움직이면 줄임 (키의 5% 안쪽)
        if depth:
            raw["depth"] = depth
        fr, _ = B.bake_breathe_sequence([c] * N, B._cli_breathe(raw))
        tops = [q.getbbox()[1] for q in fr]
        if max(tops) - min(tops) <= max(2, h * 0.05):
            break
    out = Image.new("RGBA", (c.width * N, c.height))
    for i, q in enumerate(fr):
        dy = c.getbbox()[3] - q.getbbox()[3]   # 바닥 테두리가 한 줄 얇아지는 그림이 있어 발 높이를 맞춤
        assert q.size == c.size and abs(dy) <= 2, "%s 발이 움직임 %d" % (name, dy)
        out.paste(q, (i * c.width, dy))
    out.save("assets/pixel/idle/%s.png" % name, optimize=True)
    total += os.path.getsize("assets/pixel/idle/%s.png" % name)
    print(name, max(tops) - min(tops), len({q.tobytes() for q in fr}), end="; ")
print("\n합계 %d KB" % (total // 1024))
