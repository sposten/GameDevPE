extends SceneTree
## Seek overshoots; arrive slows down in time.
## Run: godot --headless --path . -s steer.gd

const MAX_SPEED := 200.0
const MAX_FORCE := 400.0
const DT := 1.0 / 60.0


static func seek(position: Vector2, velocity: Vector2, target: Vector2) -> Vector2:
	var wanted := (target - position).normalized() * MAX_SPEED
	return (wanted - velocity).limit_length(MAX_FORCE * DT)


static func arrive(position: Vector2, velocity: Vector2, target: Vector2, slow_radius := 120.0) -> Vector2:
	var offset := target - position
	var speed := MAX_SPEED * minf(1.0, offset.length() / slow_radius)
	return (offset.normalized() * speed - velocity).limit_length(MAX_FORCE * DT)


func _init() -> void:
	for rule: Callable in [seek, arrive]:
		var position := Vector2.ZERO
		var velocity := Vector2.ZERO
		var target := Vector2(400.0, 0.0)
		var farthest := 0.0
		for i in 60 * 6:
			velocity += rule.call(position, velocity, target)
			position += velocity * DT
			farthest = maxf(farthest, position.x)
		print("%-7s farthest x %.0f, after 6 s at x %.0f moving %.0f px/s" % [rule.get_method(), farthest, position.x, velocity.length()])
	quit()
