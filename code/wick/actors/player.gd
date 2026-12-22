class_name Player
extends CharacterBody2D

signal jumped
signal landed(impact: float)
signal hurt

@export_group("Jump")
@export var jump_height := 150.0
@export var time_to_apex := 0.38
@export var fall_multiplier := 1.6
@export var jump_cut := 0.45
@export var max_fall_speed := 900.0
@export_group("Run")
@export var run_speed := 330.0
@export var ground_accel := 3000.0
@export var air_accel := 2000.0

const HALF := Vector2(14.0, 22.0)
const STUN_SECONDS := 0.2
const KNOCKBACK := Vector2(160.0, -200.0)
const SAFE_SECONDS := 1.2

var assist := JumpAssist.new()
var lit := 1.0
var _was_on_floor := true
var _fall_speed := 0.0
var _stun := 0.0
var _safe := 0.0
var _squash := Vector2.ONE
var _facing := 1.0


## The widest gap this player can cross while climbing `rise` pixels.
func reach(rise: float) -> float:
	return run_speed * JumpMath.air_time(jump_height, time_to_apex, fall_multiplier, rise)


func _physics_process(delta: float) -> void:
	_stun = maxf(0.0, _stun - delta)
	_safe = maxf(0.0, _safe - delta)
	var stick := Stick.radial(Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y)))
	var wish := clampf(Input.get_axis("move_left", "move_right") + stick.x, -1.0, 1.0)
	if _stun > 0.0:
		wish = 0.0

	var accel := ground_accel if is_on_floor() else air_accel
	velocity.x = move_toward(velocity.x, wish * run_speed, accel * delta)
	if wish != 0.0:
		_facing = signf(wish)

	var gravity := JumpMath.gravity(jump_height, time_to_apex)
	if velocity.y > 0.0:
		gravity *= fall_multiplier
	velocity.y = minf(velocity.y + gravity * delta, max_fall_speed)

	if assist.tick(delta, is_on_floor(), Input.is_action_just_pressed("jump")) and _stun <= 0.0:
		velocity.y = -JumpMath.launch_speed(jump_height, time_to_apex)
		_squash = Vector2(0.75, 1.25)
		jumped.emit()
	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= jump_cut

	_fall_speed = velocity.y
	move_and_slide()
	if is_on_floor() and not _was_on_floor:
		_squash = Vector2(1.25, 0.75)
		landed.emit(_fall_speed)
	_was_on_floor = is_on_floor()


func hit_from(x: float) -> void:
	if _safe > 0.0:
		return
	_safe = SAFE_SECONDS
	_stun = STUN_SECONDS
	var side := 1.0 if global_position.x >= x else -1.0
	velocity = Vector2(KNOCKBACK.x * side, KNOCKBACK.y)
	hurt.emit()


func _process(delta: float) -> void:
	_squash = _squash.lerp(Vector2.ONE, 1.0 - exp(-14.0 * delta))
	queue_redraw()


func _draw() -> void:
	# Feet stay planted while the body squashes: scale around the bottom edge.
	draw_set_transform(Vector2(0.0, HALF.y), 0.0, _squash)
	var body := Rect2(-HALF.x, -HALF.y * 2.0, HALF.x * 2.0, HALF.y * 2.0)
	draw_rect(body.grow(3.0), Color("#ffffff"))
	draw_rect(body, Color("#ea580c"))
	draw_rect(Rect2(-9.0 + _facing * 4.0, -36.0, 18.0, 12.0), Color("#0b1b3a"))
	draw_rect(Rect2(-5.0 + _facing * 6.0, -33.0, 4.0, 6.0), Color.WHITE)
	draw_rect(Rect2(1.0 + _facing * 6.0, -33.0, 4.0, 6.0), Color.WHITE)
	draw_line(Vector2(0.0, -47.0), Vector2(0.0, -56.0), Color.WHITE, 3.0)
	draw_circle(Vector2(0.0, -59.0), 4.0, Color("#fdba74"))
	if _safe > 0.0:  # a steady ring, not a flicker: safe for photosensitive players
		draw_arc(Vector2(0.0, -HALF.y), 38.0, 0.0, TAU, 32, Color.WHITE, 2.0)
