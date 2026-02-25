class_name MathMapping


static func inverse_lerp(a: float, b: float, value: float) -> float:
	if a == b:
		return 0.0
	return (value - a) / (b - a)


static func remap(value: float, from_min: float, from_max: float, to_min: float, to_max: float) -> float:
	if from_min == from_max:
		return to_min
	return to_min + (value - from_min) / (from_max - from_min) * (to_max - to_min)


static func smoothstep(edge0: float, edge1: float, x: float) -> float:
	if edge0 == edge1:
		if x < edge0:
			return 0.0
		return 1.0
	var t: float = clampf((x - edge0) / (edge1 - edge0), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


static func smoother_step(edge0: float, edge1: float, x: float) -> float:
	if edge0 == edge1:
		if x < edge0:
			return 0.0
		return 1.0
	var t: float = clampf((x - edge0) / (edge1 - edge0), 0.0, 1.0)
	return t * t * t * (t * (t * 6.0 - 15.0) + 10.0)


static func repeat(value: float, length: float) -> float:
	if length <= 0.0:
		return 0.0
	return fposmod(value, length)


static func almost_equal(a: float, b: float, epsilon: float = 1e-6) -> bool:
	return absf(a - b) <= epsilon
