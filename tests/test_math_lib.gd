extends SceneTree


var _passed := 0
var _failed := 0


func _init() -> void:
	_run_all()
	var total := _passed + _failed
	print("\n--- Results: %d/%d passed ---" % [_passed, total])
	if _failed > 0:
		print("FAILURES: %d" % _failed)
	quit(1 if _failed > 0 else 0)


func _run_all() -> void:
	print("=== MathLib Tests ===\n")
	_test_smoothing()
	_test_angles()
	_test_bezier()
	_test_waves()
	_test_mapping()
	_test_random()


# ---------- Helpers ----------

func _assert_approx(actual: float, expected: float, test_name: String, eps: float = 1e-4) -> void:
	if absf(actual - expected) <= eps:
		_passed += 1
		print("  PASS: %s" % test_name)
	else:
		_failed += 1
		print("  FAIL: %s (got %f, expected %f)" % [test_name, actual, expected])


func _assert_true(condition: bool, test_name: String) -> void:
	if condition:
		_passed += 1
		print("  PASS: %s" % test_name)
	else:
		_failed += 1
		print("  FAIL: %s" % test_name)


func _assert_vec2_approx(actual: Vector2, expected: Vector2, test_name: String, eps: float = 1e-4) -> void:
	if actual.distance_to(expected) <= eps:
		_passed += 1
		print("  PASS: %s" % test_name)
	else:
		_failed += 1
		print("  FAIL: %s (got %s, expected %s)" % [test_name, actual, expected])


# ---------- Smoothing ----------

func _test_smoothing() -> void:
	print("[Smoothing]")

	# smooth_damp converges to target
	var pos := 0.0
	var vel := 0.0
	for i in 300:
		var result: Array = MathSmoothing.smooth_damp(pos, 10.0, vel, 0.3, 1.0 / 60.0)
		pos = result[0]
		vel = result[1]
	_assert_approx(pos, 10.0, "smooth_damp converges to target", 0.01)

	# damp converges
	pos = 0.0
	for i in 300:
		pos = MathSmoothing.damp(pos, 5.0, 10.0, 1.0 / 60.0)
	_assert_approx(pos, 5.0, "damp converges to target", 0.01)

	# spring_interp settles at target
	pos = 0.0
	vel = 0.0
	for i in 600:
		var result: Array = MathSmoothing.spring_interp(pos, 3.0, vel, 100.0, 10.0, 1.0 / 60.0)
		pos = result[0]
		vel = result[1]
	_assert_approx(pos, 3.0, "spring_interp settles at target", 0.05)

	# critically_damped_spring settles
	pos = 0.0
	vel = 0.0
	for i in 600:
		var result: Array = MathSmoothing.critically_damped_spring(pos, 7.0, vel, 10.0, 1.0 / 60.0)
		pos = result[0]
		vel = result[1]
	_assert_approx(pos, 7.0, "critically_damped_spring settles at target", 0.01)


# ---------- Angles ----------

func _test_angles() -> void:
	print("[Angles]")

	_assert_approx(MathAngles.normalize_angle(3.0 * PI), PI, "normalize_angle wraps 3*PI")
	_assert_approx(MathAngles.normalize_angle(-3.0 * PI), -PI, "normalize_angle wraps -3*PI")
	_assert_approx(MathAngles.normalize_angle(0.5), 0.5, "normalize_angle keeps small angle")

	_assert_approx(MathAngles.normalize_angle_positive(-PI / 2.0), 1.5 * PI, "normalize_angle_positive wraps negative")
	_assert_approx(MathAngles.normalize_angle_positive(TAU + 0.1), 0.1, "normalize_angle_positive wraps past TAU")

	# delta_angle shortest path
	_assert_approx(MathAngles.delta_angle(0.1, TAU - 0.1), -0.2, "delta_angle shortest path across zero")
	_assert_approx(MathAngles.delta_angle(0.0, PI), PI, "delta_angle half turn")

	# rotate_toward respects max_delta
	var result := MathAngles.rotate_toward(0.0, PI, 0.1)
	_assert_approx(result, 0.1, "rotate_toward clamps to max_delta")


# ---------- Bezier ----------

func _test_bezier() -> void:
	print("[Bezier]")

	var p0 := Vector2(0, 0)
	var p1 := Vector2(1, 2)
	var p2 := Vector2(3, 2)
	var p3 := Vector2(4, 0)

	# Endpoints
	_assert_vec2_approx(
		MathBezier.cubic(0.0, p0, p1, p2, p3) as Vector2, p0,
		"cubic t=0 returns p0"
	)
	_assert_vec2_approx(
		MathBezier.cubic(1.0, p0, p1, p2, p3) as Vector2, p3,
		"cubic t=1 returns p3"
	)

	# Quadratic endpoints
	_assert_vec2_approx(
		MathBezier.quadratic(0.0, p0, p1, p2) as Vector2, p0,
		"quadratic t=0 returns p0"
	)
	_assert_vec2_approx(
		MathBezier.quadratic(1.0, p0, p1, p2) as Vector2, p2,
		"quadratic t=1 returns p2"
	)

	# Tangent at t=0 should point toward p1
	var tangent: Vector2 = MathBezier.cubic_tangent(0.0, p0, p1, p2, p3) as Vector2
	_assert_true(tangent.dot(p1 - p0) > 0.0, "cubic_tangent at t=0 points toward p1")

	# sample_cubic_uniform returns correct count
	var samples := MathBezier.sample_cubic_uniform(p0, p1, p2, p3, 10)
	_assert_true(samples.size() == 11, "sample_cubic_uniform returns segments+1 points")

	# cubic_closest_point to an endpoint
	var closest := MathBezier.cubic_closest_point(Vector2(-1, 0), p0, p1, p2, p3)
	_assert_vec2_approx(closest, p0, "cubic_closest_point near p0", 0.05)


# ---------- Waves ----------

func _test_waves() -> void:
	print("[Waves]")

	# Sine periodicity
	var a := MathWaves.sine_wave(0.5, 2.0)
	var b := MathWaves.sine_wave(1.0, 2.0)
	_assert_approx(a, b, "sine_wave periodic (f=2, t and t+period)")

	# Triangle wave endpoints
	_assert_approx(MathWaves.triangle_wave(0.0, 1.0), 0.0, "triangle_wave at t=0")
	_assert_approx(MathWaves.triangle_wave(0.5, 1.0), 1.0, "triangle_wave peak at t=0.5")
	_assert_approx(MathWaves.triangle_wave(1.0, 1.0), 0.0, "triangle_wave at t=period")

	# Sawtooth
	_assert_approx(MathWaves.sawtooth_wave(0.0, 1.0), 0.0, "sawtooth at t=0")
	_assert_approx(MathWaves.sawtooth_wave(0.5, 1.0), 0.5, "sawtooth at t=0.5")

	# Square wave
	_assert_approx(MathWaves.square_wave(0.25, 1.0), 1.0, "square_wave on phase")
	_assert_approx(MathWaves.square_wave(0.75, 1.0), 0.0, "square_wave off phase")

	# Pingpong
	_assert_approx(MathWaves.pingpong(0.0, 2.0), 0.0, "pingpong at 0")
	_assert_approx(MathWaves.pingpong(2.0, 2.0), 2.0, "pingpong at length")
	_assert_approx(MathWaves.pingpong(3.0, 2.0), 1.0, "pingpong bounces back")
	_assert_approx(MathWaves.pingpong(4.0, 2.0), 0.0, "pingpong full cycle")

	# Pulse at t=0 is peak
	_assert_approx(MathWaves.pulse(0.0, 1.0, 10.0), 1.0, "pulse peak at t=0")


# ---------- Mapping ----------

func _test_mapping() -> void:
	print("[Mapping]")

	# inverse_lerp
	_assert_approx(MathMapping.inverse_lerp(0.0, 10.0, 5.0), 0.5, "inverse_lerp midpoint")
	_assert_approx(MathMapping.inverse_lerp(5.0, 5.0, 5.0), 0.0, "inverse_lerp degenerate range")

	# inverse_lerp round-trip with regular lerp
	var t := 0.73
	var a_val := 2.0
	var b_val := 8.0
	var lerped := lerpf(a_val, b_val, t)
	_assert_approx(MathMapping.inverse_lerp(a_val, b_val, lerped), t, "inverse_lerp(a, b, lerp(a, b, t)) == t")

	# remap
	_assert_approx(MathMapping.remap(50.0, 0.0, 100.0, 0.0, 1.0), 0.5, "remap 50/100 -> 0.5")
	_assert_approx(MathMapping.remap(0.0, 0.0, 100.0, 10.0, 20.0), 10.0, "remap lower bound")
	_assert_approx(MathMapping.remap(100.0, 0.0, 100.0, 10.0, 20.0), 20.0, "remap upper bound")

	# smoothstep
	_assert_approx(MathMapping.smoothstep(0.0, 1.0, 0.0), 0.0, "smoothstep at edge0")
	_assert_approx(MathMapping.smoothstep(0.0, 1.0, 1.0), 1.0, "smoothstep at edge1")
	_assert_approx(MathMapping.smoothstep(0.0, 1.0, 0.5), 0.5, "smoothstep midpoint")
	_assert_approx(MathMapping.smoothstep(0.0, 1.0, -1.0), 0.0, "smoothstep below range")
	_assert_approx(MathMapping.smoothstep(0.0, 1.0, 2.0), 1.0, "smoothstep above range")

	# smoother_step
	_assert_approx(MathMapping.smoother_step(0.0, 1.0, 0.0), 0.0, "smoother_step at edge0")
	_assert_approx(MathMapping.smoother_step(0.0, 1.0, 1.0), 1.0, "smoother_step at edge1")
	_assert_approx(MathMapping.smoother_step(0.0, 1.0, 0.5), 0.5, "smoother_step midpoint")

	# repeat
	_assert_approx(MathMapping.repeat(5.5, 3.0), 2.5, "repeat wraps value")
	_assert_approx(MathMapping.repeat(-0.5, 3.0), 2.5, "repeat handles negative")
	_assert_approx(MathMapping.repeat(3.0, 0.0), 0.0, "repeat zero length")

	# almost_equal
	_assert_true(MathMapping.almost_equal(1.0, 1.0000001), "almost_equal within epsilon")
	_assert_true(not MathMapping.almost_equal(1.0, 2.0), "almost_equal rejects distant values")


# ---------- Random ----------

func _test_random() -> void:
	print("[Random]")

	# weighted_pick never picks zero-weight item
	var items := ["common", "rare", "impossible"]
	var weights := [10.0, 1.0, 0.0]
	var picked_impossible := false
	for i in 500:
		if MathRandom.weighted_pick(items, weights) == "impossible":
			picked_impossible = true
			break
	_assert_true(not picked_impossible, "weighted_pick never picks zero-weight item")

	# weighted_pick returns null for empty
	_assert_true(MathRandom.weighted_pick([], []) == null, "weighted_pick returns null for empty arrays")

	# roll_chance boundaries
	_assert_true(not MathRandom.roll_chance(0.0), "roll_chance(0) is always false")
	_assert_true(MathRandom.roll_chance(1.0), "roll_chance(1) is always true")

	# random_point_in_circle stays within radius
	var all_inside := true
	for i in 200:
		var pt := MathRandom.random_point_in_circle(5.0)
		if pt.length() > 5.001:
			all_inside = false
			break
	_assert_true(all_inside, "random_point_in_circle within radius")

	# random_point_on_circle is on circumference
	var on_circle := true
	for i in 100:
		var pt := MathRandom.random_point_on_circle(3.0)
		if absf(pt.length() - 3.0) > 0.001:
			on_circle = false
			break
	_assert_true(on_circle, "random_point_on_circle on circumference")

	# random_point_in_sphere within radius
	var all_inside_sphere := true
	for i in 200:
		var pt := MathRandom.random_point_in_sphere(4.0)
		if pt.length() > 4.001:
			all_inside_sphere = false
			break
	_assert_true(all_inside_sphere, "random_point_in_sphere within radius")

	# random_direction_2d is unit vector
	var dir2d := MathRandom.random_direction_2d()
	_assert_approx(dir2d.length(), 1.0, "random_direction_2d is unit vector")

	# random_direction_3d is unit vector
	var dir3d := MathRandom.random_direction_3d()
	_assert_approx(dir3d.length(), 1.0, "random_direction_3d is unit vector")
