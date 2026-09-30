class_name DistanceInput extends CooldownInput
## A subclass of [CooldownInput] that ticks down its cooldown
## based on *distance travelled* instead of time.


## Use an extra timer as a fallback for the distance,
## in case the player has stopped moving / is going too slow.
var _fallback_time := 1.0 # How long the timer is.
var _fallback_timer := 0.0 # How far along it is.

func tick_down(delta :float) -> void:
	_incoming_timer = move_toward(_incoming_timer, 0.0, delta)
	_outgoing_timer = move_toward(_outgoing_timer, 0.0, GameState.distance_delta)
