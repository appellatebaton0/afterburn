class_name BufferedInput extends RefCounted
## A wrapper for an input that manages its own buffering, both ways.

## References for acting upon all the existing BufferedInputs.

static var disabled :Array

## Set the disable state of a given input.
static func set_disable(input_name :String, value :bool) -> void:
	if not value and disabled.has(input_name):
		disabled.erase(input_name)
	elif value and not disabled.has(input_name):
		disabled.append(input_name)

## Get the disable state of a given input.
static func is_disabled(input_name :String) -> bool:
	return disabled.has(input_name)

## Get whether an input was pressed (or just pressed), checking for disables.
static func is_pressed(input_name :String, just := false) -> bool:
	
	if is_disabled(input_name): return false
	
	return Input.call("is_action_just_pressed" if just else "is_action_pressed", input_name)

# All currently-existing instances.
static var _inputs :Array[BufferedInput]
# Getter for the above.
static func get_inputs() -> Array[BufferedInput]:
	return _inputs
# Process all the BufferedInputs at once. This is called by the Utilities Global.
static func process_all(delta) -> void:
	
	for input in _inputs:
		# Don't try on invalid references.
		if not is_instance_valid(input): continue
		
		# Process this input.
		input.process(delta)

## Variable Definition.

# The name of the input in the [InputMap].
var _input :StringName
var _incoming_buffer :float # The buffer going into the input. Like jump_buffering.
var _outgoing_buffer :float # The buffer going out of the input. Like coyote time.

# Store the current buffer values here.
var _incoming_timer := 0.0
var _outgoing_timer := 0.0

# Whether to use just_pressed or pressed.
var _use_just :bool

## Reset the incoming buffer timer.
func restart_incoming() -> void:
	_incoming_timer = _incoming_buffer
## Reset the outgoing buffer timer.
func restart_outgoing() -> void:
	_outgoing_timer = _outgoing_buffer


# Whether this input was pressed this frame.
var _pressed :bool

## Getter for [member _pressed]
func just_pressed() -> bool:
	return _pressed

var _outgoing_condition :Callable # The condition used for the outgoing buffer.

## Make a BufferedInput.
func _init(input:StringName, condition:Callable, incoming_buffer := 0.1, outgoing_buffer := 0.1, use_just := true) -> void:
	
	# Pass all the variables out.
	
	_input = input
	
	_incoming_buffer = incoming_buffer
	_outgoing_buffer = outgoing_buffer
	
	_outgoing_condition = condition
	
	_use_just = use_just
	
	# Add to the static array.
	_inputs.append(self)
	unreference() # Don't count being in the array as a reference.

## Catch the deletion notification to remove
## this instance from the static array.
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		_inputs.erase(self)

# The processing for this input. Ran in Utilities.
func process(delta:float) -> void:
	
	# Reset the pressed state.
	_pressed = false
	
	## Update the _pressed state.
	if _is_pressed():
		
		_pressed = true
		
		# Reset both timers.
		_incoming_timer = 0
		_outgoing_timer = 0
	
	## Check if either timer needs to restart.
	
	# The incoming timer restarts on input.
	if is_pressed(_input, _use_just):
		restart_incoming()
	# The outgoing timer restarts on the condition.
	if _outgoing_condition.call():
		restart_outgoing()
	
	tick_down(delta)

## Tick down both timers towards zero.
func tick_down(delta :float) -> void:
	_incoming_timer = move_toward(_incoming_timer, 0.0, delta)
	_outgoing_timer = move_toward(_outgoing_timer, 0.0, delta)

## If both timers are over zero, this input is pressed this frame.
func _is_pressed() -> bool:
	
	return _incoming_timer > 0.0 and _outgoing_timer > 0.0
