class_name Utils extends Node

## Defines a set of static utility functions for
## use in other places.

## A framerate-dependent (safe) lerp that uses Halflife
## & Delta instead of a T value. Great for easing.
## As per Freya Holmer; https://youtu.be/LSNQuFEDOyQ?t=2921
func hl_lerp(from: Variant, to: Variant, halflife:float, delta:float) -> Variant:
	
	# Turn the halflife and delta into a T value.
	var _t := 1.0 - pow(2.0, -delta / halflife)
	
	# Lerp between the values with the newly-made T.
	return lerp(from, to, _t) 

## A wrapper for an input that manages its own buffering, both ways.
class BufferedInput extends RefCounted:
	
	## References for acting upon all the existing BufferedInputs.
	
	# All currently-existing instances.
	static var _inputs :Array[BufferedInput]
	# Getter for the above.
	static func get_inputs() -> Array[BufferedInput]:
		return _inputs
	# Process all the BufferedInputs at once.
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
	func _init(input:StringName, condition:Callable, incoming_buffer := 0.1, outgoing_buffer := 0.1) -> void:
		
		# Pass all the variables out.
		
		_input = input
		
		_incoming_buffer = incoming_buffer
		_outgoing_buffer = outgoing_buffer
		
		_outgoing_condition = condition
		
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
		
		## Check if either timer needs to restart.
		
		# The incoming timer restarts on input.
		if Input.is_action_just_pressed(_input):
			restart_incoming()
		# The outgoing timer restarts on the condition.
		if _outgoing_condition.call():
			restart_outgoing()
		
		# Reset the pressed state.
		_pressed = false
		
		## Update the _pressed state.
		if _is_pressed():
			
			_pressed = true
			
			# Reset both timers.
			_incoming_timer = 0
			_outgoing_timer = 0
		
		## Tick down both timers towards zero.
		_incoming_timer = move_toward(_incoming_timer, 0.0, delta)
		_outgoing_timer = move_toward(_outgoing_timer, 0.0, delta)
	
	## If both timers are over zero, this input is pressed this frame.
	func _is_pressed() -> bool:
		return _incoming_timer > 0.0 and _outgoing_timer > 0.0

## A subclass of [BufferedInput] that replaces the outgoing buffer with a cooldown.
class CooldownInput extends BufferedInput:
	
	func _init(input:StringName, incoming_buffer := 0.1, cooldown := 0.1) -> void:
		## The cooldown restarts when the input is pressed.
		super(input, just_pressed, incoming_buffer, cooldown)
	
	## If the incoming buffer is still going and the cooldown is 0, this input is pressed this frame.
	func _is_pressed() -> bool:
		return _incoming_timer > 0.0 and _outgoing_timer == 0.0
	
	## Whether the cooldown has ended.
	func cooldown_over() -> bool:
		return _outgoing_timer == 0.0

func _process(delta: float) -> void:
	
	## Process all the inputs.
	BufferedInput.process_all(delta)
