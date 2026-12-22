extends SceneTree
## Why the size of a time step matters, and the fixed-timestep loop itself.
## Run: godot --headless --path . -s loop.gd


func _init() -> void:
	print("Same jump, one step per drawn frame:")
	for fps: int in [20, 30, 60, 144, 1000]:
		print("  %4d fps  peak %.1f px" % [fps, _peak(1.0 / fps)])
	print("Fixed 60 Hz steps inside a wobbly 45-ish fps loop:")
	_accumulator()
	quit()


func _peak(dt: float) -> float:
	var y := 0.0
	var speed := 789.5
	var best := 0.0
	while speed > 0.0:
		speed -= 2077.6 * dt
		y += speed * dt
		best = maxf(best, y)
	return best


func _accumulator() -> void:
	const STEP := 1.0 / 60.0
	var frame_times := [0.021, 0.025, 0.019, 0.034, 0.016]
	var pool := 0.0
	var previous := 0.0
	var current := 0.0
	for frame: float in frame_times:
		pool += minf(frame, 0.25)  # never try to repay more than a quarter second
		var steps := 0
		while pool >= STEP:
			previous = current
			current += 300.0 * STEP  # the game rule: 300 px per second
			pool -= STEP
			steps += 1
		var blend := pool / STEP
		print("  frame %2.0f ms  steps %d  leftover %4.1f ms  draw at %5.1f px" % [
			frame * 1000.0, steps, pool * 1000.0, lerpf(previous, current, blend)])
