# Added: 플레이어가 직접 플레이하는 게임 규칙 (UI 없음). 수직 슬라이스 1차: 전투·소환·골드 능력치·승급·상점·치트·환생.
#        규칙 원본: 03 전투, 04 전투력, 09 성장, 10 소환, 11 상점, 14 치트·환생 문서. 수치 상수는 Formulas / CheatModel 과 공유.
#        한계(차기): V₩·다이아는 double (1e20 잔액에서 소액 차감이 안 되는 문제는 큰 수 타입으로 교체 예정, 19 문서 4장).
class_name PlayerGame
extends RefCounted

const SYSTEM_NAMES := ["장비", "스킬", "동료", "펫", "유물"]
# const GRADE_NAMES := ["일반", "고급", "희귀", "영웅", "전설", "신화", "고대", "영원", "초월", "불멸", "천상", "태초", "혼돈", "심연", "무한"]   # Removed: 방치형 표기(SSR/UR)로 교체
const GRADE_NAMES := ["일반", "고급", "희귀", "영웅", "전설", "SSR", "UR", "UR+", "LR", "LR+", "MR", "MR+", "EX", "EX+", "EX++"]   # Modified: 월드가 열릴 때마다 한 단계 높은 신규 등급(UR, UR+...)이 소환 풀에 추가됨
const STAT_NAMES := ["공격력", "체력", "치명 확률", "치명 피해"]
const BASE_CP := 6.9
const PULL_GEMS := 100
const GEMS_PER_WON := 0.1            # V₩1,000 = 다이아 100 = 소환 1회
const GOLD_COST_BASE := 100.0
const GOLD_COST_R := 1.02
const CRIT_CAP := 300
const CRITDMG_CAP := 150
const GOLD_BOX_WON := 1100.0
# Removed: const STONE_TICKET_WON := 5500.0
const STONE_TICKET_WON := 1100.0   # Modified: P-4 — 승급석 패키지와 같은 값
const TICKETS_PER_DAY := 2
const START_GEMS := 37000.0 # Modified: 60000 → 37000 (40개 시드 측정으로 15분 첫 벽 중앙값을 문서의 1-750 근처로 맞춤)         # 신규 1일차 소환권(시스템당 100회) + 튜토리얼 보상 (시뮬레이션 F2P_PULLS_FIRST15 = 120회)
# Removed: const ONE_TIME := ["speed2x", "ad_remove", "costume", "wings", "mount"]
# Removed: const ONE_TIME := ["speed2x", "ad_remove", "costume", "wings"]   # Modified: C-340 — 탈것 없앰 (탄 채로 움직이는 동작이 없음)
const ONE_TIME := ["speed2x", "ad_remove"]   # Modified: C-346 — 왕관·날개 없앰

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
# Removed: var owned := {"speed2x": false, "ad_remove": false, "costume": false, "wings": false, "mount": false}
# Removed: var owned := {"speed2x": false, "ad_remove": false, "costume": false, "wings": false}   # Modified: C-340 — 탈것 없앰 (탄 채로 움직이는 동작이 없음)
var owned := {"speed2x": false, "ad_remove": false}   # Modified: C-346 — 왕관·날개 없앰
# Removed: var auto_tickets := true
var auto_tickets := false   # Modified: C-408 — 결제한 적 없는 플레이어가 다음 날 켜면 매일 11,000원어치를 산 것으로 되어 VIP 가 오르던 것. 설정에서 켤 수 있음
#    # 하루 종료 때 승급 던전 입장권 자동 구매 (14 문서 2.3 자동 구매 목록 기본값)
var charged_total := 0.0     # 치트로 충전한 V₩
var spent_total := 0.0       # 상점에서 쓴 V₩
var paid_total := 0.0        # Added: 결제창에서 실제로 낸 금액 (재설계: 0원 결제라 보통 0)
var limits := {}             # Added: BM — 한정 패키지 id → [닫히는 시각, 대상, 몇 번째]
var pity := {}               # Added: BM — 짧은 천장에 쌓인 횟수 "종류_번째" → 횟수
var pkg_buys := {}           # Added: 패키지 구매 기록 id → [기간 키, 횟수] (Packages)
var days_skipped := 0
var blocked := false
var ended := false
var products := {}           # id → {name, price, diamonds}

# Added: 환생 특성 트리 (21 문서 3장, 30 문서 8.3). 포인트 = 기록을 넘긴 환생 1회당 1점
const TRAITS := {
	# Removed: "batch": {"name": "일괄 처리", "cost": 1, "req": [], "desc": "환생 후 소환·골드 강화를 자동으로"},   # Modified: 치트 문구 삭제
	# Removed: "batch": {"name": "일괄 처리", "cost": 1, "req": [], "desc": "환생 후 소환·강화 자동"},   # Modified: C-47
	"batch": {"name": "일괄 처리", "cost": 1, "req": [], "desc": "환생 때 강화"},   # Modified: C-518 — 환생·새 월드에서만 도는데 늘 도는 것처럼 적혀 있던 것 / C-275 — 한 단어만 다음 줄로 넘어가던 것
	# Removed: "start1": {"name": "출발 지점 I", "cost": 2, "req": [], "desc": "이전 최고 기록의 25% 지점에서 시작"},
	# Removed: "start1": {"name": "출발 지점 I", "cost": 2, "req": [], "desc": "기록의 25%에서 시작"},   # Modified: C-47 — 글 줄임
	"start1": {"name": "출발 지점 I", "cost": 2, "req": [], "desc": "기록 25%부터"},   # Modified: C-275 — 한 단어만 다음 줄로 넘어가던 것
	# Removed: "auto": {"name": "자동 환생", "cost": 3, "req": ["batch"], "desc": "기록을 넘긴 뒤 보스 압도 비율이 기준 미만이면 환생, 승급 시험 자동"},
	# Removed: "auto": {"name": "자동 환생", "cost": 3, "req": ["batch"], "desc": "환생·승급 시험 자동"},   # Modified: C-24 — 글 줄임
	"auto": {"name": "자동 환생", "cost": 3, "req": ["batch"], "desc": "환생·승급 자동"},   # Modified: C-275 — 한 단어만 다음 줄로 넘어가던 것
	# Removed: "start2": {"name": "출발 지점 II", "cost": 4, "req": ["start1"], "desc": "이전 최고 기록의 50% 지점에서 시작"},
	# Removed: "start2": {"name": "출발 지점 II", "cost": 4, "req": ["start1"], "desc": "기록의 50%에서 시작"},   # Modified: C-47 — 글 줄임
	"start2": {"name": "출발 지점 II", "cost": 4, "req": ["start1"], "desc": "기록 50%부터"},   # Modified: C-275 — 한 단어만 다음 줄로 넘어가던 것
	# Removed: "path": {"name": "길 선택", "cost": 5, "req": ["auto"], "desc": "방치의 길(질주 x1.15, 돌발 이벤트 없음) / 손의 길(돌발 이벤트 버프 효과 2배)"},
	# Removed: "path": {"name": "길 선택", "cost": 5, "req": ["auto"], "desc": "방치의 길: 질주 x1.15 / 손의 길: 돌발 버프 2배"},   # Modified: C-24 — 글 줄임
	# C-211 — 길·시련 없앰
	# Removed: "path": {"name": "길 선택", "cost": 5, "req": ["auto"], "desc": "방치의 길·손의 길"},   # Modified: C-47 — 효과는 아래 버튼에
	# Removed: "trial": {"name": "시련 개방", "cost": 2, "req": ["auto"], "desc": "시련 4종(걸어서·맨몸·홀로·강적): 새 회차 시작 때 고르고, 기록을 갱신하면 첫 완료마다 포인트 1 + 칭호"},
	# Removed: "trial": {"name": "시련 개방", "cost": 2, "req": ["auto"], "desc": "시련 4종 개방"},   # Modified: C-24 — 글 줄임
}
# Removed: const TRAIT_ORDER := ["batch", "start1", "auto", "start2", "path", "trial"]
const TRAIT_ORDER := ["batch", "start1", "auto", "start2"]   # Modified: C-211 — 길·시련 없앰 (쓴 포인트는 저절로 돌아옴)
# C-211 — 길·시련 없앰
# Removed: const TRIAL_GEMS := 1000.0   # Added: C-194
# Removed: const REPEAT_MAX := 20   # P-8 — 한 달이면 다 배우고, 승급 상한에 걸리면 증표 +1%는 뜻이 없던 것
const REPEAT_STEP := 10   # Added: C-459 — 특성 강화 10번마다 보스 피해, 골드, 방치 시간이 번갈아 한 단계
const STEP_PCT := [0.10, 0.20, 0.10]   # Added: C-459 — 한 단계에 오르는 비율 (보스 피해, 골드 획득, 방치 시간)
const REPEAT_MULT := 1.05   # Added: P-8 — 특성을 다 배운 뒤 1포인트마다 전투력 배수 (끝없음)
var traits := {}                 # 구매한 노드 id → true
var repeat_count := 0            # 반복 노드 "증표 +1%" 횟수 (최대 20)
var trait_points_earned := 0
var respec_free := false         # 새 월드 진입 시 무료 재배치
# C-211 — 길·시련 없앰
# Removed: var path := ""                   # "idle" | "hand" | ""
var batch_on := true   # Added: C-192 — 환생·새 월드에서 저절로 소환·강화 (다이아를 쓰므로 끌 수 있게)
var rebirth_news := 0   # Added: C-359 — 저절로 환생해 얻은 증표 알림 (저장 안 함)
var promo_news := false   # Added: C-629 — 저절로 승급했는지 (화면에 알리고 끔, 저장 안 함)
var batch_news := 0   # Added: C-192 — 저절로 소환한 횟수 알림 (저장 안 함)
var auto_on := true
var auto_ratio := 4.0            # 자동 환생 기준 압도 비율 (2·4·8 중 선택)
var auto_cheat_days := true      # 승급석이 모자라면 필요한 만큼 하루 종료 (치트를 쓴 적이 있을 때만)
var batch_cheat := false         # 일괄 처리가 치트(충전·구매·골드 상자)까지 수행

# Added: 돌발 이벤트 (24 문서). 조작 미니게임은 차기이고 지금은 [처리] 한 번 클릭 = 성공
const EVENTS := {
	"goblin": {"name": "보물 고블린", "gems": 100.0, "box": 0, "buff": "cp"},
	# Removed: "intruder": {"name": "보스 난입", "gems": 100.0, "box": 1, "buff": "cp"},
	"intruder": {"name": "보스 난입", "gems": 200.0, "box": 0, "buff": "cp"},   # Modified: C-188 — 골드 상자는 유료 상품 재고일 뿐이라 다이아로
	"rift": {"name": "결계 균열", "gems": 0.0, "box": 0, "buff": "dash"},
	"merchant": {"name": "떠돌이 상인", "gems": 100.0, "box": 0, "buff": "dash"},
	"fairy": {"name": "상점 요정의 부탁", "gems": 100.0, "box": 0, "buff": "cp"},
}
const WALL_EVENTS := 3   # Added: C-169 — 막혀 있을 때 하루에 나오는 수 (일일 2회, 주간 20회를 채울 만큼)
const EVENT_LIFE := 30.0          # 카드가 떠 있는 시간 (설정으로 2배 가능)
var event_time_mult := 1.0
var event := {}                   # 지금 떠 있는 이벤트 {id, left}
var buff_cp_left := 0.0
var ad_gold_left := 0.0          # Added: 광고 골드 버프 남은 시간 (초)   # Modified: C-339 — 저장함
var ad_atk_left := 0.0           # Added: 광고 공격력 버프 남은 시간 (초)   # Modified: C-339 — 저장함
var buff_dash_left := 0.0
var ev_shown := 0
var ev_done := 0
var ev_by_type := {}              # id → 처리 수
var ev_shown_by_type := {}
# Added: 엔딩 리포트용 집계 (16 문서 3장)
var play_sec := 0.0
var nick := "용사"   # Added: 닉네임 (프로필·전투 이름표, 최대 8자)
var coupons := []   # Added: 사용한 쿠폰 코드 (daily.gd COUPONS)
var hero_exp := 0.0   # Added: 용사 경험치 (스테이지 처치마다 쌓임, 표시용 — 전투력엔 영향 없음)
var total_pulls := 0.0
var first_cheat_sec := -1.0       # 치트를 처음 쓴 시점 (실제 시간, 초). -1 = 사용 안 함
var world_enter_sec := {}         # 월드 → 처음 들어간 시점
var loop_log: Array = []          # 회차별 [종료 시점 초, 도달 기록]
# Added: 패스 상태 (passes.gd)
var season_idx := 0
var season_buys := {}            # Added: C-490 — 이번 시즌 교환소 구매 수
var season_banked := 0
var season_owned := 0            # 0 없음 / 1 일반 / 2 슈퍼
var season_claimed := {}
var growth_claimed := {}
var growth_bought := {}
# Removed: var wopen_world := 0             # Added: 월드 오픈 이벤트 (world_open.gd)
# Removed: var wopen_day := 0
var wopen_world := 1   # Modified: C-535 — 새 게임의 첫 7일도 월드 미션 (예전 저장은 0 이라 그대로)
var wopen_day := 1
var wopen_season := 0   # Added: C-536 — 시즌 이벤트면 시즌 번호 (1부터), 월드 이벤트면 0
var wopen_claimed: Array = []
var wprog := {}
var offline_msg := ""            # Added: 자리 비운 동안 요약 (저장 안 함)
var offline_span := [0.0, 0.0]   # Added: [방치 인정 시간, 방치 한도] 초 (저장 안 함)
var offline_gold := 0.0          # Added: 자리 비운 동안 받은 골드 (2배 받기용, 저장 안 함)
const OFFLINE_GEMS_H := 50.0   # Modified: C-428 — 20: 하루 12시간을 비워도 진행이 그대로이던 것 / Added: 루프 13회차 — 방치 시간당 다이아
var offline_gems := 0.0   # Added: 접속 보상 창 표시용 (저장 안 함)
const OFFLINE_MAX_SEC := 12.0 * 3600.0   # 오프라인 보상 최대 12시간 (13 문서 9장)
const OFFLINE_MIN_SEC := 60.0
var ads_watched := 0             # Added: 본 가짜 광고 수 (ads.gd, 엔딩 리포트 건너뛴 광고 계산 차기)
var pig := 0.0   # Added: C-634 — 저금통에 쌓인 다이아 (packages.gd PIG_*)
var mileage := 0                 # Added: 소환 마일리지 (10 문서 4장): 소환 1회당 1, 1,000마다 등급 선택권 1장
var tickets_used := 0
var pull_log: Array = [[], [], [], [], []]   # Added: C-532 — 소환 기록: 종류마다 최근 PULL_LOG 번 [날, 횟수, [[아이템, 등급, 장수], …]]
var pay_mon: Array = []   # Added: C-529 — 월간 누적 결제 [기간, 시작 때 누적, 받은 칸 수]
var bonus_tickets := 0           # Added: 마일리지 외 등급 선택권 (월드 오픈 1일차, 출석 28일차)
var hero_count := 0              # Added: 받은 시즌 이벤트 영웅 수 (수확형, passes.gd)
var hero_season := -1
var season_msg := ""             # Added: 최근 시즌 전환 글 (저장 안 함)
var enh: Array = [[0, 0, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0]]   # Added: 강화 단계 [시스템][레벨·각성·초월] (enhance.gd)
var frag: Array = [0.0, 0.0, 0.0, 0.0, 0.0]     # Added: 시스템별 조각
var mats: Array = [0.0, 0.0, 0.0, 0.0, 0.0]     # Added: 시스템별 희귀 재화 (단조석·비전서·영혼석·펫 먹이·보석)
var train: Array = [0, 0, 0, 0, 0, 0, 0, 0]       # Added: 훈련소 단계 (training.gd)
var _tap_ms := 0


# Added: 탭 공격 — 전투 화면을 누르면 0.15초 앞당김 (0.1초에 한 번까지). 막혀 있으면 반복 사냥 골드로 감
func tap() -> bool:
	var now := Time.get_ticks_msec()
	if now - _tap_ms < 100:   # Modified: P-24 — 엔딩 뒤에도 스테이지가 이어짐
		return false
	_tap_ms = now
	_carry += 0.15
	return true
var dg_runs: Array = [0, 0, 0, 0, 0]                  # Added: 재화 던전 오늘 소탕 수 (dungeons.gd)
var wish: Array = [0, 0, 0, 0, 0]                # Added: 소원 목록 — 시스템별로 고른 등급 (풀 최고 등급 아래 0~2칸)
var wish_gauge: Array = [0, 0, 0, 0, 0]          # Added: 소원 게이지 (소환 횟수, WISH_N 에서 확정 1장)
var wish_day: Array = [-1, -1, -1, -1, -1]       # Added: 소원 확정을 마지막으로 받은 일차
var sumlv: Array = [0, 0, 0, 0, 0]               # Added: 소환 레벨 (시스템별, 해당 시스템 조각으로 상승 → 추가 소환·추가 조각)
var sum_exp: Array = [0.0, 0.0, 0.0, 0.0, 0.0]   # Added: C-400 — 지금 소환 레벨에서 한 소환 횟수 (시스템별)
var dg_stat := 0                                # Added: 스탯 던전 누적 (영구 전투력)
var job := -1                                   # Added: 직업 (jobs.gd, -1 = 미선택)
var pet_evo := 0                                # Added: 펫 진화 단계 (enhance.gd)
var runes := 0.0                                 # Added: 룬 (옵션 재설정·전용 장비 재료, options.gd)
var item_lv := {}
var item_extra := {}     # Added: 선택권·랜덤권으로 받은 종류별 추가 보유 "s_k_v" → 장수
var item_tickets := []   # Added: 안 쓴 종류 선택권·랜덤권 [시스템, 등급, 선택권인지]     # Added: 개별 아이템 강화 레벨 ("시스템_등급_종류" → 레벨, items.gd)
var codex_claimed := []   # Added: 받은 도감 달성 보상 단계 (items.gd)
var codex := {}       # Added: 장비·유물 도감 {id: [장수, 강화, 쓴 조각]} (codex.gd)
var comp := {}        # Added: 동료 (companions.gd) id → [장수, 쓴 조각, 별, 레벨, 무기, 장신구, 코스튬, 착용]
var comp_party: Array = []   # Added: 동료 편성 id 3칸
var bonds := {}   # Added: C-438 — 켠 인연 {이름: 단계}
var comp_cd := {}     # Added: 동료 스킬 남은 쿨타임 (저장 안 함)
var comp_buffs: Array = []   # Added: 켜진 동료 스킬 버프 (저장 안 함)
var comp_casts: Array = []   # Added: 화면 알림용 발동 기록 (UI 가 비움, 저장 안 함)
var mon_kills: Array = range(Formulas.TOTAL / Formulas.STAGES * 4).map(func(_i): return 0)   # Added: C-575 — 몬스터 도감 처치 수 (codex.gd)
var codex_conv: Array = []   # Added: 도감으로 바꾼 holdings 장수 [시스템][등급]
var formation := {}   # Added: 편성 ("시스템" → ["등급_종류", ...])
var opts: Array = [[[], [], []], [[], [], []], [[], [], []], [[], [], []], [[], [], []]]   # Added: 시스템별 옵션 3칸 [종류, 등급]
var opt_locks: Array = [[false, false, false], [false, false, false], [false, false, false], [false, false, false], [false, false, false]]
var opt_pity: Array = [[0, 0, 0], [0, 0, 0], [0, 0, 0], [0, 0, 0], [0, 0, 0]]   # Added: C-563 — 칸마다 등급업에 실패한 횟수
var excl: Array = [0, 0, 0, 0, 0]               # Added: 전용 장비 단계 (0 = 미제작)
var shop_seen: Dictionary = {}   # Added: C-421 — 상점 탭 → 본 상품 (빨간 점은 새 상품에만)
var race_claimed: Array = []     # Added: 이번 주 받은 처치 레이스 구간

# Added: 리그 상태 (league.gd)
var league_tier := -1
var league_bots: Array = []
var league_cp0 := 0.0   # Added: C-79 — 이번 주 상대를 정할 때의 내 전투력
var league_best_tier := 0
var league_up := 0
var league_firsts := 0
var league_settles := 0
var cp_best := 0.0           # 역대 최고 전투력 (치트 리그 봇 기준)
var last_settle := ""        # 최근 정산 결과 글 (저장 안 함)
var league_result: Array = []   # Added: C-213 — 아직 안 본 정산 [지난 리그, 순위, 새 리그, 받은 다이아]

# Added: VIP 등급 (11 문서 2.6) — 누적 결제(쓴 V₩) 기준. 문서는 VIP 1(1만)·5(100만)·10(1억)·15(100억)만 정의, 사이 등급은 로그 보간 (근사)
var demon_bought := false   # 마왕의 상점 패키지 (V₩99,000, 효과 없음, 10월드 한정 1회)
const DEMON_WON := 99000.0
# Removed: const VIP_TITLES := {1: "칭호 · 오프라인 +1시간", 5: "소탕 연출 생략", 10: "프로필 테두리 · 오프라인 +6시간", 15: "전설의 후원자"}
# Removed: const VIP_PERKS := {1: "오프라인\n+1시간", 5: "무료 빠른\n사냥 +1", 10: "오프라인\n+5시간", 15: "무료 빠른\n사냥 +1"}   # Modified: C-189 — 실제로 되는 혜택만
# Removed: const VIP_PERKS := {1: "방치\n+1시간", 5: "무료 빠른\n사냥 +1", 10: "방치\n+5시간", 15: "무료 빠른\n사냥 +1"}   # Modified: C-309 — 방치 보상 창과 같은 말로
# Modified: C-443 — 15단계 중 11단계가 다이아뿐이던 것 → 단계마다 혜택 하나. [종류, 양], 화면 글과 실제 효과가 모두 이 표에서 나옴
const VIP_PERKS := {1: ["idle", 1], 2: ["gold", 0.2], 3: ["summon", 0.01], 4: ["gold", 0.2], 5: ["hunt", 1], 6: ["summon", 0.01], 7: ["dungeon", 1], 8: ["gold", 0.3],
	9: ["summon", 0.01], 10: ["idle", 5], 11: ["gold", 0.3], 12: ["summon", 0.02], 13: ["dungeon", 1], 14: ["gold", 0.5], 15: ["hunt", 1]}
const VIP_TEXT := {"idle": "방치\n+%d시간", "gold": "골드\n+%d%%", "summon": "추가 소환\n+%d%%", "hunt": "무료 빠른\n사냥 +%d", "dungeon": "던전마다\n+%d회"}
const VIP_GIFT := [500, 1000, 2000, 4000, 7000, 10000, 15000, 20000, 30000, 50000, 70000, 100000, 150000, 200000, 300000]   # Added: C-539 — 3,000만 원을 써야 하는 VIP 15 가 1500개이던 것
var vip_gift := 0   # Added: C-189 — 선물을 받은 단계


# Added: P-5 — VIP 1~15 에 필요한 정가 합계 (만 원). 100억 원이던 VIP 15 → 3,000만 원
const VIP_WON := [1, 3, 6, 12, 20, 35, 60, 100, 180, 300, 500, 800, 1200, 2000, 3000]


static func vip_threshold(n: int) -> float:
	# Removed: if n <= 1:
		# Removed: return 1e4
	# Removed: if n <= 5:
		# Removed: return 1e4 * pow(10.0, 0.5 * (n - 1))
	# Removed: return 1e6 * pow(10.0, 0.4 * (n - 5))
	return VIP_WON[clampi(n, 1, 15) - 1] * 1e4   # Modified: P-5


func vip_level() -> int:
	var lv := 0
	while lv < 15 and spent_total >= vip_threshold(lv + 1):
		lv += 1
	return lv


func vip_sum(kind: String) -> float:   # Added: C-443 — 지금 단계까지 쌓인 그 종류의 혜택
	var out := 0.0
	for n in range(1, vip_level() + 1):
		if VIP_PERKS[n][0] == kind:
			out += VIP_PERKS[n][1]
	return out


static func vip_text(n: int) -> String:   # Added: C-443
	var k: Array = VIP_PERKS[n]
	return VIP_TEXT[k[0]] % roundi(k[1] * (100.0 if k[1] < 1 else 1.0))


func vip_claim() -> float:   # Added: C-189 — 안 받은 단계의 선물을 모두 받음
	var got := 0.0
	while vip_gift < vip_level():
		vip_gift += 1
		# Removed: got += 100.0 * vip_gift
		got += VIP_GIFT[vip_gift - 1]   # Modified: C-539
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


# Added: 가짜 서버 공지 (ticker.gd). 최근 5줄만 보관, 저장 안 함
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


# Added: 콘텐츠 코인·교환 상점 상태 (exchange.gd)
var raid_coins := 0.0
var exp_coins := 0.0
var shop_bought := {}
var shop_week := 0

# Added: 업적 상태 (achievements.gd)
var title := ""   # Added: C-533 — 고른 칭호 (업적 이름, "" 는 가장 높은 것, "-" 는 숨김)
var ach_done := {}
var ms_paid := {}
var last_ach: Array = []   # 최근 달성 업적 이름 (저장 안 함)
var _ach_t := 0.0

# Added: 출석·일일 미션 상태 (13 문서, 규칙은 daily.gd)
var weekly := {}
var weekly_chests: Array = []
var daily := {"login": 1}
var daily_chests: Array = []
var attend_count := 0
# Added: 액티브 스킬 3칸 (방치형 공통: 전투 화면 버튼 + 쿨다운 + AUTO). [이름, 전투력 배율, 지속 초, 쿨다운 초]
# 기본은 AUTO 꺼짐 → 봇·측정 경로는 기준선 그대로. AUTO 상시 가동 시 평균 약 x1.28
# const SKILLS := [["치트 베기", ...], ["버그 폭풍", ...], ["무적 코드", ...]]   # Removed: 치트는 게임 밖 요소 — 이름만 교체
const SKILLS := [["강타", 1.3, 5.0, 20.0], ["폭풍 베기", 2.0, 3.0, 30.0], ["수호 결계", 1.5, 10.0, 60.0]]
var skill_cd: Array = [0.0, 0.0, 0.0]     # 남은 쿨다운 (저장 안 함)
var skill_left: Array = [0.0, 0.0, 0.0]   # 남은 지속 (저장 안 함)
# var skill_auto := false   # Removed
var boss_auto := true   # Added: G-3 — 장르 공통 [자동 도전]. 끄면 보스에 진 뒤 [보스 도전]을 누를 때까지 반복 사냥 (봇·새 게임은 켜짐)
var farming := false   # Added: G-3 — 보스에 져서 반복 사냥 중 (저장 안 함)
var boss_g := -1         # Added: C-115 — 지금 싸우는 보스 (아래 넷은 저장 안 함)
var boss_dmg := 0.0      # 이번 도전에서 깎은 비율
var boss_last := [0, 0.0]   # Added: C-165 — 마지막으로 진 보스 [스테이지, 남은 체력 비율] (강해지는 방법 창)
var boss_t := 0.0        # 이번 도전에서 지난 전투 시간
var boss_gem := 0.0   # Added: C-198 — 방금 쓰러뜨린 보스의 첫 승리 다이아 (화면 표시용, 이미 이겼던 보스는 0)
var boss_fails := 0      # 시간 초과 횟수 (화면의 실패 연출용)
var skill_auto := true   # Modified: 동료 스킬 직접 사용 — AUTO 하나가 용사·동료 스킬을 모두 맡음, 방치형 공통으로 새 게임은 켜진 채 시작
var speed_on := true   # Added: 2배속(구매 시) 켜짐 여부
var stat_auto := false   # Added: 루프 57회차 — 능력치 자동 강화 (장르 공통 "자동 성장" 토글)
var _stat_auto_t := 0.0
var quest_idx := 0               # Added: 가이드 퀘스트 번호 (tutorial.gd)
var quest_got := 0               # Added: C-20 — 지금 퀘스트를 받은 뒤 한 횟수 (돌파 퀘스트는 받은 때의 최고 기록)
var attend_day := 0

# Added: 해금 콘텐츠 상태 (26 문서, 규칙은 unlocks.gd)
var raid_runs := 0
var raid_best: Array = [0, 0, 0]  # 보스별 최고 단계
var skill_pick: Array = ["", "", ""]   # Added: C-103 — 칸마다 직접 고른 스킬 (빈 글 = 그 갈래에서 가장 좋은 것)
var pet_pick := ""   # Added: C-102 — 직접 고른 함께 다니는 펫 (빈 글 = 가장 좋은 펫)
var raid_peak: Array = [0, 0]   # Added: C-93 — [보스, 도달한 최고 단계] (아직 안 깼어도 내려가지 않게)
var raid_total := 0
var tower_runs := 0
var tower_floor := 0
var tower_total := 0
var exp_teams := {}               # 팀 id → {hours, left}
var exp_clock := 0.0              # 게임 시계 (시간). 실제 1초 = 게임 1분, 하루 종료 = 24시간
var mine_cycles := 0
var exp_total := 0
var idle_sec := 0.0   # Modified: C-625 (on_sec, C-624) — 켜 둔 시간과 비운 시간을 합친 방치 시계
var idle_paid := 0.0   # Added: C-625 — 그중 다이아·재료를 이미 준 데까지
var idle_news := 0.0   # Added: C-624 — 방금 들어온 방치 다이아 (화면에 알리고 0 으로, 저장 안 함)
var exp_news := 0.0   # Added: C-182 — 방금 끝난 원정의 다이아 (화면에 알리고 0 으로, 저장 안 함)

# Added: 엔딩 연출 (16 문서 2장). 마왕전 피날레 → 컷신 → 리포트, 운영팀 메일 3통
const FINALE_LEFT := 10.0
const MAIL_ANSWERS := ["부자입니다", "치트입니다", "가상 화폐입니다"]
var finale_phase := 0             # 0 전 / 1~3 결제 공격 / 4 잔액 부족 / 5 끝
var finale_left := 0.0
var demon_paid := 0               # 놓쳐서 자동 결제된 수
var finale_cheated := false
var mails_seen := 0               # 도착한 운영팀 메일 수
var inbox: Array = []             # Added: 우편함 (mailbox.gd) [[제목, 내용, 다이아, 골드]]
var subs := {}   # Added: P-4 — 월정액 남은 날 {상품 id: 일}
var inbox_world := 0              # Added: 우편함 월드 도달 축하를 보낸 월드
var guild := {}                   # Added: 길드 (guild.gd) {"lv", "exp", "coin"}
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
var _codex_m := {}   # Added: C-527 — 도감 배율 {효과: 값} (_cp 를 다시 셀 때 비움)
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
		codex_conv.append(row.duplicate())   # Added: 도감 변환 기록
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
	# Removed: return Formulas.world_of(max_g)
	return Formulas.world_of(mini(max_g, Formulas.TOTAL))   # Modified: 엔딩 뒤 max_g = TOTAL+1 이 "월드 11 개방"(알림·개방 창·월드 이벤트)을 띄우던 것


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


# Added: 능력치 강화 횟수 무제한 (사용자 요청 2026-12-20) — 비용이 지수로 늘어 그 스테이지의 골드 수입이 사실상 한도.
#   Removed: 치명 확률만 100%(1000단계)에서 멈춤 → C-23 다중 치명타로 100% 너머도 계속 오름. 치트(봇) 경로는 시뮬레이션 대조를 위해 예전 상한(old_cap).
const STAT_UNLIMITED := 1 << 30


func level_cap(i: int) -> int:
	if batch_cheat:
		return old_cap(i)
	# Removed: return 1000 if i == 2 else STAT_UNLIMITED
	return STAT_UNLIMITED   # Modified: C-23 — 치명 확률도 무제한 (다중 치명타)


# Added: C-23 — 다중 치명타 (사용자 요청 2026-12-22). 확률 235% = 2중 치명 확정 + 35% 로 3중.
#   k중 치명의 피해 = 기본 x (1 + k x 치명 피해) → 평균이 1 + 확률 x 치명 피해 라서 gold_part 가 100% 너머에서도 그대로 맞고, 버려지는 확률이 없다
static func crit_hits(lv: int, roll: float) -> int:   # 이번 타격이 몇 중 치명인지 (roll: 0~1 난수)
	return lv / 1000 + (1 if roll < (lv % 1000) / 1000.0 else 0)


static func crit_hit_mult(lv: Array, k: int) -> float:   # k중 치명 한 방의 피해 / 평균 피해
	return (1.0 + k * 0.01 * lv[3]) / (1.0 + 0.001 * lv[2] * 0.01 * lv[3])


static func crit_name(k: int) -> String:
	return "치명" if k <= 1 else "%d중 치명" % k


# Removed: static func crit_text(lv: int) -> String:   # "28.0%" / "235.0% (2중 치명 확정 · 3중 35%)"
# Removed: static func crit_text(lv: int) -> String:   # "28.0%" / "235.0% (2중 치명)"   # Modified: C-24 — 글 줄임
static func crit_text(lv: int) -> String:   # "28.0%" / "235.0% (2중 치명)", 200% 아래는 숫자만   # Modified: C-24 — 글 줄임   # Modified: C-24 — 글 줄임
	var t := "%.1f%%" % (0.1 * lv)
	# Removed: if lv >= 1000:
	if lv >= 2000:   # Modified: C-24 — 글 줄임
		# Removed: t += " (%s 확정 · %d중 %.0f%%)" % [crit_name(lv / 1000), lv / 1000 + 1, floorf(0.1 * (lv % 1000))]
		t += " (%s)" % crit_name(lv / 1000)   # Modified: C-24 — 글 줄임
	return t


func old_cap(i: int) -> int:   # Modified: 예전 level_cap (승급 단계 상한) — 골드 상자·치트 경로용
	if i == 2:
		return CRIT_CAP
	if i == 3:
		return CRITDMG_CAP
	return Formulas.stat_cap(tier)


# 골드 능력치의 전투력 몫: (1 + 공격 1% + 체력 1%) x 돌파 x (1 + 치명 확률 x 치명 피해)
static func gold_part(lv: Array) -> float:
	return (1.0 + 0.01 * lv[0] + 0.01 * lv[1]) * pow(Formulas.STAT_BREAK, mini(lv[0], lv[1]) / 100) * (1.0 + 0.001 * lv[2] * 0.01 * lv[3])


# C-346 — 왕관·날개 없앰 (전투력 배율까지)
# Removed: func cosmetic_mult() -> float:
# Removed: 	var n := 0
# Removed: 	# Removed: for k in ["costume", "wings", "mount"]:
# Removed: 	for k in ["costume", "wings"]:   # Modified: C-340 — 탈것 없앰 (탄 채로 움직이는 동작이 없음)
# Removed: 		if owned[k]:
# Removed: 			n += 1
# Removed: 	# Removed: return pow(1.5, n)
# Removed: 	return pow(1.5, n * 1.5)   # Modified: C-340 — 셋이 나눠 갖던 3.375배를 둘이 (각각 x1.8)


func cp() -> float:
	if _cp < 0.0:
		_codex_m.clear()   # Added: C-527
		if not batch_cheat:   # Added: 소환으로 늘어난 장비·유물 장수를 도감 아이템으로 (치트 경로는 난수 순서 유지)
			Codex.sync(self)
			Companions.sync(self)   # Added: 동료
		var m := BASE_CP
		for s in range(Formulas.SYSTEM_COUNT):
			# C-211 — 길·시련 없앰
			# Removed: if trial == "solo" and (s == 2 or s == 3):   # Added: 홀로 시련 — 동료·펫 효과 없음
			# Removed: 	continue
			m *= system_mult(s) * complete_mult(s)
		# Removed: _cp = m * pow(Formulas.TIER_MULT, tier) * gold_part([0, 0, 0, 0] if trial == "bare" else stats) * cosmetic_mult() * pow(Formulas.MARK_MULT, marks) * Passes.hero_mult(self) * Enhance.total_mult(self) * Options.cp_mult(self) * Dungeons.cp_mult(self) * Items.cp_mult(self) * Codex.cp_mult(self) * Companions.cp_mult(self) * Guild.cp_mult(self)   # Modified: 길드 버프 / Modified: 동료 패시브·도감 / Modified: 장비·유물 도감 효과 / Modified: 개별 아이템 편성·도감 반영 / 맨몸 시련 반영, 이벤트 영웅(수확형) 반영, 시스템 강화(enhance.gd) 반영
		# Removed: _cp = m * pow(Formulas.TIER_MULT, tier) * gold_part(stats) * cosmetic_mult() * pow(Formulas.MARK_MULT, marks) * Passes.hero_mult(self) * Enhance.total_mult(self) * Options.cp_mult(self) * Dungeons.cp_mult(self) * Items.cp_mult(self) * Codex.cp_mult(self) * Companions.cp_mult(self) * Guild.cp_mult(self)   # Modified: 길드 버프 / Modified: 동료 패시브·도감 / Modified: 장비·유물 도감 효과 / Modified: 개별 아이템 편성·도감 반영 / 맨몸 시련 반영, 이벤트 영웅(수확형) 반영, 시스템 강화(enhance.gd) 반영   # Modified: C-211
		m *= Achievements.title_mult(self)   # Added: C-533
		m *= Codex.mon_mult(self)   # Added: C-575
		_cp = m * pow(Formulas.TIER_MULT, tier) * gold_part(stats) * pow(Formulas.MARK_MULT, marks) * pow(REPEAT_MULT, repeat_count) * Passes.hero_mult(self) * Enhance.total_mult(self) * Options.cp_mult(self) * Dungeons.cp_mult(self) * Items.cp_mult(self) * Codex.cp_mult(self) * Codex.equip_mult(self) * Companions.cp_mult(self)   # Modified: C-457 / Modified: 길드 버프 / Modified: 동료 패시브·도감 / Modified: 장비·유물 도감 효과 / Modified: 개별 아이템 편성·도감 반영 / 맨몸 시련 반영, 이벤트 영웅(수확형) 반영, 시스템 강화(enhance.gd) 반영   # Modified: C-211 / C-346 — 왕관·날개 없앰   # Modified: P-25 — 길드 없앰
	return _cp


# Added: 전투력 상세 — 항목별 배율. 모두 곱하면 cp() 와 같다 (캐릭터 정보 창용)
func cp_breakdown() -> Array:   # [[이름, 값]]
	var out: Array = [["기본", BASE_CP]]
	for s in range(Formulas.SYSTEM_COUNT):
		var m := system_mult(s) * complete_mult(s)
		# C-211 — 길·시련 없앰
		# Removed: if trial == "solo" and (s == 2 or s == 3):
		# Removed: 	m = 1.0
		# Removed: out.append([SYSTEM_NAMES[s], m])
		out.append(["%s 소환 누적" % SYSTEM_NAMES[s], m])   # Modified: 루프 23회차 — 도감 행과 헷갈리지 않게 (뽑은 등급 누적 배율)
	out.append(["승급 %d단" % tier, pow(Formulas.TIER_MULT, tier)])
	# Removed: out.append(["골드 능력치", gold_part([0, 0, 0, 0] if trial == "bare" else stats)])
	out.append(["골드 능력치", gold_part(stats)])   # Modified: C-211
	# Removed: out.append(["외형", cosmetic_mult()])
	out.append(["증표 %d" % marks, pow(Formulas.MARK_MULT, marks)])
	# Removed: out.append(["이벤트 영웅", Passes.hero_mult(self)])
	out.append(["특성", pow(REPEAT_MULT, repeat_count)])   # Added: P-8
	out.append(["시즌 보너스", Passes.hero_mult(self)])   # Modified: C-332
	out.append(["강화", Enhance.total_mult(self)])
	out.append(["옵션", Options.cp_mult(self)])
	out.append(["스탯 던전", Dungeons.cp_mult(self)])
	# Removed: out.append(["편성·도감", Items.cp_mult(self)])   (옛 개별 아이템 편성 — 펫까지 도감으로 옮겨 늘 x1)
	# Removed: out.append(["장비·유물 도감", Codex.cp_mult(self)])
	out.append(["장비·스킬·펫·유물 도감", Codex.cp_mult(self)])   # Modified: 루프 11회차 — 도감 범위 이름 맞춤
	out.append(["장비 장착", Codex.equip_mult(self)])   # Added: C-457
	out.append(["몬스터 도감", Codex.mon_mult(self)])   # Added: C-575
	out.append(["동료 패시브·도감", Companions.cp_mult(self)])   # Added
	out.append(["칭호", Achievements.title_mult(self)])   # Added: C-533
	# Removed: out.append(["길드 버프", Guild.cp_mult(self)])   # Added   # P-25
	return out


func gold_mult() -> float:   # Added: 광고 골드 x2 (30분)
	return (2.0 if ad_gold_left > 0.0 else 1.0) * Options.gold_mult(self) * Items.gold_mult(self) * Codex.gold_mult(self) * Companions.passive_mult(self, 1) * Companions.skill_mult(self, 2) * (1.0 + step_bonus(1)) * (1.0 if batch_cheat else 1.0 + vip_sum("gold"))   # Modified: C-443 — VIP / Modified: 동료 골드 패시브·스킬 / Modified: 도감 골드 획득 / Modified: 편성 골드 획득 반영 / Removed: 직업 삭제 (Jobs.gold_mult)   # Modified: 옵션 골드 획득 반영


func ad_buff() -> float:
	return CheatModel.ad_buff() if (owned["ad_remove"] or ad_atk_left > 0.0) else 1.0   # Modified: 광고 공격력 버프 중에도 적용


func speed() -> float:
	return 2.0 if owned["speed2x"] and speed_on else 1.0   # Modified: 전투 화면 배속 버튼으로 끄고 켤 수 있음


# Added: 월드 벽 (사용자 결정 2026-12-20 — 장르처럼 무과금·과금 차이가 크게, 무과금은 엔딩을 거의 못 볼 만큼 월드가 갈수록 가파르게)
# 요구 전투력 x WALL_R^(진행 월드^WALL_EXP). 진행 월드 = (g-1)/5000 (0~10, 소수). 치트 경로(시뮬레이션 대조)는 1.
# Removed: static var WALL_R := 2.0
static var WALL_R := 3.0   # Modified: P-24 — 패키지를 모두 사고 하루 30분이면 엔딩까지 2년쯤 (사용자 결정 2026-12-26)
# Removed: const WALL_EXP := 1.5
# Removed: static var WALL_EXP := 2.2
static var WALL_EXP := 2.264   # Modified: C-491 (2.237) — 옵션 상위 등급·레벨 상한·한정 패키지를 넣은 규칙으로 다시 재니 2.25 는 670일, 2.27 은 767일 / C-484 (2.25) — 강화 상한·비용을 고친 규칙으로 다시 재니 2.22 는 646일, 2.25 는 약 795일 / C-466 — 패키지를 모두 산 사람이 482일에 끝나던 것 → 약 2년 / P-24 — 1.5 에서 올림. 측정할 때 바꿔 볼 수 있게 static


# Added: C-495 — 60일이면 8월드까지 끝나고 남은 두 월드에 670일이 걸리던 것 → 5~8월드의 벽을 높여 시간을 나눔.
# n월드를 다 깼을 때 요구 전투력에 곱하는 10의 지수 (사이는 고르게 이음). 처음 두 월드와 엔딩은 0 이라 그대로
# Removed: var WORLD_X := [0.0, 0.0, 0.0, 1.0, 4.0, 17.0, 17.0, 13.8, 12.7, 4.5, -1.0]
# Removed: static var WORLD_X := [0.0, 0.0, 0.0, 1.0, 4.0, 17.0, 18.5, 15.2, 13.9, 5.5, -1.0]   # Modified: C-514 — 6월드부터 각성·초월 상한이 오르는 만큼(LATE_W) 7~10월드를 높임
# Removed: static var WORLD_X := [0.0, 0.0, 0.0, 1.0, 4.0, 17.0, 18.5, 15.2, 13.9, 5.5, 0.0]   # Modified: C-525 — 끝값 -1 → 0: 엔딩 690·695일차 → 2년(730일) 가까이 (값 1 은 752일차)
static var WORLD_X := [0.0, 0.0, 0.0, 1.0, 4.0, 17.0, 18.5, 15.2, 13.9, 5.5, 0.7]   # Modified: C-543 — 끝값 0 → 0.7: 다시 재니 722·698일차라 2년(730일) 쪽으로 (값 1 에 약 30일)


static func world_x(gx: int) -> float:
	var w := clampf(float(gx - 1) / Formulas.STAGES, 0.0, 9.9999)
	return pow(10.0, lerpf(WORLD_X[int(w)], WORLD_X[int(w) + 1], w - int(w)))


func wall(gx: int) -> float:
	if batch_cheat:
		return 1.0
	# Removed: return pow(WALL_R, pow(float(gx - 1) / Formulas.STAGES, WALL_EXP))
	# Removed: return pow(WALL_R, pow(float(gx - 1) / Formulas.STAGES, WALL_EXP)) * early_ease(gx) * Enhance.late_x(gx)
	return pow(WALL_R, pow(float(gx - 1) / Formulas.STAGES, WALL_EXP)) * world_x(gx) * early_ease(gx) * Enhance.late_x(gx)   # Modified: C-495   # Modified: C-475   # Modified: 비판 평가 C-1 — 초반 완화


# Added: 비판 평가 C-1 — 1-1 권장 전투력이 234만인데 새 용사는 6.9 라 10연 소환을 해도 10분간 1-1 에 멈춰 있었음.
# 1-1 을 EARLY_REQ 로 낮추고 1-EARLY_END 까지 같은 비율로 올려 원래 곡선에 이어 붙인다 (그 뒤는 그대로).
const EARLY_REQ := 3.0
const EARLY_END := 300


static func early_ease(gx: int) -> float:
	if gx >= EARLY_END:
		return 1.0
	return pow(EARLY_REQ / Formulas.req_cp(1), 1.0 - float(gx - 1) / (EARLY_END - 1))


func req() -> float:
	# Removed: return Formulas.req_cp(g) * (2.0 if trial == "strong" else 1.0)
	# Removed: return Formulas.req_cp(g) * wall(g) * (2.0 if trial == "strong" else 1.0)   # Modified: 월드 벽 / 강적 시련 — 보스 체력 x2
	return Formulas.req_cp(g) * wall(g)   # Modified: 월드 벽 / 강적 시련 — 보스 체력 x2   # Modified: C-211


func ratio() -> float:
	# Removed: return cp() * ad_buff() * event_cp_mult() * skill_mult() / req()   # Modified: 액티브 스킬 배율
	return cp() * ad_buff() * event_cp_mult() * skill_mult() * Companions.skill_mult(self, 0) * (Items.boss_mult(self) * Codex.boss_mult(self) * Companions.passive_mult(self, 2) * Companions.skill_mult(self, 1) * (1.0 + step_bonus(0)) if is_boss() else 1.0) / req()   # Modified: 동료 스킬(전투력·보스 피해)·보스 패시브 / Modified: 도감 보스 피해   # Modified: 보스 피해 펫


# Added: 시련 회차 (30 문서 5.7·8.3). 새 회차를 시작한 직후에만 고를 수 있고, 기록을 갱신하며 환생하면 첫 완료 보상(특성 포인트 1, 칭호)
# C-211 — 길·시련 없앰
# Removed: const TRIALS := {
# Removed: 	"walk": {"name": "걸어서", "desc": "질주 없음", "title": "뚜벅이"},
# Removed: 	"bare": {"name": "맨몸", "desc": "골드 능력치 없음", "title": "맨몸 용사"},
# Removed: 	"solo": {"name": "홀로", "desc": "동료·펫 효과 없음", "title": "외로운 늑대"},
# Removed: 	"strong": {"name": "강적", "desc": "보스 체력 x2", "title": "강적 사냥꾼"},
# Removed: }
# Removed: var trial := ""
# Removed: var trials_done := {}
# Removed: var trial_next := ""   # Added: C-186 — 다음 환생부터 시작할 시련 (환생 0.15초 뒤면 이미 수십 스테이지를 지나 누를 틈이 없던 것)
# Removed: var trial_news := ""   # Added: C-186 — 방금 완료한 시련 이름 (화면에 알리고 비움, 저장 안 함)


# C-211 — 길·시련 없앰
# Removed: func can_start_trial() -> bool:
# Removed: 	return traits.has("trial") and trial == "" and g == start_stage()


# C-211 — 길·시련 없앰
# Removed: func start_trial(id: String) -> bool:
# Removed: 	if not TRIALS.has(id) or not can_start_trial():
# Removed: 		return false
# Removed: 	trial = id
# Removed: 	_cp = -1.0
# Removed: 	return true


# C-211 — 길·시련 없앰
# Removed: func pick_trial(id: String) -> void:   # Added: C-186 — 지금 시작할 수 있으면 바로, 아니면 다음 환생에 예약 (다시 누르면 취소)
# Removed: 	if trial == id or not traits.has("trial") or start_trial(id):
# Removed: 		return
# Removed: 	trial_next = "" if trial_next == id else id


# C-211 — 길·시련 없앰
# Removed: func trial_goal() -> int:   # Added: C-186 — 기록의 80% (맨몸·홀로는 하루를 돌려도 기록을 못 넘어 자동 환생까지 멈추던 것)
# Removed: 	return maxi(1, int(record_start * 0.8))


# C-211 — 길·시련 없앰
# Removed: func _finish_trial() -> void:   # Added: C-186 — 첫 완료만 보상, 제약을 풀고 그대로 이어서 달림
# Removed: 	if trial == "":
# Removed: 		return
# Removed: 	if not trials_done.has(trial):
# Removed: 		trials_done[trial] = true
		# Removed: trait_points_earned += 1
# Removed: 		if traits_capped():   # Modified: C-194 — 쓸 곳 없는 포인트 대신 다이아
# Removed: 			gems += TRIAL_GEMS
# Removed: 		else:
# Removed: 			trait_points_earned += 1
# Removed: 		trial_news = trial
# Removed: 	trial = ""
# Removed: 	_cp = -1.0


# C-211 — 길·시련 없앰
# Removed: func abandon_trial() -> void:   # 보상·포인트 없음
# Removed: 	trial = ""
# Removed: 	_cp = -1.0   # Modified: 전투 각성 반영


# 손의 길이면 이벤트 버프 효과 2배 (21 문서), 방치의 길이면 이벤트가 나오지 않음
func _buff_gain(base: float) -> float:
	# Removed: return 1.0 + (base - 1.0) * (CheatModel.HAND_EVENT if path == "hand" else 1.0)
	return 1.0 + (base - 1.0)   # Modified: C-211


func cast_skill(i: int) -> bool:   # Added
	if i < 0 or i >= SKILLS.size() or skill_cd[i] > 0.0:   # Modified: P-24 — 엔딩 뒤에도 스테이지가 이어짐
		return false
	# Removed: skill_cd[i] = SKILLS[i][3]
	# Removed: skill_left[i] = SKILLS[i][2]
	skill_cd[i] = skill_wait(i)   # Modified: C-455
	skill_left[i] = skill_dur(i)
	return true


func skill_wait(i: int) -> float:   # Added: C-455 — 유물이 줄인 대기 시간
	return SKILLS[i][3] * Codex.eff(self, 8)


func skill_dur(i: int) -> float:
	return SKILLS[i][2] * Codex.eff(self, 29)


# Added: 루프 3회차 — 전투 스킬 3칸 = 스킬 도감에서 가장 좋은 베기·낙뢰·회오리 (장르 공통: 뽑은 스킬을 장착해 자동 사용)
const SKILL_SHAPES := ["sk_slash", "sk_bolt", "sk_whirl", "sk_pierce", "sk_blast"]   # Modified: C-103 — 앞 셋은 칸의 기본 갈래, 뒤 둘은 직접 골라 끼움


const SKILL_GRADE := [1.0, 1.5, 2.0, 2.5, 3.0, 5.0]   # Added: C-383 — 등급 위력 (N → EX)


func active_skill(i: int) -> String:   # 그 칸의 도감 스킬 id (없으면 "")
	if Codex.copies(self, skill_pick[i]) > 0:   # Added: C-103
		return skill_pick[i]
	var best := ""
	for it in Codex.list(1):
		if it["shape"] == SKILL_SHAPES[i] and not skill_pick.has(it["id"]) and Codex.copies(self, it["id"]) > 0 and (best == "" or [it["rarity"], Codex.lv(self, it["id"])] > [Codex.item(best)["rarity"], Codex.lv(self, best)]):
			best = it["id"]
	return best


func skill_name(i: int) -> String:
	var id := active_skill(i)
	return SKILLS[i][0] if id == "" else str(Codex.item(id)["name"])


# Removed: func skill_power(i: int) -> float:   # 발동 배율 — 등급(N→EX)마다 +50%, 색 별 단계마다 +10% (기본 스킬 대비 증가분에 곱)
func skill_power(i: int, of := "") -> float:   # Modified: C-60 — of: 그 도감 스킬을 쓸 때의 배율 / 발동 배율 — 등급(N→EX)마다 +50%, 색 별 단계마다 +10% (기본 스킬 대비 증가분에 곱)
	var base: float = SKILLS[i][1]
	# Removed: var id := "" if batch_cheat else active_skill(i)
	var id := "" if batch_cheat else of if of != "" else active_skill(i)   # Modified: C-60
	if id == "":
		return base
	# Removed: return 1.0 + (base - 1.0) * (1.0 + 0.5 * int(Codex.item(id)["rarity"])) * (1.0 + 0.1 * Codex.lv(self, id))
	var r := int(Codex.item(id)["rarity"])   # Modified: C-383 — 별을 많이 쌓은 N(x4.40)이 새 EX(x4.50)와 같던 것 → 별 한 단계의 효과도 등급에 비례 (N 2% ~ UR 10% ~ EX 12%)
	return 1.0 + (base - 1.0) * SKILL_GRADE[r] * (1.0 + 0.02 * (r + 1) * Codex.lv(self, id)) * Codex.eff(self, 7)   # Modified: C-455


func skill_put(k: int, id: String) -> void:   # Added: C-242 — k 칸에 끼움. 다른 칸에 있던 스킬이면 두 칸을 맞바꿈
	var j := range(SKILLS.size()).map(func(i): return active_skill(i)).find(id)
	var old := active_skill(k)
	skill_pick[k] = id
	if j >= 0 and j != k:
		skill_pick[j] = old


func skill_put_gain(k: int, id: String) -> float:   # Added: C-404 — k 칸에 끼우면(서로 바뀌는 칸까지) 평균 공격이 얼마나 달라지는지 (0.02 = +2%)
	var avg := func() -> float:   # ponytail: 두 스킬이 겹쳐 켜지는 시간은 따로 곱하지 않음 (skill_best 와 같은 기준)
		return range(SKILLS.size()).reduce(func(m, i): return m + (skill_power(i) - 1.0) * skill_dur(i) / skill_wait(i), 1.0)   # Modified: C-455
	var keep := skill_pick.duplicate()
	var was: float = avg.call()
	skill_put(k, id)
	var now: float = avg.call()
	skill_pick = keep
	return now / was - 1.0


func skill_best() -> Array:   # Added: C-373 — [자동 장착]: 가진 스킬 중 센 셋을 효과가 큰 칸부터. 지금이 가장 좋으면 []
	var w := range(SKILLS.size()).map(func(i): return (SKILLS[i][1] - 1.0) * SKILLS[i][2] / SKILLS[i][3])   # 칸의 몫: 배율 x 켜진 시간 비율
	var own: Array = Codex.list(1).map(func(it): return it["id"]).filter(func(id): return Codex.copies(self, id) > 0)
	var pw := {}   # Added: C-480 — 견줄 때마다 세기를 다시 셈하던 것
	for id in own:
		pw[id] = skill_power(0, id)
	own.sort_custom(func(x, y): return pw[x] > pw[y])   # Modified: C-480
	var ord := range(SKILLS.size())
	ord.sort_custom(func(x, y): return w[x] > w[y])
	var out: Array = ["", "", ""]
	for k in range(mini(ord.size(), own.size())):
		out[ord[k]] = own[k]
	var sum := func(ids: Array) -> float:
		var s := 0.0
		for i in range(ids.size()):
			s += w[i] * ((skill_power(i, ids[i]) if ids[i] != "" else SKILLS[i][1]) - 1.0) / (SKILLS[i][1] - 1.0)
		return s
	return out if sum.call(out) > sum.call(range(SKILLS.size()).map(func(i): return active_skill(i))) + 0.000001 else []


func skill_better(id: String) -> bool:   # Added: C-234 — 어느 칸이든 끼우면 지금보다 세지는 스킬인지
	return range(SKILLS.size()).any(func(i): return skill_power(i, id) > skill_power(i))


func skill_mult() -> float:   # Added: 지금 켜진 스킬 배율의 곱
	var m := 1.0
	for i in range(SKILLS.size()):
		if skill_left[i] > 0.0:
			# Removed: m *= SKILLS[i][1]
			m *= skill_power(i)   # Modified: 도감 스킬 위력
	return m


func event_cp_mult() -> float:
	return _buff_gain(CheatModel.EVENT_CP) if buff_cp_left > 0.0 else 1.0


func event_dash_mult() -> float:
	return _buff_gain(CheatModel.EVENT_DASH) if buff_dash_left > 0.0 else 1.0


# 이벤트 시계: 진행 중(최근 60초에 50스테이지 이상 또는 보스 도전)일 때만 90초 간격으로 등장
func _tick_events(dt: float) -> void:
	play_sec += dt
	buff_cp_left = maxf(0.0, buff_cp_left - dt)
	for i in range(SKILLS.size()):   # Added: 스킬 쿨다운·지속, AUTO 면 준비되는 대로 발동
		skill_cd[i] = maxf(0.0, skill_cd[i] - dt)
		skill_left[i] = maxf(0.0, skill_left[i] - dt)
		if skill_auto:
			cast_skill(i)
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
			# Removed: if event.get("fight", false) and ratio() >= 1.0:   # Added: 보스 난입 30초 자동 전투 — 이길 수 있으면 보상
				# Removed: claim_event()
			# Removed: else:
			event = {}   # Modified: C-188 — 난입은 누르면 바로 전투 장면
		return
	# Removed: if path == "idle" or not _active:
	# Removed: if path == "idle" or (not _active and Daily.count(self, "events") >= WALL_EVENTS):   # Modified: C-169 — 보스에 막힌 날은 하나도 안 나와 일일·주간 미션을 못 끝내던 것
	if not _active and Daily.count(self, "events") >= WALL_EVENTS:   # Modified: C-169 — 보스에 막힌 날은 하나도 안 나와 일일·주간 미션을 못 끝내던 것   # Modified: C-211
		return
	if quest_idx < 5 and loops == 0:   # Added: C-169 — 첫 퀘스트 안내 줄을 가리지 않게
		return
	_ev_timer += dt if _active else dt / 3.0   # Modified: C-169 — 막혔을 때는 뜸하게
	if _ev_timer >= CheatModel.EVENT_EVERY:
		_ev_timer = 0.0
		# Removed: var ids: Array = EVENTS.keys()
		var ids: Array = EVENT_SPAWN   # Modified: C-188
		var id: String = ids[_rng.randi() % ids.size()]
		# Removed: if id == "rift" and ratio() < CheatModel.DASH_RATIO:
		# Removed: 	id = "goblin"   # 결계 균열은 질주 중에만
		if id == "intruder" and ratio() < 1.0:   # Modified: C-188 — 못 이길 때는 난입하지 않음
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


func finale_sec() -> float:   # Added: C-478 — 마지막 전투에서 지난 시간 (막으면 그 단계만큼 건너뜀). 아니면 0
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
			# return "마왕: 결제를 받아라! ..."   # Removed: 치트(V₩ 충전) 전제 연출
			# Removed: return "마왕: 받아라, 어둠의 일격! (%d/3) — [막기]로 막아 내세요." % finale_phase
			return "마왕의 일격! (%d/3)" % finale_phase   # Modified: C-24 — 글 줄임
		4:
			# return "...충전했느냐? 그 버튼은 반칙이다!" ...   # Removed: 치트 전제 연출
			return "마왕: 크윽... 이것이 용사의 힘인가!"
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
		"용사 %s의 이름이 대륙 곳곳에 새겨집니다." % nick,   # Modified: 닉네임 (조사 '의'는 받침 무관)
		# "용사의 이름이 대륙 곳곳에 새겨집니다.",   # Removed (Modified: 치트(V₩ 충전)·운영팀 결제 경고 줄 → 평범한 엔딩 줄)
		"그리고 모험은 계속됩니다. 수고하셨습니다."]
	if mail_blocked:
		L.append("[운영팀] 메일은 차단되지 않았습니다.")
	L.append("함께한 동료와 상점 요정이 배웅합니다.")   # Modified: 운영팀 해명(치트 메일) 줄 삭제
	return L


# Added: 이벤트 조작 (24 문서 3장). 제한 시간 안에 1~5번 클릭. 옵션은 event_options() 순서의 번호로 event_act(i)
# Removed: const EVENT_TIME := {"goblin": 10.0, "intruder": 30.0, "rift": 5.0, "merchant": 30.0, "fairy": 30.0}
const EVENT_TIME := {"goblin": 40.0, "intruder": 60.0, "rift": 10.0, "merchant": 60.0, "fairy": 60.0}   # Modified: P-28 — 설정의 "시간 2배"를 모두에게   # Modified: C-188 — 고블린 10 → 20초
const EVENT_SPAWN := ["goblin", "intruder", "merchant"]   # Added: C-188 — 글이 시키는 단추를 누르는 균열·요정은 나오지 않음
const GOBLIN_HITS := 3   # Added: C-188
const MERCHANT_OPTIONS := ["다이아 100", "골드 상자 1개", "스킨 염색"]
const FAIRY_PRICES := ["₩1,100", "₩3,300", "₩5,500"]   # Modified: V₩(치트 충전 화폐) 표기 삭제


func _new_event(id: String) -> Dictionary:
	var e := {"id": id, "left": EVENT_TIME[id]}   # Modified: P-28
	match id:
		"goblin":   # 약점 5곳 중 무작위 3곳을 모두 클릭
			# Removed: var spots := [0, 1, 2, 3, 4]
			# Removed: spots.shuffle()
			# Removed: e["weak"] = spots.slice(0, 3)
			# Removed: e["hit"] = []
			e["hit"] = 0   # Modified: C-188 — 숫자 단추 찍기 → 뛰어다니는 고블린을 세 번 때리기
		"merchant":   # Added: C-188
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
			# Removed: return ["약점 1", "약점 2", "약점 3", "약점 4", "약점 5"]
			# Removed: return ["1", "2", "3", "4", "5"]   # Modified: C-30
			# Removed: return ["잡기"]
			return ["잡기  %d" % int(EVENTS["goblin"]["gems"])]   # Modified: C-395 — 얼마를 받는지 / C-188 — 화면을 크게 덮은 메뉴에서도 잡을 수 있게
		"intruder":
			# Removed: return [] if event.get("fight", false) else ["도전"]
			# Removed: return ["도전"]
			return ["도전  %d" % int(EVENTS["intruder"]["gems"])]   # Modified: C-395 / C-188
		"rift":
			return ["좌", "우"]
		"merchant":
			# Removed: return MERCHANT_OPTIONS
			# Removed: return ["다이아 100", "골드 " + NumFmt.korean(event["gold"])]   # Modified: C-188 — 골드 상자(유료 재고)·스킨 염색(아무것도 없음)을 뺌
			# Removed: return ["받기 100", "받기 " + NumFmt.korean(event["gold"])]
			return ["받기  100", "받기  " + NumFmt.korean(event["gold"])]   # Modified: C-395   # Modified: C-202 — 내는 값으로 읽히던 것 (화면에서는 앞에 다이아·골드 그림)
		"fairy":
			return FAIRY_PRICES
	return []


func event_prompt() -> String:
	if event.is_empty():
		return ""
	match event["id"]:
		"goblin":
			# Removed: return "보물 고블린! 약점 3곳을 모두 누르세요 (%d/3)" % event["hit"].size()
			# Removed: return "보물 고블린! 약점을 누르세요 (%d/3)" % event["hit"].size()   # Modified: C-24 — 글 줄임
			# Removed: return "보물 고블린   약점 찾기 %d/3" % event["hit"].size()   # Modified: C-30 — 한 줄에 들어가게
			return "보물 고블린   %d/%d" % [event["hit"], GOBLIN_HITS]   # Modified: C-188
		"intruder":
			# Removed: return "엘리트 보스가 난입했습니다. 전투 중… (30초)" if event.get("fight", false) else "보스 난입! 도전하시겠습니까?"
			# Removed: return "엘리트 보스가 난입했습니다. 전투 중… (30초)" if event.get("fight", false) else "보스 난입!"   # Modified: C-24 — 글 줄임
			# Removed: return "난입 보스와 전투 중" if event.get("fight", false) else "보스 난입!"   # Modified: C-30
			return "보스 난입!"   # Modified: C-188
		"rift":
			# Removed: return "결계 균열! 피하세요: %s (%d/3)" % ["좌" if event["seq"][event["idx"]] == 0 else "우", event["idx"]]
			return "결계 균열   %s로 피하기 %d/3" % ["좌" if event["seq"][event["idx"]] == 0 else "우", event["idx"]]   # Modified: C-30
		"merchant":
			# Removed: return "떠돌이 상인의 특가! 무료 상품 하나를 고르세요"
			# Removed: return "떠돌이 상인! 하나를 고르세요"   # Modified: C-24 — 글 줄임
			return "떠돌이 상인"   # Modified: C-30
		"fairy":
			# Removed: return "상점 요정: 결제창이 고장 났어요. 가격표 %s 를 눌러 주세요" % FAIRY_PRICES[event["correct"]]
			# Removed: return "상점 요정! 가격표 %s 를 누르세요" % FAIRY_PRICES[event["correct"]]   # Modified: C-24 — 글 줄임
			return "상점 요정   %s 고르기" % FAIRY_PRICES[event["correct"]]   # Modified: C-30
	return ""


func event_act(i: int) -> bool:
	if event.is_empty() or i < 0 or i >= event_options().size():
		return false
	match event["id"]:
		"goblin":
			# Removed: if event["weak"].has(i) and not event["hit"].has(i):
				# Removed: event["hit"].append(i)
			# Removed: if event["hit"].size() >= 3:
				# Removed: return claim_event()
			event["hit"] += 1   # Modified: C-188
			if event["hit"] >= GOBLIN_HITS:
				return claim_event()
		"intruder":
			# Removed: event["fight"] = true
			# Removed: event["left"] = 30.0 * event_time_mult
			return claim_event()   # Modified: C-188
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


func claim_event(choice: int = -1) -> bool:   # Modified: 상인 선택(choice) 지원
	if event.is_empty():
		return false
	var e: Dictionary = EVENTS[event["id"]]
	if event["id"] == "merchant":
		gems += 100.0 if choice == 0 else 0.0
		# Removed: gold_box_stock += 1 if choice == 1 else 0
		gold += float(event.get("gold", 0.0)) if choice == 1 else 0.0   # Modified: C-188
	else:
		gems += e["gems"]
		gold_box_stock += e["box"]
	if e["buff"] == "cp":
		buff_cp_left = CheatModel.EVENT_BUFF_SEC
	else:
		buff_dash_left = CheatModel.EVENT_BUFF_SEC
	ev_done += 1
	say("event_click")
	Daily.add(self, "events")   # Added: 일일 미션 집계
	ev_by_type[event["id"]] = ev_by_type.get(event["id"], 0) + 1
	event = {}
	return true


func is_boss() -> bool:
	return g % CheatModel.BOSS_EVERY == 0


# ── 전투 ────────────────────────────────────────────────────────
func step(dt: float) -> void:
	# Removed: if ended:   # P-24 — 엔딩 뒤에도 전투가 이어짐
	# Removed: 	return
	var climb := climb_speed()   # Added: P-19
	_carry += dt * climb   # Modified: P-19 — 환생할 때마다 같은 길을 15~28분씩 다시 걷던 것
	if stat_auto:   # Added: 루프 57회차 — 1초마다 일괄 강화
		_stat_auto_t += dt
		if _stat_auto_t >= 1.0:
			_stat_auto_t = 0.0
			upgrade_all()
	var was_blocked := blocked
	blocked = false
	_tick_events(dt)   # Added
	Companions.tick(self, dt)   # Added: 동료 스킬 자동 발동
	if play_sec < 1.0:
		say("start", true)
	if was_blocked:
		say("first_wall", true)
	_idle_t += dt   # 이벤트·조작이 없을 때 가끔 한마디
	if _idle_t >= 120.0:
		_idle_t = 0.0
		say("idle")
	Unlocks.advance(self, dt / 60.0)   # Added: 원정 게임 시계
	idle_sec += dt   # Added: C-624 / Modified: C-625
	if idle_sec - idle_paid >= 3600.0:
		_give_online()
	_ach_t += dt
	if _ach_t >= 1.0:   # Added: 업적 판정은 1초마다
		_ach_t = 0.0
		var fresh := Achievements.check(self)
		if fresh.size() > 0:
			last_ach = fresh
	_check_mails()
	if pool_world() > inbox_world:   # Added: 환영·월드 도달 축하 우편 (저장되는 inbox_world 로 한 번씩)
		Mailbox.on_world(self, pool_world())
	if g == Formulas.TOTAL and finale_phase < 5 and ratio() >= 1.0:   # Added: 마왕 앞에서 피날레 (전투 정지)
		_carry = 0.0
		_tick_finale(dt)
		return
	while _carry > 0.0:
		if traits.has("batch"):   # Added: 특성 자동화 (일괄 처리·자동 환생)
			_auto()
		var r := ratio()
		var cost: float
		# Removed: if r >= CheatModel.DASH_RATIO and trial != "walk":   # Modified: 걸어서 시련 — 질주 없음
		if r >= CheatModel.DASH_RATIO:   # Modified: 걸어서 시련 — 질주 없음   # Modified: C-211
			cost = 0.2 if is_boss() else 1.0 / dash_speed()   # Modified: 길 선택 반영
		elif farming and not boss_auto and is_boss():   # Added: G-3 — 자동 도전 꺼짐: [보스 도전]을 누를 때까지 반복 사냥
			blocked = true
			_farm_gold(_carry / climb)   # Modified: P-19 — 반복 사냥 골드는 그대로
			_carry = 0.0
			return
		# Removed: elif r >= 1.0 or not is_boss():
		elif not is_boss():   # Modified: C-115
			cost = CheatModel.stage_seconds(r, g, speed())
		# Removed: else:
		# Removed: 	blocked = true   # 보스 패배: 이전 스테이지를 반복하며 골드 사냥
		# Removed: 	farming = true   # Added: G-3
		# Removed: 	_farm_gold(_carry)
		# Removed: 	_carry = 0.0
		# Removed: 	return
		else:   # Modified: C-115 — 스킬이 꺼지면 넣은 피해를 버리던 것 → 제한 시간 30초 동안 쌓음
			if boss_g != g:
				boss_g = g
				boss_dmg = 0.0
				boss_t = 0.0
			var lim := boss_limit()   # Added: C-455
			var per := r * speed() / Formulas.T_BOSS   # 1초에 깎는 비율
			var use := maxf(0.0, minf(_carry, minf((1.0 - boss_dmg) / per, (lim - boss_t) / speed())))   # Modified: C-455
			boss_dmg += per * use
			boss_t += use * speed()
			_carry -= use
			if r < 1.0:   # 모자란 동안에는 이전 스테이지를 반복하며 골드 사냥
				blocked = true
				_farm_gold(use / climb)   # Modified: P-19
			if boss_dmg < 1.0 - 1e-9:
				if boss_t >= lim - 1e-9:   # 시간 초과: 보스 패배, 처음부터 다시
					boss_last = [g, 1.0 - boss_dmg]   # Added: C-165
					boss_dmg = 0.0
					boss_t = 0.0
					boss_fails += 1
					Packages.trigger(self, "wall_support")   # Added: BM
					farming = true   # Added: G-3
				continue
			cost = 1.0   # 쓰러지는 시간
		if _carry < cost:
			return
		_carry -= cost
		_clear()
		farming = false   # Added: G-3 — 보스를 넘으면 반복 사냥 끝
		# Removed: if ended:   # P-24
		# Removed: 	return


func boss_limit() -> float:   # Added: C-455 — 보스 제한 시간
	return Formulas.T_BOSS * Codex.eff(self, 11)


# Added: G-3 — [보스 도전]: 반복 사냥을 멈추고 다음 틱에 보스에 다시 도전 (전투력이 모자라면 다시 짐)
func challenge_boss() -> void:
	farming = false


# Added: 용사 레벨 — L레벨에서 다음까지 20*L 경험치. [레벨, 이번 레벨 진행 0~1]
func hero_level() -> Array:
	var L := int(floor((1.0 + sqrt(1.0 + hero_exp / 2.5)) / 2.0))   # 누적 10*L*(L-1) 의 역함수
	var base := 10.0 * L * (L - 1)
	return [L, clampf((hero_exp - base) / (20.0 * L), 0.0, 1.0)]


func _clear() -> void:
	# C-211 — 길·시련 없앰
	# Removed: if trial != "" and g >= trial_goal():   # Added: C-186
	# Removed: 	_finish_trial()
	Daily.add(self, "kill")   # Added: 주간 처치 레이스 집계
	Codex.mon_kill(self, g)   # Added: C-575
	# Removed: hero_exp += 1.0 + Formulas.world_of(g)
	hero_exp += (1.0 + Formulas.world_of(mini(g, Formulas.TOTAL))) * Codex.eff(self, 16)   # Added: 경험치 (높은 월드일수록 많이) / Modified: 엔딩 뒤 월드 11 몫이 붙던 것 — 마지막 월드에 고정
	if is_boss() and g > best and WorldData.zone_info(g).has("line"):   # Added: 구역·월드 보스 첫 처치 대사 (03 문서 6장)
		last_boss_line = "%s: %s" % [WorldData.boss_name(g), WorldData.zone_info(g)["line"]]
	if is_boss():
		Daily.add(self, "boss")   # Added: 일일 미션 집계
		if g % CheatModel.ZONE == 0 and g > best:
			say("zone_clear")
	if g > best:
		Daily.add(self, "record")
	if is_boss():   # Added: C-198
		boss_gem = 0.0
	if is_boss() and g > best:   # 첫 클리어 보상: 일반 50, 구역 500, 월드 5000 (환생해도 중복 지급 없음)
		# Removed: gems += 5000.0 if g % Formulas.STAGES == 0 else (500.0 if g % CheatModel.ZONE == 0 else 50.0)
		boss_gem = 5000.0 if g % Formulas.STAGES == 0 else (500.0 if g % CheatModel.ZONE == 0 else 50.0)   # Modified: C-198
		boss_gem = roundf(boss_gem * Codex.eff(self, 31))   # Added: C-455
		gems += boss_gem
	# gold += Formulas.boss_hp(g) / 1000.0 * gold_mult()   # Removed: 골드 수입을 훈련소 기준(Training.income)으로 교체
	gold += Training.income(g) * gold_mult()   # Modified: 광고 골드 버프·옵션·훈련 반영
	if g > best and g % 1000 == 0:   # Added: BM
		Packages.trigger(self, "pkg_stage")
	best = maxi(best, g)
	g += 1
	_win_stages += 1
	var w0 := pool_world()
	max_g = maxi(max_g, g)
	if pool_world() > w0:
		respec_free = true   # Added: 새 월드 진입 시 특성 무료 재배치
		say("world_%d" % pool_world(), true)
		world_enter_sec[pool_world()] = play_sec
		WorldOpen.start(self, pool_world())   # Added: 월드 오픈 이벤트 시작
		Packages.trigger(self, "pkg_world")   # Added: BM
		Packages.trigger(self, "lim_world")
	# Removed: if g > Formulas.TOTAL:
	if g > Formulas.TOTAL and not ended:   # Modified: P-24 — 한 번만
		ended = true
		say("ending")


func farm_stage() -> int:   # Added: C-293 — 반복 사냥하는 스테이지. 보스를 막 잡은 뒤면 그 보스 앞 (빠른 사냥·패키지 골드가 21분의 1로 줄던 것)
	var prev := maxi(g - 1, 1)
	return prev - 1 if prev % CheatModel.BOSS_EVERY == 0 else prev


# Added: 분당 골드 (현재 스테이지 사냥 속도 기준, _farm_gold 와 같은 식). 막혀 있어도 이전 스테이지를 반복 사냥
func gold_per_min() -> float:
	# Removed: var prev := maxi(g - 1, 1)
	# Removed: if prev % CheatModel.BOSS_EVERY == 0:   # Modified: C-63 — 보스 바로 다음 스테이지에서 분당 골드가 10분의 1로 떨어져 보이던 것
	# Removed: 	prev -= 1
	var prev := farm_stage()   # Modified: C-293
	var per := CheatModel.stage_seconds(cp() * ad_buff() / (Formulas.req_cp(prev) * wall(prev)), prev, speed())   # Modified: 월드 벽
	return 0.0 if per <= 0.0 else 60.0 / per * Training.income(prev) * gold_mult()


# Added: 루프 75회차 — dt 초 사냥하면 받을 골드 (_farm_gold 와 같은 계산, 상태는 안 바꿈) — 빠른 사냥 창 미리 보기
func farm_preview(dt: float) -> float:
	# Removed: var prev := maxi(g - 1, 1)
	var prev := farm_stage()   # Modified: C-293
	var per := CheatModel.stage_seconds(cp() * ad_buff() / (Formulas.req_cp(prev) * wall(prev)), prev, speed())
	return 0.0 if per <= 0.0 else int((_farm + dt) / per) * Training.income(prev) * gold_mult()


func _farm_gold(dt: float) -> int:   # Modified: 사냥 횟수를 돌려줌 (접속 보상 창 표시용)
	# Removed: var prev := maxi(g - 1, 1)
	var prev := farm_stage()   # Modified: C-293
	_farm += dt
	var per := CheatModel.stage_seconds(cp() * ad_buff() / (Formulas.req_cp(prev) * wall(prev)), prev, speed())   # Modified: 월드 벽
	var n := int(_farm / per)
	if n > 0:
		_farm -= n * per
		# gold += n * Formulas.boss_hp(prev) / 1000.0 * gold_mult()   # Removed: Training.income 으로 교체
		gold += n * Training.income(prev) * gold_mult()
		Codex.mon_kill(self, prev, n)   # Added: C-575
		Tutorial.count(self, "kill", n)   # Added: C-20 — 보스에 막혀 반복 사냥 중에도 처치 퀘스트는 진행
	return n   # Added


# ── 소환 ────────────────────────────────────────────────────────
func first_ten(s: int) -> bool:   # Added: C-152 — 아직 동료 10회 소환을 안 한 새 게임
	Codex._ensure()
	return s == Companions.SYS and not batch_cheat and holdings[s].reduce(func(a, b): return a + b, 0.0) < 10.0


const PITY := [[2, 100], [3, 1000]]   # Added: BM — 짧은 천장: SR 100회, SSR 1000회 안에 1장 (열린 등급만)


func pity_left(s: int, i: int) -> int:   # Added: BM — 확정까지 남은 횟수, 아직 안 열린 등급이면 -1
	if not Codex.rarity_open(self, PITY[i][0]):
		return -1
	return PITY[i][1] - int(pity.get("%d_%d" % [s, i], 0))


func summon(s: int, n: int) -> Dictionary:
	n = mini(n, int(gems / PULL_GEMS))
	if n <= 0:
		return {}
	gems -= n * PULL_GEMS
	total_pulls += n
	mileage += n   # Added: 마일리지 적립
	pig = minf(Packages.PIG_CAP, pig + n * PULL_GEMS * Packages.PIG_RATE)   # Added: C-634
	sum_exp[s] = float(sum_exp[s]) + n * Codex.eff(self, 17)   # Added: C-400 — 소환할수록 소환 레벨이 오름 (조각으로 올라 100번 뽑아도 0 / 150 이던 것)
	Daily.add(self, "pulls", n)   # Added: 일일 미션 집계
	var got := PullSampler.sample_pulls(_rng, n, pool_world())
	# Removed: if not batch_cheat and int(sumlv[s]) > 0:
	if not batch_cheat and sumlv_bonus(s) > 0.0:   # Modified: C-443 — VIP 추가 소환은 소환 레벨 0에서도   # Added: 소환 레벨 보너스 — 레벨당 1.5% 추가 소환(무료, 상위 등급 확률 증가 효과) + 소환당 조각
		# Removed: var extra := int(n * 0.015 * int(sumlv[s]) + _rng.randf())
		var extra := int(n * sumlv_bonus(s) + _rng.randf())   # Modified: C-254
		if extra > 0:
			var eg := PullSampler.sample_pulls(_rng, extra, pool_world())
			for k in range(got.size()):
				got[k] += eg[k]
		frag[s] = float(frag[s]) + n * 0.05 * int(sumlv[s])
	if n >= 10 and first_ten(s):   # Added: C-152 — 첫 동료 10회: SR 1명 확정 (가장 낮은 등급 한 장과 바꿈)
		var sr := int(Codex.rarities[2]["min_grade"])
		if got.slice(sr).all(func(x): return x == 0):
			for k in range(sr):
				if got[k] > 0:
					got[k] -= 1
					break
			got[sr] += 1
	if not batch_cheat:   # Added: BM — 짧은 천장: 채우면 가장 낮은 등급 한 장이 확정 등급으로 바뀜
		for i in range(PITY.size()):
			if pity_left(s, i) < 0:
				continue
			var pk := "%d_%d" % [s, i]
			var mg := int(Codex.rarities[PITY[i][0]]["min_grade"])
			pity[pk] = 0 if got.slice(mg).any(func(x): return x > 0) else int(pity.get(pk, 0)) + n
			if int(pity[pk]) >= PITY[i][1]:
				pity[pk] = 0
				for k in range(mg):
					if got[k] > 0:
						got[k] -= 1
						break
				got[mg] += 1
	for k in range(got.size()):
		holdings[s][k] += got[k]
	if not batch_cheat:   # Added: 소원 목록 — 고른 등급이 자연히 나오면 게이지 초기화, WISH_N 회 못 만나면 1장 확정 (치트 경로 제외)
		var wk := wish_grade(s)
		if got.slice(wk).any(func(x): return x > 0):   # Modified: C-545 — 짧은 천장처럼 그 등급 이상이 나오면 / Removed: if got[wk] > 0:
			wish_gauge[s] = 0
		else:
			wish_gauge[s] = int(wish_gauge[s]) + n
			if int(wish_gauge[s]) >= wish_need(s):   # Modified: 기대 횟수의 2배(운 나쁠 때만 보정). 고정 횟수는 후반 대량 소환에서 등급을 통째로 올려 엔딩이 450일로 당겨짐
				wish_gauge[s] = 0
				wish_day[s] = day
				holdings[s][wk] += 1
				got[wk] += 1
	_cp = -1.0
	var fresh: Array = [] if batch_cheat else Codex.sync(self) + Companions.sync(self)   # Added: 새로 발견한 도감 아이템·동료 (소환 결과 창용)
	if n >= 10 and gems < 10 * PULL_GEMS:   # Added: BM — 다이아를 다 쓴 때
		Packages.trigger(self, "lim_empty")
	if not batch_cheat:   # Added: C-532 — 높은 등급부터 여섯 가지만 남김
		var pg: Dictionary = Companions.last_gain if s == Companions.SYS else Codex.last_gain
		var pl := pg.keys().map(func(id): return [id, int((Companions.info(id) if s == Companions.SYS else Codex.item(id))["rarity"]), int(pg[id])])
		pl.sort_custom(func(a, b): return a[1] > b[1] or a[1] == b[1] and a[2] > b[2])
		pull_log[s].push_front([day, n, pl.slice(0, 6)])
		pull_log[s].resize(mini(pull_log[s].size(), PULL_LOG))
	# Removed: return {"system": s, "n": n, "got": got, "new_items": fresh}
	return {"system": s, "n": n, "got": got, "new_items": fresh, "gain": {} if batch_cheat else (Companions.last_gain if s == Companions.SYS else Codex.last_gain).duplicate(), "gear": [] if batch_cheat or s != Companions.SYS else Companions.last_gear.duplicate()}   # Modified: 루프 7회차 — 동료도   # Modified: 아이템별 획득 (결과 창)


# Added: 소환 레벨 — 월드가 열릴수록 상한이 늘고(월드당 +5), 비용은 그 시스템의 조각
func sumlv_cap() -> int:
	return mini(60, 5 + 5 * pool_world())


func sumlv_bonus(s: int) -> float:   # Added: C-254 — 추가 소환 비율 (화면에도 같은 값)
	# Removed: return 0.015 * int(sumlv[s])
	return 0.015 * int(sumlv[s]) + vip_sum("summon") + Codex.eff(self, 18) - 1.0   # Modified: C-443


func sumlv_cost(s: int) -> float:
	return 150.0 * pow(1.4, int(sumlv[s]))


func sumlv_auto() -> void:   # Added: 자동 플레이 — 조각이 비용의 2배 이상일 때만 (강화 몫을 남김)
	for s in range(Formulas.SYSTEM_COUNT):
		# Removed: while float(frag[s]) >= 2.0 * sumlv_cost(s) and sumlv_up(s):
		while sumlv_up(s):   # Modified: C-400 — 조각을 안 쓰므로 바로
			pass


func sumlv_ready(s: int) -> bool:   # Added: C-328 — [레벨 업] 버튼과 빨간 점이 함께 쓰는 기준
	# Removed: return int(sumlv[s]) < sumlv_cap() and float(frag[s]) >= sumlv_cost(s)
	return int(sumlv[s]) < sumlv_cap() and float(sum_exp[s]) >= sumlv_cost(s)   # Modified: C-400


func sumlv_up(s: int) -> bool:
	# Removed: if int(sumlv[s]) >= sumlv_cap() or float(frag[s]) < sumlv_cost(s):
	if not sumlv_ready(s):   # Modified: C-400
		return false
	# Removed: frag[s] = float(frag[s]) - sumlv_cost(s)
	sum_exp[s] = float(sum_exp[s]) - sumlv_cost(s)
	sumlv[s] = int(sumlv[s]) + 1
	Items.on_sumlv(self, s, int(sumlv[s]))   # Added: 단계 보상 종류 선택권·랜덤권
	return true


# Added: 소원 목록 — 풀 최고 등급 바로 아래(0)부터 2칸 더 아래까지 고름
const WISH_N := 300


func wish_grade(s: int) -> int:
	# Modified: C-545 — UR·UR+·UR++ 가운데 고르던 것. 받는 것은 똑같은 UR 한 장인데 횟수만 4.4만·14.5만·48.4만이고 기본이 가장 손해였음 → 등급째로 고르고 그 등급에서 가장 빠른 확정
	return int(Codex.rarities[maxi(Codex.rarity_of_grade(pool_top() - 1) - int(wish[s]), 0)]["min_grade"])
	# Removed: return maxi(pool_top() - 1 - int(wish[s]), 0)   # Modified: 풀 최고-2 부터 (확정이 너무 세서 엔딩이 450일로 당겨짐)


func wish_need(s: int) -> int:
	return int(ceil(2.0 / (0.7 * pow(Formulas.GRADE_RATE, wish_grade(s)))))


func wish_covered(s: int) -> bool:   # Added: C-412 — 짧은 천장이 같거나 더 높은 등급을 더 빨리 주는가 (그러면 소원은 쓸모가 없음)
	for i in range(PITY.size()):
		if pity_left(s, i) >= 0 and int(Codex.rarities[PITY[i][0]]["min_grade"]) >= wish_grade(s) and PITY[i][1] <= wish_need(s):
			return true
	return false


func wish_cycle(s: int) -> void:
	wish[s] = (int(wish[s]) + 1) % 3
	if wish_covered(s):   # Added: C-412 — 쓸모 있는 등급만 (아래 등급은 모두 천장에 덮임)
		wish[s] = 0
	# Removed: wish_gauge[s] = 0   (버튼 한 번에 쌓은 천장이 말없이 사라짐 — 장르 픽업 천장은 이어짐. 소환 횟수 그대로라 악용 여지 없음)   # Modified: 루프 62회차


# Added: 등급 선택권 (10 문서 4장). 사용 시점의 풀 최고 등급 바로 아래 등급 1장을 시스템 s 에 받음
func grade_tickets() -> int:
	return mileage / 1000 + bonus_tickets - tickets_used


func use_grade_ticket(s: int) -> bool:
	if grade_tickets() <= 0 or s < 0 or s >= Formulas.SYSTEM_COUNT:
		return false
	tickets_used += 1
	holdings[s][maxi(pool_top() - 1, 0)] += 1
	_cp = -1.0
	# Added: 루프 20회차 — 바로 도감·동료로 변환하고 결과(무엇을 얻었는지)를 남김. 전에는 다음 소환까지 아이템이 안 생겼음
	var got: Array = []
	got.resize(Formulas.GRADE_COUNT)
	got.fill(0)
	got[maxi(pool_top() - 1, 0)] = 1
	var fresh: Array = [] if batch_cheat else Codex.sync(self) + Companions.sync(self)
	last_ticket = {"ticket": true, "system": s, "n": 1, "got": got, "new_items": fresh, "gain": {} if batch_cheat else (Companions.last_gain if s == Companions.SYS else Codex.last_gain).duplicate(), "gear": [] if batch_cheat or s != Companions.SYS else Companions.last_gear.duplicate()}
	return true


var last_ticket := {}   # Added: 루프 20회차 — 마지막 등급 선택권 결과 (결과 창용, 저장 안 함)


func summon_max(s: int) -> Dictionary:
	return summon(s, int(gems / PULL_GEMS))


# 다이아를 5종에 균등하게 (나머지는 앞 시스템부터)
func summon_all_max() -> Array:
	var total := int(gems / PULL_GEMS)
	var out: Array = []
	for s in range(Formulas.SYSTEM_COUNT):
		var share := total / Formulas.SYSTEM_COUNT + (1 if s < total % Formulas.SYSTEM_COUNT else 0)
		out.append(summon(s, share))
	return out


# ── 골드 능력치 ─────────────────────────────────────────────────
# Removed: const STAT_OVER_R := 1.06
const STAT_OVER_R := 1.15   # Modified: 1.06 은 너무 약함 (원인 분리 실험 2026-12-20: 도감·동료를 꺼도 무과금 197일) / Added: 옛 승급 상한을 넘은 레벨은 비용이 단계마다 x1.06 더 (무제한이지만 완만한 상한 — 무과금 엔딩 속도 보정 2026-12-20)

const CRIT_OVER_R := 1.03   # Added: C-23 — 치명 확률은 완만하게 (1.15 로는 엔딩 무렵에야 100% 라 다중 치명이 안 보임)


func stat_wait_tier(i: int) -> bool:   # Added: C-481 — 승급 단계의 레벨을 다 올려, 골드를 8시간 넘게 모으는 것보다 승급이 먼저인지
	return i < 2 and tier < CheatModel.MAX_TIER and stats[i] >= old_cap(i) and gold < stat_cost(i) and stat_cost(i) > gold_per_min() * 480.0


func stat_cost(i: int) -> float:
	# Removed: return GOLD_COST_BASE * pow(GOLD_COST_R, stats[i])
	return GOLD_COST_BASE * pow(GOLD_COST_R, stats[i]) * pow(CRIT_OVER_R if i == 2 else STAT_OVER_R, maxi(0, stats[i] - old_cap(i))) * Codex.eff(self, 22)   # Modified: C-455 / 상한 초과분 비용 가중


# Added: G-11 — 배수만큼 올릴 때 드는 골드와 횟수 ([비용, 횟수]). n 이 1000000(최대)이면 가진 골드 안에서
func stat_cost_n(i: int, n: int) -> Array:
	# Modified: C-426 — 한 레벨씩 세던 반복문이 골드가 많으면 화면을 느리게 하던 것 → 등비 합 (옛 상한 아래·위 두 구간)
	# Removed: var s0: int = stats[i]
	# Removed: var c := 0.0
	# Removed: var k := 0
	# Removed: while k < n and stats[i] < level_cap(i):
	# Removed: var nc := stat_cost(i)
	# Removed: if n >= 1000000 and c + nc > gold:
	# Removed: break
	# Removed: c += nc
	# Removed: stats[i] += 1
	# Removed: k += 1
	# Removed: stats[i] = s0
	# Removed: return [c, k]
	var c := 0.0
	var k := 0
	var lv: int = stats[i]
	for seg in range(2):
		var top := mini(level_cap(i), old_cap(i)) if seg == 0 else level_cap(i)
		var m := mini(n - k, top - lv)
		if m <= 0:
			continue
		var r := GOLD_COST_R * (1.0 if seg == 0 else CRIT_OVER_R if i == 2 else STAT_OVER_R)
		var a := GOLD_COST_BASE * pow(GOLD_COST_R, lv) * pow(r / GOLD_COST_R, maxi(0, lv - old_cap(i))) * Codex.eff(self, 22)   # Modified: C-455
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
		Daily.add(self, "upg")   # Added: 일일 미션 집계
	if done > 0:
		_cp = -1.0
	return done


# Added: C-77 — 지금 살 수 있는 것 가운데 같은 골드로 전투력이 가장 많이 오르는 능력치 (없으면 -1). [일괄 강화]와 화면의 추천이 함께 씀
const CRIT_PAIR := 50   # Added: C-85

func best_stat() -> int:
	var pick := -1
	var top := 0.0
	# Removed: var base := gold_part(stats)   # C-85
	for i in range(4):
		if stats[i] >= level_cap(i) or gold < stat_cost(i):
			continue
		var a := stats.duplicate()   # Modified: C-85 — 치명 확률·피해는 곱이라 한쪽이 0 이면 이득도 0 → 둘 다 영영 안 올리던 것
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


# 일괄 강화   # Modified: C-77 — 1레벨 증가폭 순서(비싼 것부터 사서 손해) → 골드당 증가폭 순서
func upgrade_all() -> int:
	var total := 0
	while true:
		var pick := best_stat()
		if pick < 0:
			break
		upgrade_stat(pick)
		total += 1
	return total


# Removed: func upgrade_all() -> int:
# Removed: 	var total := 0
# Removed: 	while true:
# Removed: 		var pick := -1
# Removed: 		var gain := 0.0
# Removed: 		var base := gold_part(stats)
# Removed: 		for i in range(4):
# Removed: 			if stats[i] >= level_cap(i) or gold < stat_cost(i):
# Removed: 				continue
# Removed: 			var t := stats.duplicate()
# Removed: 			t[i] += 1
# Removed: 			var gn := gold_part(t) / base
# Removed: 			if gn > gain:
# Removed: 				gain = gn
# Removed: 				pick = i
# Removed: 		if pick < 0:
# Removed: 			break
# Removed: 		upgrade_stat(pick)
# Removed: 		total += 1
# Removed: 	return total


# 골드 상자: V₩1,100 "상한까지 채우기" (환생마다 재입고)
func gold_box_gain() -> Array:   # Added: C-192 — 골드 상자로 오르는 능력치 레벨 [공격력, 체력, 치명 확률, 치명 피해]
	return range(4).map(func(i): return maxi(old_cap(i) - int(stats[i]), 0))


func buy_gold_box() -> bool:
	if gold_box_stock <= 0 or won < GOLD_BOX_WON:
		return false
	won -= GOLD_BOX_WON
	spent_total += GOLD_BOX_WON
	gold_box_stock -= 1
	for i in range(4):
		# Removed: stats[i] = level_cap(i)
		stats[i] = maxi(int(stats[i]), old_cap(i))   # Modified: 무제한이 된 뒤에도 골드 상자는 예전 상한까지 채움
	_cp = -1.0
	return true


# ── 승급 ────────────────────────────────────────────────────────
func stone_need() -> int:
	return CheatModel.stone_per_tier(tier)


func stones_spare() -> int:   # Added: C-473 — 100단까지 다 올라도 남는 승급석
	return maxi(stones - range(tier, CheatModel.MAX_TIER).reduce(func(a, t): return a + CheatModel.stone_per_tier(t), 0), 0)


func swap_stones() -> int:   # Added: C-473 — 남는 승급석 1개 = 다이아 1개 (패키지를 다 사면 60일차에 6만 개가 쓸 곳 없이 남던 것)
	var n := stones_spare()
	stones -= n
	gems += n
	return n


func can_promote() -> bool:
	return tier < CheatModel.MAX_TIER and best >= (tier + 1) * CheatModel.ZONE and stones >= stone_need()


# Added: 루프 60회차 — 지금 승급석·최고 기록으로 한 번에 오를 수 있는 단계 (일괄 승급)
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
	Daily.add(self, "promo")   # Added: 미션 집계
	Packages.trigger(self, "pkg_tier")   # Added: BM
	_cp = -1.0
	return true


func dungeon_available() -> bool:
	if tier >= CheatModel.MAX_TIER:   # Added: P-24 — 100단을 다 오르면 승급석을 쓸 곳이 없음
		return false
	return dungeon_runs < 1 + ticket_runs


func run_dungeon() -> bool:
	if not dungeon_available():
		return false
	stones += CheatModel.stone_per_day(tier)
	dungeon_runs += 1
	Daily.add(self, "dungeon")   # Added: 일일 미션 집계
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
			finale_cheated = true   # Added: 마왕전 중 충전


# 하루 종료 N번: 일일 초기화, 승급 던전 자동 소탕(입장권 자동 구매 포함), 골드 상자 재입고 (14 문서 2.3)
func cheat_end_day(n: int = 1) -> void:
	for _i in range(n):
		if first_cheat_sec < 0.0:
			first_cheat_sec = play_sec
		say("day_skip")
		_day_pass(true)
		days_skipped += 1


# Added: 실제 날짜가 지났을 때 (저장 파일을 며칠 뒤에 불러옴). 치트 아님: 출석·상자 자동 수령 없음, 소탕은 자동
# Added: 오프라인 보상 (13 문서 9장). 현재 스테이지 기준 골드만, 진행 없음. VIP 1 +1시간, VIP 10 +6시간
# Added: C-428 — 방치 재료 [다섯 조각 각, 다섯 재료 각, 룬]. 골드로 올린 능력치는 환생하면 사라져 방치로 남는 것이 없었음. 6시간 = 강화 던전 1회
var offline_items: Array = [0.0, 0.0, 0.0]


func idle_items(hours: float) -> Array:
	var u := Dungeons.max_level(self) * hours / 6.0
	return [floorf(u * Enhance.run_x(self, 1, Dungeons.max_level(self))), floorf(u * 0.2), floorf(u * 0.1)]


func _idle_due() -> Array:   # Added: C-625 — [다이아, 재료]: 지난번에 준 뒤로 쌓인 만큼. 누적의 차이로 셈해, 자주 접속하면 매번 소수점이 버려져 재료·룬이 0이던 것
	var a := idle_items(idle_paid / 3600.0)
	var b := idle_items(idle_sec / 3600.0)
	var r: float = OFFLINE_GEMS_H * Codex.eff(self, 30) / 3600.0
	var gm := floorf(r * idle_sec) - floorf(r * idle_paid)
	idle_paid = idle_sec
	return [gm, range(3).map(func(i): return b[i] - a[i])]


func _give_online() -> void:   # Added: C-624 — 끄고 오면 다이아·조각·재료·룬을 받는데 켜 두면 골드뿐이라, 켜 둘수록 손해이던 것
	var k := 2.0 if Ads.skip(self) else 1.0   # 방치 보상 창도 광고 제거면 늘 2배
	var due := _idle_due()   # Modified: C-625
	gems += due[0] * k
	idle_news += due[0] * k
	give_idle(due[1].map(func(x): return x * k))


func give_idle(it: Array) -> void:
	for s in range(Formulas.SYSTEM_COUNT):
		frag[s] = float(frag[s]) + it[0]
		Options.add_mat(self, s, it[1])
	runes += it[2]


func idle_cards(it: Array, k := 1.0) -> Array:   # 보상 칸 (받은 것만)
	return [[["frag"], it[0] * k], [["mat_0", "mat_1", "mat_2", "mat_3", "mat_4"], it[1] * k * Options.mat_gain(self)], [["rune"], it[2] * k]].filter(func(x): return x[1] >= 1.0)


func offline_reward(sec: float) -> float:
	var buffed := ad_gold_left   # Added: C-626
	ad_gold_left = maxf(0.0, ad_gold_left - maxf(sec, 0.0))   # Added: C-339 — 자리 비운 동안에도 흐름
	ad_atk_left = maxf(0.0, ad_atk_left - maxf(sec, 0.0))
	Unlocks.exp_pass(self, maxf(sec, 0.0) / 60.0)   # Added: C-397 — 보내 놓고 게임을 끄면 다음 날에도 그대로 남아 있던 원정
	if sec < OFFLINE_MIN_SEC:   # Modified: P-24 — 엔딩 뒤에도 스테이지가 이어짐
		return 0.0
	# Removed: var cap := OFFLINE_MAX_SEC + (3600.0 if vip_level() >= 1 else 0.0) + (5.0 * 3600.0 if vip_level() >= 10 else 0.0) + Options.offline_hours(self) * 3600.0
	var cap := OFFLINE_MAX_SEC + vip_sum("idle") * 3600.0 + Options.offline_hours(self) * 3600.0   # Modified: 옵션 오프라인 시간
	cap *= Items.offline_mult(self) * Codex.offline_mult(self) * Companions.passive_mult(self, 3) * (1.0 + step_bonus(2))   # Modified: 동료 오프라인 패시브 / Modified: 도감 오프라인 시간
	# Removed(위 줄로): cap *= Items.offline_mult(self)   # Added: 유물 모래시계 편성 시 한도 증가
	var used := minf(sec, cap)
	var before := gold
	var hunts := _farm_gold(used)   # Modified: 사냥 횟수 받음
	gold += (gold - before) * (Codex.eff(self, 19) - 1.0)   # Added: C-455
	if ad_gold_left <= 0.0:   # Added: C-626 — 골드 2배를 켜고 끄면 시간만 흐르고 골드는 그대로이던 것 → 남아 있던 시간만큼은 2배 (아직 남았으면 위에서 이미 2배)
		gold += (gold - before) * minf(buffed / used, 1.0)
	var got := gold - before
	offline_gold = got   # Added
	idle_sec += used   # Added: C-625
	var due := _idle_due()
	# Removed: offline_gems = floorf(OFFLINE_GEMS_H * Codex.eff(self, 30) * used / 3600.0)
	offline_gems = due[0]   # Modified: C-625   # Added: 루프 13회차 — 장르 공통: 방치 보상에 골드 외 다이아도 (시간당 20, 12시간 240)
	gems += offline_gems
	offline_items = due[1]   # Modified: C-625 (idle_items(used / 3600.0))   # Added: C-428
	give_idle(offline_items)
	offline_span = [used, cap]   # Added: 접속 보상 창의 한도 막대용
	offline_msg = "자리 비운 %d시간 %d분: 골드 +%s  (사냥 %s회)" % [int(used / 3600.0), int(fmod(used, 3600.0) / 60.0), NumFmt.korean(got), NumFmt.korean(hunts)]   # Modified: 사냥 횟수 표시
	if offline_gems > 0.0:   # Added: 루프 35회차 — 방치 다이아도 한 줄 알림에
		offline_msg += "  · 다이아 +%s" % NumFmt.korean(offline_gems)
	if Items.offline_mult(self) * Codex.offline_mult(self) > 1.0:   # Added: 모래시계로 늘어난 한도 안내 (Modified: 도감 포함)
		# Removed: offline_msg += "  · 모래시계 한도 x%s" % ...   (옛 편성 아이템 이름)
		offline_msg += "  · 도감 효과로 시간 한도 x%s" % NumFmt.korean(Items.offline_mult(self) * Codex.offline_mult(self))   # Modified: 루프 35회차 — 지금은 도감 '오프라인 시간' 효과
	return got


# Added: 접속 보상 2배 (광고 시청 연출 — 광고 제거를 샀으면 바로). 한 번만
func double_offline() -> float:
	var add := offline_gold
	gold += add
	gems += offline_gems   # Added: 다이아도 2배
	offline_gems = 0.0
	give_idle(offline_items)   # Added: C-428
	offline_items = [0.0, 0.0, 0.0]
	offline_gold = 0.0
	return add


var _seen_at := 0.0   # Added: C-600 — 보상을 이미 셈한 시각과 날 (시계를 앞으로 돌렸다 되돌리면 지금보다 뒤)
var _seen_day := 0


# Added: C-600 — 시계를 앞뒤로 돌릴 때마다 하루치 보상을 다시 받던 것. ponytail: 시계를 잘못 맞췄던 사람이 오래 막히지 않게 방치는 하루, 날짜는 60일까지만 기억 — 더 멀리 돌리면 여전히 샘 (서버가 있어야 막힘)
func seen(now: float) -> void:
	_seen_at = clampf(_seen_at, now, now + 86400.0)
	_seen_day = clampi(_seen_day, local_day(now), local_day(now) + 60)


static func local_day(unix: float, tz := int(Time.get_time_zone_from_system()["bias"])) -> int:   # Added: C-469 — 하루가 세계 표준시로 바뀌어 한국에서는 아침 9시에 초기화되던 것 → 기기 시간 자정. tz = 분
	return floori((unix + tz * 60.0) / 86400.0)


static func day_left() -> int:   # Added: C-469 — 다음 자정까지 초
	var now := Time.get_unix_time_from_system() + int(Time.get_time_zone_from_system()["bias"]) * 60.0
	return 86400 - int(now) % 86400


func real_days_passed(n: int) -> void:
	if n >= 3:   # Added: BM — 이틀 넘게 쉬고 돌아옴
		Packages.trigger(self, "lim_return")
	for _i in range(clampi(n, 0, 60)):
		_day_pass(false)
	if n >= 3:   # Added: C-542 — 돌아온 사람에게 유료 패키지만 권하던 것 → 무료 복귀 선물 (맨 위 우편)
		Mailbox.send(self, "복귀 선물", "", minf((n - 1) * Mailbox.BACK_GEMS, Mailbox.BACK_MAX))


func _day_pass(auto: bool) -> void:
	cp_best = maxf(cp_best, cp())
	if not auto and not batch_cheat:   # Added: C-531 — 못 받은 보상이 말없이 사라지던 것 → 우편
		Mailbox.keep(self, "못 받은 보상", func(): Daily.claim_left(self))
	_sweep_left(auto)   # Added: C-408
	# Removed: League.start(self)   # P-26
	# Removed: if Daily.week_of(self, day + 1) != Daily.week_of(self, day):   # 주가 바뀌는 날: 리그 정산   # P-26
		# last_settle = League.settle(self)
	Passes.bank(self, Daily.week_of(self, day + 1) != Daily.week_of(self, day))
	# Removed: Guild.on_new_day(self, Daily.week_of(self, day + 1) != Daily.week_of(self, day))   # Added: 길드원 활동·주간 보상 우편   # P-25
	Mailbox.on_new_day(self)   # Added: 접속 선물 우편
	Daily.new_day(self, auto)   # Added: 새 날 — (치트면 출석·상자 자동 수령) 후 미션 초기화
	day += 1
	if not batch_cheat:   # Added: C-529 — 30일이 바뀌면 안 받은 누적 결제 보상을 주고 새로 시작
		Packages.paid_month(self)
		Tutorial.skip_stuck(self)   # Added: C-557
	Passes.new_season_check(self, auto)
	# Removed: dungeon_runs = 0   # C-408 — 위로 옮김
	# Removed: ticket_runs = 0
	gold_box_stock = maxi(gold_box_stock, 1)


func _sweep_left(auto: bool) -> void:   # Added: C-408 — 날이 바뀌면 오늘 몫을 켜자마자 다 써 버리던 것 → 어제 남긴 몫만 소탕하고 오늘 몫은 새로 채움 (하루 횟수는 그대로)
	# Removed: if auto_tickets:
	if auto:   # Modified: P-28 — 설정의 입장권 자동 구매 없앰 (게임이 알아서 결제하는 항목) /   # Modified: C-408 — 치트 하루 종료는 전처럼 삼
		Packages.cover(self, STONE_TICKET_WON * TICKETS_PER_DAY)   # Added: 재설계 — 자동 구매도 결제창(0원) 경유 (V₩가 넉넉하면 변화 없음)
		while buy_ticket():
			pass
	while run_dungeon():
		pass
	# Removed: dg_runs = [0, 0, 0, 0, 0]   # Added: 재화 던전 일일 초기화 후 자동 소탕 (치트 경로 제외)
	if not batch_cheat:
		Dungeons.sweep_all(self)
	Unlocks.end_day(self)   # Added: 레이드·탑·원정 자동 소탕 (26 문서 7장)
	dungeon_runs = 0
	ticket_runs = 0
	dg_runs = [0, 0, 0, 0, 0]


# ── 환생 ────────────────────────────────────────────────────────
func can_prestige() -> bool:
	return g - 1 > record_start


func marks_gain() -> int:   # Added: 반복 노드의 증표 +1%씩 반영
	return Formulas.marks_from(g - 1, record_start)   # Modified: P-8 — 반복 특성은 전투력으로


func marks_preview() -> int:
	return mini(Formulas.mark_cap(tier) - marks, marks_gain()) if can_prestige() else 0


const CLIMB_SPEED := 3.0   # Added: P-19 — 환생 뒤 전 기록까지 다시 오르는 동안의 전투 속도


func climb_speed() -> float:
	return CLIMB_SPEED * Codex.eff(self, 28) if g <= record_start else 1.0


func start_stage() -> int:
	var frac := 0.5 if traits.has("start2") else (0.25 if traits.has("start1") else 0.0)
	return maxi(1, int(record_start * frac) / CheatModel.BOSS_EVERY * CheatModel.BOSS_EVERY + 1) if frac > 0.0 else 1


const FIRST_REBIRTH_GEMS := 3000.0   # Added: C-89 — 첫 환생은 증표가 적어(전투력 x1.06) 돌아갈 마음이 안 들던 것


func prestige() -> bool:
	if not can_prestige():
		return false
	cp_best = maxf(cp_best, cp())   # Added: C-382 — 리그는 환생 전 전투력으로
	marks = mini(Formulas.mark_cap(tier), marks + marks_gain())
	trait_points_earned += 1
	say("prestige")
	Daily.add(self, "record")   # Added: 일일 미션 집계
	# Removed: if trial != "":   # Added: 시련 완료 (첫 완료만 보상)
	# Removed: 	if not trials_done.has(trial):
	# Removed: 		trials_done[trial] = true
	# Removed: 		trait_points_earned += 1
	# Removed: 	trial = ""
	# Removed: 	_cp = -1.0
	# C-211 — 길·시련 없앰
	# Removed: _finish_trial()   # Modified: C-186
	loop_log.append([play_sec, best])
	record_start = best
	g = start_stage()   # Modified: 출발 지점 특성 (기존: 항상 1)
	Codex.mon_pass(self, g - 1)   # Added: C-578 — 건너뛴 구간도 잡은 것으로. 빨리 지나간 낮은 월드의 도감이 영영 안 차던 것
	stats = [0, 0, 0, 0]
	gold = 0.0
	gold_box_stock += 1
	if loops == 0 and not batch_cheat:   # Added: C-89
		gems += FIRST_REBIRTH_GEMS
	loops += 1
	Packages.trigger(self, "lim_rebirth")   # Added: BM
	blocked = false
	farming = false   # Added: C-21 — 환생 직후 "막힘" 표시가 남지 않게
	_carry = 0.0
	# C-211 — 길·시련 없앰
	# Removed: trial = trial_next   # Added: C-186
	# Removed: trial_next = ""
	_cp = -1.0
	if traits.has("batch"):
		# Removed: run_batch()
		_auto_batch()   # Modified: C-192
	return true


# ── 특성 트리 ───────────────────────────────────────────────────
func trait_points() -> int:
	var spent := repeat_count
	for id in traits:
		spent += TRAITS[id]["cost"]
	return trait_points_earned - spent


static func trait_total() -> int:   # Added: C-194 — 특성을 전부 배우는 데 드는 포인트
	var n := 0
	for id in TRAITS:
		n += int(TRAITS[id]["cost"])
	return n


# Removed: P-8 — 반복 특성은 끝없이
# func traits_capped() -> bool:   # Added: C-194 — 특성과 환생 증표를 다 채울 만큼 얻음: 더 받아도 쓸 곳이 없음
# 	return trait_points_earned >= trait_total() + REPEAT_MAX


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


func step_bonus(k: int) -> float:   # Added: C-459 — 특성 강화 단계 보상 (k: 0 보스 피해, 1 골드, 2 방치 시간)
	return STEP_PCT[k] * int((int(repeat_count) / REPEAT_STEP + 2 - k) / 3)


func repeat_available() -> bool:
	for id in TRAIT_ORDER:
		if not traits.has(id):
			return false
	return trait_points() >= 1   # Modified: P-8


func buy_repeat() -> bool:
	if not repeat_available():
		return false
	repeat_count += 1
	_cp = -1.0   # Added: P-8
	return true


# C-211 — 길·시련 없앰
# Removed: func set_path(p: String) -> void:
# Removed: 	if traits.has("path") and (p == "idle" or p == "hand"):
# Removed: 		path = p


# 새 월드에 들어갈 때 한 번 무료로 전부 되돌려 다시 찍을 수 있다
func respec() -> bool:
	if not respec_free:
		return false
	traits.clear()
	repeat_count = 0
	_cp = -1.0   # Added: P-8
	# C-211 — 길·시련 없앰
	# Removed: path = ""
	respec_free = false
	return true


func dash_speed() -> float:
	# Removed: return CheatModel.DASH_PER_SEC * (CheatModel.IDLE_DASH if path == "idle" else 1.0) * event_dash_mult()   # Modified: 질풍 반영
	return CheatModel.DASH_PER_SEC * event_dash_mult()   # Modified: 질풍 반영   # Modified: C-211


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


func _auto_batch() -> void:   # Added: C-192
	if not batch_on:
		return
	var n0 := total_pulls
	run_batch()
	batch_news += int(total_pulls - n0)


func run_batch() -> void:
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
		summon_all_max()
		var rr := 0
		while grade_tickets() > 0:   # 일괄 처리: 등급 선택권을 5종에 돌려가며 사용
			use_grade_ticket(rr % Formulas.SYSTEM_COUNT)
			rr += 1
		sumlv_auto()   # Added: 소환 레벨 자동 상승
		Enhance.auto(self)   # Added: 분해·강화 (치트 경로는 쓰지 않음)
		Options.auto(self)   # Added: 전용 장비·옵션 자동
		grow_collections()   # Added: 도감·동료 조각 강화
	upgrade_all()
	if not batch_cheat:
		pass   # Removed: Training.auto (훈련소 콘텐츠 삭제)


# Added: 도감 일괄 강화 + 동료 일괄 별 강화 + 자동 편성 (일괄 버튼과 같은 일; 자동 진행·시뮬레이션용)
func grow_collections() -> void:
	Codex.upgrade_all(self)
	# Removed: Companions._ensure() / for c in Companions.all: while Companions.star_up(self, c["id"]): pass
	Companions.auto_form(self)
	Companions.grow_all(self)   # Modified: C-25 — 별만 올리던 것 → 레벨·스킬·패시브·전용 장비까지
	Companions.bond_all(self)   # Added: C-438
	Companions.auto_form(self)


func _cheat_used() -> bool:
	return charged_total > 0.0 or days_skipped > 0


func _auto() -> void:
	# Removed: (우편 월드 축하 — _auto 는 일괄 특성이 있을 때만 불려서 step 으로 옮김)
	if pool_world() > _batched_world:
		_batched_world = pool_world()
		# Removed: run_batch()
		_auto_batch()   # Modified: C-192
	if not traits.has("auto") or not auto_on:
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
		var promoted := false
		while can_promote():
			promote()
			promoted = true
		if promoted:
			promo_news = true   # Added: C-629
			upgrade_all()
	# 환생: 기록을 넘긴 뒤 보스 앞에서 압도 비율이 기준 미만이면 (증표가 상한이면 쉼)
	if is_boss() and can_prestige() and marks < Formulas.mark_cap(tier) and ratio() < auto_ratio:
		# Removed: prestige()
		var got := marks_preview()   # Added: C-359
		if prestige():   # Modified: C-359
			rebirth_news += got


# ── 엔딩 리포트 "원정 기록" (16 문서 3장). 가상 결제액 최소 환산식(3.2)은 차기, 지금은 실제 충전·사용액만 ──
# 가상 결제액 최소 환산 (16 문서 3.2의 구조, 근사): 월정액·패스·패키지 같은 고정 상품 + 그 상품 다이아로 못 채운 소환분을 상점 결제로 환산.
# 근사인 이유: 추가 상품(11 문서 2.7~2.8)·리그 패키지·골드 상자 구매 수 집계가 아직 없음 → 실제 최소값보다 작게 나옴
func virtual_spend() -> float:
	var months := ceili(day / 30.0)
	var seasons := ceili(day / 28.0)
	var weeks := ceili(day / 7.0)
	var used := total_pulls * PULL_GEMS
	# Removed: var fixed := 9900.0 * months + 99000.0 * seasons + 1500000.0 + 3300.0 * day + 33000.0 * weeks + 165000.0 + 44000.0
	var fixed := 9900.0 * months + 99000.0 * seasons + 1500000.0 + 3300.0 * day + 16500.0 * weeks + 165000.0 + 44000.0   # Modified: C-401 — 주간 다이아 패키지 정가
	# Removed: if auto_tickets:
	if days_skipped > 0:   # Modified: C-408 — 치트 하루 종료는 늘 삼
		fixed += STONE_TICKET_WON * TICKETS_PER_DAY * days_skipped
	var fixed_dia := 7000.0 * months + 30000.0 * seasons + 600000.0 + 600.0 * day + 5000.0 * weeks
	var shop := maxf(0.0, used - fixed_dia - 0.005 * fixed) / (GEMS_PER_WON + 0.005)
	return fixed + shop


# 공유 카드 한 장: 가상 결제액, 게임 날짜, 실제 시간, 회차, 고른 해명, 체급 비교 한 줄
func card_lines() -> Array:
	return ["원정 기록", "",
		"패키지 정가 ₩%s어치를 %s에 경험했습니다 (실제 결제 0원)" % [NumFmt.korean(spent_total), fmt_time(play_sec)],   # Modified: 치트·V₩·운영팀 해명 줄 삭제
		"", "게임 날짜 %d일 · 환생 %d회 · 승급 %d단 · VIP %d" % [day, loops, tier, vip_level()],
		"총 소환 %s회 · 최고 기록 %s" % [NumFmt.korean(total_pulls), Formulas.label(best)]]   # Added


static func fmt_time(sec: float) -> String:
	var m := int(sec / 60.0)
	# Removed: return "%d시간 %d분" % [m / 60, m % 60]
	if m < 60:   # Added: C-347 — "0시간 45분" → "45분"
		return "%d분" % m
	return "%d시간" % (m / 60) + (" %d분" % (m % 60) if m % 60 > 0 else "")   # Modified: C-347 — "3시간 0분" → "3시간"


func report_lines() -> Array:
	var cheated := first_cheat_sec >= 0.0
	var L: Array = []
	L.append("=== 원정 기록 ===")
	L.append("결과: %s" % ("마왕 처치 (10-5000)" if ended else "진행 중 (%s)" % Formulas.label(g)))
	L.append("실제 플레이 시간: %s" % fmt_time(play_sec))
	L.append("흐른 게임 시간: %d일" % day)   # Modified: 하루 종료(치트) 언급 삭제
	L.append("총 소환: %s회" % NumFmt.korean(total_pulls))
	# Removed: 가상 결제액·충전한 V₩ 줄 (치트 전제)
	L.append("구매한 패키지 정가 합계: ₩%s (실제 결제 0원)   VIP %d" % [NumFmt.korean(spent_total), vip_level()])   # Modified
	# Removed: L.append("마왕의 상점 패키지: %s" % ("구매했습니다 (아무 효과 없음)" if demon_bought else "구매하지 않았습니다"))
	if demon_bought:   # Modified: C-33 — 안 산 것은 안 적음
			L.append("마왕의 상점 패키지: 구매 (아무 효과 없음)")
	L.append("월정액 환산: %d개월   건너뛴 광고: %s회" % [ceili(day / 30.0), NumFmt.korean(day * 60.0)])
	L.append("환생: %d회 (%d회차)   승급 %d단" % [loops, loops + 1, tier])
	# Removed: var parts: Array = []
	# Removed: for id in EVENTS:
	# Removed: 	parts.append("%s %d/%d" % [EVENTS[id]["name"], ev_by_type.get(id, 0), ev_shown_by_type.get(id, 0)])
	# Removed: L.append("돌발 이벤트: 나타난 %d개 중 %d개 처리 (%s)" % [ev_shown, ev_done, ", ".join(parts)])
	L.append("돌발 이벤트: %d / %d" % [ev_done, ev_shown])   # Modified: C-33 — 종류별 숫자 생략
	# Removed: L.append("리그: %s (최고 %s) · 정산 %d회 · 승급 %d회 · 1위 %d회" % [League.NAMES[maxi(league_tier, 0)] if league_tier >= 0 else "미참여", League.NAMES[league_best_tier], league_settles, league_up, league_firsts])   # P-26
	L.append("업적: %d개 달성" % ach_done.size())
	# C-211 — 길·시련 없앰
	# Removed: L.append("시련 완료: %s" % (", ".join(trials_done.keys().map(func(k): return "%s(%s)" % [TRIALS[k]["name"], TRIALS[k]["title"]])) if trials_done.size() > 0 else "없음"))
	# Removed: L.append("해금 콘텐츠: 레이드 %d회 (최고 단계 %s) · 탑 %d층 (누적 +%d) · 원정 %d회" % [raid_total, "/".join(raid_best.map(func(x): return str(int(x)))), tower_floor, tower_total, exp_total])
	L.append("레이드: %d회   무한의 탑: %d층   원정: %d회" % [raid_total, tower_floor, exp_total])   # Modified: C-33
	# Removed: if true:   # Modified: 잘못 들어간 조건 제거 (항상 표시)
	if finale_phase > 0 or ended:   # Modified: C-33 — 마왕전 전에는 0회뿐
		L.append("마왕의 일격: %d회 맞음 (놓친 [막기])" % demon_paid)   # Modified: 결제·운영팀 해명(치트 전제) 문구 삭제
	# Removed: 마왕전 충전·치트 첫 사용·치트 미사용 줄 (치트는 게임 밖 요소)
	# Removed: 331일 문구는 알파 점검(치트 없이 841일에 전체의 약 70%)과 맞지 않아 교체
	# L.append("무과금으로 매일 50분 플레이했다면: 331일(약 11개월) 뒤 엔딩 (시뮬레이션)")
	# Removed: L.append("무과금으로 매일 30분 플레이했다면: 엔딩까지 약 1년 반 (알파 점검 기준, 확정치 아님)")   # Modified: 재설계 측정치(546~678일)
	# Removed: L.append("무과금으로 매일 30분 플레이하면: 엔딩까지 2년 넘게 (패키지 구매 시 약 2~3개월)")   # Modified: 루프 51회차 — 월드 벽 뒤 측정치(무과금 841일에도 미완, 과금 74일), 개발 용어 삭제
	# Removed: L.append("무과금으로 매일 30분: 2년 이상")   # Modified: 루프 51회차 — 월드 벽 뒤 측정치(무과금 841일에도 미완, 과금 74일), 개발 용어 삭제   # Modified: C-24 — 글 줄임
	if ended:   # Modified: C-33 — 엔딩 뒤에만
			L.append("무과금으로 매일 30분: 2년 이상")
	# Removed: "치트 117일" 비교 줄
	return L


# ── 저장 / 불러오기 ─────────────────────────────────────────────
const SAVE_VERSION := 1
const PULL_LOG := 30   # Added: C-532
const SAVE_FIELDS := ["won", "nick", "coupons", "gems", "gold", "stones", "holdings", "stats", "tier", "marks", "g", "best", "max_g", "record_start", "day", "loops",
		"dungeon_runs", "ticket_runs", "gold_box_stock", "owned", "auto_tickets", "charged_total", "spent_total", "vip_gift", "days_skipped",
		# Removed: "traits", "repeat_count", "trait_points_earned", "respec_free", "path", "auto_on", "batch_on", "auto_ratio", "auto_cheat_days", "batch_cheat",
		"traits", "repeat_count", "trait_points_earned", "respec_free", "auto_on", "batch_on", "auto_ratio", "auto_cheat_days", "batch_cheat",   # Modified: C-211
		"ev_shown", "ev_done", "ev_by_type", "ev_shown_by_type", "play_sec", "idle_sec", "idle_paid", "hero_exp", "total_pulls", "first_cheat_sec", "loop_log", "event_time_mult", "ended",
		"season_idx", "season_banked", "season_owned", "season_claimed", "growth_claimed", "growth_bought", "league_tier", "league_bots", "league_cp0", "league_best_tier", "league_up", "league_firsts", "league_settles", "league_result", "cp_best", "demon_bought", "raid_coins", "exp_coins", "shop_bought", "shop_week", "ach_done", "ms_paid", "weekly", "weekly_chests", "race_claimed", "runes", "job", "train", "dg_runs", "dg_stat", "sumlv", "sum_exp", "wish", "wish_gauge", "wish_day", "pet_evo", "opts", "opt_locks", "opt_pity", "item_lv", "codex", "codex_conv", "comp", "comp_party", "formation", "codex_claimed", "item_extra", "item_tickets", "excl", "enh", "frag", "mats", "hero_count", "hero_season", "pig", "mileage", "tickets_used", "bonus_tickets", "ads_watched", "wopen_world", "wopen_day", "wopen_season", "wopen_claimed", "wprog", "daily", "daily_chests", "attend_count", "attend_day", "quest_idx", "quest_got", "skill_auto", "boss_auto", "speed_on", "stat_auto", "raid_runs", "raid_best", "raid_peak", "pet_pick", "skill_pick", "raid_total", "tower_runs", "tower_floor", "tower_total", "exp_teams", "exp_clock", "mine_cycles", "exp_total",
		# Removed: "trial", "trials_done", "paid_total", "pkg_buys",   # Modified: 패키지 구매 기록 저장
		# Removed: "trial", "trials_done", "trial_next", "paid_total", "pkg_buys",   # Modified: 패키지 구매 기록 저장 / C-186
		"pity", "limits",   # Added: BM
		"shop_seen",   # Added: C-421
		"season_buys",   # Added: C-490
		"pay_mon",   # Added: C-529
		"pull_log",   # Added: C-532
		"title",   # Added: C-533
		"bonds",   # Added: C-438
		"paid_total", "pkg_buys",   # Modified: 패키지 구매 기록 저장 / C-186   # Modified: C-211
		"ad_gold_left", "ad_atk_left",   # Added: C-339 — 광고 효과가 게임을 끄면 사라지던 것
		"finale_phase", "finale_left", "demon_paid", "finale_cheated", "mails_seen", "mail_choices", "mail_blocked", "cutscene_seen", "inbox", "inbox_world", "guild", "subs", "mon_kills"]   # Modified: 우편함·길드


func to_dict() -> Dictionary:
	# Removed: var d := {"version": SAVE_VERSION, "saved_unix": Time.get_unix_time_from_system()}
	# Removed: var d := {"version": SAVE_VERSION, "saved_unix": Time.get_unix_time_from_system(), "ticket_ask": true}   # Modified: C-408
	seen(Time.get_unix_time_from_system())
	var d := {"version": SAVE_VERSION, "saved_unix": _seen_at, "seen_day": _seen_day, "ticket_ask": true}   # Modified: C-600 / C-408
	for f in SAVE_FIELDS:
		d[f] = get(f)
	return d


# Added: C-603 — 기기를 바꿀 때 쓰는 이전 코드 (서버가 없어 기기를 바꾸면 기록을 모두 잃던 것): 저장을 눌러 담은 글
func to_code() -> String:
	return "CH1." + Marshalls.raw_to_base64(JSON.stringify(to_dict()).to_utf8_buffer().compress(FileAccess.COMPRESSION_GZIP))


# Removed: static func from_code(code: String) -> PlayerGame:   # 이전 코드가 아니거나 잘렸으면 null
static func from_code(code: String) -> Dictionary:   # 이전 코드가 아니거나 잘렸으면 빈 것   # Modified: C-604 — 저장한 시각까지 그대로 돌려줌 (코드를 복사한 뒤의 방치 보상 · 하루 초기화가 사라지던 것)
	var b := code.strip_edges().replace("\n", "").replace("\r", "").replace(" ", "")
	if not b.begins_with("CH1.") or b.length() % 4 != 0 or RegEx.create_from_string("^CH1\\.[A-Za-z0-9+/]+=*$").search(b) == null:
		return {}
	var js := JSON.new()
	if js.parse(Marshalls.base64_to_raw(b.substr(4)).decompress_dynamic(8000000, FileAccess.COMPRESSION_GZIP).get_string_from_utf8()) != OK or not js.data is Dictionary or not js.data.has("version"):
		return {}
	# Removed: var p := PlayerGame.new()
	# Removed: p.from_dict(js.data)
	# Removed: return p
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
			"mon_kills":   # Added: C-575
				for i in range(mini(v.size(), mon_kills.size())):
					mon_kills[i] = int(v[i])
			"codex_conv":   # Added: 장비·유물 도감 변환 기록 (int 로)
				for s in range(mini(v.size(), codex_conv.size())):
					for k in range(mini(v[s].size(), codex_conv[s].size())):
						codex_conv[s][k] = int(v[s][k])
			"daily_chests", "weekly_chests", "race_claimed", "wopen_claimed", "codex_claimed":   # Added: C-398 — 불러오면 [1.0]이라 has(1)이 거짓 → 게임을 켤 때마다 받은 보상을 또 받던 것
				var got := []
				for x in v:
					if not got.has(int(x)):   # 이미 두 번 받은 저장의 중복도 정리
						got.append(int(x))
				set(f, got)
			"stats":
				for i in range(mini(v.size(), 4)):
					stats[i] = int(v[i])
			"nick":   # Added: 빈 이름·긴 이름 방지
				var nn := str(v).strip_edges().left(8)
				nick = nn if nn != "" else "용사"
			"owned":
				for k in v:
					if owned.has(k):
						owned[k] = bool(v[k])
			"traits":
				traits.clear()
				for k in v:
					if TRAITS.has(k):
						traits[k] = true
			"stones", "tier", "marks", "g", "best", "max_g", "record_start", "day", "loops", "dungeon_runs", "ticket_runs", "gold_box_stock", "days_skipped", "repeat_count", "trait_points_earned", "ev_shown", "ev_done", "finale_phase", "demon_paid", "mails_seen", "raid_runs", "raid_total", "tower_runs", "tower_floor", "tower_total", "mine_cycles", "exp_total", "attend_count", "attend_day", "quest_idx", "quest_got", "shop_week", "season_idx", "season_banked", "season_owned", "hero_count", "hero_season", "ads_watched", "mileage", "tickets_used", "bonus_tickets", "job", "dg_stat", "pet_evo", "wopen_world", "wopen_day", "wopen_season", "league_tier", "league_best_tier", "league_up", "league_firsts", "league_settles":
				set(f, int(v))
			_:
				set(f, v)
	if not d.has("mon_kills"):   # Added: C-575 — 옛 저장: 지나온 스테이지만큼은 잡은 것으로
		# Removed: for i in range(mon_kills.size()):
		# Removed: 	mon_kills[i] = clampi(best - i / 4 * Formulas.STAGES, 0, Formulas.STAGES) / (50 if i % 4 == 3 else 3)
		mon_kills.fill(0)
		Codex.mon_pass(self, best)   # Modified: C-578 — 환생과 같은 셈
	if not d.has("ticket_ask"):   # Added: C-408 — 옛 저장은 고르지 않았는데도 켜져 있으므로 한 번 끔
		auto_tickets = false
	if not d.has("sum_exp") and d.has("frag"):   # Added: C-400 — 옛 저장: 조각으로 올릴 수 있던 만큼은 그대로 이어 줌
		for s in range(sum_exp.size()):
			sum_exp[s] = minf(float(frag[s]), sumlv_cost(s))
	for s in range(codex_conv.size()):   # Added: C-36 — 분해 뒤 도감 기준이 보유 수보다 크게 남은 옛 저장 고침 (소환이 도감에 안 들어가던 것)
		for k in range(codex_conv[s].size()):
			codex_conv[s][k] = mini(int(codex_conv[s][k]), int(holdings[s][k]))
	_cp = -1.0
	_batched_world = pool_world()
	_carry = 0.0


# 임시 파일에 다 쓴 뒤 교체하고, 직전 저장은 .bak 으로 보관 (19 문서 2장)
# Removed: func save_to(path_str: String) -> bool:
func save_to(path_str: String, data := {}) -> bool:   # Modified: C-604 — data: 옮겨 온 기록을 그대로 씀
	var tmp := path_str + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	# Removed: f.store_string(JSON.stringify(to_dict()))
	if not f.store_string(JSON.stringify(to_dict() if data.is_empty() else data)):   # Modified: C-469 — 디스크가 가득 차 다 못 썼으면 멀쩡한 저장을 바꾸지 않음
		return false
	f.close()
	if FileAccess.file_exists(path_str):
		DirAccess.copy_absolute(path_str, path_str + ".bak")
		var old := path_str + ".day"   # Added: C-479 — .bak 은 1분 전 것이라 함께 상하면 새 게임으로 시작했음 → 하루 한 번 따로 보관
		if not FileAccess.file_exists(old) or local_day(FileAccess.get_modified_time(old)) != local_day(Time.get_unix_time_from_system()):
			DirAccess.copy_absolute(path_str, old)
	return DirAccess.rename_absolute(tmp, path_str) == OK


# Removed: func load_from(path_str: String) -> bool:
func load_from(path_str: String, loaded := Callable()) -> bool:   # Modified: C-408 — loaded: 지난 날을 셈하기 전에 부름 (받은 것을 견주려고)
	for p in [path_str, path_str + ".bak", path_str + ".day"]:   # 손상 시 직전 백업으로   # Modified: C-479 — 그것도 상했으면 하루 백업으로
		if not FileAccess.file_exists(p):
			continue
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(p))
		if parsed is Dictionary and parsed.has("version"):
			if p != path_str:
				DirAccess.copy_absolute(p, path_str)   # Added: C-479 — 상한 파일이 다음 저장 때 백업을 덮지 않게
			from_dict(parsed)
			if loaded.is_valid():
				loaded.call()
			if parsed.has("saved_unix"):   # 저장 뒤 지난 실제 날짜만큼 하루가 지난다
				# Removed: real_days_passed(int(Time.get_unix_time_from_system() / 86400.0) - int(float(parsed["saved_unix"]) / 86400.0))
				# Removed: real_days_passed(local_day(Time.get_unix_time_from_system()) - local_day(float(parsed["saved_unix"])))   # Modified: C-469
				# Removed: offline_reward(Time.get_unix_time_from_system() - float(parsed["saved_unix"]))   # Added: 오프라인 보상이 정의만 되고 호출되지 않던 버그 수정
				var now := Time.get_unix_time_from_system()   # Modified: C-600
				_seen_at = float(parsed["saved_unix"])
				_seen_day = int(parsed.get("seen_day", local_day(_seen_at)))
				var away := now - _seen_at
				real_days_passed(local_day(now) - _seen_day)
				offline_reward(away)
				seen(now)
			return true
	return false
