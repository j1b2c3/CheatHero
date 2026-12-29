# 게임 속 가짜 광고와 무료 보상. 규칙은 바로 주고, 5초 장면은 화면(game_ui.gd _ad)이 띄움. 광고 제거를 사면 장면 없이 받음
# 승급석·증표는 광고로 주지 않음(지키는 선).
class_name Ads
extends RefCounted

const DAILY_TOTAL := 19
const BUFF_SEC := 3600.0   # 한 번 보면 1시간
const SURFACES := {
	"gold": ["골드 버프 (1시간 x2, 최대 2시간 누적)", 4],
	"atk": ["공격력 버프 (1시간 x1.5, 최대 2시간 누적)", 3],
	"gem_box": ["다이아 상자 (다이아 100)", 5],
	"summon": ["광고 소환 (선택 시스템 10연)", 3],
	"attend": ["출석 보상 2배 (오늘 출석 전)", 1],   # 광고 보고 출석 2배 (상용 공통)
	"dungeon": ["던전 추가 소탕 (오늘 횟수를 다 쓴 던전 1회)", 2],   # 광고 보고 던전 1회 더 (상용 공통)
	"exp": ["원정 즉시 완료 (파견 중인 팀 1개)", 1],   # 광고 보고 원정 즉시 완료
}


static func used(p, key: String) -> int:
	return int(p.daily.get("ad_" + key, 0))


static func total_used(p) -> int:
	var n := 0
	for k in SURFACES:
		n += used(p, k)
	return n


static func left(p, key: String) -> int:
	if key == "attend" and not Daily.attend_ready(p):   # 오늘 출석을 이미 받았으면 0 (반복 호출이 멈추도록)
		return 0
	if key == "dungeon" and Dungeons.ad_target(p, 0) < 0:   # 횟수를 다 쓴 던전이 없으면 0
		return 0
	if key == "exp" and p.exp_teams.is_empty():   # 파견 중인 팀이 없으면 0
		return 0
	return mini(int(SURFACES[key][1]) - used(p, key), DAILY_TOTAL - total_used(p))


static func skip(p) -> bool:   # 광고 제거를 샀는지 (단추에서 "광고"를 뺌)
	return p.owned.get("ad_remove", false)


static func full(p, key: String) -> bool:   # 30분을 더 쌓을 자리가 없음
	return (key == "gold" and p.ad_gold_left > 7200.0 - BUFF_SEC) or (key == "atk" and (p.ad_atk_left > 7200.0 - BUFF_SEC or skip(p)))


static var last_pull := {}   # 방금 광고 소환한 결과


static func gem_key(p) -> String:   # 다이아 광고 셋(100, 50, 50)을 한 칸으로: 많이 주는 것부터
	return "gem_box" if left(p, "gem_box") > 0 else ""


static func gem_left(p) -> int:
	return left(p, "gem_box")


# 광고를 보고 보상 받기. 시스템 소환은 s(0~4)가 필요. 성공하면 true
static func watch(p, key: String, s: int = 0) -> bool:
	if not SURFACES.has(key) or left(p, key) <= 0:
		return false
	var n := left(p, key) if skip(p) and key in ["gem_box", "summon"] else 1   # 광고 제거를 샀으면 남은 횟수를 한 번에
	if skip(p) and key == "gold":   # 골드 버프도 쌓을 수 있는 만큼 한 번에
		n = clampi(int((7200.0 - p.ad_gold_left) / BUFF_SEC), 1, left(p, key))
	p.daily["ad_" + key] = used(p, key) + n
	p.ads_watched += n
	match key:
		"gold":
			p.ad_gold_left = minf(p.ad_gold_left + BUFF_SEC * n, 7200.0)
		"atk":
			p.ad_atk_left = minf(p.ad_atk_left + BUFF_SEC, 7200.0)
		"gem_box":
			p.gems += 100.0 * n
		"dungeon":   # 횟수 1회 돌려준 뒤 바로 소탕
			var t := Dungeons.ad_target(p, s)
			p.dg_runs[t] = int(p.dg_runs[t]) - 1
			Dungeons.run(p, t)
		"exp":   # 파견 중인 팀 즉시 귀환 (보상은 정상 완료와 같음)
			Unlocks._collect(p, Unlocks.ad_finish_target(p, s))
		"attend":   # 오늘 출석 보상을 두 번 (claim_attend 와 같은 환산)
			var r: Array = Daily.attend_reward(p)
			Daily.claim_attend(p)
			Passes._give(p, r)
		"summon":
			last_pull = p.summon(s, 10 * n, "free")
	return true


const SYS_OPEN := {3: 150, 4: 250}   # 펫, 유물: 메뉴와 소환이 함께 열리는 최고 기록. 첫날 막히는 보스마다 새 종류가 하나씩


static func sys_open(p, s: int) -> bool:
	return p.best >= SYS_OPEN.get(s, 0) or p.ended


static func free_pull_ready(p, s: int) -> bool:
	return PlayerGame.SYS.has(s) and sys_open(p, s) and int(p.daily.get("free1_%d" % s, 0)) == 0


# 시스템별 하루 1회 무료 1연 (10연이 아니라 1회 소환)
static func free_pull(p, s: int) -> Dictionary:   # 소환 결과 (실패하면 빈 값)
	if not free_pull_ready(p, s):
		return {}
	p.daily["free1_%d" % s] = 1
	return p.summon(s, 1, "free")
