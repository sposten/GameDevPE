class_name Lamp
extends Area2D

signal lit(lamp: Lamp)

@export var is_great := false
var is_lit := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is Player and not is_lit:
		is_lit = true
		queue_redraw()
		lit.emit(self)


## Unlit is a hollow diamond. Lit is a solid one with rays. Shape carries the
## meaning, so the color is only decoration.
func _draw() -> void:
	var size := 26.0 if is_great else 15.0
	var diamond := PackedVector2Array([Vector2(0, -size * 1.3), Vector2(size, 0), Vector2(0, size * 1.3), Vector2(-size, 0)])
	if is_lit:
		draw_colored_polygon(diamond, Color("#fdba74"))
		for i in 8:
			var ray := Vector2.from_angle(TAU * i / 8.0)
			draw_line(ray * size * 1.6, ray * size * 2.2, Color.WHITE, 3.0)
	diamond.append(diamond[0])
	draw_polyline(diamond, Color.WHITE, 3.0)
	draw_line(Vector2(0, size * 1.3), Vector2(0, 40.0), Color.WHITE, 3.0)
