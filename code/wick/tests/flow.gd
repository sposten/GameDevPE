extends Node
## Clicks through the menus the way a player would.
## Run: godot --headless --fixed-fps 60 --path . res://tests/flow.tscn

const MAIN := preload("res://main.tscn")

var main: Node
var failures := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Settings.path = "user://flow_save.json"
	Settings.data = SaveFile.defaults()
	Sound.silent = true
	main = MAIN.instantiate()
	add_child(main)
	await _wait(2)
	check(main.screen == main.Screen.TITLE, "opens on the title")
	check(_button("Gull Tower").disabled, "second tower starts locked")
	await _press("The Stub")
	check(main.screen == main.Screen.PLAYING, "starts a climb")
	await _tap("pause")
	check(main.screen == main.Screen.PAUSED and get_tree().paused, "pauses")
	var frozen: float = main.world.elapsed
	await _wait(10)
	check(main.world.elapsed == frozen, "the clock stops while paused")
	await _press("Options")
	await _press("Reduced motion")
	check(Settings.data["reduced_motion"], "toggles reduced motion")
	check(get_viewport().gui_get_focus_owner().text.begins_with("Reduced motion"), "keeps the row focused")
	await _press("Jump")
	await _key(KEY_A)
	check(Settings.keys_for("jump")[0] == KEY_SPACE, "refuses a key that is taken")
	await _press("Jump")
	await _key(KEY_J)
	check(Settings.keys_for("jump") == [KEY_J], "rebinds jump")
	await _press("Back")
	await _press("Resume")
	check(main.screen == main.Screen.PLAYING and not get_tree().paused, "resumes")
	main.world.won.emit(12340)
	await _wait(2)
	check(main.screen == main.Screen.RESULT, "shows the result")
	check(int(Settings.data["best_ms"]["0"]) == 12340 and int(Settings.data["unlocked"]) == 2, "saves and unlocks")
	await _press("Next tower")
	check(main.world.tower_index == 1, "goes to the next tower")
	await _tap("restart")
	check(main.world.elapsed < 0.2, "restarts at once")
	check(int(SaveFile.read(Settings.path)["best_ms"]["0"]) == 12340, "the file has it too")
	DirAccess.remove_absolute(Settings.path)
	print("flow: %d failed" % failures)
	get_tree().quit(1 if failures > 0 else 0)


func check(passed: bool, what: String) -> void:
	print("%s  %s" % ["ok  " if passed else "FAIL", what])
	if not passed:
		failures += 1


func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().process_frame


func _button(starts_with: String) -> Button:
	for button: Button in main.menu.find_children("*", "Button", true, false):
		if button.text.begins_with(starts_with) and not button.is_queued_for_deletion():
			return button
	return null


func _press(starts_with: String) -> void:
	var button := _button(starts_with)
	button.grab_focus()
	button.pressed.emit()
	await _wait(3)


func _tap(action: String) -> void:
	for down: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = down
		Input.parse_input_event(event)
		await _wait(2)


func _key(code: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = true
	Input.parse_input_event(event)
	await _wait(3)
