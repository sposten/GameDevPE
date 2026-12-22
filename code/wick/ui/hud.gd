class_name Hud
extends CanvasLayer
## Reads the world and shows it. Never changes it.

var world: World
var _top := Label.new()
var _gap := Label.new()
var _caption := Label.new()
var _caption_left := 0.0


func _ready() -> void:
	_top.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT, Control.PRESET_MODE_MINSIZE, 20)
	_gap.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 20)
	_gap.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_caption.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 30)
	_caption.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_caption.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var backing := StyleBoxFlat.new()  # keeps text readable over ledges and waves
	backing.bg_color = Color("0b1a38")
	backing.set_content_margin_all(6)
	for label: Label in [_top, _gap, _caption]:
		label.add_theme_stylebox_override("normal", backing)
		label.add_theme_font_size_override("font_size", int(26 * float(Settings.data["text_scale"])))
		label.add_theme_color_override("font_outline_color", Color("#0b1b3a"))
		label.add_theme_constant_override("outline_size", 10)
		add_child(label)
	world.caption.connect(_show_caption)


func _process(delta: float) -> void:
	var layout := "Lamps %d of %d\nTime %s" if Settings.data["text_scale"] > 1.2 else "Lamps %d of %d    Time %s"
	_top.text = layout % [world.lamps_lit, world.lamps_total, clock(world.elapsed)]
	var gap := maxf(0.0, world.tide.level - world.player.position.y - Player.HALF.y)
	var state := "HOLDING" if world.tide.calm_left > 0.0 else ("CLOSE!" if gap < 220.0 else "rising")
	_gap.text = "Tide %d below, %s" % [int(gap / 10.0), state]
	_caption_left -= delta
	_caption.visible = _caption_left > 0.0


func _show_caption(text: String) -> void:
	if Settings.data["captions"]:
		_caption.text = text
		_caption_left = 1.8


static func clock(seconds: float) -> String:
	return "%d:%05.2f" % [int(seconds) / 60, fmod(seconds, 60.0)]
