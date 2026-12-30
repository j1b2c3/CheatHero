# 일괄 소환 추첨 (28 문서 10.1). 등급 순서대로 조건부 이항 추첨 → 합이 정확히 n이고 희귀 등급도 정수 장수.
#        이항 추첨은 Python random.binomialvariate 와 같은 방식(n*p<10 대기시간, 그 밖은 BTRS)이라 10^15회도 즉시.
class_name PullSampler


# lgamma 근사: x<10 은 점화식으로 올린 뒤 스털링 급수
static func _lgamma(x: float) -> float:
	var shift := 0.0
	while x < 10.0:
		shift += log(x)
		x += 1.0
	return (x - 0.5) * log(x) - x + 0.5 * log(TAU) + 1.0 / (12.0 * x) - 1.0 / (360.0 * x * x * x) - shift


static func _log_u(rng: RandomNumberGenerator) -> float:   # randf() 는 드물게 정확히 1.0 을 내어 log(0) 이 됨
	return log(maxf(1.0 - rng.randf(), 1e-9))


static func binomial(rng: RandomNumberGenerator, n: int, p: float) -> int:
	if n <= 0 or p <= 0.0:
		return 0
	if p >= 1.0:
		return n
	if p > 0.5:
		return n - binomial(rng, n, 1.0 - p)
	if n * p < 10.0:
		var lq := log(1.0 - p)
		var x := 0
		var acc := 0
		while true:
			acc += int(_log_u(rng) / lq) + 1
			if acc > n:
				return x
			x += 1
	var spq := sqrt(n * p * (1.0 - p))
	var b := 1.15 + 2.53 * spq
	var a := -0.0873 + 0.0248 * b + 0.01 * p
	var c := n * p + 0.5
	var vr := 0.92 - 4.2 / b
	var alpha := (2.83 + 5.1 / b) * spq
	var lpq := log(p / (1.0 - p))
	var m := int(floor((n + 1) * p))
	var h := _lgamma(m + 1.0) + _lgamma(n - m + 1.0)
	while true:
		var u := rng.randf() - 0.5
		var us := 0.5 - absf(u)
		var k := int(floor((2.0 * a / us + b) * u + c))
		if k < 0 or k > n:
			continue
		var v := rng.randf()
		if us >= 0.07 and v <= vr:
			return k
		v *= alpha / (a / (us * us) + b)
		if log(v) <= h - _lgamma(k + 1.0) - _lgamma(n - k + 1.0) + (k - m) * lpq:
			return k
	return 0


# n회 소환의 등급별 장수 (낮은 등급부터). exclude_top: 최고 등급을 뺀 나머지 등급에서만 추첨 ("★5까지"의 나머지 소환)
static func sample_pulls(rng: RandomNumberGenerator, n: int, world: int, exclude_top := false) -> Array:   # exclude_top 옵션 추가
	var rates := Formulas.grade_rates(world)
	if exclude_top:
		rates[rates.size() - 1] = 0.0
	var out: Array = []
	var left := n
	for i in range(rates.size()):
		var rest := 0.0
		for j in range(i, rates.size()):
			rest += rates[j]
		var k := binomial(rng, left, minf(1.0, rates[i] / rest)) if left > 0 else 0
		out.append(k)
		left -= k
	return out


# "★5까지" 버튼: 최고 등급 16장째가 나오는 소환 수 (기하 대기 16번의 합)
static func pulls_until_star5(rng: RandomNumberGenerator, world: int, copies: int = Formulas.STAR_COPIES[-1]) -> int:   # copies 인자 추가 (이미 가진 장수를 뺀 나머지만)
	var r := Formulas.grade_rates(world)
	var lq := log(1.0 - r[r.size() - 1])
	var total := 0
	for _i in range(copies):
		total += int(_log_u(rng) / lq) + 1
	return total
