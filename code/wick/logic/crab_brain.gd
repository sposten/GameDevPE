class_name CrabBrain
extends RefCounted
## A four-state machine. It decides; the Crab node moves and draws.

enum State { PATROL, REST, WARN, CHARGE }

const PATROL_SPEED := 55.0
const CHARGE_SPEED := 190.0
const SIGHT := 170.0

var state := State.PATROL
var direction := 1.0
var time_in_state := 0.0


func enter(next: State) -> void:
	state = next
	time_in_state = 0.0


## `player_offset` is player minus crab. Returns the x speed for this tick.
func tick(delta: float, player_offset: Vector2, at_edge: bool) -> float:
	time_in_state += delta
	var sees := absf(player_offset.x) < SIGHT and absf(player_offset.y) < 40.0
	match state:
		State.PATROL:
			if sees:
				direction = signf(player_offset.x) if player_offset.x != 0.0 else direction
				enter(State.WARN)
			elif at_edge:
				direction = -direction
				enter(State.REST)
			else:
				return direction * PATROL_SPEED
		State.REST:
			if time_in_state >= 0.5:
				enter(State.PATROL)
				return direction * PATROL_SPEED
		State.WARN:  # claws up: the player's chance to react
			if time_in_state >= 0.45:
				enter(State.CHARGE)
		State.CHARGE:
			if at_edge or time_in_state >= 0.8:
				direction = -direction
				enter(State.REST)
			else:
				return direction * CHARGE_SPEED
	return 0.0
