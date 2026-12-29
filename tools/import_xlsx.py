# 엑셀(CheatHero_밸런스데이터.xlsx)에서 roster_* 시트를 data/*.csv 로 되돌림 (이름·효과 수정용). 사용: python tools/import_xlsx.py
# 한계: grades·stars·tiers 시트는 수식 상수(formulas.gd)와 시뮬레이션 py 가 원본이라 되돌리지 않음.
import csv, openpyxl, pathlib
GAME = pathlib.Path(__file__).resolve().parents[1]
wb = openpyxl.load_workbook(GAME.parent / "문서" / "CheatHero_밸런스데이터.xlsx", data_only=True)
for ws in wb.worksheets:
    if not ws.title.startswith("roster_"):
        continue
    with open(GAME / "data" / f"{ws.title}.csv", "w", encoding="utf-8", newline="") as f:
        w = csv.writer(f)
        for row in ws.iter_rows(values_only=True):
            w.writerow(["" if c is None else c for c in row])
    print("wrote", ws.title)
