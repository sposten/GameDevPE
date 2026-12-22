class_name Tower
extends RefCounted
## Builds a climbable tower from a seed. Same seed and same Godot version,
## same tower. y = 0 is the ground floor and up is negative.

const WIDTH := 960.0
const WALL_MARGIN := 20.0
const SAFETY := 0.65  # use at most 65% of what a perfect jump could cross
const CRAB_ROOM := 60.0  # wider ledges where a crab lives


class Ledge:
	var center: Vector2  # middle of the TOP surface
	var width: float
	var has_lamp := false
	var has_crab := false

	func left() -> float:
		return center.x - width / 2.0

	func right() -> float:
		return center.x + width / 2.0


## `reach` is a Callable: rise in pixels -> widest gap the player can cross.
static func build(tower_seed: int, count: int, reach: Callable) -> Array[Ledge]:
	var rng := RandomNumberGenerator.new()
	rng.seed = tower_seed
	var ledges: Array[Ledge] = []
	var ground := Ledge.new()
	ground.center = Vector2(WIDTH / 2.0, 0.0)
	ground.width = WIDTH
	ledges.append(ground)
	for i in range(1, count + 1):
		var progress := float(i) / count
		var ledge := Ledge.new()
		ledge.has_lamp = i % 4 == 0 or i == count
		ledge.has_crab = i > 3 and i % 3 == 0 and not ledge.has_lamp
		ledge.width = lerpf(260.0, 150.0, progress) + rng.randf_range(-15.0, 15.0)
		if ledge.has_crab:
			ledge.width += CRAB_ROOM
		var rise := rng.randf_range(90.0, lerpf(100.0, 125.0, progress))
		var gap: float = reach.call(rise) * SAFETY * rng.randf_range(0.2, 1.0)
		ledge.center = Vector2(_next_x(rng, ledges[-1], ledge.width, gap), ledges[-1].center.y - rise)
		ledges.append(ledge)
	return ledges


static func _next_x(rng: RandomNumberGenerator, from: Ledge, width: float, gap: float) -> float:
	var low := WALL_MARGIN + width / 2.0
	var high := WIDTH - low
	if from.width >= WIDTH:  # the first jump leaves from the ground floor
		return rng.randf_range(low, high)
	var step := (from.width + width) / 2.0 + gap
	var side := 1.0 if rng.randf() < 0.5 else -1.0
	var x := from.center.x + step * side
	if x < low or x > high:  # would hit a wall: go the other way
		x = from.center.x - step * side
	return clampf(x, low, high)


## Empty space between two ledges, measured edge to edge.
static func gap_between(a: Ledge, b: Ledge) -> float:
	return maxf(0.0, maxf(b.left() - a.right(), a.left() - b.right()))
