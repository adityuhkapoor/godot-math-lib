class_name MathSmoothing


static func smooth_damp(
	current: float,
	target: float,
	velocity: float,
	smooth_time: float,
	delta: float,
	max_speed: float = INF,
) -> Array:
	smooth_time = maxf(smooth_time, 0.0001)
	var omega := 2.0 / smooth_time
	var x := omega * delta
	var exp_factor := 1.0 / (1.0 + x + 0.48 * x * x + 0.235 * x * x * x)

	var change := current - target
	var original_to := target

	var max_change := max_speed * smooth_time
	change = clampf(change, -max_change, max_change)
	target = current - change

	var temp := (velocity + omega * change) * delta
	velocity = (velocity - omega * temp) * exp_factor
	var output := target + (change + temp) * exp_factor

	if (original_to - current > 0.0) == (output > original_to):
		output = original_to
		velocity = (output - original_to) / delta

	return [output, velocity]


static func damp(
	current: float,
	target: float,
	smoothing: float,
	delta: float,
) -> float:
	return lerpf(current, target, 1.0 - exp(-smoothing * delta))


static func spring_interp(
	current: float,
	target: float,
	velocity: float,
	stiffness: float,
	damping: float,
	delta: float,
) -> Array:
	var force := -stiffness * (current - target) - damping * velocity
	velocity += force * delta
	current += velocity * delta
	return [current, velocity]


static func critically_damped_spring(
	current: float,
	target: float,
	velocity: float,
	omega: float,
	delta: float,
) -> Array:
	# Closed-form solution for a critically damped harmonic oscillator.
	var exp_term := exp(-omega * delta)
	var displacement := current - target
	var new_position := target + (displacement + (velocity + omega * displacement) * delta) * exp_term
	var new_velocity := (velocity - (velocity + omega * displacement) * omega * delta) * exp_term
	return [new_position, new_velocity]
