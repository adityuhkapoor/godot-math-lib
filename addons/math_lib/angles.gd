class_name MathAngles


static func normalize_angle(angle: float) -> float:
	angle = fmod(angle, TAU)
	if angle > PI:
		angle -= TAU
	elif angle <= -PI:
		angle += TAU
	return angle


static func normalize_angle_positive(angle: float) -> float:
	angle = fmod(angle, TAU)
	if angle < 0.0:
		angle += TAU
	return angle


static func delta_angle(from: float, to: float) -> float:
	return normalize_angle(to - from)


static func lerp_angle_smooth(from: float, to: float, weight: float) -> float:
	return from + delta_angle(from, to) * weight


static func rotate_toward(from: float, to: float, max_delta: float) -> float:
	var delta := delta_angle(from, to)
	delta = clampf(delta, -max_delta, max_delta)
	return from + delta
