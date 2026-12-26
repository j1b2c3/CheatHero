# Added: 가짜 광고·무료 보상 (27 문서 1~3장). 하루 광고 60회 상한(광고 제거 상품이면 즉시 받기, 상한 동일). 5초 연출은 UI 쪽(차기), 로직은 즉시.
# 구현 지면: 골드 버프(16)·공격력 버프(8)·다이아 상자(3)·광고 소환(5, 시스템별 10연)·광고 상점(5)·광고 상자(12, 타이머 없이 횟수만)·무료 1연(시스템별 하루 1회, 광고 아님).
# 한계(차기): 우편·쿠폰. 레이드 추가 입장은 다이아 유료 입장이 이미 있어 제외.   # Modified: 탑 추가 도전(tower)·원정 즉시 완료(exp) 구현
# 한계(차기): 콘텐츠(레이드·탑) 추가 입장, 원정 즉시 완료, 우편·쿠폰.   # Removed (위 줄로 교체 — 던전 추가 소탕 구현 시점의 목록)
# 한계(차기): 던전·콘텐츠 추가 입장, 원정 즉시 완료, 우편·쿠폰. 승급석·증표는 광고로 주지 않음(지키는 선).   # Removed (위 줄로 교체 — 출석 2배·접속 선물·오프라인 2배 구현 시점의 목록)
# 한계(차기): 오프라인·출석 2배, 던전·콘텐츠 추가 입장, 원정 즉시 완료, 접속 선물, 우편·쿠폰. 승급석·증표는 광고로 주지 않음(지키는 선).   # Removed
class_name Ads
extends RefCounted

# Removed: const DAILY_TOTAL := 60
const DAILY_TOTAL := 20   # Modified: P-3 — 무과금 다이아의 40%가 광고 60회에서 나오던 것 → 20회 (같은 장르의 하루 12~20회)
const BUFF_SEC := 3600.0   # Added: P-3 — 한 번 보면 1시간 (30분씩 24번 누르던 것)
const SURFACES := {
	# Removed: "gold": 16회 30분, "atk": 8회 30분, "gem_box": 3, "summon": 5, "shop": 다이아 50 5회, "box": 다이아 50 12회   (P-3)
	"gold": ["골드 버프 (1시간 x2, 최대 2시간 누적)", 4],
	"atk": ["공격력 버프 (1시간 x1.5, 최대 2시간 누적)", 3],
	"gem_box": ["다이아 상자 (다이아 100)", 5],
	"summon": ["광고 소환 (선택 시스템 10연)", 3],
	"attend": ["출석 보상 2배 (오늘 출석 전)", 1],   # Added: 광고 보고 출석 2배 (상용 공통)
	"dungeon": ["던전 추가 소탕 (오늘 횟수를 다 쓴 던전 1회)", 2],   # Added: 광고 보고 던전 1회 더 (상용 공통)
	"tower": ["무한의 탑 추가 도전 (오늘 횟수를 다 쓴 뒤)", 1],   # Added: 광고 보고 탑 1회 더
	"exp": ["원정 즉시 완료 (파견 중인 팀 1개)", 1],   # Added: 광고 보고 원정 즉시 완료
}


static func used(p, key: String) -> int:
	return int(p.daily.get("ad_" + key, 0))


static func total_used(p) -> int:
	var n := 0
	for k in SURFACES:
		n += used(p, k)
	return n


static func left(p, key: String) -> int:
	if key == "attend" and not Daily.attend_ready(p):   # Added: 오늘 출석을 이미 받았으면 0 (반복 호출이 멈추도록)
		return 0
	if key == "dungeon" and Dungeons.ad_target(p, 0) < 0:   # Added: 횟수를 다 쓴 던전이 없으면 0
		return 0
	if key == "exp" and p.exp_teams.is_empty():   # Added: 파견 중인 팀이 없으면 0
		return 0
	if key == "tower" and (Unlocks.tower_sections(p) == 0 or p.tower_runs < Unlocks.TOWER_RUNS):   # Added: 탑 횟수가 남았거나 미개방이면 0
		return 0
	return mini(int(SURFACES[key][1]) - used(p, key), DAILY_TOTAL - total_used(p))


static func skip(p) -> bool:   # Added: C-364 — 광고 제거를 샀는지 (단추에서 "광고"를 뺌)
	return p.owned.get("ad_remove", false)


static func full(p, key: String) -> bool:   # Added: C-339 — 30분을 더 쌓을 자리가 없음 (최대 2시간인데 더 봐도 횟수만 줄던 것)
	# Removed: return (key == "gold" and p.ad_gold_left > 5400.0) or (key == "atk" and p.ad_atk_left > 5400.0)
	return (key == "gold" and p.ad_gold_left > 7200.0 - BUFF_SEC) or (key == "atk" and (p.ad_atk_left > 7200.0 - BUFF_SEC or skip(p)))   # Modified: C-364 — 광고 제거를 사면 공격 버프는 늘 켜져 있음


static var last_pull := {}   # Added: C-75 — 방금 광고 소환한 결과


static func gem_key(p) -> String:   # Added: C-75 — 다이아 광고 셋(100, 50, 50)을 한 칸으로: 많이 주는 것부터
	# Removed: for k in ["gem_box", "shop", "box"]: ...
	return "gem_box" if left(p, "gem_box") > 0 else ""   # Modified: P-3


static func gem_left(p) -> int:
	return left(p, "gem_box")   # Modified: P-3


# 광고를 보고 보상 받기. 시스템 소환은 s(0~4)가 필요. 성공하면 true
static func watch(p, key: String, s: int = 0) -> bool:
	if not SURFACES.has(key) or left(p, key) <= 0:
		return false
	p.daily["ad_" + key] = used(p, key) + 1
	p.ads_watched += 1
	match key:
		"gold":
			p.ad_gold_left = minf(p.ad_gold_left + BUFF_SEC, 7200.0)
		"atk":
			p.ad_atk_left = minf(p.ad_atk_left + BUFF_SEC, 7200.0)
		"gem_box":
			p.gems += 100.0
		# Removed: "shop", "box": p.gems += 50.0
		"dungeon":   # Added: 횟수 1회 돌려준 뒤 바로 소탕
			var t := Dungeons.ad_target(p, s)
			p.dg_runs[t] = int(p.dg_runs[t]) - 1
			Dungeons.run(p, t)
		"exp":   # Added: 파견 중인 팀 즉시 귀환 (보상은 정상 완료와 같음)
			Unlocks._collect(p, Unlocks.ad_finish_target(p, s))
		"tower":   # Added: 오늘 탑 횟수 1회 돌려줌 (도전은 UI 가 바로 이어서)
			p.tower_runs -= 1
		"attend":   # Added: 오늘 출석 보상을 두 번 (소환권 1장 = 다이아 100, claim_attend 와 같은 환산)
			var r: Array = Daily.attend_reward(p)
			Daily.claim_attend(p)
			Passes._give(p, r)   # Modified: C-463 — 다이아만 넣던 것
		"summon":
			p.gems += 10.0 * PlayerGame.PULL_GEMS   # 10연 값을 채워 소환하면 다이아는 그대로, 소환만 공짜
			# Removed: p.summon(clampi(s, 0, Formulas.SYSTEM_COUNT - 1), 10)
			last_pull = p.summon(clampi(s, 0, Formulas.SYSTEM_COUNT - 1), 10)   # Modified: C-75 — 결과 창에 쓰려고
	return true


static func free_pull_ready(p, s: int) -> bool:
	return int(p.daily.get("free1_%d" % s, 0)) == 0


# 시스템별 하루 1회 무료 1연 (10연이 아니라 1회 소환)
static func free_pull(p, s: int) -> Dictionary:   # 소환 결과 (실패하면 빈 값)
	if s < 0 or s >= Formulas.SYSTEM_COUNT or not free_pull_ready(p, s):
		return {}
	p.daily["free1_%d" % s] = 1
	p.gems += PlayerGame.PULL_GEMS
	return p.summon(s, 1)
