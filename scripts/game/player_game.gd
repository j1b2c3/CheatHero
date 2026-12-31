# 플레이어가 직접 플레이하는 게임 규칙 (UI 없음). 수직 슬라이스 1차: 전투·소환·골드 능력치·승급·상점·치트·환생.
#        규칙 원본: 03 전투, 04 전투력, 09 성장, 10 소환, 11 상점, 14 치트·환생 문서. 수치 상수는 Formulas / CheatModel 과 공유.
#        한계(차기): V₩·다이아는 double (1e20 잔액에서 소액 차감이 안 되는 문제는 큰 수 타입으로 교체 예정, 19 문서 4장).
class_name PlayerGame
extends RefCounted

const SYSTEM_NAMES := ["장비", "", "영웅", "펫", "유물"]
const SYS := [0, 2, 3, 4]   # 쓰는 종류. 1 은 없앤 모험단 스킬 자리 (옛 저장과 시뮬레이션 대조 때문에 번호를 당기지 않음)
const TK_NAMES := ["장비 의뢰서", "", "동료 모집권", "펫 소환권", "유물 소환권"]   # 소환 티켓. 한 장이 그 종류 소환 1회 (그림 tk_0~4)
const GRADE_NAMES := ["일반", "고급", "희귀", "영웅", "전설", "SSR", "UR", "UR+", "LR", "LR+", "MR", "MR+", "EX", "EX+", "EX++"]   # 월드가 열릴 때마다 한 단계 높은 신규 등급(UR, UR+...)이 소환 풀에 추가됨
const STAT_NAMES := ["공격력", "체력", "치명 확률", "치명 피해"]
const BASE_CP := 6.9
const PULL_GEMS := 100
const GOLD_COST_BASE := 100.0
const GOLD_COST_R := 1.02
const CRIT_CAP := 300
const CRITDMG_CAP := 150
const GOLD_BOX_WON := 1100.0
const STONE_TICKET_WON := 1100.0   # 승급석 패키지와 같은 값
const TICKETS_PER_DAY := 2
const START_GEMS := 37000.0   # 신규 1일차 소환권(시스템당 100회) + 튜토리얼 보상 (시뮬레이션 F2P_PULLS_FIRST15 = 120회)
const ONE_TIME := ["speed2x", "ad_remove"]

var won := 0.0
var gems := START_GEMS
var gold := 0.0
var stones := 0
var holdings: Array = []     # [시스템 5][등급 15] 장수
var stats: Array = [0, 0, 0, 0]
var tier := 0
var marks := 0
var g := 1
var best := 0                # 지금까지 처치한 최고 스테이지 (전역)
var max_g := 1               # 도달한 최고 스테이지 (소환 풀 월드 기준)
var record_start := 0        # 이번 회차를 시작할 때의 최고 기록. 이것을 넘겨야 환생 가능
var day := 1
var loops := 0
var dungeon_runs := 0
var ticket_runs := 0
var gold_box_stock := 1
var owned := {"speed2x": false, "ad_remove": false}
var auto_tickets := false
#    # 하루 종료 때 승급 던전 입장권 자동 구매 (14 문서 2.3 자동 구매 목록 기본값)
var charged_total := 0.0     # 치트로 충전한 V₩
var spent_total := 0.0       # 상점에서 쓴 V₩
var paid_total := 0.0   # 결제창에서 실제로 낸 금액 (재설계: 0원 결제라 보통 0)
var limits := {}   # 한정 패키지 id → [닫히는 시각, 대상, 몇 번째]
var pity := {}   # 짧은 천장에 쌓인 횟수 "종류_번째" → 횟수
var pkg_buys := {}   # 패키지 구매 기록 id → [기간 키, 횟수] (Packages)
var days_skipped := 0
var blocked := false
var ended := false
var products := {}           # id → {name, price, diamonds}

# 환생 특성 트리 (21 문서 3장, 30 문서 8.3). 포인트는 환생할 때 새로 넘긴 스테이지만큼
const TRAITS := {
	"batch": {"name": "일괄 처리", "cost": 1, "req": [], "desc": "환생 때 강화"},
	"start1": {"name": "출발 지점 I", "cost": 2, "req": [], "desc": "기록 25%부터"},
	"auto": {"name": "자동 환생", "cost": 3, "req": ["batch"], "desc": "환생·승급 자동"},
	"start2": {"name": "출발 지점 II", "cost": 4, "req": ["start1"], "desc": "기록 50%부터"},
}
const TRAIT_ORDER := ["batch", "start1", "auto", "start2"]
const REPEAT_STEP := 5   # 특성 강화 5번마다 한 단계. 셋 가운데 하나를 골라 올림
const STEP_PCT := [0.05, 0.05, 0.05]   # 한 단계에 오르는 비율 (보스 피해, 던전 보상, 방치 보상)
const STEP_RESET := 300.0   # 고른 것을 되돌리는 다이아 (영웅 초기화와 같음)
const REPEAT_MULT := 1.05   # 특성을 다 배운 뒤 1포인트마다 전투력 배수 (끝없음)
var traits := {}                 # 구매한 노드 id → true
var step_pick: Array = [0, 0, 0]   # 고른 단계 수 (STEP_PCT 순서)
var repeat_count := 0            # 전투력 특성을 올린 횟수 (한도 없음)
var trait_points_earned := 0
var respec_free := false         # 새 월드 진입 시 무료 재배치
var batch_on := false   # 환생·새 월드의 일괄 처리가 다이아와 선택권까지 써서 소환 (켠 사람만)
var rebirth_news := 0   # 저절로 환생해 얻은 증표 알림 (저장 안 함)
var promo_news := 0   # 저절로 승급한 단 수 (화면에 알리고 끔, 저장 안 함)
var batch_heroes := 0   # 그때 합류한 새 영웅
var batch_news := 0   # 저절로 소환한 횟수 알림 (저장 안 함)
var auto_on := true
var spend_first := false   # 방치 골드를 받은 뒤 첫 자동 환생 전 (저장 안 함)
var auto_hold := false   # 창을 보는 동안 자동 승급·환생을 미룸 (화면이 정함, 저장 안 함)
const AUTO_MARKS := 25   # 한도까지 이보다 적게 남았으면 저절로 환생하지 않고 다음 승급까지 모아 받음
var auto_ratio := 4.0            # 자동 환생 기준 압도 비율
var auto_cheat_days := true      # 승급석이 모자라면 필요한 만큼 하루 종료 (치트를 쓴 적이 있을 때만)
var batch_cheat := false         # 일괄 처리가 치트(충전·구매·골드 상자)까지 수행

# 돌발 이벤트 (24 문서). 조작 미니게임은 차기이고 지금은 [처리] 한 번 클릭 = 성공
const EVENTS := {
	"goblin": {"name": "보물 고블린", "gems": 100.0, "box": 0, "buff": "cp"},
	"intruder": {"name": "보스 난입", "gems": 200.0, "box": 0, "buff": "cp"},
	"rift": {"name": "결계 균열", "gems": 0.0, "box": 0, "buff": "dash"},
	"merchant": {"name": "떠돌이 상인", "gems": 100.0, "box": 0, "buff": "dash"},
	"fairy": {"name": "상점 요정의 부탁", "gems": 100.0, "box": 0, "buff": "cp"},
}
const WALL_EVENTS := 3   # 막혀 있을 때 하루에 나오는 수 (일일 2회, 주간 20회를 채울 만큼)
var event := {}                   # 지금 떠 있는 이벤트 {id, left}
var buff_cp_left := 0.0
var ad_gold_left := 0.0   # 광고 골드 버프 남은 시간 (초) / 저장함
var ad_atk_left := 0.0   # 광고 공격력 버프 남은 시간 (초) / 저장함
var buff_dash_left := 0.0
var ev_shown := 0
var ev_done := 0
var ev_by_type := {}              # id → 처리 수
var ev_shown_by_type := {}
# 엔딩 리포트용 집계 (16 문서 3장)
var play_sec := 0.0
var nick := "후원자"   # 닉네임 (프로필·전투 이름표, 최대 8자)
var hero_exp := 0.0   # 용사 경험치 (스테이지 처치마다 쌓임, 표시용 — 전투력엔 영향 없음)
var total_pulls := 0.0
var first_cheat_sec := -1.0       # 치트를 처음 쓴 시점 (실제 시간, 초). -1 = 사용 안 함
var world_enter_sec := {}         # 월드 → 처음 들어간 시점
var loop_log: Array = []          # 회차별 [종료 시점 초, 도달 기록]
# 패스 상태 (passes.gd)
var season_idx := 0
var season_buys := {}   # 이번 시즌 교환소 구매 수
var season_banked := 0
var season_owned := 0            # 0 없음 / 1 일반 / 2 슈퍼
var season_claimed := {}
var growth_claimed := {}
var growth_bought := {}
var wopen_world := 1
var wopen_day := 1
var wopen_sdone := 1   # 7일 이벤트를 연 마지막 시즌 번호 (첫 시즌은 신규 이벤트가 대신함)
var wopen_season := 0   # 시즌 이벤트면 시즌 번호 (1부터), 월드 이벤트면 0
var wopen_claimed: Array = []
var rift := {}   # 균열 토벌 진행 (Rift.fresh)
var wprog := {}
var offline_msg := ""   # 자리 비운 동안 요약 (저장 안 함)
var offline_span := [0.0, 0.0]   # [방치 인정 시간, 방치 한도] 초 (저장 안 함)
var offline_gold := 0.0   # 자리 비운 동안 받은 골드 (2배 받기용, 저장 안 함)
const OFFLINE_GEMS_H := 50.0   # 방치 시간당 다이아
var offline_gems := 0.0   # 접속 보상 창 표시용 (저장 안 함)
const OFFLINE_MAX_SEC := 12.0 * 3600.0   # 오프라인 보상 최대 12시간 (13 문서 9장)
const OFFLINE_MIN_SEC := 60.0
var ads_watched := 0   # 본 가짜 광고 수 (ads.gd, 엔딩 리포트 건너뛴 광고 계산 차기)
var pig := 0.0   # 저금통에 쌓인 다이아 (packages.gd PIG_*)
var mileage := 0   # 소환 마일리지 (10 문서 4장): 소환 1회당 1, 1,000마다 등급 선택권 1장
var tickets_used := 0
var pull_log: Array = [[], [], [], [], []]   # 소환 기록: 종류마다 최근 PULL_LOG 번 [날, 횟수, [[아이템, 등급, 장수], …]]
var pay_mon: Array = []   # 월간 누적 결제 [기간, 시작 때 누적, 받은 칸 수]
var tk := [0, 0, 0, 0, 0]   # 소환 티켓 (TK_NAMES)
var bonus_tickets := 0   # 마일리지 외 등급 선택권 (월드 오픈 1일차, 출석 28일차)
var hero_count := 0   # 받은 시즌 이벤트 영웅 수 (수확형, passes.gd)
var hero_season := -1
var season_msg := ""   # 새로 시작한 시즌·이벤트 알림 (저장 안 함, 화면이 띄우고 비움)
var enh: Array = [[0, 0, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0]]   # 강화 단계 [시스템][레벨·각성·초월] (enhance.gd)
var frag: Array = [0.0, 0.0, 0.0, 0.0, 0.0]   # 시스템별 조각
var mats: Array = [0.0, 0.0, 0.0, 0.0, 0.0]   # 시스템별 희귀 재화 (단조석·비전서·영혼석·펫 먹이·보석)
var train: Array = [0, 0, 0, 0, 0, 0, 0, 0]   # 훈련소 단계 (training.gd)
var _tap_ms := 0


# 탭 공격 — 전투 화면을 누르면 0.15초 앞당김 (0.1초에 한 번까지). 막혀 있으면 반복 사냥 골드로 감
func tap() -> bool:
	var now := Time.get_ticks_msec()
	if now - _tap_ms < 100:
		return false
	_tap_ms = now
	_carry += 0.15
	return true
var dg_lv: Array = [0, 0, 0, 0, 0, 0, 0]   # 던전마다 깬 레벨
var dg_runs: Array = [0, 0, 0, 0, 0, 0, 0]   # 재화 던전 오늘 소탕 수 (dungeons.gd)
var wish: Array = [0, 0, 0, 0, 0]   # 소원 목록 — 시스템별로 고른 등급 (풀 최고 등급 아래 0~2칸)
var wish_hero: Array = []   # 찜한 영웅과 유물, 등급마다 하나씩 (Companions.wished)
var wish_gauge: Array = [0, 0, 0, 0, 0]   # 소원 게이지 (소환 횟수)
var wish_day: Array = [-1, -1, -1, -1, -1]   # 소원 확정을 마지막으로 받은 일차
var sumlv: Array = [0, 0, 0, 0, 0]   # 소환 레벨
var sum_exp: Array = [0.0, 0.0, 0.0, 0.0, 0.0]   # 지금 소환 레벨에서 한 소환 횟수 (시스템별)
var dg_stat := 0   # 스탯 던전 누적 (영구 전투력)
var runes := 0.0   # 룬 (옵션 재설정·전용 장비 재료, options.gd)
var item_lv := {}
var item_extra := {}   # 선택권·랜덤권으로 받은 종류별 추가 보유 "s_k_v" → 장수
var item_tickets := []   # 안 쓴 종류 선택권·랜덤권 [시스템, 등급, 선택권인지] / 개별 아이템 강화 레벨
var codex_claimed := []   # 받은 도감 달성 보상 단계 (items.gd)
var codex := {}   # 장비·유물 도감 {id: [장수, 강화, 쓴 조각]} (codex.gd)
var comp := {}   # 영웅 (companions.gd) id → [장수, 쓴 조각, 별, 레벨, 무기, 장신구, 코스튬, 착용]
var comp_shard := {}   # 아직 없는 영웅의 조각 {id: 개수}
var comp_sure := {}   # 다음 Companions.sync 에서 완성된 영웅으로 나올 수 {등급: 수} (저장 안 함)
var comp_party: Array = []   # 영웅 편성 id (칸 수는 Companions.slots)
var books: Array = [0.0, 0.0, 0.0, 0.0]   # 역할 훈련서 (Companions.ROLES 순서)
var hero_floor := 0   # 영웅의 탑 층
var hero_teams := {}   # 직접 고른 편성 {"tower": [id…], "raid": [id…]}, 없으면 자동
var bonds := {}   # 켠 인연 {이름: 단계}
var comp_gap := 0.0   # 다음 영웅 스킬까지 (저장 안 함)
var comp_cd := {}   # 영웅 스킬 남은 쿨타임 (저장 안 함)
var comp_buffs: Array = []   # 켜진 영웅 스킬 버프 (저장 안 함)
var comp_casts: Array = []   # 화면 알림용 발동 기록 [영웅, 터진 특성] (UI 가 비움, 저장 안 함)
var mon_kills: Array = range(Formulas.TOTAL / Formulas.STAGES * 4).map(func(_i): return 0)   # 몬스터 도감 처치 수 (codex.gd)
var codex_conv: Array = []   # 도감으로 바꾼 holdings 장수 [시스템][등급]
var formation := {}
var opts: Array = [[[], [], []], [[], [], []], [[], [], []], [[], [], []], [[], [], []]]   # 시스템별 옵션 3칸 [종류, 등급]
var opt_locks: Array = [[false, false, false], [false, false, false], [false, false, false], [false, false, false], [false, false, false]]
var opt_pity: Array = [[0, 0, 0], [0, 0, 0], [0, 0, 0], [0, 0, 0], [0, 0, 0]]   # 칸마다 등급업에 실패한 횟수
var shop_seen: Dictionary = {}   # 상점 탭 → 본 상품 (빨간 점은 새 상품에만)
var race_claimed: Array = []   # 이번 주 받은 처치 레이스 구간

var cp_best := 0.0           # 역대 최고 전투력 (치트 리그 봇 기준)

# VIP 등급 (11 문서 2.6) — 누적 결제(쓴 V₩) 기준. 문서는 VIP 1(1만)·5(100만)·10(1억)·15(100억)만 정의, 사이 등급은 로그 보간 (근사)
var demon_bought := false   # 마왕의 상점 패키지 (V₩99,000, 효과 없음, 10월드 한정 1회)
const DEMON_WON := 99000.0
const VIP_PERKS := {1: ["idle", 1], 2: ["gold", 0.2], 3: ["summon", 0.01], 4: ["gold", 0.2], 5: ["hunt", 1], 6: ["summon", 0.01], 7: ["dungeon", 1], 8: ["gold", 0.3],
	9: ["summon", 0.01], 10: ["idle", 5], 11: ["gold", 0.3], 12: ["summon", 0.02], 13: ["dungeon", 1], 14: ["gold", 0.5], 15: ["hunt", 1]}
const VIP_TEXT := {"idle": "방치\n+%d시간", "gold": "골드\n+%d%%", "summon": "추가 소환\n+%d%%", "hunt": "무료 빠른\n사냥 +%d", "dungeon": "던전마다\n+%d회"}
const VIP_GIFT := [500, 1000, 2000, 4000, 7000, 10000, 15000, 20000, 30000, 50000, 70000, 100000, 150000, 200000, 300000]
var vip_gift := 0   # 선물을 받은 단계


# VIP 1~15 에 필요한 정가 합계 (만 원). 100억 원이던 VIP 15 → 3,000만 원
const VIP_WON := [1, 3, 6, 12, 20, 35, 60, 100, 180, 300, 500, 800, 1200, 2000, 3000]


static func vip_threshold(n: int) -> float:
	return VIP_WON[clampi(n, 1, 15) - 1] * 1e4


func vip_level() -> int:
	var lv := 0
	while lv < 15 and spent_total >= vip_threshold(lv + 1):
		lv += 1
	return lv


func vip_sum(kind: String) -> float:   # 지금 단계까지 쌓인 그 종류의 혜택
	var out := 0.0
	for n in range(1, vip_level() + 1):
		if VIP_PERKS[n][0] == kind:
			out += VIP_PERKS[n][1]
	return out


static func vip_text(n: int) -> String:
	var k: Array = VIP_PERKS[n]
	return VIP_TEXT[k[0]] % roundi(k[1] * (100.0 if k[1] < 1 else 1.0))


func vip_claim() -> float:   # 안 받은 단계의 선물을 모두 받음
	var got := 0.0
	while vip_gift < vip_level():
		vip_gift += 1
		got += VIP_GIFT[vip_gift - 1]
	gems += got
	return got


func buy_demon() -> bool:
	if demon_bought or max_g <= 9 * Formulas.STAGES or won < DEMON_WON:
		return false
	won -= DEMON_WON
	spent_total += DEMON_WON
	demon_bought = true
	say("demon_shop")
	return true


# 가짜 서버 공지 (ticker.gd). 최근 5줄만 보관, 저장 안 함
var ticker_log: Array = []
var _said := {}              # 한 번만 말하는 조건


func say(cond: String, once := false) -> void:
	if once and _said.has(cond):
		return
	var t := Ticker.pick(cond, _rng)
	if t == "":
		return
	_said[cond] = true
	ticker_log.append(t)
	if ticker_log.size() > 5:
		ticker_log.pop_front()


# 상점 상태
var shop_bought := {}

# 업적 상태 (achievements.gd)
var title := ""   # 고른 칭호 (업적 이름, "" 는 가장 높은 것, "-" 는 숨김)
var ach_done := {}
var ach_due: Array = []   # 달성하고 아직 안 받은 업적
var ms_paid := {}
var last_ach: Array = []   # 최근 달성 업적 이름 (저장 안 함)
var _ach_t := 0.0

# 출석·일일 미션 상태 (13 문서, 규칙은 daily.gd)
var weekly := {}
var weekly_chests: Array = []
var daily := {"login": 1}
var daily_chests: Array = []
var attend_count := 0
var boss_auto := true   # G-3 — 장르 공통 [자동 도전]. 끄면 보스에 진 뒤 [보스 도전]을 누를 때까지 반복 사냥 (봇·새 게임은 켜짐)
var farming := false   # G-3 — 보스에 져서 반복 사냥 중 (저장 안 함)
var boss_g := -1   # 지금 싸우는 보스 (아래 넷은 저장 안 함)
var boss_dmg := 0.0      # 이번 도전에서 깎은 비율
var boss_last := [0, 0.0]   # 마지막으로 진 보스 [스테이지, 남은 체력 비율] (강해지는 방법 창)
var boss_t := 0.0        # 이번 도전에서 지난 전투 시간
var boss_plus := 0.0     # 이번 도전에서 영웅 스킬이 늘린 제한 시간
var boss_gem := 0.0   # 방금 쓰러뜨린 보스의 첫 승리 다이아 (화면 표시용, 이미 이겼던 보스는 0)
var boss_fails := 0      # 시간 초과 횟수 (화면의 실패 연출용)
var skill_auto := true   # 영웅 스킬 직접 사용 — 방치형 공통으로 새 게임은 켜진 채 시작
var speed_on := true   # 2배속(구매 시) 켜짐 여부
var stat_auto := false   # 능력치 자동 강화 (장르 공통 "자동 성장" 토글)
var _stat_auto_t := 0.0
var unlock_got := 0   # 개방 보상을 받은 수 (tutorial.gd)
var quest_idx := 0   # 가이드 퀘스트 번호 (tutorial.gd)
var quest_got := 0   # 지금 퀘스트를 받은 뒤 한 횟수 (돌파 퀘스트는 받은 때의 최고 기록)
var attend_day := 0

# 해금 콘텐츠 상태 (26 문서, 규칙은 unlocks.gd)
var raid_runs := 0
var raid_best: Array = [0, 0, 0]  # 보스별 최고 단계
var raid_weak: Array = []   # [보스, 약점 역할마다의 최고 단계 넷]. 첫 돌파 보상은 이것으로 셈
var pet_pick := ""   # 직접 고른 함께 다니는 펫 (빈 글 = 가장 좋은 펫)
var raid_peak: Array = [0, 0]   # [보스, 도달한 최고 단계] (아직 안 깼어도 내려가지 않게)
var raid_total := 0
var tower_runs := 0
var tower_floor := 0
var tower_total := 0
var exp_teams := {}               # 팀 id → {hours, left, role, who}
var exp_roles := {"t1": 1, "t2": 0, "t3": 2}   # 영웅 팀 id → 보낼 역할
var exp_clock := 0.0              # 게임 시계 (시간). 실제 1초 = 게임 1분, 하루 종료 = 24시간
var mine_cycles := 0
var exp_total := 0
var idle_sec := 0.0
var idle_paid := 0.0   # 그중 다이아·재료를 이미 준 데까지
var idle_news := 0.0   # 방금 들어온 방치 다이아 (화면에 알리고 0 으로, 저장 안 함)
var exp_mats := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]   # 그 원정의 네 훈련서와 영혼석, 룬
var exp_news := 0.0   # 방금 끝난 원정의 다이아 (화면에 알리고 0 으로, 저장 안 함)

# 엔딩 연출 (16 문서 2장). 마왕전 피날레 → 컷신 → 리포트, 운영팀 메일 3통
const FINALE_LEFT := 10.0
const MAIL_ANSWERS := ["부자입니다", "치트입니다", "가상 화폐입니다"]
var finale_phase := 0             # 0 전 / 1~3 결제 공격 / 4 잔액 부족 / 5 끝
var finale_left := 0.0
var demon_paid := 0               # 놓쳐서 자동 결제된 수
var finale_cheated := false
var mails_seen := 0               # 도착한 운영팀 메일 수
var inbox: Array = []   # 우편함 (mailbox.gd) [[제목, 내용, 다이아, 골드]]
var subs := {}   # 월정액 남은 날 {상품 id: 일}
var inbox_world := 0   # 우편함 월드 도달 축하를 보낸 월드
var mail_choices: Array = []      # 고른 해명 (메일 순서대로)
var mail_blocked := false         # 3차 메일의 [차단] 시도 (효과 없음)
var cutscene_seen := false
var last_boss_line := ""          # 마지막으로 처음 처치한 구역·월드 보스의 대사 (저장 안 함)
var _idle_t := 0.0
var _ev_timer := 0.0
var _win_t := 0.0
var _win_stages := 0
var _active := false

var _batched_world := 0
var _carry := 0.0
var _farm := 0.0
var _cp := -1.0
var _codex_m := {}   # 도감 배율 {효과: 값} (_cp 를 다시 셀 때 비움)
var _rng := RandomNumberGenerator.new()


func _init(seed_value: int = 0) -> void:
	if seed_value != 0:
		_rng.seed = seed_value
	else:
		_rng.randomize()
	for _s in range(Formulas.SYSTEM_COUNT):
		var row: Array = []
		row.resize(Formulas.GRADE_COUNT)
		row.fill(0)
		holdings.append(row)
		codex_conv.append(row.duplicate())   # 도감 변환 기록
	Companions.give_hero(self)
	_load_products()


func _load_products() -> void:
	var f := FileAccess.open("res://data/products.csv", FileAccess.READ)
	if f == null:
		return
	f.get_csv_line()   # 머리글
	while not f.eof_reached():
		var r := f.get_csv_line()
		if r.size() >= 4 and r[0] != "":
			products[r[0].trim_prefix("\ufeff")] = {"id": r[0], "name": r[1], "price": float(r[2]), "diamonds": float(r[3])}


# ── 전투력 ──────────────────────────────────────────────────────
func pool_world() -> int:
	return Formulas.world_of(mini(max_g, Formulas.TOTAL))


static func _floor_log2(n: int) -> int:
	return int(floor(log(float(n)) / log(2.0) + 1e-12))


func system_mult(s: int) -> float:
	for k in range(Formulas.GRADE_COUNT - 1, -1, -1):
		var n: int = holdings[s][k]
		if n > 0:
			return pow(Formulas.GRADE_MULT, k) * Formulas.STAR_MULT[mini(4, _floor_log2(n))]
	return 1.0


func complete_mult(s: int) -> float:
	var c := 0
	for k in range(Formulas.GRADE_COUNT):
		if holdings[s][k] >= Formulas.STAR_COPIES[-1]:
			c += 1
	return pow(Formulas.COMPLETE_MULT, c)


# 능력치 강화 횟수 무제한 (사용자 요청 2026-12-20) — 비용이 지수로 늘어 그 스테이지의 골드 수입이 사실상 한도.
const STAT_UNLIMITED := 1 << 30


func level_cap(i: int) -> int:
	if batch_cheat:
		return old_cap(i)
	return STAT_UNLIMITED


# 다중 치명타 (사용자 요청 2026-12-22). 확률 235% = 2중 치명 확정 + 35% 로 3중.
#   k중 치명의 피해 = 기본 x (1 + k x 치명 피해) → 평균이 1 + 확률 x 치명 피해 라서 gold_part 가 100% 너머에서도 그대로 맞고, 버려지는 확률이 없다
static func crit_hits(lv: int, roll: float) -> int:   # 이번 타격이 몇 중 치명인지 (roll: 0~1 난수)
	return lv / 1000 + (1 if roll < (lv % 1000) / 1000.0 else 0)


static func crit_hit_mult(lv: Array, k: int) -> float:   # k중 치명 한 방의 피해 / 평균 피해
	return (1.0 + k * 0.01 * lv[3]) / (1.0 + 0.001 * lv[2] * 0.01 * lv[3])


static func crit_name(k: int) -> String:
	return "치명" if k <= 1 else "%d중 치명" % k


static func crit_text(lv: int) -> String:   # "28.0%" / "235.0% (2중 치명)", 200% 아래는 숫자만 / 글 줄임
	var t := "%.1f%%" % (0.1 * lv)
	if lv >= 2000:
		t += " (%s)" % crit_name(lv / 1000)
	return t


func old_cap(i: int) -> int:
	if i == 2:
		return CRIT_CAP
	if i == 3:
		return CRITDMG_CAP
	return Formulas.stat_cap(tier)


# 골드 능력치의 전투력 몫: (1 + 공격 1% + 체력 1%) x 돌파 x (1 + 치명 확률 x 치명 피해)
static func gold_part(lv: Array) -> float:
	return (1.0 + 0.01 * lv[0] + 0.01 * lv[1]) * pow(Formulas.STAT_BREAK, mini(lv[0], lv[1]) / 100) * (1.0 + 0.001 * lv[2] * 0.01 * lv[3])


func cp() -> float:
	if _cp < 0.0:
		_codex_m.clear()
		if not batch_cheat:   # 소환으로 늘어난 장비·유물 장수를 도감 아이템으로 (치트 경로는 난수 순서 유지)
			Codex.sync(self)
			Companions.sync(self)
		var m := BASE_CP
		for s in range(Formulas.SYSTEM_COUNT):
			m *= system_mult(s) * complete_mult(s)
		m *= Achievements.title_mult(self)
		m *= Codex.mon_mult(self)
		_cp = m * pow(Formulas.TIER_MULT, tier) * gold_part(stats) * pow(Formulas.MARK_MULT, marks) * pow(REPEAT_MULT, repeat_count) * Passes.hero_mult(self) * Enhance.total_mult(self) * Options.cp_mult(self) * Dungeons.cp_mult(self) * Items.cp_mult(self) * Codex.cp_mult(self) * Codex.equip_mult(self) * Companions.cp_mult(self)
	return _cp


func gold_mult(avg := false) -> float:   # avg: 한꺼번에 받는 골드는 스킬이 켜진 비율로. 광고 골드 x2 (30분)
	return (2.0 if ad_gold_left > 0.0 else 1.0) * Items.gold_mult(self) * Codex.gold_mult(self) * Companions.passive_mult(self, 1) * (Companions.skill_avg(self, 2) if avg else Companions.skill_mult(self, 2)) * (1.0 if batch_cheat else 1.0 + vip_sum("gold"))


func ad_buff() -> float:
	return CheatModel.ad_buff() if (owned["ad_remove"] or ad_atk_left > 0.0) else 1.0


func speed() -> float:
	return 2.0 if owned["speed2x"] and speed_on else 1.0


# 월드 벽 (사용자 결정 2026-12-20 — 장르처럼 무과금·과금 차이가 크게, 무과금은 엔딩을 거의 못 볼 만큼 월드가 갈수록 가파르게)
# 요구 전투력 x WALL_R^(진행 월드^WALL_EXP). 진행 월드 = (g-1)/5000 (0~10, 소수). 치트 경로(시뮬레이션 대조)는 1.
static var WALL_R := 3.0   # 패키지를 모두 사고 하루 30분이면 엔딩까지 2년쯤 (사용자 결정 2026-12-26)
static var WALL_EXP := 2.264   # 옵션 상위 등급·레벨 상한·한정 패키지를 넣은 규칙으로 다시 재니 2.25 는 670일, 2.27 은 767일


# n월드를 다 깼을 때 요구 전투력에 곱하는 10의 지수 (사이는 고르게 이음). 모험단 스킬을 없앤 만큼 낮춘 추정값, 7월드부터는 아직 재지 않음
static var WORLD_X := [0.0, -1.6, -3.0, -2.6, -0.6, 7.2, 10.3, 4.4, 0.6, -9.0, -14.5]


static func world_x(gx: int) -> float:
	var w := clampf(float(gx - 1) / Formulas.STAGES, 0.0, 9.9999)
	return pow(10.0, lerpf(WORLD_X[int(w)], WORLD_X[int(w) + 1], w - int(w)))


func wall(gx: int) -> float:
	if batch_cheat:
		return 1.0
	return pow(WALL_R, pow(float(gx - 1) / Formulas.STAGES, WALL_EXP)) * world_x(gx) * early_ease(gx) * Enhance.late_x(gx)


# 1-1 을 EARLY_REQ 로 낮추고 1-EARLY_END 까지 같은 비율로 올려 원래 곡선에 이어 붙인다 (그 뒤는 그대로).
const EARLY_REQ := 3.0
const EARLY_END := 300


static func early_ease(gx: int) -> float:
	if gx >= EARLY_END:
		return 1.0
	return pow(EARLY_REQ / Formulas.req_cp(1), 1.0 - float(gx - 1) / (EARLY_END - 1))


func req() -> float:
	return Formulas.req_cp(g) * wall(g)


func might(boss: bool) -> float:   # 스킬과 보스 피해까지 곱한, 지금 때리는 힘
	return cp() * ad_buff() * event_cp_mult() * Companions.skill_mult(self, 0) * (Items.boss_mult(self) * Codex.boss_mult(self) * Companions.passive_mult(self, 2) * Companions.skill_mult(self, 1) * (1.0 + step_bonus(0)) if boss else 1.0)


func ratio() -> float:
	return might(is_boss()) / req()


func _buff_gain(base: float) -> float:
	return 1.0 + (base - 1.0)


func event_cp_mult() -> float:
	return _buff_gain(CheatModel.EVENT_CP) if buff_cp_left > 0.0 else 1.0


func event_dash_mult() -> float:
	return _buff_gain(CheatModel.EVENT_DASH) if buff_dash_left > 0.0 else 1.0


# 이벤트 시계: 진행 중(최근 60초에 50스테이지 이상 또는 보스 도전)일 때만 90초 간격으로 등장
func _tick_events(dt: float) -> void:
	play_sec += dt
	buff_cp_left = maxf(0.0, buff_cp_left - dt)
	ad_atk_left = maxf(0.0, ad_atk_left - dt)
	ad_gold_left = maxf(0.0, ad_gold_left - dt)
	buff_dash_left = maxf(0.0, buff_dash_left - dt)
	_win_t += dt
	if _win_t >= 60.0:
		_active = _win_stages >= 50   # 벽 앞 정체(골드 사냥)에서는 나오지 않음
		_win_t = 0.0
		_win_stages = 0
	if not event.is_empty():
		event["left"] -= dt
		if event["left"] <= 0.0:
			event = {}
		return
	if not _active and Daily.count(self, "events") >= WALL_EVENTS:
		return
	if quest_idx < 5 and loops == 0:   # 첫 퀘스트 안내 줄을 가리지 않게
		return
	_ev_timer += dt if _active or Daily.count(self, "events") < 2 else dt / 3.0   # 하루 두 번까지는 막혀 있어도 제때
	if _ev_timer >= CheatModel.EVENT_EVERY:
		_ev_timer = 0.0
		var ids: Array = EVENT_SPAWN
		var id: String = ids[_rng.randi() % ids.size()]
		if id == "intruder" and ratio() < 1.0:
			id = "goblin"
		event = _new_event(id)
		ev_shown += 1
		ev_shown_by_type[id] = ev_shown_by_type.get(id, 0) + 1


func _tick_finale(dt: float) -> void:
	if finale_phase == 0:
		finale_phase = 1
		finale_left = FINALE_LEFT
		say("finale")
	finale_left -= dt
	if finale_left <= 0.0:
		if finale_phase <= 3:
			demon_paid += 1   # 놓치면 자동 결제 (실패는 없음)
		_next_phase()


func _next_phase() -> void:
	finale_phase += 1
	finale_left = 5.0 if finale_phase == 4 else FINALE_LEFT


func finale_sec() -> float:   # 마지막 전투에서 지난 시간 (막으면 그 단계만큼 건너뜀). 아니면 0
	if g != Formulas.TOTAL or finale_phase < 1 or finale_phase > 4 or ratio() < 1.0:
		return 0.0
	return FINALE_LEFT * finale_phase - finale_left - (FINALE_LEFT - 5.0 if finale_phase == 4 else 0.0)


func cancel_payment() -> bool:   # [결제 취소]
	if finale_phase < 1 or finale_phase > 3:
		return false
	_next_phase()
	return true


func finale_text() -> String:
	match finale_phase:
		1, 2, 3:
			return "마왕의 일격! (%d/3)" % finale_phase
		4:
			return "마왕: 크윽... 이것이 모험단의 힘인가!"
	return ""


# 운영팀 메일 (16 문서 2.1). 누적 충전 10억 / 6월드 / 9월드. 답장은 3지선다, 미답이면 다음 메일은 오지 않음
func mail_pending() -> bool:
	return mail_choices.size() < mails_seen


func _check_mails() -> void:
	if mail_pending() or mails_seen >= 3:
		return
	var due := (charged_total >= 1e9) if mails_seen == 0 else (pool_world() >= (6 if mails_seen == 1 else 9))
	if due:
		mails_seen += 1
		say("mail")


func mail_text() -> String:
	match mails_seen:
		1:
			return "[운영팀] 비정상 결제 감지: 짧은 시간에 매우 큰 결제가 확인되었습니다. 어떤 일인지 알려 주세요."
		2:
			return "[운영팀] 2차 경고: %s" % ("정직하시네요. 그래도 계정 확인은 계속됩니다." if mail_choices.size() > 0 and mail_choices[0] == "치트입니다" else "여전히 정상적인 결제 패턴이 아닙니다. 다시 해명해 주세요.")
		3:
			return "[운영팀] 3차 경고: 마지막으로 해명해 주세요. (메일 차단 기능이 있습니다)"
	return ""


func answer_mail(i: int) -> bool:
	if not mail_pending() or i < 0 or i >= MAIL_ANSWERS.size():
		return false
	mail_choices.append(MAIL_ANSWERS[i])
	return true


func block_mail() -> bool:
	if mails_seen < 3:
		return false
	mail_blocked = true   # 효과 없음: 마지막 메일이 "차단되지 않았습니다"로 옴
	return true


func cutscene_lines() -> Array:
	var L: Array = ["루멘 대륙이 복구됩니다. 마왕성에 햇빛이 듭니다.",
		"%s 모험단의 이름이 대륙 곳곳에 새겨집니다." % Lang.own(nick),
		"그리고 모험은 계속됩니다. 수고하셨습니다."]
	if mail_blocked:
		L.append("[운영팀] 메일은 차단되지 않았습니다.")
	L.append("함께한 영웅과 상점 요정이 배웅합니다.")
	return L


# 이벤트 조작 (24 문서 3장). 제한 시간 안에 1~5번 클릭. 옵션은 event_options() 순서의 번호로 event_act(i)
const EVENT_TIME := {"goblin": 40.0, "intruder": 60.0, "rift": 10.0, "merchant": 60.0, "fairy": 60.0}   # 설정의 "시간 2배"를 모두에게
const EVENT_SPAWN := ["goblin", "intruder", "merchant"]   # 글이 시키는 단추를 누르는 균열·요정은 나오지 않음
const FAIRY_PRICES := ["₩1,100", "₩3,300", "₩5,500"]


func _new_event(id: String) -> Dictionary:
	var e := {"id": id, "left": EVENT_TIME[id]}
	match id:
		"merchant":
			e["gold"] = maxf(gold_per_min() * 30.0, 1.0)
		"rift":   # 좌/우 회피 3번
			e["seq"] = [_rng.randi() % 2, _rng.randi() % 2, _rng.randi() % 2]
			e["idx"] = 0
		"fairy":   # 가격표 맞추기
			e["correct"] = _rng.randi() % 3
	return e


func event_options() -> Array:
	if event.is_empty():
		return []
	match event["id"]:
		"goblin":
			return ["잡기  %d" % int(EVENTS["goblin"]["gems"])]
		"intruder":
			return ["도전  %d" % int(EVENTS["intruder"]["gems"])]
		"rift":
			return ["좌", "우"]
		"merchant":
			return ["받기  100", "받기  " + NumFmt.korean(event["gold"])]
		"fairy":
			return FAIRY_PRICES
	return []


func event_prompt() -> String:
	if event.is_empty():
		return ""
	match event["id"]:
		"goblin":
			return "보물 고블린"
		"intruder":
			return "보스 난입!"
		"rift":
			return "결계 균열   %s로 피하기 %d/3" % ["좌" if event["seq"][event["idx"]] == 0 else "우", event["idx"]]
		"merchant":
			return "떠돌이 상인"
		"fairy":
			return "상점 요정   %s 고르기" % FAIRY_PRICES[event["correct"]]
	return ""


func event_act(i: int) -> bool:
	if event.is_empty() or i < 0 or i >= event_options().size():
		return false
	match event["id"]:
		"goblin", "intruder":
			return claim_event()
		"rift":
			if i == event["seq"][event["idx"]]:
				event["idx"] += 1
				if event["idx"] >= 3:
					return claim_event()
			else:
				event = {}   # 부딪힘: 실패
		"merchant":
			return claim_event(i)
		"fairy":
			if i == event["correct"]:
				return claim_event()
			event = {}
	return true


func claim_event(choice: int = -1) -> bool:   # 상인 선택(choice) 지원
	if event.is_empty():
		return false
	var e: Dictionary = EVENTS[event["id"]]
	if event["id"] == "merchant":
		gems += 100.0 if choice == 0 else 0.0
		gold += float(event.get("gold", 0.0)) if choice == 1 else 0.0
	else:
		gems += e["gems"]
		gold_box_stock += e["box"]
	if e["buff"] == "cp":
		buff_cp_left = CheatModel.EVENT_BUFF_SEC
	else:
		buff_dash_left = CheatModel.EVENT_BUFF_SEC
	ev_done += 1
	say("event_click")
	Daily.add(self, "events")   # 일일 미션 집계
	ev_by_type[event["id"]] = ev_by_type.get(event["id"], 0) + 1
	event = {}
	return true


# 보스가 몇 스테이지마다 있는지. 뒤로 갈수록 50스테이지에 전투력이 1.4~1.7배씩 필요해 며칠씩 기록이 멈춤 → 관문을 잘게 나눔 (스테이지별 난이도는 그대로)
static func gap_of(gx: int) -> int:
	return CheatModel.BOSS_EVERY if gx <= 3 * Formulas.STAGES else 10 if gx <= 4 * Formulas.STAGES else 5


func boss_gap(gx: int) -> int:
	return CheatModel.BOSS_EVERY if batch_cheat else gap_of(gx)


func is_boss() -> bool:
	return g % boss_gap(g) == 0


# ── 전투 ────────────────────────────────────────────────────────
func step(dt: float) -> void:
	Rift.advance(self, dt)
	var climb := climb_speed()
	_carry += dt * climb
	if stat_auto and not auto_hold:   # 1초마다 일괄 강화. 방치 보상 창을 닫은 뒤에 오르는 것이 보이게
		_stat_auto_t += dt
		if _stat_auto_t >= 1.0:
			_stat_auto_t = 0.0
			upgrade_all()
	var was_blocked := blocked
	blocked = false
	_tick_events(dt)
	Companions.tick(self, dt)   # 영웅 스킬 자동 발동
	if play_sec < 1.0:
		say("start", true)
	if was_blocked:
		say("first_wall", true)
	_idle_t += dt   # 이벤트·조작이 없을 때 가끔 한마디
	if _idle_t >= 120.0:
		_idle_t = 0.0
		say("idle")
	Unlocks.advance(self, dt / 60.0)   # 원정 게임 시계
	idle_sec += dt
	if idle_sec - idle_paid >= 3600.0:
		_give_online()
	_ach_t += dt
	if _ach_t >= 1.0:   # 업적 판정은 1초마다
		_ach_t = 0.0
		var fresh := Achievements.check(self)
		if fresh.size() > 0:
			last_ach = fresh
	_check_mails()
	if pool_world() > inbox_world:   # 환영·월드 도달 축하 우편 (저장되는 inbox_world 로 한 번씩)
		Mailbox.on_world(self, pool_world())
	if g == Formulas.TOTAL and finale_phase < 5 and ratio() >= 1.0:   # 마왕 앞에서 피날레 (전투 정지)
		_carry = 0.0
		_tick_finale(dt)
		return
	while _carry > 0.0:
		if traits.has("batch"):   # 특성 자동화 (일괄 처리·자동 환생)
			_auto()
		var r := ratio()
		var cost: float
		if r >= CheatModel.DASH_RATIO:
			cost = 0.2 * boss_gap(g) / CheatModel.BOSS_EVERY if is_boss() else 1.0 / dash_speed()
		elif farming and not boss_auto and is_boss():   # G-3 — 자동 도전 꺼짐: [보스 도전]을 누를 때까지 반복 사냥
			blocked = true
			_farm_gold(_carry / climb)
			_carry = 0.0
			return
		elif not is_boss():
			cost = CheatModel.stage_seconds(r, g, speed())
		else:
			if boss_g != g:
				boss_g = g
				boss_dmg = 0.0
				boss_t = 0.0
				boss_plus = 0.0
			var lim := boss_limit()
			var per := r * speed() / Formulas.T_BOSS   # 1초에 깎는 비율
			var use := maxf(0.0, minf(_carry, minf((1.0 - boss_dmg) / per, (lim - boss_t) / speed())))
			boss_dmg += per * use
			boss_t += use * speed()
			_carry -= use
			if r < 1.0:   # 모자란 동안에는 이전 스테이지를 반복하며 골드 사냥
				blocked = true
			if r < 1.0 or farming:   # 스킬로 잠깐 1을 넘는 동안에도 이어서
				_farm_gold(use / climb)
			if boss_dmg < 1.0 - 1e-9:
				if boss_t >= lim - 1e-9:   # 시간 초과: 보스 패배, 처음부터 다시
					boss_last = [g, 1.0 - boss_dmg]
					boss_dmg = 0.0
					boss_t = 0.0
					boss_plus = 0.0
					boss_fails += 1
					Packages.trigger(self, "wall_support")
					farming = true
				continue
			cost = 1.0   # 쓰러지는 시간
		if _carry < cost:
			return
		_carry -= cost
		_clear()
		farming = false   # G-3 — 보스를 넘으면 반복 사냥 끝


func boss_limit() -> float:   # 보스 제한 시간
	return Formulas.T_BOSS * Codex.eff(self, 11) + boss_plus


# G-3 — [보스 도전]: 반복 사냥을 멈추고 다음 틱에 보스에 다시 도전 (전투력이 모자라면 다시 짐)
func challenge_boss() -> void:
	farming = false


# 용사 레벨 — L레벨에서 다음까지 20*L 경험치. [레벨, 이번 레벨 진행 0~1]
func hero_level() -> Array:
	var L := int(floor((1.0 + sqrt(1.0 + hero_exp / 2.5)) / 2.0))   # 누적 10*L*(L-1) 의 역함수
	var base := 10.0 * L * (L - 1)
	return [L, clampf((hero_exp - base) / (20.0 * L), 0.0, 1.0)]


func boss_prize() -> float:   # 첫 클리어 보상: 일반은 스테이지 하나에 1, 구역 500, 월드 5000 (환생해도 중복 지급 없음)
	if g <= best:
		return 0.0
	return roundf((5000.0 if g % Formulas.STAGES == 0 else 500.0 if g % CheatModel.ZONE == 0 else float(boss_gap(g))) * Codex.eff(self, 31))


func _clear() -> void:
	Daily.add(self, "kill")   # 주간 처치 레이스 집계
	Codex.mon_kill(self, g)
	hero_exp += (1.0 + Formulas.world_of(mini(g, Formulas.TOTAL))) * Codex.eff(self, 16)   # 경험치 (높은 월드일수록 많이)
	if is_boss() and g > best and WorldData.zone_info(g).has("line"):   # 구역·월드 보스 첫 처치 대사 (03 문서 6장)
		last_boss_line = "%s: %s" % [WorldData.boss_name(g), WorldData.zone_info(g)["line"]]
	if is_boss():
		Daily.add(self, "boss")   # 일일 미션 집계
		if g % CheatModel.ZONE == 0 and g > best:
			say("zone_clear")
	if g > best:
		Daily.add(self, "record")
	if is_boss():
		boss_gem = boss_prize()
		gems += boss_gem
	gold += Training.income(g) * gold_mult()
	if g > best and g % 1000 == 0:
		Packages.trigger(self, "pkg_stage")
	best = maxi(best, g)
	g += 1
	_win_stages += 1
	var w0 := pool_world()
	if g > max_g:
		max_g = g
		if Companions.SLOT_OPEN.has(g):
			Companions.fill(self)
	if pool_world() > w0:
		if Formulas.max_grade(w0) < int(Codex.rarities[3]["min_grade"]) and pity_left(0, 1) > 10:
			pity["0_1"] = PITY[1][1] - 10   # SSR 이 처음 열린 날: 장비 10회에 한 장 확정
		respec_free = true   # 새 월드 진입 시 특성 무료 재배치
		say("world_%d" % pool_world(), true)
		world_enter_sec[pool_world()] = play_sec
		WorldOpen.start(self, pool_world())   # 월드 오픈 이벤트 시작
		Packages.trigger(self, "pkg_world")
		Packages.trigger(self, "lim_world")
	if g > Formulas.TOTAL and not ended:
		ended = true
		say("ending")


func farm_stage() -> int:   # 반복 사냥하는 스테이지. 보스를 막 잡은 뒤면 그 보스 앞
	var prev := maxi(g - 1, 1)
	return prev - 1 if prev % boss_gap(prev) == 0 else prev


# 분당 골드 (현재 스테이지 사냥 속도 기준, _farm_gold 와 같은 식). 막혀 있어도 이전 스테이지를 반복 사냥
func gold_per_min() -> float:
	var prev := farm_stage()
	var per := CheatModel.stage_seconds(cp() * ad_buff() / (Formulas.req_cp(prev) * wall(prev)), prev, speed())   # 월드 벽
	return 0.0 if per <= 0.0 else 60.0 / per * Training.income(prev) * gold_mult(true)


# dt 초 사냥하면 받을 골드 (_farm_gold 와 같은 계산, 상태는 안 바꿈) — 빠른 사냥 창 미리 보기
func farm_preview(dt: float) -> float:
	var prev := farm_stage()
	var per := CheatModel.stage_seconds(cp() * ad_buff() / (Formulas.req_cp(prev) * wall(prev)), prev, speed())
	return 0.0 if per <= 0.0 else int((_farm + dt) / per) * Training.income(prev) * gold_mult(true)


func _farm_gold(dt: float, bulk := false) -> int:   # bulk: 방치·빠른 사냥·상품처럼 한꺼번에. 사냥 횟수를 돌려줌 (접속 보상 창 표시용)
	var prev := farm_stage()
	_farm += dt
	var per := CheatModel.stage_seconds(cp() * ad_buff() / (Formulas.req_cp(prev) * wall(prev)), prev, speed())   # 월드 벽
	var n := int(_farm / per)
	if n > 0:
		_farm -= n * per
		gold += n * Training.income(prev) * gold_mult(bulk)
		if not bulk:
			Daily.add(self, "hunt", n)   # 막혀서 반복 사냥해도 처치 레이스는 진행
		Codex.mon_kill(self, prev, n)
		Tutorial.count(self, "kill", n)   # 보스에 막혀 반복 사냥 중에도 처치 퀘스트는 진행
	return n


# ── 소환 ────────────────────────────────────────────────────────
func first_ten(s: int) -> bool:   # 아직 영웅 10회 소환을 안 한 새 게임
	Codex._ensure()
	return s == Companions.SYS and not batch_cheat and holdings[s].reduce(func(a, b): return a + b, 0.0) < 10.0


const PITY := [[2, 100], [3, 1000]]   # 짧은 천장: SR 100회, SSR 1000회 안에 1장 (열린 등급만)
const COMP_SR_PITY := 200   # 영웅은 조각이 나와도 다시 세지 않으므로 SR 을 두 배로


func pity_need(s: int, i: int) -> int:
	return COMP_SR_PITY if s == Companions.SYS and i == 0 else PITY[i][1]


func pity_left(s: int, i: int) -> int:   # 확정까지 남은 횟수, 아직 안 열린 등급이면 -1
	if not Codex.rarity_open(self, PITY[i][0]):
		return -1
	return maxi(pity_need(s, i) - int(pity.get("%d_%d" % [s, i], 0)), 1)


static func sum_lift(lv: int) -> Array:   # 소환 레벨이 오를수록 [N → R, R → SR] 로 바뀌는 비율. SSR 부터는 그대로
	return [minf(0.03 * lv, 0.9), minf(0.005 * lv, 0.3)]


func _sample(s: int, n: int) -> Array:
	var got := PullSampler.sample_pulls(_rng, n, pool_world())
	if not batch_cheat:
		var up := sum_lift(int(sumlv[s]))
		for r in range(2):   # 등급 하나가 두 단계: N 0·1, R 2·3, SR 4·5
			for k in [r * 2, r * 2 + 1]:
				var m := PullSampler.binomial(_rng, got[k], up[r])
				got[k] -= m
				got[k + 2] += m
	return got


func give_tk(s: int, n: int) -> void:
	if batch_cheat:   # 치트 경로는 시뮬레이션 대조라 다이아로
		gems += n * PULL_GEMS
	else:
		tk[s] = int(tk[s]) + n


func pull_tk(s: int, n: int) -> int:   # n회 소환에 쓸 티켓. 모자라면 다이아와 티켓 가운데 더 많이 뽑을 수 있는 쪽으로
	return n if tk[s] >= n else int(tk[s]) if int(gems / PULL_GEMS) < mini(n, int(tk[s])) else 0


func pull_n(s: int, n: int) -> int:   # 지금 할 수 있는 횟수 (n 까지)
	return maxi(pull_tk(s, n), mini(n, int(gems / PULL_GEMS)))


func pull_max(s: int) -> int:   # [최대]: 티켓을 모두 쓰고 다이아를 모두. 티켓이 100장 넘으면 티켓만 (다이아는 다른 종류에도 쓰게)
	return int(tk[s]) if tk[s] > 100 else int(tk[s]) + int(gems / PULL_GEMS)


static func _sure(total: int, need: int, have: int) -> Array:   # 확정: need 회마다 1장. [더 줄 장수, 남는 횟수]
	var add := maxi(total / need - have, 0)
	return [add, total % need if have == 0 or add > 0 else 0]


func summon(s: int, n: int, mode := "") -> Dictionary:   # mode: free 는 값을 받지 않음, mix 는 티켓을 모두 쓰고 나머지를 다이아로
	var used := 0
	if mode == "mix":
		used = mini(n, int(tk[s]))
		n = mini(n, used + int(gems / PULL_GEMS))
	elif mode != "free":
		used = pull_tk(s, n)
		n = pull_n(s, n)
	if n <= 0:
		return {}
	var paid: float = 0.0 if mode == "free" else (n - used) * PULL_GEMS
	tk[s] = int(tk[s]) - used
	gems -= paid
	total_pulls += n
	mileage += n   # 마일리지 적립
	pig = minf(Packages.PIG_CAP, pig + paid * Packages.PIG_RATE)
	sum_exp[s] = float(sum_exp[s]) + n * Codex.eff(self, 17)   # 소환할수록 소환 레벨이 오름
	Daily.add(self, "pulls", n)   # 일일 미션 집계
	var got := _sample(s, n)
	if not batch_cheat and sumlv_bonus(s) > 0.0:   # 소환 레벨 보너스 — 레벨당 1.5% 추가 소환(무료) + 소환당 조각
		var extra := int(n * sumlv_bonus(s) + _rng.randf())
		if extra > 0:
			var eg := _sample(s, extra)
			for k in range(got.size()):
				got[k] += eg[k]
		frag[s] = float(frag[s]) + n * 0.05 * int(sumlv[s])
	if n >= 10 and first_ten(s):   # 첫 영웅 10회: SR 1명 확정 (가장 낮은 등급 한 장과 바꿈)
		var sr := int(Codex.rarities[2]["min_grade"])
		if got.slice(sr).all(func(x): return x == 0):
			for k in range(sr):
				if got[k] > 0:
					got[k] -= 1
					break
			got[sr] += 1
		for r in range(2, Codex.rarities.size()):   # 그 한 명은 조각이 아닌 완성된 영웅
			if range(got.size()).any(func(k): return got[k] > 0 and Codex.rarity_of_grade(k) == r):
				comp_sure[r] = 1
				break
	if not batch_cheat:   # 짧은 천장: 채우면 가장 낮은 등급 한 장이 확정 등급으로 바뀜
		for i in range(PITY.size()):
			if pity_left(s, i) < 0:
				continue
			var pk := "%d_%d" % [s, i]
			var mg := int(Codex.rarities[PITY[i][0]]["min_grade"])
			var whole := s == Companions.SYS   # 영웅은 조각이 나와도 횟수가 그대로 쌓임
			var su := _sure(int(pity.get(pk, 0)) + n, pity_need(s, i), 0 if whole else got.slice(mg).reduce(func(a, x): return a + x, 0))
			pity[pk] = su[1]
			var cut: int = su[0]
			for k in range(mg):
				var c := mini(cut, got[k])
				got[k] -= c
				cut -= c
			got[mg] += su[0]
			if whole and su[0] > 0:
				comp_sure[PITY[i][0]] = int(comp_sure.get(PITY[i][0], 0)) + su[0]
	for k in range(got.size()):
		holdings[s][k] += got[k]
	if not batch_cheat:   # 소원 목록 — 고른 등급이 자연히 나오면 게이지 초기화, 채우면 1장 확정. 영웅은 조각이 나와도 그대로 쌓임 (치트 경로 제외)
		var wk := wish_grade(s)
		var ws := _sure(int(wish_gauge[s]) + n, wish_need(s), 0 if s == Companions.SYS else got.slice(wk).reduce(func(a, x): return a + x, 0))
		wish_gauge[s] = ws[1]
		if ws[0] > 0:
			wish_day[s] = day
			holdings[s][wk] += ws[0]
			got[wk] += ws[0]
			if s == Companions.SYS:
				comp_sure[Codex.rarity_of_grade(wk)] = int(comp_sure.get(Codex.rarity_of_grade(wk), 0)) + ws[0]
	_cp = -1.0
	var fresh: Array = [] if batch_cheat else Codex.sync(self) + Companions.sync(self)   # 새로 발견한 도감 아이템·영웅 (소환 결과 창용)
	if n >= 10 and paid > 0.0 and gems < 10 * PULL_GEMS:   # 다이아를 다 쓴 때
		Packages.trigger(self, "lim_empty")
	if not batch_cheat:   # 높은 등급부터 여섯 가지만 남김
		var pg: Dictionary = Companions.last_gain if s == Companions.SYS else Codex.last_gain
		var pl := pg.keys().map(func(id): return [id, int((Companions.info(id) if s == Companions.SYS else Codex.item(id))["rarity"]), int(pg[id])])
		pl.sort_custom(func(a, b): return a[1] > b[1] or a[1] == b[1] and a[2] > b[2])
		pull_log[s].push_front([day, n, pl.slice(0, 6)])
		pull_log[s].resize(mini(pull_log[s].size(), PULL_LOG))
	return {"system": s, "n": n, "got": got, "new_items": fresh, "gain": {} if batch_cheat else (Companions.last_gain if s == Companions.SYS else Codex.last_gain).duplicate(), "gear": [] if batch_cheat or s != Companions.SYS else Companions.last_gear.duplicate(), "full": {} if batch_cheat or s != Companions.SYS else Companions.last_full.duplicate(), "shard": {} if batch_cheat or s != Companions.SYS else Companions.last_shard.duplicate()}


# 소환 레벨 — 월드가 열릴수록 상한이 늘고(월드당 +5), 비용은 그 시스템의 조각
func sumlv_cap() -> int:
	return mini(60, 5 + 5 * pool_world())


func sumlv_bonus(s: int) -> float:   # 추가 소환 비율 (화면에도 같은 값)
	return 0.015 * int(sumlv[s]) + vip_sum("summon") + Codex.eff(self, 18) - 1.0


func sumlv_cost(s: int) -> float:
	return 150.0 * pow(1.4, int(sumlv[s]))


func sumlv_auto() -> void:   # 자동 플레이 — 조각이 비용의 2배 이상일 때만 (강화 몫을 남김)
	for s in SYS:
		while sumlv_up(s):
			pass


func sumlv_ready(s: int) -> bool:   # [레벨 업] 버튼과 빨간 점이 함께 쓰는 기준
	return int(sumlv[s]) < sumlv_cap() and float(sum_exp[s]) >= sumlv_cost(s)


func sumlv_up(s: int) -> bool:
	if not sumlv_ready(s):
		return false
	sum_exp[s] = float(sum_exp[s]) - sumlv_cost(s)
	sumlv[s] = int(sumlv[s]) + 1
	Items.on_sumlv(self, s, int(sumlv[s]))   # 단계 보상 종류 선택권·랜덤권
	return true


# 소원 목록 — 풀 최고 등급 바로 아래(0)부터 2칸 더 아래까지 고름


func wish_grade(s: int) -> int:
	return int(Codex.rarities[maxi(Codex.rarity_of_grade(pool_top() - 1) - int(wish[s]), 0)]["min_grade"])


func wish_need(s: int) -> int:
	return int(ceil(2.0 / (0.7 * pow(Formulas.GRADE_RATE, wish_grade(s)))))


func wish_covered(s: int) -> bool:   # 짧은 천장이 같거나 더 높은 등급을 더 빨리 주는가 (그러면 소원은 쓸모가 없음)
	for i in range(PITY.size()):
		if pity_left(s, i) >= 0 and int(Codex.rarities[PITY[i][0]]["min_grade"]) >= wish_grade(s) and PITY[i][1] <= wish_need(s):
			return true
	return false


func wish_cycle(s: int) -> void:
	wish[s] = (int(wish[s]) + 1) % 3
	if wish_covered(s):   # 쓸모 있는 등급만 (아래 등급은 모두 천장에 덮임)
		wish[s] = 0


# 등급 선택권 (10 문서 4장). 사용 시점의 풀 최고 등급 바로 아래 등급 1장을 시스템 s 에 받음
func grade_tickets() -> int:
	return mileage / 1000 + bonus_tickets - tickets_used


func use_grade_ticket(s: int) -> bool:
	if grade_tickets() <= 0 or not SYS.has(s):
		return false
	tickets_used += 1
	holdings[s][maxi(pool_top() - 1, 0)] += 1
	_cp = -1.0
	var got: Array = []
	got.resize(Formulas.GRADE_COUNT)
	got.fill(0)
	got[maxi(pool_top() - 1, 0)] = 1
	var fresh: Array = [] if batch_cheat else Codex.sync(self) + Companions.sync(self)
	last_ticket = {"ticket": true, "system": s, "n": 1, "got": got, "new_items": fresh, "gain": {} if batch_cheat else (Companions.last_gain if s == Companions.SYS else Codex.last_gain).duplicate(), "gear": [] if batch_cheat or s != Companions.SYS else Companions.last_gear.duplicate(), "full": {} if batch_cheat or s != Companions.SYS else Companions.last_full.duplicate(), "shard": {} if batch_cheat or s != Companions.SYS else Companions.last_shard.duplicate()}
	return true


var last_ticket := {}   # 마지막 등급 선택권 결과 (결과 창용, 저장 안 함)


func summon_max(s: int) -> Dictionary:
	return summon(s, pull_max(s), "mix")


# 티켓을 모두 쓰고, 다이아는 네 종류에 균등하게 (나머지는 앞 시스템부터)
func summon_all_max() -> Array:
	var total := int(gems / PULL_GEMS)
	var out: Array = []
	for i in range(SYS.size()):
		var share := total / SYS.size() + (1 if i < total % SYS.size() else 0)
		out.append(summon(SYS[i], share + int(tk[SYS[i]]), "mix"))
	return out


# ── 골드 능력치 ─────────────────────────────────────────────────
const STAT_OVER_R := 1.15   # 1.06 은 너무 약함 (원인 분리 실험 2026-12-20: 도감·영웅을 꺼도 무과금 197일) / 옛 승급 상한을 넘은 레벨은 비용이 단계마다 x1.06 더 (무제한이지만 완만한 상한 — 무과금 엔딩 속도 보정 2026-12-20)

const CRIT_OVER_R := 1.03   # 치명 확률은 완만하게 (1.15 로는 엔딩 무렵에야 100% 라 다중 치명이 안 보임)


func stat_wait_tier(i: int) -> bool:   # 승급 단계의 레벨을 다 올려, 골드를 8시간 넘게 모으는 것보다 승급이 먼저인지
	return i < 2 and tier < CheatModel.MAX_TIER and stats[i] >= old_cap(i) and gold < stat_cost(i) and stat_cost(i) > gold_per_min() * 480.0


func stat_cost(i: int) -> float:
	return GOLD_COST_BASE * pow(GOLD_COST_R, stats[i]) * pow(CRIT_OVER_R if i == 2 else STAT_OVER_R, maxi(0, stats[i] - old_cap(i))) * Codex.eff(self, 22)


# G-11 — 배수만큼 올릴 때 드는 골드와 횟수 ([비용, 횟수]). n 이 1000000(최대)이면 가진 골드 안에서
func stat_cost_n(i: int, n: int) -> Array:
	var c := 0.0
	var k := 0
	var lv: int = stats[i]
	for seg in range(2):
		var top := mini(level_cap(i), old_cap(i)) if seg == 0 else level_cap(i)
		var m := mini(n - k, top - lv)
		if m <= 0:
			continue
		var r := GOLD_COST_R * (1.0 if seg == 0 else CRIT_OVER_R if i == 2 else STAT_OVER_R)
		var a := GOLD_COST_BASE * pow(GOLD_COST_R, lv) * pow(r / GOLD_COST_R, maxi(0, lv - old_cap(i))) * Codex.eff(self, 22)
		var room := m
		if n >= 1000000:
			m = clampi(int(log(maxf(gold - c, 0.0) * (r - 1.0) / a + 1.0) / log(r)), 0, room)
		c += a * (pow(r, m) - 1.0) / (r - 1.0)
		k += m
		lv += m
		if m < room:
			break
	return [c, k]


func upgrade_stat(i: int, count: int = 1) -> int:
	var done := 0
	while done < count and stats[i] < level_cap(i) and gold >= stat_cost(i):
		gold -= stat_cost(i)
		stats[i] += 1
		done += 1
		Daily.add(self, "upg")   # 일일 미션 집계
	if done > 0:
		_cp = -1.0
	return done


# 지금 살 수 있는 것 가운데 같은 골드로 전투력이 가장 많이 오르는 능력치 (없으면 -1). [일괄 강화]와 화면의 추천이 함께 씀
const CRIT_PAIR := 50

func best_stat() -> int:
	var pick := -1
	var top := 0.0
	for i in range(4):
		if stats[i] >= level_cap(i) or gold < stat_cost(i):
			continue
		var a := stats.duplicate()
		var k := 1.0
		if i >= 2 and stats[5 - i] < CRIT_PAIR:   # ponytail: 짝을 50레벨까지 함께 올린다고 보고 평균 이득(절반)으로 침, 더 정확히 하려면 묶음 비용까지 계산
			a[5 - i] = CRIT_PAIR
			k = 0.5
		var t := a.duplicate()
		t[i] += 1
		var gn := (gold_part(t) / gold_part(a) - 1.0) * k / stat_cost(i)
		if gn > top:
			top = gn
			pick = i
	return pick


# 일괄 강화
func upgrade_all() -> int:
	var total := 0
	while true:
		var pick := best_stat()
		if pick < 0:
			break
		total += upgrade_stat(pick, 10 if gold > stat_cost(pick) * 1000.0 else 1)   # 환생 뒤 수천 레벨을 하나씩 고르면 화면이 멈춤
	return total


# 골드 상자: V₩1,100 "상한까지 채우기" (환생마다 재입고)
func gold_box_gain() -> Array:   # 골드 상자로 오르는 능력치 레벨 [공격력, 체력, 치명 확률, 치명 피해]
	return range(4).map(func(i): return maxi(old_cap(i) - int(stats[i]), 0))


func buy_gold_box() -> bool:
	if gold_box_stock <= 0 or won < GOLD_BOX_WON:
		return false
	won -= GOLD_BOX_WON
	spent_total += GOLD_BOX_WON
	gold_box_stock -= 1
	for i in range(4):
		stats[i] = maxi(int(stats[i]), old_cap(i))
	_cp = -1.0
	return true


# ── 승급 ────────────────────────────────────────────────────────
func stone_need() -> int:
	return CheatModel.stone_per_tier(tier)


func stones_rich() -> bool:   # 앞으로 10단을 오르고도 남음
	return stones >= range(tier, mini(tier + 10, CheatModel.MAX_TIER)).reduce(func(a, t): return a + CheatModel.stone_per_tier(t), 0)


func stones_spare() -> int:   # 100단까지 다 올라도 남는 승급석
	return maxi(stones - range(tier, CheatModel.MAX_TIER).reduce(func(a, t): return a + CheatModel.stone_per_tier(t), 0), 0)


func swap_stones() -> int:   # 남는 승급석 1개 = 다이아 1개
	var n := stones_spare()
	stones -= n
	gems += n
	return n


func can_promote() -> bool:
	return tier < CheatModel.MAX_TIER and best >= (tier + 1) * CheatModel.ZONE and stones >= stone_need()


# 지금 승급석·최고 기록으로 한 번에 오를 수 있는 단계 (일괄 승급)
func promote_target() -> int:
	var t := tier
	var st := stones
	while t < CheatModel.MAX_TIER and best >= (t + 1) * CheatModel.ZONE and st >= CheatModel.stone_per_tier(t):
		st -= CheatModel.stone_per_tier(t)
		t += 1
	return t


func promote() -> bool:
	if not can_promote():
		return false
	stones -= stone_need()
	tier += 1
	Daily.add(self, "promo")   # 미션 집계
	Packages.trigger(self, "pkg_tier")
	_cp = -1.0
	return true


func dungeon_available() -> bool:
	if tier >= CheatModel.MAX_TIER:   # 100단을 다 오르면 승급석을 쓸 곳이 없음
		return false
	return dungeon_runs < 1 + ticket_runs


func run_dungeon() -> bool:
	if not dungeon_available():
		return false
	stones += CheatModel.stone_per_day(tier)
	dungeon_runs += 1
	Daily.add(self, "dungeon")   # 일일 미션 집계
	return true


func buy_ticket() -> bool:
	if ticket_runs >= TICKETS_PER_DAY or won < STONE_TICKET_WON:
		return false
	won -= STONE_TICKET_WON
	spent_total += STONE_TICKET_WON
	ticket_runs += 1
	return true


# ── 상점 ────────────────────────────────────────────────────────
func is_diamond_product(id: String) -> bool:
	return id.begins_with("diamond_")


func max_affordable(id: String) -> int:
	if not products.has(id):
		return 0
	return int(won / products[id]["price"])


# 구매. 다이아 상품은 수량 지원, 영구 상품은 1회
func buy(id: String, qty: int = 1) -> bool:
	if not products.has(id) or qty <= 0:
		return false
	var p: Dictionary = products[id]
	if id in ONE_TIME:
		if owned[id]:
			return false
		qty = 1
	elif not is_diamond_product(id):
		return false
	var price: float = p["price"] * qty
	if won < price:
		return false
	won -= price
	spent_total += price
	if id in ONE_TIME:
		owned[id] = true
		_cp = -1.0
	else:
		gems += p["diamonds"] * qty
	return true


# ── 치트 메뉴 ───────────────────────────────────────────────────
func cheat_charge(amount: float) -> void:
	if amount > 0.0:
		won += amount
		charged_total += amount
		if first_cheat_sec < 0.0:
			first_cheat_sec = play_sec
			say("first_charge")
		if finale_phase >= 1 and finale_phase <= 4:
			finale_cheated = true   # 마왕전 중 충전


# 하루 종료 N번: 일일 초기화, 승급 던전 자동 소탕(입장권 자동 구매 포함), 골드 상자 재입고 (14 문서 2.3)
func cheat_end_day(n: int = 1) -> void:
	for _i in range(n):
		if first_cheat_sec < 0.0:
			first_cheat_sec = play_sec
		say("day_skip")
		_day_pass(true)
		days_skipped += 1


# 실제 날짜가 지났을 때 (저장 파일을 며칠 뒤에 불러옴). 치트 아님: 출석·상자 자동 수령 없음, 소탕은 자동
# 오프라인 보상 (13 문서 9장). 현재 스테이지 기준 골드만, 진행 없음. VIP 1 +1시간, VIP 10 +6시간
# 방치 재료 [다섯 조각 각, 다섯 재료 각, 룬]. 골드로 올린 능력치는 환생하면 사라져 방치로 남는 것이 없었음. 6시간 = 강화 던전 1회
var offline_items: Array = [0.0, 0.0, 0.0]


func idle_items(hours: float) -> Array:
	var u := Dungeons.max_level(self) * hours / 6.0
	return [floorf(u * Options.frag_gain(self) * Enhance.run_x(self, 1, Dungeons.max_level(self))), floorf(u * 0.2), floorf(u * 0.1)]


func _idle_due() -> Array:
	var a := idle_items(idle_paid / 3600.0)
	var b := idle_items(idle_sec / 3600.0)
	var r: float = OFFLINE_GEMS_H * Codex.eff(self, 30) / 3600.0
	var gm := floorf(r * idle_sec) - floorf(r * idle_paid)
	idle_paid = idle_sec
	var k := 1.0 + step_bonus(2)
	return [roundf(gm * k), range(3).map(func(i): return (b[i] - a[i]) * k)]


func _give_online() -> void:
	var k := 2.0 if Ads.skip(self) else 1.0   # 방치 보상 창도 광고 제거면 늘 2배
	var due := _idle_due()
	gems += due[0] * k
	idle_news += due[0] * k
	give_idle(due[1].map(func(x): return x * k))


func give_idle(it: Array) -> void:
	for s in SYS:
		frag[s] = float(frag[s]) + it[0]
		Options.add_mat(self, s, it[1])
	add_books(it[1] * Companions.BOOK_RATE)
	runes += it[2]


func add_books(n: float) -> void:   # 네 역할 훈련서를 고르게
	for r in range(books.size()):
		books[r] = float(books[r]) + n * Options.mat_gain(self) * Codex.eff(self, 8)


func exp_cards() -> Array:   # 돌아온 원정의 보상 칸. 부르면 비움
	var out := [[["cur_gem"], exp_news]]
	for i in range(6):
		out.append([["book_%d" % i if i < 4 else ["mat_2", "rune"][i - 4]], exp_mats[i]])
	exp_news = 0.0
	exp_mats.fill(0.0)
	return out.filter(func(x): return x[1] >= 1.0)


func idle_cards(it: Array, k := 1.0) -> Array:   # 보상 칸 (받은 것만). 한 칸의 그림 여럿은 그림마다 그 양
	var m: float = it[1] * k * Options.mat_gain(self)
	return [[["frag"], it[0] * k], [["mat_0", "mat_2", "mat_3", "mat_4"], m], [["book_0", "book_1", "book_2", "book_3"], m * Companions.BOOK_RATE * Codex.eff(self, 8)], [["rune"], it[2] * k]].filter(func(x): return x[1] >= 1.0)


func offline_reward(sec: float) -> float:
	var buffed := ad_gold_left
	ad_gold_left = maxf(0.0, ad_gold_left - maxf(sec, 0.0))   # 자리 비운 동안에도 흐름
	ad_atk_left = maxf(0.0, ad_atk_left - maxf(sec, 0.0))
	Unlocks.exp_pass(self, maxf(sec, 0.0) / 60.0)   # 보내 놓고 게임을 끄면 다음 날에도 그대로 남아 있던 원정
	if sec < OFFLINE_MIN_SEC:
		if sec > 0.0:
			_farm_gold(sec, true)
		return 0.0
	var cap := OFFLINE_MAX_SEC + vip_sum("idle") * 3600.0 + Options.offline_hours(self) * 3600.0   # 옵션 오프라인 시간
	cap *= Items.offline_mult(self) * Codex.offline_mult(self) * Companions.passive_mult(self, 3)
	var used := minf(sec, cap)
	var before := gold
	var hunts := _farm_gold(used, true)   # 사냥 횟수 받음
	gold += (gold - before) * (Codex.eff(self, 19) * (1.0 + step_bonus(2)) - 1.0)
	if ad_gold_left <= 0.0:
		gold += (gold - before) * minf(buffed / used, 1.0)
	var got := gold - before
	offline_gold = got
	spend_first = got > 0.0
	idle_sec += used
	var due := _idle_due()
	offline_gems = due[0]   # 장르 공통: 방치 보상에 골드 외 다이아도 (시간당 20, 12시간 240)
	gems += offline_gems
	offline_items = due[1]
	give_idle(offline_items)
	offline_span = [used, cap]   # 접속 보상 창의 한도 막대용
	offline_msg = "자리 비운 %d시간 %d분: 골드 +%s  (사냥 %s회)" % [int(used / 3600.0), int(fmod(used, 3600.0) / 60.0), NumFmt.korean(got), NumFmt.korean(hunts)]
	if offline_gems > 0.0:   # 방치 다이아도 한 줄 알림에
		offline_msg += "  · 다이아 +%s" % NumFmt.korean(offline_gems)
	if Items.offline_mult(self) * Codex.offline_mult(self) > 1.0:   # 모래시계로 늘어난 한도 안내
		offline_msg += "  · 도감 효과로 시간 한도 x%s" % NumFmt.korean(Items.offline_mult(self) * Codex.offline_mult(self))
	return got


# 접속 보상 2배 (광고 시청 연출 — 광고 제거를 샀으면 바로). 한 번만
func double_offline() -> float:
	var add := offline_gold
	gold += add
	gems += offline_gems   # 다이아도 2배
	offline_gems = 0.0
	give_idle(offline_items)
	offline_items = [0.0, 0.0, 0.0]
	offline_gold = 0.0
	return add


var _seen_at := 0.0   # 보상을 이미 셈한 시각과 날 (시계를 앞으로 돌렸다 되돌리면 지금보다 뒤)
var _seen_day := 0
var _far_day := 0   # 지금까지 본 가장 뒤의 날


# ponytail: 시계를 잘못 맞췄던 사람이 오래 막히지 않게 방치도 날짜도 하루까지만 기억 — 더 멀리 돌리면 여전히 샘 (서버가 있어야 막힘)
func seen(now: float) -> void:
	_seen_at = clampf(_seen_at, now, now + 86400.0)
	_far_day = maxi(_far_day, _seen_day)
	_seen_day = clampi(_seen_day, local_day(now), local_day(now) + 1)


static func local_day(unix: float, tz := int(Time.get_time_zone_from_system()["bias"])) -> int:
	return floori((unix + tz * 60.0) / 86400.0)


static func day_left() -> int:   # 다음 자정까지 초
	var now := Time.get_unix_time_from_system() + int(Time.get_time_zone_from_system()["bias"]) * 60.0
	return 86400 - int(now) % 86400


func real_days_passed(n: int) -> void:
	if n >= 3:   # 이틀 넘게 쉬고 돌아옴
		Packages.trigger(self, "lim_return")
	var rift_on := Passes.season_of(self) if Rift.active(self) else -1   # 오래 쉬면 지난 시즌의 균열에서 새 시즌의 균열로 바로 넘어옴
	for i in range(clampi(n, 0, 60)):
		_day_pass(false, i > 0)
	if Rift.active(self) and Passes.season_of(self) != rift_on:   # 자는 동안 열린 균열: 열린 자정부터 지금까지의 몫
		Rift.advance(self, (Rift.DAYS - Rift.days_left(self)) * 86400.0 + 86400.0 - day_left(), true)
	if n >= 3:
		Mailbox.send(self, "복귀 선물", "", minf((n - 1) * Mailbox.BACK_GEMS, Mailbox.BACK_MAX))


func _day_pass(auto: bool, away := false) -> void:   # away: 한 번도 켜지 않은 날
	cp_best = maxf(cp_best, cp())
	if not away:   # 소탕으로 채운 미션 상자까지. 켜지 않은 날의 소탕으로는 상자를 주지 않음
		_sweep_left(auto)
	if not auto and not batch_cheat:
		Mailbox.keep(self, "못 받은 보상", func():
			if not away:   # 켜고도 안 받은 출석
				Daily.claim_attend(self)
			Daily.claim_left(self))
	if away:
		_sweep_left(auto)
	Passes.bank(self, Daily.week_of(self, day + 1) != Daily.week_of(self, day))
	Mailbox.on_new_day(self)   # 접속 선물 우편
	Tutorial.keep_done(self)
	Daily.new_day(self, auto)   # 새 날 — (치트면 출석·상자 자동 수령) 후 미션 초기화
	day += 1
	if not batch_cheat:   # 30일이 바뀌면 안 받은 누적 결제 보상을 주고 새로 시작
		Packages.paid_month(self)
		Tutorial.skip_stuck(self)
	Passes.new_season_check(self, auto)
	if not batch_cheat:
		WorldOpen.tick(self)
	if Rift.active(self):
		if Rift.days_left(self) == Rift.DAYS:
			season_msg = "균열 토벌 시작"
	elif season_msg.begins_with("균열"):   # 오래 쉬는 동안 이미 끝남
		season_msg = ""
	gold_box_stock = maxi(gold_box_stock, 1)


func _sweep_left(auto: bool) -> void:
	if auto:
		Packages.cover(self, STONE_TICKET_WON * TICKETS_PER_DAY)   # 재설계 — 자동 구매도 결제창(0원) 경유 (V₩가 넉넉하면 변화 없음)
		while buy_ticket():
			pass
	while run_dungeon():
		pass
	if not batch_cheat:
		Dungeons.sweep_all(self)
	Unlocks.end_day(self)   # 레이드·탑·원정 자동 소탕 (26 문서 7장)
	dungeon_runs = 0
	ticket_runs = 0
	dg_runs = [0, 0, 0, 0, 0, 0, 0]


# ── 환생 ────────────────────────────────────────────────────────
func can_prestige() -> bool:   # 새로 얻는 것이 있을 때만
	return g - 1 > record_start and (rebirth_points() > 0 or (marks < Formulas.mark_cap(tier) and marks_gain() > 0))


# 환생이 주는 특성 포인트: 새로 넘긴 스테이지만큼. 잘게 나눠 환생해도 합계가 같음 (150마다 1점, 첫 10점 뒤로는 550마다 1점)
func rebirth_points() -> int:
	return maxi(points_at(g - 1) - points_at(record_start), 0)


static func points_at(b: int) -> int:
	return b / 150 if b < 1500 else 10 + (b - 1500) / 550


const FIRST_MARKS := 20   # 첫 환생에 더 주는 증표. 1-2000 을 넘겨야 받아 너무 이른 환생을 권하지 않음


func marks_gain() -> int:
	return Formulas.marks_from(g - 1, record_start) + (FIRST_MARKS if loops == 0 and g > 2000 else 0)


func marks_preview() -> int:
	return mini(Formulas.mark_cap(tier) - marks, marks_gain()) if can_prestige() else 0


const CLIMB_SPEED := 3.0   # 환생 뒤 전 기록까지 다시 오르는 동안의 전투 속도


func climb_speed() -> float:
	return CLIMB_SPEED * Codex.eff(self, 28) if g <= record_start else 1.0


func start_stage() -> int:
	var frac := 0.5 if traits.has("start2") else (0.25 if traits.has("start1") else 0.0)
	return maxi(1, int(record_start * frac) / CheatModel.BOSS_EVERY * CheatModel.BOSS_EVERY + 1) if frac > 0.0 else 1


const FIRST_REBIRTH_GEMS := 3000.0


func prestige() -> bool:
	if not can_prestige():
		return false
	cp_best = maxf(cp_best, cp())   # 리그는 환생 전 전투력으로
	marks = mini(Formulas.mark_cap(tier), marks + marks_gain())
	trait_points_earned += rebirth_points()
	say("prestige")
	Daily.add(self, "record")   # 일일 미션 집계
	loop_log.append([play_sec, best])
	record_start = best
	g = start_stage()
	Codex.mon_pass(self, g - 1)
	stats = [0, 0, 0, 0]
	gold = 0.0
	gold_box_stock += 1
	if loops == 0 and not batch_cheat:
		gems += FIRST_REBIRTH_GEMS
	loops += 1
	Packages.trigger(self, "lim_rebirth")
	blocked = false
	farming = false   # 환생 직후 "막힘" 표시가 남지 않게
	_carry = 0.0
	_cp = -1.0
	if traits.has("batch"):
		_auto_batch()
	return true


# ── 특성 트리 ───────────────────────────────────────────────────
func trait_points() -> int:
	var spent := repeat_count
	for id in traits:
		spent += TRAITS[id]["cost"]
	return trait_points_earned - spent


static func trait_total() -> int:   # 특성을 전부 배우는 데 드는 포인트
	var n := 0
	for id in TRAITS:
		n += int(TRAITS[id]["cost"])
	return n


func can_buy_trait(id: String) -> bool:
	if traits.has(id) or trait_points() < TRAITS[id]["cost"]:
		return false
	for r in TRAITS[id]["req"]:
		if not traits.has(r):
			return false
	return true


func buy_trait(id: String) -> bool:
	if not can_buy_trait(id):
		return false
	traits[id] = true
	if id == "batch":
		_batched_world = pool_world()   # 구매 순간에 한꺼번에 소환하지 않고 다음 회차·월드부터 적용
	return true


func step_bonus(k: int) -> float:   # 특성 강화 단계 보상 (k: 0 보스 피해, 1 던전 보상, 2 방치 보상)
	return STEP_PCT[k] * step_pick[k]


func step_left() -> int:   # 아직 고르지 않은 단계
	return int(repeat_count) / REPEAT_STEP - int(step_pick[0] + step_pick[1] + step_pick[2])


func pick_step(k: int) -> bool:
	if step_left() <= 0:
		return false
	step_pick[k] += 1
	return true


func reset_steps() -> bool:
	if gems < STEP_RESET or step_pick == [0, 0, 0]:
		return false
	gems -= STEP_RESET
	step_pick = [0, 0, 0]
	return true


func repeat_available() -> bool:
	for id in TRAIT_ORDER:
		if not traits.has(id):
			return false
	return trait_points() >= 1


func buy_repeat() -> bool:
	if not repeat_available():
		return false
	repeat_count += 1
	_cp = -1.0
	return true


# 새 월드에 들어갈 때 한 번 무료로 전부 되돌려 다시 찍을 수 있다
func respec() -> bool:
	if not respec_free:
		return false
	traits.clear()
	repeat_count = 0
	step_pick = [0, 0, 0]
	_cp = -1.0
	respec_free = false
	return true


func dash_speed() -> float:
	return CheatModel.DASH_PER_SEC * event_dash_mult()


# ── 일괄 처리 · ★5까지 · 자동 환생 ──────────────────────────────
func pool_top() -> int:
	return Formulas.max_grade(pool_world())


# 다이아가 모자라면 치트로 V₩를 충전해 다이아를 산다
func _buy_gems_with_cheat(amount: float) -> void:
	var qty := int(ceil(amount / products["diamond_1"]["diamonds"]))
	var price: float = qty * products["diamond_1"]["price"]
	if won < price:
		cheat_charge(price - won)
	buy("diamond_1", qty)


# "★5까지": 현재 풀 최고 등급이 ★5(16장)가 될 때까지. 다이아가 모자라면 실행하지 않고 부족분을 알림 (use_cheat 이면 충전·구매까지)
func summon_star5(s: int, use_cheat := false) -> Dictionary:
	var top := pool_top()
	var need := maxi(0, Formulas.STAR_COPIES[-1] - holdings[s][top])
	if need == 0:
		return {"done": true}
	var n := PullSampler.pulls_until_star5(_rng, pool_world(), need)
	var cost := float(n) * PULL_GEMS
	if gems < cost:
		if not use_cheat:
			return {"short": cost - gems}
		_buy_gems_with_cheat(cost - gems)
	gems -= cost
	total_pulls += n
	var got := PullSampler.sample_pulls(_rng, n - need, pool_world(), true)
	got[top] += need
	for k in range(got.size()):
		holdings[s][k] += got[k]
	_cp = -1.0
	return {"system": s, "n": n, "got": got}


func _auto_batch() -> void:
	var n0 := total_pulls
	var h0 := Companions.discovered(self)
	run_batch(batch_on, false)
	Companions.sync(self)
	batch_heroes += Companions.discovered(self) - h0
	batch_news += int(total_pulls - n0)


func run_batch(pulls := true, spend_runes := true) -> void:   # 저절로 도는 환생은 룬을 남겨 직접 돌리게 함
	if batch_cheat:
		for id in ONE_TIME:   # 배속·광고 제거·외형은 한 번만 사면 되는 영구 상품
			if not owned[id]:
				if won < products[id]["price"]:
					cheat_charge(products[id]["price"] - won)
				buy(id)
		for s in range(Formulas.SYSTEM_COUNT):
			summon_star5(s, true)
		if gold_box_stock > 0:
			if won < GOLD_BOX_WON:
				cheat_charge(GOLD_BOX_WON - won)
			buy_gold_box()
	else:
		if pulls:
			summon_all_max()
			var rr := 0
			while grade_tickets() > 0:   # 일괄 처리: 등급 선택권을 종류마다 돌려가며 사용
				use_grade_ticket(SYS[rr % SYS.size()])
				rr += 1
		sumlv_auto()   # 소환 레벨 자동 상승
		Enhance.auto(self)   # 분해·강화 (치트 경로는 쓰지 않음)
		Options.auto(self, spend_runes)   # 전용 장비·옵션 자동
		grow_collections()   # 도감·영웅 조각 강화
	upgrade_all()


# 도감 일괄 강화 + 영웅 일괄 별 강화. 편성은 빈칸만 채우고 직접 세운 영웅은 바꾸지 않음
func grow_collections() -> void:
	Codex.upgrade_all(self)
	Companions.fill(self)
	Companions.grow_all(self)
	Companions.bond_all(self)


func _cheat_used() -> bool:
	return charged_total > 0.0 or days_skipped > 0


func _auto() -> void:
	if pool_world() > _batched_world:
		_batched_world = pool_world()
		_auto_batch()
	if not traits.has("auto") or not auto_on or auto_hold:
		return
	# 승급 시험 자동: 치트를 쓰는 중이면 승급석이 찰 때까지 하루 종료
	if tier < CheatModel.MAX_TIER and best >= (tier + 1) * CheatModel.ZONE:
		if stones < stone_need() and auto_cheat_days and _cheat_used():
			var n := 0
			while stones < stone_need() and n < 9999:
				if batch_cheat and auto_tickets and won < TICKETS_PER_DAY * STONE_TICKET_WON:
					cheat_charge(TICKETS_PER_DAY * STONE_TICKET_WON - won)   # 입장권 값까지 충전해 하루 3회 소탕
				cheat_end_day(1)
				n += 1
		var promoted := 0
		while can_promote():
			promote()
			promoted += 1
		if promoted > 0:
			promo_news += promoted
			upgrade_all()
	# 환생: 기록을 넘긴 뒤 보스 앞에서 압도 비율이 기준 미만이면 (증표가 상한이면 쉼)
	if is_boss() and marks_preview() > 0 and (marks_preview() >= mini(marks_gain(), AUTO_MARKS) or tier >= CheatModel.MAX_TIER) and ratio() < auto_ratio:
		if spend_first:   # 방금 받은 방치 골드는 환생으로 사라지기 전에 쓰고, 그래도 막히면 환생
			spend_first = false
			if upgrade_all() > 0 and ratio() >= auto_ratio:
				return
		var got := marks_preview()
		if prestige():
			rebirth_news += got


# ── 엔딩 리포트 "원정 기록" (16 문서 3장). 가상 결제액 최소 환산식(3.2)은 차기, 지금은 실제 충전·사용액만 ──
static func fmt_time(sec: float) -> String:
	var m := int(sec / 60.0)
	if m < 60:   # "0시간 45분" → "45분"
		return "%d분" % m
	return "%d시간" % (m / 60) + (" %d분" % (m % 60) if m % 60 > 0 else "")


func report_lines() -> Array:
	var L: Array = []
	L.append("=== 원정 기록 ===")
	L.append("결과: %s" % ("마왕 처치 (10-5000)" if ended else "진행 중 (%s)" % Formulas.label(g)))
	L.append("실제 플레이 시간: %s" % fmt_time(play_sec))
	L.append("흐른 게임 시간: %d일" % day)
	L.append("총 소환: %s회" % NumFmt.korean(total_pulls))
	L.append("구매한 패키지 정가 합계: ₩%s (실제 결제 0원)   VIP %d" % [NumFmt.korean(spent_total), vip_level()])
	if demon_bought:
			L.append("마왕의 상점 패키지: 구매 (아무 효과 없음)")
	L.append("월정액 환산: %d개월   건너뛴 광고: %s회" % [ceili(day / 30.0), NumFmt.korean(day * 60.0)])
	L.append("환생: %d회 (%d회차)   승급 %d단" % [loops, loops + 1, tier])
	L.append("돌발 이벤트: %d / %d" % [ev_done, ev_shown])
	L.append("업적: %d개 달성" % ach_done.size())
	L.append("레이드: %d회   무한의 탑: %d층   원정: %d회" % [raid_total, tower_floor, exp_total])
	if finale_phase > 0 or ended:
		L.append("마왕의 일격: %d회 맞음 (놓친 [막기])" % demon_paid)
	if ended:
			L.append("무과금으로 매일 30분: 2년 이상")
	return L


# ── 저장 / 불러오기 ─────────────────────────────────────────────
const SAVE_VERSION := 1
const PULL_LOG := 30
const SAVE_FIELDS := ["won", "nick", "gems", "gold", "stones", "holdings", "stats", "tier", "marks", "g", "best", "max_g", "record_start", "day", "loops",
		"dungeon_runs", "ticket_runs", "gold_box_stock", "owned", "auto_tickets", "charged_total", "spent_total", "vip_gift", "days_skipped",
		"traits", "repeat_count", "trait_points_earned", "respec_free", "farming", "auto_on", "batch_on", "auto_cheat_days", "batch_cheat",
		"ev_shown", "ev_done", "ev_by_type", "ev_shown_by_type", "play_sec", "idle_sec", "idle_paid", "hero_exp", "total_pulls", "first_cheat_sec", "loop_log", "ended",
		"season_idx", "season_banked", "season_owned", "season_claimed", "growth_claimed", "growth_bought", "cp_best", "demon_bought", "shop_bought", "ach_done", "ach_due", "ms_paid", "weekly", "weekly_chests", "race_claimed", "runes", "train", "dg_runs", "dg_stat", "sumlv", "sum_exp", "wish", "wish_gauge", "wish_day", "opts", "opt_locks", "opt_pity", "item_lv", "codex", "codex_conv", "comp", "comp_shard", "comp_party", "books", "hero_floor", "hero_teams", "formation", "codex_claimed", "item_extra", "item_tickets", "enh", "frag", "mats", "hero_count", "hero_season", "pig", "mileage", "tickets_used", "bonus_tickets", "tk", "ads_watched", "wopen_world", "wopen_day", "wopen_season", "wopen_sdone", "wopen_claimed", "wprog", "daily", "daily_chests", "attend_count", "attend_day", "quest_idx", "quest_got", "unlock_got", "skill_auto", "boss_auto", "speed_on", "stat_auto", "raid_runs", "raid_best", "raid_weak", "raid_peak", "pet_pick", "raid_total", "tower_runs", "tower_floor", "tower_total", "exp_teams", "exp_roles", "exp_clock", "mine_cycles", "exp_total",
		"pity", "limits", "wish_hero", "dg_lv", "step_pick",
		"shop_seen",
		"season_buys",
		"rift",
		"pay_mon",
		"pull_log",
		"title",
		"bonds",
		"paid_total", "pkg_buys",
		"ad_gold_left", "ad_atk_left",
		"finale_phase", "finale_left", "demon_paid", "finale_cheated", "mails_seen", "mail_choices", "mail_blocked", "cutscene_seen", "inbox", "inbox_world", "subs", "mon_kills"]


func to_dict() -> Dictionary:
	seen(Time.get_unix_time_from_system())
	var d := {"version": SAVE_VERSION, "saved_unix": _seen_at, "seen_day": _seen_day, "far_day": _far_day, "ticket_ask": true}
	for f in SAVE_FIELDS:
		d[f] = get(f)
	return d


# 기기를 바꿀 때 쓰는 이전 코드: 저장을 눌러 담은 글
func to_code() -> String:
	return "CH1." + Marshalls.raw_to_base64(JSON.stringify(to_dict()).to_utf8_buffer().compress(FileAccess.COMPRESSION_GZIP))


static func from_code(code: String) -> Dictionary:   # 이전 코드가 아니거나 잘렸으면 빈 것 / 저장한 시각까지 그대로 돌려줌
	var b := code.strip_edges().replace("\n", "").replace("\r", "").replace(" ", "")
	b = b.substr(maxi(b.find("CH1."), 0))   # 앞에 붙은 글은 버림
	if not b.begins_with("CH1.") or b.length() % 4 != 0 or RegEx.create_from_string("^CH1\\.[A-Za-z0-9+/]+=*$").search(b) == null:
		return {}
	var js := JSON.new()
	if js.parse(Marshalls.base64_to_raw(b.substr(4)).decompress_dynamic(8000000, FileAccess.COMPRESSION_GZIP).get_string_from_utf8()) != OK or not js.data is Dictionary or not js.data.has_all(["version", "day", "holdings"]):
		return {}
	return js.data


# 모르는 필드는 무시하고, 없는 필드는 기본값을 유지한다 (세이브 버전 대응)
func from_dict(d: Dictionary) -> void:
	for f in SAVE_FIELDS:
		if not d.has(f):
			continue
		var v = d[f]
		match f:
			"holdings":
				for s in range(mini(v.size(), holdings.size())):
					for k in range(mini(v[s].size(), holdings[s].size())):
						holdings[s][k] = int(v[s][k])
			"mon_kills":
				for i in range(mini(v.size(), mon_kills.size())):
					mon_kills[i] = int(v[i])
			"codex_conv":   # 장비·유물 도감 변환 기록 (int 로)
				for s in range(mini(v.size(), codex_conv.size())):
					for k in range(mini(v[s].size(), codex_conv[s].size())):
						codex_conv[s][k] = int(v[s][k])
			"daily_chests", "weekly_chests", "race_claimed", "wopen_claimed", "codex_claimed":
				var got := []
				for x in v:
					if not got.has(int(x)):   # 이미 두 번 받은 저장의 중복도 정리
						got.append(int(x))
				set(f, got)
			"comp_shard":
				comp_shard.clear()
				for k in v:
					comp_shard[k] = int(v[k])
			"rift":
				rift = Rift.from_save(v)
			"weekly":
				weekly = v
				if v.has("bingocells"):   # 연 빙고 칸: 정수로 되돌리고, 두 번 열린 저장은 한 번으로
					var cells := []
					for x in v["bingocells"]:
						if not cells.has(int(x)):
							cells.append(int(x))
					weekly["bingocells"] = cells
			"step_pick":
				step_pick = v.map(func(x): return int(x))
			"tk":
				for i in range(mini(v.size(), tk.size())):
					tk[i] = int(v[i])
			"stats":
				for i in range(mini(v.size(), 4)):
					stats[i] = int(v[i])
			"nick":   # 빈 이름·긴 이름 방지
				var nn := str(v).strip_edges().left(8)
				nick = nn if nn not in ["", "용사"] else "후원자"   # 옛 기본 이름도 바꿈
			"owned":
				for k in v:
					if owned.has(k):
						owned[k] = bool(v[k])
			"traits":
				traits.clear()
				for k in v:
					if TRAITS.has(k):
						traits[k] = true
			"stones", "tier", "marks", "g", "best", "max_g", "record_start", "day", "loops", "dungeon_runs", "ticket_runs", "gold_box_stock", "days_skipped", "repeat_count", "trait_points_earned", "ev_shown", "ev_done", "finale_phase", "demon_paid", "mails_seen", "raid_runs", "raid_total", "tower_runs", "tower_floor", "tower_total", "hero_floor", "mine_cycles", "exp_total", "attend_count", "attend_day", "quest_idx", "quest_got", "unlock_got", "season_idx", "season_banked", "season_owned", "hero_count", "hero_season", "ads_watched", "mileage", "tickets_used", "bonus_tickets", "dg_stat", "wopen_world", "wopen_day", "wopen_season":
				set(f, int(v))
			_:
				set(f, v)
	if d.has("skill_pick"):   # 옛 저장: 모험단 스킬을 없애기 전. 스킬 전수서는 동료 모집권으로 바꿔 줌
		tk[2] += tk[1]
		tk[1] = 0
		unlock_got -= int(unlock_got > 7) + int(unlock_got > 11)
		for k in codex.keys():
			if Codex.item(k).is_empty():
				codex.erase(k)
		if not batch_cheat:
			holdings[1].fill(0)
			codex_conv[1].fill(0)
	if not d.has("mon_kills"):   # 옛 저장: 지나온 스테이지만큼은 잡은 것으로
		mon_kills.fill(0)
		Codex.mon_pass(self, best)
	if d.has("comp") and not d.has("comp_shard"):
		Companions.scale_old(self)
	if not d.has("books"):
		Companions.merge_old(self)
	if not d.has("wopen_sdone"):
		wopen_sdone = season_idx + 1
	for k in comp.keys():   # 지금은 없는 영웅
		if Companions.info(k).is_empty():
			comp.erase(k)
	comp_party = comp_party.filter(func(id): return comp.has(id))
	if not Companions.owned(self, Companions.HERO):   # 옛 저장: 용사가 늘 함께 싸우던 때
		Companions.give_hero(self)
	while dg_lv.size() < Dungeons.NAMES.size():   # 옛 저장: 뒤에 넣은 던전
		dg_lv.append(0)
	Options.fix_old(self)
	if not d.has("step_pick"):   # 옛 저장: 차례로 오르던 대로
		step_pick = [0, 1, 2].map(func(k): return (int(repeat_count) / REPEAT_STEP + 2 - k) / 3)
	if not d.has("dg_lv"):   # 옛 저장: 지금 레벨까지는 깬 것으로
		dg_lv.fill(Dungeons.max_level(self))
	if not d.has("ticket_ask"):   # 옛 저장은 고르지 않았는데도 켜져 있으므로 한 번 끔
		auto_tickets = false
	if not d.has("sum_exp") and d.has("frag"):   # 옛 저장: 조각으로 올릴 수 있던 만큼은 그대로 이어 줌
		for s in range(sum_exp.size()):
			sum_exp[s] = minf(float(frag[s]), sumlv_cost(s))
	for s in range(codex_conv.size()):   # 분해 뒤 도감 기준이 보유 수보다 크게 남은 옛 저장 고침
		for k in range(codex_conv[s].size()):
			codex_conv[s][k] = mini(int(codex_conv[s][k]), int(holdings[s][k]))
	_cp = -1.0
	_batched_world = pool_world()
	_carry = 0.0


# 임시 파일에 다 쓴 뒤 교체하고, 직전 저장은 .bak 으로 보관 (19 문서 2장)
func save_to(path_str: String, data := {}) -> bool:   # data: 옮겨 온 기록을 그대로 씀
	var tmp := path_str + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	var txt := JSON.stringify(to_dict() if data.is_empty() else data)
	if not f.store_string(txt):
		return false
	f.close()
	if FileAccess.get_file_as_string(tmp) != txt:   # 저장 공간이 모자라 잘린 글로 본 기록을 덮지 않게
		return false
	if FileAccess.file_exists(path_str):
		DirAccess.copy_absolute(path_str, path_str + ".bak")
		var old := path_str + ".day"   # .bak 은 1분 전 것이라 함께 상하면 새 게임으로 시작했음 → 하루 한 번 따로 보관
		if not FileAccess.file_exists(old) or local_day(FileAccess.get_modified_time(old)) != local_day(Time.get_unix_time_from_system()):
			DirAccess.copy_absolute(path_str, old)
	return DirAccess.rename_absolute(tmp, path_str) == OK


func load_from(path_str: String, loaded := Callable()) -> bool:   # loaded: 지난 날을 셈하기 전에 부름 (받은 것을 견주려고)
	for p in [path_str, path_str + ".bak", path_str + ".day"]:   # 손상 시 직전 백업으로
		if not FileAccess.file_exists(p):
			continue
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(p))
		if parsed is Dictionary and parsed.has_all(["version", "day", "holdings"]) and parsed["holdings"] is Array:   # 내용이 빠진 저장도 백업으로
			if p != path_str:
				DirAccess.copy_absolute(p, path_str)   # 상한 파일이 다음 저장 때 백업을 덮지 않게
			from_dict(parsed)
			if loaded.is_valid():
				loaded.call()
			if parsed.has("saved_unix"):   # 저장 뒤 지난 실제 날짜만큼 하루가 지난다
				var now := Time.get_unix_time_from_system()
				_seen_at = float(parsed["saved_unix"])
				_seen_day = int(parsed.get("seen_day", local_day(_seen_at)))
				var away := now - _seen_at
				Rift.advance(self, away, true)   # 날이 넘어가기 전에. 마지막 날 끈 사람의 몫까지
				_far_day = maxi(int(parsed.get("far_day", 0)), _seen_day)
				var gone := local_day(now) - _seen_day
				if local_day(now) >= _far_day:   # 방전 뒤 2020년으로 켜졌다 바로잡힌 시계: 그사이 몇 년을 지난 날로 세지 않음
					gone = mini(gone, maxi(local_day(now) - _far_day, 1))
				real_days_passed(gone)
				offline_reward(away)
				seen(now)
			return true
	if FileAccess.file_exists(path_str):   # 셋 다 상함: 새 게임이 덮기 전에 남겨 둠
		DirAccess.copy_absolute(path_str, path_str + ".bad")
	return false
