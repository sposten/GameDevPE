class_name JumpMath
extends RefCounted
## Turns numbers a designer can picture (how high, how long) into the ones
## physics needs (gravity, launch speed). No nodes, so tests can call it.


static func gravity(height: float, time_to_apex: float) -> float:
	return 2.0 * height / (time_to_apex * time_to_apex)


static func launch_speed(height: float, time_to_apex: float) -> float:
	return 2.0 * height / time_to_apex


## Seconds in the air when landing `rise` pixels above the takeoff point.
static func air_time(height: float, time_to_apex: float, fall_multiplier: float, rise: float) -> float:
	if rise > height:
		return 0.0
	var fall_gravity := gravity(height, time_to_apex) * fall_multiplier
	return time_to_apex + sqrt(2.0 * (height - rise) / fall_gravity)
