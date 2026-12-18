# Added: 픽셀아트 UI 틀 생성기 — python tools/gen_ui.py → assets/ui/*.png (12x12 도트를 2배 확대한 24x24, 9-슬라이스 여백 8px)
# 테두리: 검은 외곽선 + 위·왼쪽 밝은 빛 + 아래·오른쪽 그림자 (고전 RPG 창 느낌). 그림이 생기면 PNG 만 교체
import os
from PIL import Image

OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "ui")
os.makedirs(OUT, exist_ok=True)
K = (12, 10, 24, 255)


def frame(name, fill, light, dark, outline=K, size=12):
    im = Image.new("RGBA", (size, size), fill)
    px = im.load()
    for i in range(size):
        for j in range(size):
            edge = i == 0 or j == 0 or i == size - 1 or j == size - 1
            if edge:
                px[i, j] = outline
            elif i == 1 or j == 1:
                px[i, j] = light
            elif i == size - 2 or j == size - 2:
                px[i, j] = dark
    for c in [(0, 0), (0, size - 1), (size - 1, 0), (size - 1, size - 1)]:   # 모서리 한 칸 깎기 (둥근 도트 느낌)
        px[c] = (0, 0, 0, 0)
    im.resize((size * 2, size * 2), Image.NEAREST).save(os.path.join(OUT, name + ".png"))


frame("panel", (30, 35, 64, 255), (74, 84, 143, 255), (18, 20, 40, 255))
frame("panel_light", (42, 49, 96, 255), (96, 108, 180, 255), (24, 28, 56, 255))
frame("btn", (52, 62, 120, 255), (110, 124, 200, 255), (28, 32, 70, 255))
frame("btn_hover", (66, 78, 150, 255), (255, 214, 90, 255), (34, 40, 86, 255))
frame("btn_pressed", (138, 106, 20, 255), (90, 70, 10, 255), (255, 214, 90, 255))   # 눌림: 빛·그림자 반전
frame("btn_disabled", (26, 30, 56, 255), (44, 50, 90, 255), (20, 22, 42, 255), outline=(30, 30, 44, 255))
frame("chip", (14, 17, 34, 255), (60, 68, 120, 255), (8, 10, 20, 255))
frame("tab_on", (57, 67, 138, 255), (255, 214, 90, 255), (30, 36, 80, 255))
frame("tab_off", (35, 42, 82, 255), (74, 84, 143, 255), (20, 24, 48, 255))
frame("card_white", (150, 150, 160, 255), (235, 235, 240, 255), (90, 90, 100, 255))   # 등급 색을 곱해 쓰는 무채색 카드
print("ok")
