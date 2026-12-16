@abstract class_name TemporaryPlayerState extends PlayerState
## A state that's transitioned to temporarily, and returns to the original
## after some period of time. *Separate* from Gadgets, this is for
## Dashing and Sliding.

#region -- SETTINGS -- ##

@export_group("Time")
@export var _time :float ## How long the state lasts.
@export var _cooldown :float ## How long the player has to wait before they can transition here again.

#endregion

## The state to return to at the end of the state. Has to be a PlatformingPlayerState.
var _return_state :PlatformingPlayerState:
	get():
		if not _return_state:
			return find_state(PlatformingPlayerState)
		return _return_state

func get_return() -> PlatformingPlayerState:
	return _return_state

## The input wrapper for the input.
@onready var _input :CooldownInput = CooldownInput.new(get_input_name(), 0.1, _cooldown + _time)

## The name of the input used for the cooldown; overridable.
@abstract func get_input_name() -> String

# Push out the just_pressed function for other
# classes' transitioning.
func just_pressed() -> bool:
	return _input.just_pressed()

## Figure out the state to return to.
func on_enter(...args:Array) -> void:
	
	# Takes in the state to return to as an argument. Done as a queue so
	# arrays get parsed correctly (since super.callv doesn't work, 
	# subclasses will pass up args in an array)
	var queue := args
	while queue.size() > 0:
		var item = queue.pop_front()
		if item is PlatformingPlayerState:
			_return_state = item
		elif item is Array:
			queue.append_array(item)
	
	_player.action_bar.activate(_time)

func _player_physics_process(delta:float):
	
	_input.process(delta)
	
	if not is_current(): return
	
	if _return_state:
		_return_state.manage_sfx(delta)
		_return_state.while_temporary(delta)
	
	# If the distance's been travelled, transition back.
	if should_stop():
		_transition(_return_state)

func can_pass_semisolids() -> bool:
	return BufferedInput.is_pressed("Down")

func should_stop() -> bool:
	return _input.cooldown_remaining() <= _cooldown

func reset_cooldown() -> void:
	_input.reset_cooldown()

## Delegate hits to the return state.
func on_hit(by :Node) -> bool:
	return _return_state.on_hit(by)
