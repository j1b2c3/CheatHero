# Added: 동료 — 핵심 뽑기 콘텐츠 (사용자 설계 2026-12-20, D:\agent\CheatHero_동료_뽑기_설계.md)
# 동료마다 이름·직업·일러스트·액티브 스킬·패시브·별 강화(중복 조각)·레벨(골드)·전용 무기·전용 장신구·코스튬.
# 데이터: data/companions.csv (등급은 codex_rarity.csv 공용). 동료를 추가하려면 CSV 한 줄 + tools/gen_comp_illust.py 실행.
# 획득: 동료 소환 — 늘어난 holdings[2] 를 sync() 가 같은 등급 묶음(Codex.rarity_of_grade)의 동료로 바꿈.
# 효과: 편성(3칸)한 동료의 패시브 + 쿨타임마다 자동 발동하는 스킬 버프. 보유 동료 수만큼 도감 보너스.
class_name Companions
extends RefCounted

const SYS := 2
const SLOTS := 3
const SKILL_NAMES := ["전투력", "보스 피해", "골드 획득"]
const PASSIVE_NAMES := ["전투력", "골드 획득", "보스 피해", "오프라인 시간"]
const PASSIVE_BASE := [0.03, 0.06, 0.12, 0.25, 0.5, 1.0]   # 등급별 (N → EX)
const STAR_STEP := 0.25        # 별 1개당 +25%
const LV_STEP := 0.03          # 레벨 1당 +3%
const WEAPON_STEP := 0.1       # 전용 무기 1단계당 패시브 +10%
const ACC_STEP := 0.15         # 전용 장신구 1단계당 스킬 +15%
const COSTUME_MULT := 1.1
const COSTUME_GEMS := 1000.0   # x (등급 번호 + 1)
const SKILL_DUR := 8.0
const OWN_PCT := 0.005         # 보유 동료 1명당 전투력 +0.5% (도감)
const SYNERGY_PCT := 0.05      # 서로 다른 직업 3명 → +5%
# 상태 p.comp[id] = [얻은 장수, 쓴 조각, 별, 레벨, 전용 무기, 전용 장신구, 코스튬 보유(0/1), 코스튬 착용(0/1)]
enum { N, SPENT, STAR, LV, WPN, ACC, COS, WEAR }

static var all: Array = []
static var _by_id := {}


static func _ensure() -> void:
	if not all.is_empty():
		return
	Codex._ensure()
	var ri := {}
	for i in range(Codex.rarities.size()):
		ri[Codex.rarities[i]["id"]] = i
	var f := FileAccess.open("res://data/companions.csv", FileAccess.READ)
	var head := f.get_csv_line()
	while not f.eof_reached():
		var r := f.get_csv_line()
		if r.size() < head.size() or r[0] == "":
			continue
		var c := {}
		for i in range(head.size()):
			c[head[i]] = r[i]
		c["rarity"] = int(ri[c["rarity"]])
		c["skill_type"] = int(c["skill_type"])
		c["passive_type"] = int(c["passive_type"])
		all.append(c)
		_by_id[c["id"]] = c


static func info(id: String) -> Dictionary:
	_ensure()
	return _by_id.get(id, {})


static func _g(p, id: String, i: int) -> int:
	return int(p.comp[id][i]) if p.comp.has(id) else 0


static func _s(p, id: String, i: int, v: int) -> void:
	p.comp[id][i] = v
	p._cp = -1.0


static func copies(p, id: String) -> int:
	return _g(p, id, N)


static func owned(p, id: String) -> bool:
	return copies(p, id) > 0


static func star(p, id: String) -> int:
	return _g(p, id, STAR)


static func lv(p, id: String) -> int:
	return _g(p, id, LV)


static func weapon(p, id: String) -> int:
	return _g(p, id, WPN)


static func acc(p, id: String) -> int:
	return _g(p, id, ACC)


static func shards(p, id: String) -> int:
	return maxi(0, copies(p, id) - 1 - _g(p, id, SPENT))


static func discovered(p) -> int:
	_ensure()
	return all.filter(func(c): return owned(p, c["id"])).size()


# ── 성장 ──
static func star_need(p, id: String) -> int:   # 다음 별에 드는 조각 — 도감과 같은 구간제 곡선 (Codex.shard_need)
	# Removed: return star(p, id) + 1
	return Codex.shard_need(star(p, id), info(id)["rarity"])   # Modified: 구간제


static func star_up(p, id: String) -> bool:
	if not owned(p, id) or shards(p, id) < star_need(p, id):
		return false
	_s(p, id, SPENT, _g(p, id, SPENT) + star_need(p, id))
	_s(p, id, STAR, star(p, id) + 1)
	Tutorial.count(p, "grow")   # Added: C-20
	return true


static func lv_cost(p, id: String) -> float:   # 골드 — 지금 스테이지 수입에 맞춤 (Training.income)
	return Training.income(maxi(p.best, 1)) * 15.0 * pow(1.07, lv(p, id))


static func lv_up(p, id: String) -> bool:
	if not owned(p, id) or p.gold < lv_cost(p, id):
		return false
	p.gold -= lv_cost(p, id)
	_s(p, id, LV, lv(p, id) + 1)
	Tutorial.count(p, "grow")   # Added: C-20
	return true


static func gear_cost(p, id: String, slot: int) -> float:   # 영혼석 (mats[2]) — slot 0 무기 / 1 장신구
	return 5.0 * (info(id)["rarity"] + 1) * ((weapon(p, id) if slot == 0 else acc(p, id)) + 1)


static func gear_up(p, id: String, slot: int) -> bool:
	if not owned(p, id) or float(p.mats[SYS]) < gear_cost(p, id, slot):
		return false
	p.mats[SYS] = float(p.mats[SYS]) - gear_cost(p, id, slot)
	_s(p, id, WPN if slot == 0 else ACC, (weapon(p, id) if slot == 0 else acc(p, id)) + 1)
	return true


static func costume_cost(id: String) -> float:
	return COSTUME_GEMS * (info(id)["rarity"] + 1)


static func has_costume(p, id: String) -> bool:
	return _g(p, id, COS) == 1


static func wearing(p, id: String) -> bool:
	return has_costume(p, id) and _g(p, id, WEAR) == 1


static func buy_costume(p, id: String) -> bool:
	if not owned(p, id) or has_costume(p, id) or p.gems < costume_cost(id):
		return false
	p.gems -= costume_cost(id)
	_s(p, id, COS, 1)
	_s(p, id, WEAR, 1)
	return true


static func toggle_wear(p, id: String) -> void:
	if has_costume(p, id):
		_s(p, id, WEAR, 0 if wearing(p, id) else 1)


# ── 효과 ──
static func passive(p, id: String, at_star := -1, at_lv := -1) -> float:
	var c := info(id)
	return PASSIVE_BASE[c["rarity"]] * (1.0 + STAR_STEP * (star(p, id) if at_star < 0 else at_star)) * (1.0 + LV_STEP * (lv(p, id) if at_lv < 0 else at_lv)) \
		* (1.0 + WEAPON_STEP * weapon(p, id)) * (COSTUME_MULT if has_costume(p, id) else 1.0)


static func skill_value(p, id: String) -> float:
	return 2.0 * PASSIVE_BASE[info(id)["rarity"]] * (1.0 + STAR_STEP * star(p, id)) * (1.0 + ACC_STEP * acc(p, id))


static func skill_cd(id: String) -> float:
	return 40.0 - 3.0 * info(id)["rarity"]


static func party(p) -> Array:
	return p.comp_party.filter(func(id): return owned(p, id))


static func toggle(p, id: String) -> bool:
	if p.comp_party.has(id):
		p.comp_party.erase(id)
	elif owned(p, id) and party(p).size() < SLOTS:
		p.comp_party = party(p)
		p.comp_party.append(id)
	else:
		return false
	p._cp = -1.0
	return true


static func score(p, id: String) -> float:   # 자동 편성 기준: 전투력 패시브 우선
	return passive(p, id) * (2.0 if info(id)["passive_type"] == 0 else 1.0) + skill_value(p, id) * 0.3


static func auto_form(p) -> void:
	_ensure()
	var c: Array = all.filter(func(x): return owned(p, x["id"]))
	c.sort_custom(func(a, b): return score(p, a["id"]) > score(p, b["id"]))
	var t: Array = []
	var used := {}
	for x in c:   # 서로 다른 직업 먼저 (시너지)
		if t.size() < SLOTS and not used.has(x["class"]):
			t.append(x["id"])
			used[x["class"]] = true
	for x in c:
		if t.size() < SLOTS and not t.has(x["id"]):
			t.append(x["id"])
	p.comp_party = t
	p._cp = -1.0


static func synergy(p) -> bool:
	var cls := {}
	for id in party(p):
		cls[info(id)["class"]] = true
	return cls.size() >= SLOTS


static var sim_off := false   # Added: 밸런스 원인 분리 실험용 (tests/alpha_playthrough.gd "nocomp") — 게임에서는 늘 false


static func _off(p) -> bool:   # 치트(봇) 경로·홀로 시련은 동료 효과 없음
	return p.batch_cheat or p.trial == "solo" or sim_off   # Modified: 실험 스위치


static func passive_mult(p, t: int) -> float:
	if _off(p):
		return 1.0
	var m := 1.0
	for id in party(p):
		if info(id)["passive_type"] == t:
			m *= 1.0 + passive(p, id)
	return m


static func cp_mult(p) -> float:
	if _off(p):
		return 1.0
	return passive_mult(p, 0) * (1.0 + OWN_PCT * discovered(p)) * (1.0 + SYNERGY_PCT if synergy(p) else 1.0)


# ── 스킬 자동 발동 (저장 안 함: p.comp_cd 남은 쿨타임, p.comp_buffs [[종류, 배율, 남은 초, 이름]]) ──
static func tick(p, dt: float) -> void:
	if _off(p):
		return
	for b in p.comp_buffs:
		b[2] -= dt
	p.comp_buffs = p.comp_buffs.filter(func(b): return b[2] > 0.0)
	# Removed: 쿨타임이 끝나면 늘 자동 발동하던 옛 루프 (아래로 교체)
	#for id in party(p):
	#	var cd: float = float(p.comp_cd.get(id, 3.0)) - dt
	#	if cd <= 0.0:
	#		cd = skill_cd(id)
	#		var c := info(id)
	#		p.comp_buffs.append([c["skill_type"], 1.0 + skill_value(p, id), SKILL_DUR, "%s · %s" % [c["name"], c["skill"]]])
	#		p.comp_casts.append(p.comp_buffs[-1][3])
	#	p.comp_cd[id] = cd
	for id in party(p):   # Modified: 동료 스킬도 용사 스킬처럼 AUTO 면 자동, 아니면 전투 화면 버튼으로 직접 발동
		p.comp_cd[id] = maxf(0.0, float(p.comp_cd.get(id, 3.0)) - dt)
		if p.skill_auto:
			cast(p, id)


static func cast(p, id: String) -> bool:   # Added: 동료 스킬 발동 (손으로·AUTO 공통)
	if _off(p) or not party(p).has(id) or float(p.comp_cd.get(id, 3.0)) > 0.0 or p.ended:
		return false
	var c := info(id)
	p.comp_cd[id] = skill_cd(id)
	p.comp_buffs.append([c["skill_type"], 1.0 + skill_value(p, id), SKILL_DUR, "%s · %s" % [c["name"], c["skill"]], id])   # 5번째 = 누가 쓴 버프인지 (버튼 "발동" 표시용)
	p.comp_casts.append(p.comp_buffs[-1][3])
	return true


static func active_left(p, id: String) -> float:   # Added: 그 동료 스킬 버프 남은 초 (0 = 꺼짐)
	var t := 0.0
	for b in p.comp_buffs:
		if b.size() > 4 and b[4] == id:
			t = maxf(t, b[2])
	return t


static func skill_mult(p, t: int) -> float:
	var m := 1.0
	for b in p.comp_buffs:
		if b[0] == t:
			m *= b[1]
	return m


# ── 소환 → 동료 (Codex.sync 와 같은 방식, codex_conv[2] 공용) ──
static var last_gain := {}   # Added: 루프 7회차 — 마지막 sync 에서 동료별로 얻은 장수 (소환 결과 창용)


static func sync(p) -> Array:
	_ensure()
	last_gain = {}
	var fresh: Array = []
	for k in range(Formulas.GRADE_COUNT):
		var d: int = int(p.holdings[SYS][k]) - int(p.codex_conv[SYS][k])
		if d <= 0:
			continue
		p.codex_conv[SYS][k] = int(p.holdings[SYS][k])
		var r := Codex.rarity_of_grade(k)
		var pool: Array = all.filter(func(c): return c["rarity"] == r)
		if pool.is_empty():
			continue
		var add := {}
		if d > 200:   # ponytail: 대량은 고르게 나누고 나머지만 무작위
			for c in pool:
				add[c["id"]] = d / pool.size()
			d %= pool.size()
		for _i in range(d):
			var id: String = pool[p._rng.randi() % pool.size()]["id"]
			add[id] = int(add.get(id, 0)) + 1
		for id in add:
			if not p.comp.has(id):
				p.comp[id] = [0, 0, 0, 0, 0, 0, 0, 0]
				fresh.append(id)
			p.comp[id][N] = int(p.comp[id][N]) + int(add[id])
			last_gain[id] = int(add[id])
	if not fresh.is_empty():
		p._cp = -1.0
		if party(p).size() < SLOTS:   # 빈 칸이 있으면 바로 편성 (처음 뽑은 동료가 곧바로 싸움)
			auto_form(p)
	return fresh


# ── 그림 ──
static func _art(p, id: String, pre: String) -> String:   # Added: 그래픽 개편 — 새 그림 경로 (없으면 "")
	var a := "res://assets/art/%scomp_%s%s.png" % [pre, id, "_cos" if wearing(p, id) else ""]
	return a if ResourceLoader.exists(a) else ""


static func face(p, id: String) -> String:   # Added: 초상화
	var a := _art(p, id, "face_")
	return a if a != "" else sprite(p, id)


static func illust(p, id: String) -> String:
	if _art(p, id, "") != "":   # Added: 그래픽 개편
		return _art(p, id, "")
	return "res://assets/comp/%s%s.png" % [id, "_cos" if wearing(p, id) else ""]


static func sprite(p, id: String) -> String:
	if _art(p, id, "") != "":   # Added: 그래픽 개편 — 전투에서도 같은 그림
		return _art(p, id, "")
	return "res://assets/comp/%s%s_px.png" % [id, "_cos" if wearing(p, id) else ""]


static func color(id: String) -> Color:
	return Codex.rarities[info(id)["rarity"]]["color"]


static func rarity_name(id: String) -> String:
	return Codex.rarities[info(id)["rarity"]]["name"]


static func describe(p, id: String) -> String:
	var c := info(id)
	if not owned(p, id):
		# Removed: return "???  [%s · %s]\n아직 만나지 못함 — 동료 소환에서 얻을 수 있음" % [rarity_name(id), c["class"]]
		# Removed: return "%s  [%s · %s]\n아직 만나지 못한 동료입니다.\n\n합류하면\n패시브: 파티 %s +%.1f%%\n스킬 [%s]: %d초마다 %d초간 %s +%.0f%%\n\n%s" % [c["name"], rarity_name(id), c["class"],   # Modified: C-17 — 능력 미리보기
		return "%s  [%s · %s]\n패시브: 파티 %s +%.1f%%\n스킬 [%s]: %d초마다 %d초간 %s +%.0f%%" % [c["name"], rarity_name(id), c["class"],   # Modified: C-17 — 능력 미리보기   # Modified: C-24 — 글 줄임
			PASSIVE_NAMES[c["passive_type"]], passive(p, id) * 100.0, c["skill"], int(skill_cd(id)), int(SKILL_DUR), SKILL_NAMES[c["skill_type"]], skill_value(p, id) * 100.0,
			# Removed: "동료 소환에서 만날 수 있습니다." if Codex.rarity_open(p, c["rarity"]) else "이 등급은 더 높은 월드에 가면 소환에 나옵니다."]
			]   # Modified: C-24 — 글 줄임
	return "%s  [%s · %s]  %s · Lv %d\n패시브: 파티 %s +%.1f%%\n스킬 [%s]: %d초마다 %d초간 %s +%.0f%%\n전용 무기 %s +%d · 전용 장신구 %s +%d%s\n조각 %s / %s" % [
		c["name"], rarity_name(id), c["class"], Codex.star_text(star(p, id)), lv(p, id),   # Modified: 색 별
		PASSIVE_NAMES[c["passive_type"]], passive(p, id) * 100.0,
		c["skill"], int(skill_cd(id)), int(SKILL_DUR), SKILL_NAMES[c["skill_type"]], skill_value(p, id) * 100.0,
		c["weapon"], weapon(p, id), c["acc"], acc(p, id), ("\n코스튬: %s%s" % [c["costume"], " (착용 중)" if wearing(p, id) else ""]) if has_costume(p, id) else "",
		NumFmt.korean(float(shards(p, id))), NumFmt.korean(float(star_need(p, id)))]   # Modified: 큰 수 표시
