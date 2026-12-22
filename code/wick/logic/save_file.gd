class_name SaveFile
extends RefCounted
## Versioned JSON saves: check, migrate, fill the gaps, and never trust a file.

const VERSION := 2


static func defaults() -> Dictionary:
	return {
		"version": VERSION,
		"best_ms": {},
		"unlocked": 1,
		"music": 0.6,
		"sfx": 0.8,
		"tide_assist": 1.0,
		"text_scale": 1.0,
		"reduced_motion": false,
		"captions": true,
		"keys": {},
	}


static func migrate(data: Dictionary) -> Dictionary:
	var version := int(data.get("version", 1))
	if version < 2:
		# Version 1 kept one best time, in seconds, for tower 0 only.
		if data.has("best_time"):
			data["best_ms"] = {"0": int(round(float(data["best_time"]) * 1000.0))}
			data.erase("best_time")
		version = 2
	data["version"] = version
	return data


static func parse(text: String) -> Dictionary:
	var clean := defaults()
	var json := JSON.new()
	if json.parse(text) != OK or typeof(json.data) != TYPE_DICTIONARY:
		return clean
	var data := migrate(json.data)
	for key: String in clean:
		if data.has(key) and _same_kind(data[key], clean[key]):
			clean[key] = data[key]
	clean["unlocked"] = clampi(int(clean["unlocked"]), 1, 3)
	clean["music"] = clampf(clean["music"], 0.0, 1.0)
	clean["sfx"] = clampf(clean["sfx"], 0.0, 1.0)
	clean["tide_assist"] = clampf(clean["tide_assist"], 0.0, 1.0)
	clean["text_scale"] = clampf(clean["text_scale"], 1.0, 2.0)
	return clean


## JSON has one number type, so 1 comes back as 1.0. Treat both as "a number".
static func _same_kind(a: Variant, b: Variant) -> bool:
	var numbers := [TYPE_INT, TYPE_FLOAT]
	return typeof(a) == typeof(b) or (typeof(a) in numbers and typeof(b) in numbers)


static func read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return defaults()
	return parse(FileAccess.get_file_as_string(path))


## Write a new file, then swap it in, so a crash can't leave half a save.
static func write(path: String, data: Dictionary) -> bool:
	var temporary := path + ".tmp"
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return false
	var stored := file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return stored and DirAccess.rename_absolute(temporary, path) == OK
