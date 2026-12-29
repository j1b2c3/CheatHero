# 밸런스·장비·유물 표를 엑셀 한 파일로 내보냄 (편집 후 CSV 로 되돌리는 건 차기). 사용: python tools/export_xlsx.py
import csv, openpyxl, pathlib
ROOT = pathlib.Path(__file__).resolve().parents[2]
SRC = ROOT / "수치원본" / "용사키우기_v3_기획서" / "data"
OUT = ROOT / "문서" / "CheatHero_밸런스데이터.xlsx"
wb = openpyxl.Workbook()
wb.remove(wb.active)
for name in ["grades", "stars", "tiers", "roster_equip", "roster_skill", "roster_companion", "roster_pet", "roster_relic"]:
    ws = wb.create_sheet(name)
    with open(f"{SRC}\\{name}.csv", encoding="utf-8-sig", newline="") as f:
        for row in csv.reader(f):
            ws.append([float(c) if c.replace(".", "", 1).replace("-", "", 1).isdigit() else c for c in row])
    ws.freeze_panes = "A2"
wb.save(OUT)
print(OUT)
