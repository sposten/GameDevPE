class_name Crab
extends Area2D

var brain := CrabBrain.new()
var target: Node2D
var left_edge := 0.0
var right_edge := 0.0


func _physics_process(delta: float) -> void:
	var offset := target.global_position - global_position if target else Vector2.INF
	var at_edge := (brain.direction < 0.0 and position.x <= left_edge) or (brain.direction > 0.0 and position.x >= right_edge)
	position.x = clampf(position.x + brain.tick(delta, offset, at_edge) * delta, left_edge, right_edge)
	for body in get_overlapping_bodies():
		if body is Player:
			body.hit_from(global_position.x)
	queue_redraw()


func _draw() -> void:
	var ink := Color("#0b1b3a")
	var claws := 20.0 if brain.state == CrabBrain.State.WARN else 4.0
	for side: float in [-1.0, 1.0]:
		draw_line(Vector2(12 * side, -2), Vector2(24 * side, -claws), Color.WHITE, 4.0)
		draw_circle(Vector2(24 * side, -claws - 4), 6.0, Color.WHITE)
		for leg in 3:
			draw_line(Vector2((4 + leg * 5) * side, 6), Vector2((8 + leg * 6) * side, 14), Color.WHITE, 2.0)
	draw_rect(Rect2(-16, -8, 32, 16), Color.WHITE)
	draw_rect(Rect2(-13, -5, 26, 10), ink)
	draw_circle(Vector2(-5, -1), 2.5, Color.WHITE)
	draw_circle(Vector2(5, -1), 2.5, Color.WHITE)
	if brain.state == CrabBrain.State.WARN:
		draw_line(Vector2(0, -46), Vector2(0, -32), Color.WHITE, 5.0)
		draw_circle(Vector2(0, -25), 3.0, Color.WHITE)
