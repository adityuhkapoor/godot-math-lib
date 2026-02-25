class_name MathWaves


static func sine_wave(time: float, frequency: float = 1.0, amplitude: float = 1.0, phase: float = 0.0) -> float:
	return amplitude * sin(TAU * frequency * time + phase)


static func triangle_wave(time: float, period: float = 1.0) -> float:
	var t := fposmod(time / period, 1.0)
	return 1.0 - absf(2.0 * t - 1.0)


static func sawtooth_wave(time: float, period: float = 1.0) -> float:
	return fposmod(time / period, 1.0)


static func square_wave(time: float, period: float = 1.0, duty_cycle: float = 0.5) -> float:
	var phase := fposmod(time / period, 1.0)
	return 1.0 if phase < duty_cycle else 0.0


static func pingpong(value: float, length: float) -> float:
	var t := fposmod(value, 2.0 * length)
	return length - absf(t - length)


static func pulse(time: float, frequency: float = 1.0, sharpness: float = 10.0) -> float:
	return exp(-sharpness * fposmod(time * frequency, 1.0))
