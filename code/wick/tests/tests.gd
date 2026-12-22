extends Node
## Plain logic tests. Run: godot --headless --path . res://tests/tests.tscn

const TICK := 1.0 / 60.0

var _checks := 0
var _failures := 0


func _ready() -> void:
	for test: Callable in [
		jump_numbers, coyote_and_buffer, dead_zone, tide_rules, towers_are_climbable,
		same_seed_same_tower, crab_warns_before_charging, saves_survive_anything,
		save_round_trip, every_sound_exists,
	]:
		var before := _failures
		test.call()
		print("%s  %s" % ["ok  " if _failures == before else "FAIL", test.get_method()])
	print("%d checks, %d failed" % [_checks, _failures])
	get_tree().quit(1 if _failures > 0 else 0)


func check(passed: bool, what: String) -> void:
	_checks += 1
	if not passed:
		_failures += 1
		printerr("  failed: ", what)


func jump_numbers() -> void:
	check(is_equal_approx(JumpMath.launch_speed(150.0, 0.38), 789.4737), "launch speed")
	check(absf(JumpMath.gravity(150.0, 0.38) - 2077.56) < 0.01, "gravity")
	check(JumpMath.air_time(150.0, 0.38, 1.6, 151.0) == 0.0, "can't reach above the apex")
	check(JumpMath.air_time(150.0, 0.38, 1.6, 100.0) < JumpMath.air_time(150.0, 0.38, 1.6, 0.0), "higher means less time")


func coyote_and_buffer() -> void:
	check(_jumps_after(5, 0), "5 ticks after leaving a ledge still jumps")
	check(not _jumps_after(8, 0), "8 ticks after leaving is too late")
	check(_jumps_after(0, 6), "pressed 6 ticks before landing still jumps")
	check(not _jumps_after(0, 9), "pressed 9 ticks early is forgotten")
	var assist := JumpAssist.new()
	check(assist.tick(TICK, true, true), "plain jump")
	check(not assist.tick(TICK, false, true), "no second jump in the air")


func _jumps_after(ticks_since_floor: int, ticks_since_press: int) -> bool:
	var assist := JumpAssist.new()
	if ticks_since_press > 0:
		assist.tick(TICK, false, true)
		for i in ticks_since_press - 1:
			assist.tick(TICK, false, false)
		return assist.tick(TICK, true, false)
	assist.tick(TICK, true, false)
	for i in ticks_since_floor - 1:
		assist.tick(TICK, false, false)
	return assist.tick(TICK, false, true)


func dead_zone() -> void:
	check(Stick.radial(Vector2(0.15, 0.1)) == Vector2.ZERO, "wobble is ignored")
	check(Stick.radial(Vector2(1.0, 0.0)).is_equal_approx(Vector2.RIGHT), "full tilt is full speed")
	check(Stick.radial(Vector2(0.21, 0.0)).x < 0.05, "no jump at the edge of the zone")


func tide_rules() -> void:
	var tide := Tide.new()
	tide.base_speed = 60.0
	tide.tick(1.0, tide.level - 100.0)
	check(is_equal_approx(tide.level, Tide.START - 60.0), "rises at base speed")
	check(is_equal_approx(tide.speed(tide.level - 5000.0), 120.0), "at most double speed")
	tide.calm()
	var before := tide.level
	tide.tick(1.0, 0.0)
	check(tide.level == before, "a lamp holds it still")
	tide.calm_left = 0.0
	tide.assist = 0.0
	tide.tick(1.0, 0.0)
	check(tide.level == before, "assist can switch it off")


func towers_are_climbable() -> void:
	var player := Player.new()
	var narrowest := INF
	for tower_seed in 2000:
		var ledges := Tower.build(tower_seed, 28, player.reach)
		for i in range(1, ledges.size()):
			var rise := ledges[i - 1].center.y - ledges[i].center.y
			var gap := Tower.gap_between(ledges[i - 1], ledges[i])
			narrowest = minf(narrowest, player.reach(rise) - gap)
			if gap > player.reach(rise) * Tower.SAFETY or ledges[i].left() < 0.0 or ledges[i].right() > Tower.WIDTH:
				check(false, "seed %d ledge %d" % [tower_seed, i])
	check(narrowest > 0.0, "2,000 towers, every jump possible")
	print("      smallest spare distance in 56,000 jumps: %.0f px" % narrowest)
	player.free()


func same_seed_same_tower() -> void:
	var player := Player.new()
	var a := Tower.build(11, 12, player.reach)
	var b := Tower.build(11, 12, player.reach)
	var c := Tower.build(12, 12, player.reach)
	check(a[5].center == b[5].center, "same seed matches")
	check(a[5].center != c[5].center, "another seed differs")
	check(a[-1].has_lamp, "the top always has a lamp")
	player.free()


func crab_warns_before_charging() -> void:
	var brain := CrabBrain.new()
	brain.tick(TICK, Vector2(100.0, 0.0), false)
	check(brain.state == CrabBrain.State.WARN, "sees the player, warns first")
	var ticks := 0
	while brain.state == CrabBrain.State.WARN and ticks < 100:
		check(brain.tick(TICK, Vector2(100.0, 0.0), false) == 0.0, "stands still while warning")
		ticks += 1
	check(ticks >= 27, "at least 0.45 s of warning")
	check(brain.state == CrabBrain.State.CHARGE, "then charges")


func saves_survive_anything() -> void:
	check(SaveFile.parse("") == SaveFile.defaults(), "empty file")
	check(SaveFile.parse("{ not json") == SaveFile.defaults(), "broken file")
	check(SaveFile.parse('{"version": 2, "music": "loud"}')["music"] == 0.6, "wrong type ignored")
	check(SaveFile.parse('{"version": 2, "unlocked": 99}')["unlocked"] == 3, "out of range clamped")
	var old := SaveFile.parse('{"best_time": 41.25}')
	check(int(old["best_ms"]["0"]) == 41250 and old["version"] == 2, "version 1 migrates")


func save_round_trip() -> void:
	var path := "user://test_save.json"
	var data := SaveFile.defaults()
	data["best_ms"]["1"] = 61234
	data["reduced_motion"] = true
	check(SaveFile.write(path, data), "writes")
	var back := SaveFile.read(path)
	check(int(back["best_ms"]["1"]) == 61234 and back["reduced_motion"], "reads back")
	DirAccess.remove_absolute(path)


func every_sound_exists() -> void:
	for sound: String in ["jump", "land", "hurt", "lamp", "surge", "splash", "music_calm", "music_tense"]:
		check(ResourceLoader.exists("res://audio/%s.wav" % sound), sound)
	check((load("res://audio/music_calm.wav") as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD, "music loops")
