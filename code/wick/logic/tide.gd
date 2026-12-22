class_name Tide
extends RefCounted
## The water. `level` is a y coordinate, so a SMALLER number is higher up.

const START := 300.0
const CALM_SECONDS := 2.5
const FAR := 620.0

var level := START
var base_speed := 40.0
var assist := 1.0
var calm_left := 0.0


func calm() -> void:
	calm_left = CALM_SECONDS


func tick(delta: float, player_y: float) -> void:
	if calm_left > 0.0:
		calm_left = maxf(0.0, calm_left - delta)
		return
	level -= speed(player_y) * delta


## Faster when the player is far ahead, so a lead never makes the water boring.
func speed(player_y: float) -> float:
	var gap := level - player_y
	var hurry := remap(clampf(gap, FAR, FAR * 2.0), FAR, FAR * 2.0, 1.0, 2.0)
	return base_speed * hurry * assist
