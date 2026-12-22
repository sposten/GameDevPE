class_name World
extends Node2D
## One climb: builds the tower, runs the tide, follows the player.

signal won(milliseconds: int)
signal lost
signal caption(text: String)
signal lamp_count_changed(lit: int, total: int)

const TOWERS := [
	{"name": "The Stub", "seed": 11, "ledges": 12, "tide": 38.0},
	{"name": "Gull Tower", "seed": 27, "ledges": 20, "tide": 52.0},
	{"name": "The Long Light", "seed": 58, "ledges": 28, "tide": 66.0},
]
const PLAYER := preload("res://actors/player.tscn")
const LAMP := preload("res://actors/lamp.tscn")
const CRAB := preload("res://actors/crab.tscn")
const VIEW := Vector2(1280, 720)

var tower_index := 0
var ledges: Array[Tower.Ledge] = []
var tide := Tide.new()
var player: Player
var elapsed := 0.0
var lamps_lit := 0
var lamps_total := 0
var _camera: Camera2D
var _trauma := 0.0
var _over := false
var _warned := false
var _waves := 0.0


func setup(index: int) -> void:
	tower_index = index
	var plan: Dictionary = TOWERS[index]
	player = PLAYER.instantiate()
	ledges = Tower.build(plan["seed"], plan["ledges"], player.reach)
	tide.base_speed = plan["tide"]
	tide.assist = Settings.data["tide_assist"]


func _ready() -> void:
	for ledge in ledges:
		_add_ledge(ledge)
	_add_wall(-20.0)
	_add_wall(Tower.WIDTH + 20.0)
	player.position = Vector2(Tower.WIDTH / 2.0, -Player.HALF.y)
	player.jumped.connect(func() -> void: Sound.play("jump"))
	player.landed.connect(_on_landed)
	player.hurt.connect(_on_hurt)
	add_child(player)
	_camera = Camera2D.new()
	_camera.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	_camera.position = Vector2(Tower.WIDTH / 2.0, -160.0)
	add_child(_camera)
	_camera.make_current()


func _physics_process(delta: float) -> void:
	if _over:
		return
	elapsed += delta
	tide.tick(delta, player.position.y)
	_follow(delta)
	var gap := tide.level - (player.position.y + Player.HALF.y)
	Sound.set_danger(remap(gap, 450.0, 120.0, 0.0, 1.0))
	if gap < 220.0 and not _warned:
		_warned = true
		Sound.play("surge", 0.0)
		caption.emit("[water surging just below]")
	elif gap > 320.0:
		_warned = false
	if gap < 0.0:
		_over = true
		Sound.play("splash")
		lost.emit()


## Frame-rate independent smoothing, looking a little above the player.
func _follow(delta: float) -> void:
	var goal := minf(player.position.y - 90.0, -160.0)
	_camera.position.y = lerpf(_camera.position.y, goal, 1.0 - exp(-6.0 * delta))
	_trauma = maxf(0.0, _trauma - 1.8 * delta)
	var shake := 0.0 if Settings.data["reduced_motion"] else _trauma * _trauma
	_camera.offset = Vector2(randf_range(-14.0, 14.0), randf_range(-14.0, 14.0)) * shake


func _process(delta: float) -> void:
	if not Settings.data["reduced_motion"]:
		_waves += delta
	queue_redraw()


func _add_ledge(ledge: Tower.Ledge) -> void:
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(ledge.width, 20.0)
	shape.shape = box
	shape.position.y = 10.0
	shape.one_way_collision = true
	body.position = ledge.center
	body.add_child(shape)
	add_child(body)
	if ledge.has_lamp:
		var lamp: Lamp = LAMP.instantiate()
		lamp.is_great = ledge == ledges[-1]
		lamp.position = ledge.center - Vector2(0.0, 40.0)
		lamp.lit.connect(_on_lamp_lit)
		lamps_total += 1
		add_child(lamp)
	if ledge.has_crab:
		var crab: Crab = CRAB.instantiate()
		crab.position = ledge.center - Vector2(0.0, 14.0)
		crab.left_edge = ledge.left() + 20.0
		crab.right_edge = ledge.right() - 20.0
		crab.target = player
		add_child(crab)


func _add_wall(x: float) -> void:
	var wall := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(40.0, 8000.0)
	shape.shape = box
	wall.position = Vector2(x, -3600.0)
	wall.add_child(shape)
	add_child(wall)


func _on_lamp_lit(lamp: Lamp) -> void:
	lamps_lit += 1
	lamp_count_changed.emit(lamps_lit, lamps_total)
	tide.calm()
	Sound.play("lamp", 0.0)
	caption.emit("[lamp chimes, tide holds]")
	if lamp.is_great and not _over:
		_over = true
		Sound.set_danger(0.0)
		won.emit(int(round(elapsed * 1000.0)))


func _on_landed(impact: float) -> void:
	Sound.play("land")
	if impact > 700.0:
		_trauma = minf(1.0, _trauma + 0.35)


func _on_hurt() -> void:
	_trauma = minf(1.0, _trauma + 0.7)
	Sound.play("hurt")
	caption.emit("[crab snaps]")


func _draw() -> void:
	var top: float = ledges[-1].center.y - 500.0
	draw_rect(Rect2(0.0, top, Tower.WIDTH, 1200.0 - top), Color("#12274f"))
	for y in range(int(top), 600, 80):  # faint bricks, so height is readable
		draw_line(Vector2(0, y), Vector2(Tower.WIDTH, y), Color("#1c3768"), 2.0)
	for ledge in ledges:
		var slab := Rect2(ledge.left(), ledge.center.y, ledge.width, 20.0)
		draw_rect(slab, Color("#cbd5e1"))
		draw_rect(Rect2(slab.position, Vector2(ledge.width, 5.0)), Color.WHITE)
	_draw_tide()


func _draw_tide() -> void:
	# On top of everything: solid blue, a white crest and dashes, not just a tint.
	var line := PackedVector2Array()
	for x in range(-200, int(Tower.WIDTH) + 201, 20):
		line.append(Vector2(x, tide.level + sin(x * 0.03 + _waves * 3.0) * 6.0))
	var water := line.duplicate()
	water.append(Vector2(Tower.WIDTH + 200.0, tide.level + 1500.0))
	water.append(Vector2(-200.0, tide.level + 1500.0))
	draw_colored_polygon(water, Color("#2563eb"))
	draw_polyline(line, Color.WHITE, 5.0)
	for row in range(1, 6):
		for x in range(-180 + (row % 2) * 60, int(Tower.WIDTH) + 180, 120):
			var y := tide.level + row * 45.0
			draw_line(Vector2(x, y), Vector2(x + 40.0, y), Color("#bfdbfe"), 3.0)
