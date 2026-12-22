extends Node
## A robot that plays the real game through the real input actions.
## Run: godot --headless --fixed-fps 60 --path . res://tests/robot.tscn

var world: World
var tower := 0
var failures := 0
var hits := 0
var ticks := 0


func _ready() -> void:
	Settings.path = "user://robot_save.json"  # never touch a real save
	Settings.data = SaveFile.defaults()
	Sound.silent = true
	_start()


func _start() -> void:
	hits = 0
	ticks = 0
	world = World.new()
	world.setup(tower)
	world.won.connect(_done.bind(true))
	world.lost.connect(_done.bind(0, false))
	world.player.hurt.connect(func() -> void: hits += 1)
	add_child(world)


func _done(milliseconds: int, won: bool) -> void:
	print("%s  %-14s %6.2f s  lamps %d/%d  crab hits %d" % [
		"ok  " if won else "FAIL", World.TOWERS[tower]["name"], milliseconds / 1000.0,
		world.lamps_lit, world.lamps_total, hits])
	if not won:
		failures += 1
	world.queue_free()
	world = null
	_release()
	tower += 1
	if tower < World.TOWERS.size():
		_start.call_deferred()
	else:
		DirAccess.remove_absolute(Settings.path)
		get_tree().quit(1 if failures > 0 else 0)


func _physics_process(_delta: float) -> void:
	if world == null:
		return
	ticks += 1
	if ticks > 60 * 240:
		_done(0, false)
		return
	var player := world.player
	var here := _ledge_under(player)
	if here < 0:  # in the air: steer at the ledge we want, and hold the button
		_steer(player.position.x, _aim)
		if player.velocity.y > 0.0:
			Input.action_release("jump")
		return
	var next := world.ledges[mini(here + 1, world.ledges.size() - 1)]
	var ledge := world.ledges[here]
	_aim = clampf(player.position.x, next.left() + 24.0, next.right() - 24.0)
	if next.has_lamp:  # lamps hang over the middle of their ledge
		_aim = next.center.x
	var takeoff := clampf(_aim, ledge.left() + 6.0, ledge.right() - 6.0)
	_steer(player.position.x, takeoff)
	if absf(player.position.x - takeoff) < 12.0 and player.is_on_floor():
		_steer(player.position.x, _aim)
		Input.action_press("jump")


var _aim := 0.0


func _steer(from: float, to: float) -> void:
	Input.action_release("move_left")
	Input.action_release("move_right")
	if to > from + 5.0:
		Input.action_press("move_right")
	elif to < from - 5.0:
		Input.action_press("move_left")


func _ledge_under(player: Player) -> int:
	if not player.is_on_floor():
		return -1
	var feet := player.position.y + Player.HALF.y
	for i in world.ledges.size():
		var ledge := world.ledges[i]
		if absf(ledge.center.y - feet) < 4.0 and player.position.x > ledge.left() - 15.0 and player.position.x < ledge.right() + 15.0:
			return i
	return -1


func _release() -> void:
	for action: String in ["move_left", "move_right", "jump"]:
		Input.action_release(action)
