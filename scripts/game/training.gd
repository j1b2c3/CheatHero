# Added: 훈련소 — 골드를 쓰는 메인 콘텐츠. 골드 수입(income)은 초반엔 적고 스테이지가 오를수록 훨씬 가파르게 늘고,
# 훈련 비용은 "현재 진행도의 골드 수입 × 배수 × 단계 성장"이라 어느 시점에서도 골드가 모자람. 치트 경로(더 높은 스테이지로 빨리 감)는 많은 골드를 받아 영향이 작음.
class_name Training
extends RefCounted

const INCOME_BASE := 300.0
const INCOME_R := 1.003
# Removed: C-388 — const TAP_STAGES := 15.0     # 탭 1회 = 수입 15스테이지분
# Removed: C-388 — const TAP_COOLDOWN_MS := 1500
const NODES := [   # [이름, 효과 종류(0 전투력 1 골드 2 재료 3 오프라인시간), 단계당 값, 상한, 비용 배수 K, 성장]
	["공격 단련", 0, 0.003, 100, 40.0, 1.10],
	["체력 단련", 0, 0.003, 100, 60.0, 1.10],
	["치명 단련", 0, 0.002, 100, 100.0, 1.11],
	["방어 단련", 0, 0.002, 100, 160.0, 1.11],
	["황금 손", 1, 0.01, 100, 80.0, 1.10],
	["약탈 훈련", 1, 0.01, 100, 240.0, 1.12],
	["채집 훈련", 2, 0.005, 100, 200.0, 1.11],
	["휴식 훈련", 3, 0.05, 100, 400.0, 1.12],
]
# Removed: const KIND_NAMES := ["전투력", "골드 획득", "재료 획득", "오프라인 시간(시간)"]
const KIND_NAMES := ["전투력", "골드 획득", "재료 획득", "방치 시간(시간)"]   # Modified: C-309 — 방치 보상 창과 같은 말로


static func income(g: int) -> float:   # 스테이지 1회 클리어 골드 (골드 배수 적용 전)
	return INCOME_BASE * pow(INCOME_R, maxi(g, 1))


static func lv(p, i: int) -> int:
	return int(p.train[i]) if p.train.size() > i else 0


static func cost(p, i: int) -> float:
	var n: Array = NODES[i]
	return income(maxi(p.best, 1)) * n[4] * pow(n[5], lv(p, i))


static func can_buy(p, i: int) -> bool:
	return lv(p, i) < NODES[i][3] and p.gold >= cost(p, i)


static func buy(p, i: int) -> bool:
	if not can_buy(p, i):
		return false
	p.gold -= cost(p, i)
	while p.train.size() <= i:
		p.train.append(0)
	p.train[i] = lv(p, i) + 1
	p._cp = -1.0
	return true


static func sum(p, kind: int) -> float:
	var v := 0.0
	for i in range(NODES.size()):
		if NODES[i][1] == kind:
			v += NODES[i][2] * lv(p, i)
	return v


static func cp_mult(p) -> float:
	return 1.0 + sum(p, 0)


static func gold_mult(p) -> float:
	return 1.0 + sum(p, 1)


static func mat_gain(p) -> float:
	return 1.0 + sum(p, 2)


static func offline_hours(p) -> float:
	return sum(p, 3)


# 탭 골드: 초반에 직접 눌러 골드를 모음 (쿨다운 1.5초)
# Removed: C-388 — 누르기가 방치 수입의 24배
# Removed: static func tap(p) -> float:
# Removed: 	var now := Time.get_ticks_msec()
# Removed: 	if now - p._tap_ms < TAP_COOLDOWN_MS:
# Removed: 		return 0.0
# Removed: 	p._tap_ms = now
# Removed: 	var gain: float = income(maxi(p.max_g, 1)) * TAP_STAGES * p.gold_mult()
# Removed: 	p.gold += gain
# Removed: 	return gain


# 일괄 처리용: 가장 싼 훈련부터 살 수 있는 만큼 산다
static func auto(p) -> int:
	var n := 0
	while true:
		var pick := -1
		var best_c := INF
		for i in range(NODES.size()):
			if can_buy(p, i) and cost(p, i) < best_c:
				best_c = cost(p, i)
				pick = i
		if pick < 0:
			break
		buy(p, pick)
		n += 1
	return n
