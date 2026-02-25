# godot-math-lib

Game math utilities for Godot 4.x that you'd otherwise end up writing yourself every project.

## Why this exists

Every Godot project I start, I end up copying the same handful of math functions from the last one. `SmoothDamp` for camera follow. Angle wrapping so turrets don't spin the long way around. Pingpong for UI bobbing. Weighted random picks for loot tables. Smoothstep for... everything.

Godot covers the basics well (vectors, trig, lerp, tweens, easing curves) but it's missing the "game math glue" that you reach for constantly. Unity has `Mathf.SmoothDamp`, `Mathf.PingPong`, `Mathf.Repeat`, etc. Godot doesn't. So here they are.

## Install

1. Copy the `addons/math_lib/` folder into your project's `addons/` directory.
2. In the editor: **Project > Project Settings > Plugins** > enable **MathLib**.
3. Access everything through the `MathLib` autoload.

## Usage

```gdscript
# Frame-rate independent camera follow (the big one)
var result = MathLib.Smoothing.smooth_damp(pos.x, target.x, vel_x, 0.3, delta)
pos.x = result[0]
vel_x = result[1]

# Turret rotation that doesn't spin 350° when it should spin 10°
var angle_diff = MathLib.Angles.delta_angle(turret.rotation, target_angle)

# Evenly-spaced points along a bezier path
var points = MathLib.Bezier.sample_cubic_uniform(p0, p1, p2, p3, 20)

# UI element bobbing
sprite.position.y = base_y + MathLib.Waves.pingpong(time, 8.0)

# Health bar color from green to red
var t = MathLib.Mapping.remap(hp, 0, max_hp, 0.0, 1.0)

# Loot drop with weighted probabilities
var item = MathLib.Random.weighted_pick(loot_table, drop_rates)
```

## API

### Smoothing

| Function | Description |
|---|---|
| `smooth_damp(current, target, velocity, smooth_time, delta, max_speed)` | Unity's SmoothDamp. Returns `[position, velocity]`. |
| `damp(current, target, smoothing, delta)` | Exponential decay, i.e. frame-rate independent lerp. |
| `spring_interp(current, target, velocity, stiffness, damping, delta)` | Damped spring. Returns `[position, velocity]`. |
| `critically_damped_spring(current, target, velocity, omega, delta)` | Analytical critically damped spring. Returns `[position, velocity]`. |

### Angles

| Function | Description |
|---|---|
| `normalize_angle(angle)` | Wrap to `[-PI, PI]`. |
| `normalize_angle_positive(angle)` | Wrap to `[0, TAU)`. |
| `delta_angle(from, to)` | Shortest signed difference between two angles. |
| `lerp_angle_smooth(from, to, weight)` | Angle lerp that handles wrapping. |
| `rotate_toward(from, to, max_delta)` | Step toward target angle by at most `max_delta` radians. |

### Bezier

| Function | Description |
|---|---|
| `quadratic(t, p0, p1, p2)` | Quadratic bezier. Works with float or Vector2. |
| `cubic(t, p0, p1, p2, p3)` | Cubic bezier. Works with float or Vector2. |
| `quadratic_tangent(t, p0, p1, p2)` | Derivative at `t` on a quadratic curve. |
| `cubic_tangent(t, p0, p1, p2, p3)` | Derivative at `t` on a cubic curve. |
| `sample_cubic_uniform(p0, p1, p2, p3, segments)` | Evenly-spaced points along a cubic bezier. Returns `PackedVector2Array`. |
| `cubic_closest_point(point, p0, p1, p2, p3, steps)` | Approximate nearest point on a cubic bezier to a given point. |

### Waves

| Function | Description |
|---|---|
| `sine_wave(time, frequency, amplitude, phase)` | Sine oscillator. |
| `triangle_wave(time, period)` | Triangle wave in `[0, 1]`. |
| `sawtooth_wave(time, period)` | Sawtooth in `[0, 1)`. |
| `square_wave(time, period, duty_cycle)` | Square wave, `0` or `1`. |
| `pingpong(value, length)` | Bounces value between `0` and `length`. |
| `pulse(time, frequency, sharpness)` | Exponential spike at each period boundary. |

### Mapping

| Function | Description |
|---|---|
| `inverse_lerp(a, b, value)` | Where does `value` sit between `a` and `b`? Returns `0..1`. |
| `remap(value, from_min, from_max, to_min, to_max)` | Map a value from one range to another. |
| `smoothstep(edge0, edge1, x)` | Hermite smoothstep. Available in shaders but not in GDScript, so here it is. |
| `smoother_step(edge0, edge1, x)` | Perlin's C2-continuous version of smoothstep. |
| `repeat(value, length)` | Wrap value into `[0, length)`. |
| `almost_equal(a, b, epsilon)` | Float comparison with tolerance. Default epsilon: `1e-6`. |

### Random

| Function | Description |
|---|---|
| `weighted_pick(items, weights)` | Weighted random selection. |
| `roll_chance(probability)` | Returns `true` with given probability (0.0 to 1.0). |
| `random_point_in_circle(radius)` | Uniform random point inside a circle. |
| `random_point_on_circle(radius)` | Random point on the circumference. |
| `random_point_in_sphere(radius)` | Uniform random point inside a sphere. |
| `random_direction_2d()` | Random unit vector in 2D. |
| `random_direction_3d()` | Random unit vector on a sphere surface. |

## Running tests

From the command line:

```bash
godot --headless --script tests/test_math_lib.gd
```

Or open the project in the editor and run `tests/test_math_lib.gd` as a scene script.

## License

MIT
