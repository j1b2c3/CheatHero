# Python 시뮬레이션(../수치원본/용사키우기_v3_시뮬.py)에서 기준값을 뽑아 tests/expected.json 에 저장한다.
# 실행: python tools/gen_expected.py   (시뮬레이션 상수를 바꾼 뒤에는 반드시 다시 실행)
import importlib.util, json, pathlib

SIM = pathlib.Path(__file__).resolve().parents[2] / "수치원본" / "용사키우기_v3_시뮬.py"
spec = importlib.util.spec_from_file_location("sim", SIM)
sim = importlib.util.module_from_spec(spec)
spec.loader.exec_module(sim)

out = {"boss_hp": [], "req_cp": [], "system_mult": [], "pulls_to_max": [], "coll_mult": [],
       "stat_mult": [], "marks_from": [], "mark_cap": [], "cp": [], "label": []}

for g in [1, 50, 750, 2999, 5000, 5001, 25000, 49999, 50000, 50001, 60000]:
    out["boss_hp"].append([g, sim.boss_hp(g)])
    out["req_cp"].append([g, sim.req_cp(g)])
    out["label"].append([g, sim.label(g)])
for w in range(1, 11):
    out["pulls_to_max"].append([w, sim.pulls_to_max(w)])
    for n in [0, 1, 7, 8, 100, 9400, 1e6, 1e9, 1e15]:
        out["system_mult"].append([n, w, sim.system_mult(n, w)])
        out["coll_mult"].append([n, w, sim.coll_mult(round(n, 3), w)])
for lv in [0, 1, 99, 100, 101, 250, 1000, 9900]:
    out["stat_mult"].append([lv, sim.stat_mult(lv)])
for best, prev in [(100, 50), (2999, 0), (12950, 12000), (500, 500), (400, 500)]:
    out["marks_from"].append([best, prev, sim.marks_from(best, prev)])
for t in [0, 1, 50, 99]:
    out["mark_cap"].append([t, sim.mark_cap(t)])
for per, w, tier, lv, marks, cos in [
    ([120] * 5, 1, 0, 100, 0, False),
    ([9400] * 5, 1, 5, 600, 100, True),
    ([1e6, 2e6, 3e6, 4e6, 5e6], 3, 20, 2100, 500, True),
    ([1e12] * 5, 10, 99, 9900, 4305, True),
]:
    out["cp"].append([per, w, tier, lv, marks, cos, sim.cp(per, w, tier, lv, marks, cos)])

# 치트 플레이 엔딩 모델(run_cheat) 기준값. 카드가 없어 시드와 무관
out["unlock_stages"] = sim.UNLOCK_STAGES
out["run_cheat"] = {}
for style in ["idle", "casual", "event"]:
    r = sim.run_cheat(seed=0, style=style)
    out["run_cheat"][style] = {"real_min": r["real_min"], "days": r["days"], "tier": r["tier"],
                               "pulls": r["pulls"], "loops": [list(x) for x in r["loops"]]}

path = pathlib.Path(__file__).resolve().parent.parent / "tests" / "expected.json"
path.parent.mkdir(exist_ok=True)
path.write_text(json.dumps(out, ensure_ascii=False, indent=1), encoding="utf-8")
print("wrote", path, sum(len(v) for v in out.values()), "cases")
