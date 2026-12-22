extends Node
## Autoload "Settings": the save file, the key bindings and the volumes.

signal changed

const DEFAULT_KEYS := {
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"jump": [KEY_SPACE, KEY_W, KEY_UP],
	"restart": [KEY_R],
	"pause": [KEY_ESCAPE, KEY_P],
}
const PAD_BUTTONS := {
	"move_left": [JOY_BUTTON_DPAD_LEFT],
	"move_right": [JOY_BUTTON_DPAD_RIGHT],
	"jump": [JOY_BUTTON_A, JOY_BUTTON_B],
	"restart": [JOY_BUTTON_Y],
	"pause": [JOY_BUTTON_START],
}

var path := "user://save.json"
var data := SaveFile.defaults()


func _ready() -> void:
	for bus: String in ["Music", "SFX"]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	for action: String in DEFAULT_KEYS:
		InputMap.add_action(action)
	data = SaveFile.read(path)
	apply()


func apply() -> void:
	for action: String in DEFAULT_KEYS:
		InputMap.action_erase_events(action)
		for key: int in keys_for(action):
			var event := InputEventKey.new()
			event.physical_keycode = key as Key
			InputMap.action_add_event(action, event)
		for button: int in PAD_BUTTONS[action]:
			var event := InputEventJoypadButton.new()
			event.button_index = button as JoyButton
			InputMap.action_add_event(action, event)
	_set_volume("Music", data["music"])
	_set_volume("SFX", data["sfx"])
	changed.emit()


func keys_for(action: String) -> Array:
	if data["keys"].has(action):
		return [int(data["keys"][action])]
	return DEFAULT_KEYS[action]


## Returns the action already using this key, or "" when the rebind worked.
func rebind(action: String, key: int) -> String:
	for other: String in DEFAULT_KEYS:
		if other != action and key in keys_for(other):
			return other
	data["keys"][action] = key
	save()
	return ""


func key_name(action: String) -> String:
	return OS.get_keycode_string(keys_for(action)[0])


func change(key: String, value: Variant) -> void:
	data[key] = value
	save()


func save() -> void:
	apply()
	if not SaveFile.write(path, data):
		push_warning("Could not write %s" % path)


## Records a finished tower. Returns true for a new best time.
func finish(tower: int, milliseconds: int) -> bool:
	var id := str(tower)
	var best: Dictionary = data["best_ms"]
	var is_best := not best.has(id) or milliseconds < int(best[id])
	if is_best:
		best[id] = milliseconds
	data["unlocked"] = clampi(maxi(int(data["unlocked"]), tower + 2), 1, 3)
	save()
	return is_best


func _set_volume(bus: String, amount: float) -> void:
	var index := AudioServer.get_bus_index(bus)
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(amount, 0.0001)))
	AudioServer.set_bus_mute(index, amount <= 0.0)
