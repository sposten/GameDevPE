extends SceneTree
## Fires real physics bodies at a 10 px wall 1,020 px away.
## Run: godot --headless --fixed-fps 60 --path . -s tunnel.gd


func _initialize() -> void:
	for speed: float in [500.0, 3000.0, 6000.0]:
		for ccd: int in [RigidBody2D.CCD_MODE_DISABLED, RigidBody2D.CCD_MODE_CAST_RAY, RigidBody2D.CCD_MODE_CAST_SHAPE]:
			var x := await _shoot_rigid(speed, ccd)
			print("rigid body   %5.0f px/s  %.0f px per tick  ccd %-5s  %s" % [
				speed, speed / 60.0, ["off", "ray", "shape"][ccd], _verdict(x)])
		print("character    %5.0f px/s  move_and_collide          %s" % [speed, _verdict(await _shoot_character(speed))])
	quit()


func _verdict(x: float) -> String:
	return "went THROUGH" if x > 1030.0 else "stopped at the wall"


func _wall(world: Node2D) -> void:
	var wall := StaticBody2D.new()
	wall.position = Vector2(1025.0, 0.0)
	wall.add_child(_box(Vector2(10.0, 400.0)))
	world.add_child(wall)


func _box(size: Vector2) -> CollisionShape2D:
	var node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	node.shape = shape
	return node


func _shoot_rigid(speed: float, ccd: int) -> float:
	var world := Node2D.new()
	root.add_child(world)
	_wall(world)
	var ball := RigidBody2D.new()
	ball.gravity_scale = 0.0
	ball.linear_damp_mode = RigidBody2D.DAMP_MODE_REPLACE
	ball.continuous_cd = ccd as RigidBody2D.CCDMode
	ball.add_child(_box(Vector2(8.0, 8.0)))
	ball.linear_velocity = Vector2(speed, 0.0)
	world.add_child(ball)
	for i in 150:
		await physics_frame
	var x := ball.position.x
	world.queue_free()
	await physics_frame
	return x


func _shoot_character(speed: float) -> float:
	var world := Node2D.new()
	root.add_child(world)
	_wall(world)
	var body := CharacterBody2D.new()
	body.add_child(_box(Vector2(8.0, 8.0)))
	world.add_child(body)
	for i in 150:
		await physics_frame
		body.move_and_collide(Vector2(speed / 60.0, 0.0))
	var x := body.position.x
	world.queue_free()
	await physics_frame
	return x
