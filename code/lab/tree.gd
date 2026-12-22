extends SceneTree
## A behavior tree in a few lines: sequence, selector, and leaves.
## Run: godot --headless --path . -s tree.gd

enum { SUCCESS, FAILURE, RUNNING }


## All children in order; stops at the first that isn't a success.
static func sequence(children: Array) -> Callable:
	return func(guard: Dictionary) -> int:
		for child: Callable in children:
			var result: int = child.call(guard)
			if result != SUCCESS:
				return result
		return SUCCESS


## Tries children in order; stops at the first that isn't a failure.
static func selector(children: Array) -> Callable:
	return func(guard: Dictionary) -> int:
		for child: Callable in children:
			var result: int = child.call(guard)
			if result != FAILURE:
				return result
		return FAILURE


static func condition(key: String) -> Callable:
	return func(guard: Dictionary) -> int: return SUCCESS if guard[key] else FAILURE


static func action(text: String) -> Callable:
	return func(guard: Dictionary) -> int:
		guard["doing"] = text
		return RUNNING


func _init() -> void:
	var brain := selector([
		sequence([condition("hurt"), action("retreat")]),
		sequence([condition("sees_player"), action("chase")]),
		sequence([condition("heard_noise"), action("investigate")]),
		action("patrol"),
	])
	for facts: Dictionary in [
		{"hurt": false, "sees_player": false, "heard_noise": false},
		{"hurt": false, "sees_player": false, "heard_noise": true},
		{"hurt": false, "sees_player": true, "heard_noise": true},
		{"hurt": true, "sees_player": true, "heard_noise": true},
	]:
		brain.call(facts)
		print(facts["doing"])
	quit()
