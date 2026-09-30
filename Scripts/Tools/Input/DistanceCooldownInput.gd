class_name DistanceInput extends CooldownInput
## A subclass of [CooldownInput] that ticks down its cooldown
## based on *distance travelled* instead of time.

func tick_down(delta :float) -> void:
	_incoming_timer = move_toward(_incoming_timer, 0.0, delta)
	_outgoing_timer = move_toward(_outgoing_timer, 0.0, GameState.distance_delta)
