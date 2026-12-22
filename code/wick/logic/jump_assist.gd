class_name JumpAssist
extends RefCounted
## Coyote time and jump buffering as two stopwatches.

var coyote_time := 0.10
var buffer_time := 0.12
var _since_ground := INF
var _since_press := INF


## Call once per physics tick. Returns true on the tick a jump should start.
func tick(delta: float, on_floor: bool, pressed: bool) -> bool:
	_since_ground = 0.0 if on_floor else _since_ground + delta
	_since_press = 0.0 if pressed else _since_press + delta
	if _since_press <= buffer_time and _since_ground <= coyote_time:
		_since_press = INF
		_since_ground = INF
		return true
	return false
