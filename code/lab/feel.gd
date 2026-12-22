extends SceneTree
## Frame-rate independent smoothing: same second, different frame rates.
## Run: godot --headless --path . -s feel.gd


func _init() -> void:
	for fps: int in [30, 60, 144]:
		var naive := 0.0
		var correct := 0.0
		for i in int(fps / 2.0):
			naive = lerpf(naive, 100.0, 0.1)
			correct = lerpf(correct, 100.0, 1.0 - exp(-6.0 / fps))
		print("%3d fps  lerp(a, b, 0.1): %.1f   with exp(-6 dt): %.1f" % [fps, naive, correct])
	quit()
