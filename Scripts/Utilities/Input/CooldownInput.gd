class_name CooldownInput extends BufferedInput
## A subclass of [BufferedInput] that replaces the outgoing buffer with a cooldown.

func _init(input:StringName, incoming_buffer := 0.1, cooldown := 0.1, use_just := true) -> void:
	## The cooldown restarts when the input is pressed.
	super(input, just_pressed, incoming_buffer, cooldown, use_just)

## If the incoming buffer is still going and the cooldown is 0, this input is pressed this frame.
func _is_pressed() -> bool:
	return _incoming_timer > 0.0 and _outgoing_timer == 0.0

## Whether the cooldown has ended.
func cooldown_over() -> bool:
	return _outgoing_timer == 0.0

## How long the cooldown has left.
func cooldown_remaining() -> float:
	return _outgoing_timer

func reset_cooldown() -> void:
	_outgoing_timer = 0.0
