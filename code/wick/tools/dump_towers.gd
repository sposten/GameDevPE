extends SceneTree
## Prints towers as JSON so another program can draw them.
## Run: godot --headless --path . -s tools/dump_towers.gd


func _init() -> void:
	var player := Player.new()
	var towers := {}
	for plan: Dictionary in [{"seed": 11, "count": 12}, {"seed": 27, "count": 20}, {"seed": 58, "count": 28}]:
		var rows := []
		for ledge in Tower.build(plan["seed"], plan["count"], player.reach):
			rows.append([ledge.center.x, -ledge.center.y, ledge.width, ledge.has_lamp, ledge.has_crab])
		towers[plan["seed"]] = rows
	print("JSON", JSON.stringify(towers))
	player.free()
	quit()
