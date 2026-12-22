class_name Menu
extends CanvasLayer
## Every menu screen, built in code. All of it works from keyboard or gamepad.

signal play(tower: int)
signal resume
signal quit_to_title

var _box: VBoxContainer
var _waiting_for := ""
var _message := ""
var _back := Callable()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 10


func title() -> void:
	_page("Wick and the Rising Tide", "Climb. Light the lamps. Stay ahead of the water.")
	for i in World.TOWERS.size():
		var best: Dictionary = Settings.data["best_ms"]
		var text: String = World.TOWERS[i]["name"]
		if i >= int(Settings.data["unlocked"]):
			text += "  (locked: finish the tower before it)"
		elif best.has(str(i)):
			text += "  (best %s)" % Hud.clock(float(best[str(i)]) / 1000.0)
		var button := _button(text, play.emit.bind(i))
		if i >= int(Settings.data["unlocked"]):
			button.disabled = true
			button.focus_mode = Control.FOCUS_NONE
	_button("Options", options.bind(title))
	_button("Credits", credits)
	_focus()


func paused() -> void:
	_page("Paused", "")
	_button("Resume", resume.emit)
	_button("Options", options.bind(paused))
	_button("Quit to title", quit_to_title.emit)
	_focus()


func result(is_win: bool, tower: int, milliseconds: int, is_best: bool) -> void:
	if is_win:
		_page("The light is on!", "Time %s%s" % [Hud.clock(milliseconds / 1000.0), ". New best!" if is_best else ""])
		if tower + 1 < World.TOWERS.size():
			_button("Next tower", play.emit.bind(tower + 1))
		_button("Climb again", play.emit.bind(tower))
	else:
		_page("The tide got you", "Tip: every lamp holds the water still for a moment.")
		_button("Try again", play.emit.bind(tower))
	_button("Quit to title", quit_to_title.emit)
	_focus()


func credits() -> void:
	_page("Credits", "Design, code, drawings and sounds: made for this guide, CC BY-SA 4.0.\nMade with Godot Engine (MIT license): godotengine.org/license")
	_button("Back", title)
	_focus()


func options(back: Callable) -> void:
	_back = back
	_page("Options", _message)
	_message = ""
	_cycle("Music", "music", [0.0, 0.2, 0.4, 0.6, 0.8, 1.0])
	_cycle("Sound effects", "sfx", [0.0, 0.2, 0.4, 0.6, 0.8, 1.0])
	_cycle("Tide speed", "tide_assist", [0.0, 0.5, 0.75, 1.0])
	_cycle("Text size", "text_scale", [1.0, 1.5, 2.0])
	_toggle("Reduced motion", "reduced_motion")
	_toggle("Sound captions", "captions")
	for action: String in ["move_left", "move_right", "jump"]:
		var label := "%s: %s" % [action.capitalize(), Settings.key_name(action)]
		_button("Press a key..." if _waiting_for == action else label, _wait_for_key.bind(action))
	_button("Back", back)
	_focus()


func close() -> void:
	_waiting_for = ""
	for child in get_children():
		child.queue_free()


func _wait_for_key(action: String) -> void:
	_waiting_for = action
	options(_back)


func _input(event: InputEvent) -> void:
	if _waiting_for == "" or not (event is InputEventKey and event.pressed and not event.echo):
		return
	get_viewport().set_input_as_handled()
	if event.physical_keycode != KEY_ESCAPE:
		var clash: String = Settings.rebind(_waiting_for, event.physical_keycode)
		if clash != "":
			_message = "That key is already used for: %s" % clash.capitalize()
	_waiting_for = ""
	options(_back)


func _cycle(text: String, key: String, steps: Array) -> void:
	var now: float = Settings.data[key]
	_button("%s: %d%%" % [text, roundi(now * 100.0)], func() -> void:
		var next: float = steps[0]
		for step: float in steps:
			if step > now + 0.01:
				next = step
				break
		_redo(key, next))


func _toggle(text: String, key: String) -> void:
	var now: bool = Settings.data[key]
	_button("%s: %s" % [text, "On" if now else "Off"], _redo.bind(key, not now))


## Change one setting, redraw the page, and keep the same row focused.
func _redo(key: String, value: Variant) -> void:
	var row := get_viewport().gui_get_focus_owner().get_index()
	Settings.change(key, value)
	options(_back)
	(_box.get_child(row) as Control).grab_focus()


func _page(heading: String, body: String) -> void:
	for child in get_children():
		child.queue_free()
	var shade := ColorRect.new()
	shade.color = Color(0.043, 0.106, 0.227, 0.92)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var scroll := ScrollContainer.new()  # so large text can never fall off the page
	scroll.follow_focus = true
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(scroll)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)
	_box = VBoxContainer.new()
	center.add_child(_box)
	_label(heading, 44)
	_label(body, 22)


func _label(text: String, size: int) -> void:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD
	label.custom_minimum_size.x = 1100.0
	label.add_theme_font_size_override("font_size", _scaled(size))
	_box.add_child(label)


func _button(text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.add_theme_font_size_override("font_size", _scaled(24))
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.custom_minimum_size.x = 420.0
	button.pressed.connect(action)
	_box.add_child(button)
	return button


func _focus() -> void:
	for child in _box.get_children():
		if child is Button and not child.disabled:
			child.grab_focus()
			return


func _scaled(size: int) -> int:
	return int(size * float(Settings.data["text_scale"]))
