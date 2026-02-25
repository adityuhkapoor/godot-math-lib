class_name MathRandom


static func weighted_pick(items: Array, weights: Array):
	if items.is_empty() or items.size() != weights.size():
		return null

	var total := 0.0
	for w in weights:
		total += w

	if total <= 0.0:
		return null

	var pick := randf() * total
	var cumulative := 0.0
	for i in items.size():
		cumulative += weights[i]
		if pick < cumulative:
			return items[i]

	return items[items.size() - 1]


static func roll_chance(probability: float) -> bool:
	return randf() < probability


static func random_point_in_circle(radius: float = 1.0) -> Vector2:
	var angle := randf() * TAU
	var r := radius * sqrt(randf())
	return Vector2(cos(angle), sin(angle)) * r


static func random_point_on_circle(radius: float = 1.0) -> Vector2:
	var angle := randf() * TAU
	return Vector2(cos(angle), sin(angle)) * radius


static func random_point_in_sphere(radius: float = 1.0) -> Vector3:
	var dir := random_direction_3d()
	return dir * radius * pow(randf(), 1.0 / 3.0)


static func random_direction_2d() -> Vector2:
	var angle := randf() * TAU
	return Vector2(cos(angle), sin(angle))


static func random_direction_3d() -> Vector3:
	var z := randf_range(-1.0, 1.0)
	var angle := randf() * TAU
	var r := sqrt(1.0 - z * z)
	return Vector3(r * cos(angle), r * sin(angle), z)
