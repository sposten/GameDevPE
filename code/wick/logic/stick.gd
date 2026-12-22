class_name Stick
extends RefCounted


## Radial dead zone: ignore small wobble, then rescale so motion starts at 0.
static func radial(raw: Vector2, inner := 0.2, outer := 0.95) -> Vector2:
	var size := raw.length()
	if size <= inner:
		return Vector2.ZERO
	var scaled := clampf((size - inner) / (outer - inner), 0.0, 1.0)
	return raw / size * scaled
