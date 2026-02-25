class_name MathBezier


static func quadratic(t: float, p0, p1, p2):
	var mt := 1.0 - t
	return mt * mt * p0 + 2.0 * mt * t * p1 + t * t * p2


static func cubic(t: float, p0, p1, p2, p3):
	var mt := 1.0 - t
	var mt2 := mt * mt
	var t2 := t * t
	return mt2 * mt * p0 + 3.0 * mt2 * t * p1 + 3.0 * mt * t2 * p2 + t2 * t * p3


static func quadratic_tangent(t: float, p0, p1, p2):
	var mt := 1.0 - t
	return 2.0 * mt * (p1 - p0) + 2.0 * t * (p2 - p1)


static func cubic_tangent(t: float, p0, p1, p2, p3):
	var mt := 1.0 - t
	return 3.0 * mt * mt * (p1 - p0) + 6.0 * mt * t * (p2 - p1) + 3.0 * t * t * (p3 - p2)


static func sample_cubic_uniform(
	p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2, segments: int = 20
) -> PackedVector2Array:
	# Build arc-length lookup table from densely sampled points.
	var density := segments * 10
	var arc_lengths: PackedFloat64Array = PackedFloat64Array()
	arc_lengths.resize(density + 1)
	arc_lengths[0] = 0.0

	var prev := p0
	for i in range(1, density + 1):
		var t := float(i) / float(density)
		var pt := cubic(t, p0, p1, p2, p3) as Vector2
		arc_lengths[i] = arc_lengths[i - 1] + prev.distance_to(pt)
		prev = pt

	var total_length := arc_lengths[density]

	# Resample at uniform arc-length intervals via linear interpolation on the table.
	var result := PackedVector2Array()
	result.resize(segments + 1)
	result[0] = p0

	var table_index := 1
	for i in range(1, segments + 1):
		var target_length := total_length * float(i) / float(segments)

		while table_index < density and arc_lengths[table_index] < target_length:
			table_index += 1

		var seg_start := arc_lengths[table_index - 1]
		var seg_end := arc_lengths[table_index]
		var seg_span := seg_end - seg_start
		var frac := 0.0 if seg_span < 1e-12 else (target_length - seg_start) / seg_span

		var t_low := float(table_index - 1) / float(density)
		var t_high := float(table_index) / float(density)
		var t := t_low + frac * (t_high - t_low)

		result[i] = cubic(t, p0, p1, p2, p3) as Vector2

	return result


static func cubic_closest_point(
	point: Vector2,
	p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2,
	steps: int = 50
) -> Vector2:
	# Coarse pass: brute-force sample to find the nearest segment.
	var best_t := 0.0
	var best_dist_sq := INF

	for i in range(steps + 1):
		var t := float(i) / float(steps)
		var pt := cubic(t, p0, p1, p2, p3) as Vector2
		var dist_sq := point.distance_squared_to(pt)
		if dist_sq < best_dist_sq:
			best_dist_sq = dist_sq
			best_t = t

	# Refine: binary-search-style narrowing around the best sample.
	var half_step := 1.0 / float(steps)
	for _iteration in range(16):
		half_step *= 0.5
		var t_left := clampf(best_t - half_step, 0.0, 1.0)
		var t_right := clampf(best_t + half_step, 0.0, 1.0)

		var pt_left := cubic(t_left, p0, p1, p2, p3) as Vector2
		var pt_right := cubic(t_right, p0, p1, p2, p3) as Vector2

		var dist_left := point.distance_squared_to(pt_left)
		var dist_right := point.distance_squared_to(pt_right)

		if dist_left < best_dist_sq:
			best_dist_sq = dist_left
			best_t = t_left
		if dist_right < best_dist_sq:
			best_dist_sq = dist_right
			best_t = t_right

	return cubic(best_t, p0, p1, p2, p3) as Vector2
