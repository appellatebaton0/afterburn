@abstract class_name PlayerState extends Node
## Defines and implements a state the player can be in.

var _player :Player ## The player this is a state for.


## TRANSITION DETECTION

# Ran when transitioning to this state, with optional arguments.
func on_enter(..._args:Array) -> void: pass 
# Ran when transitioning from this state.
func on_exit() -> void: pass

## PROCESSING

# Ran by the player during its physics_process,
# but before move_and_slide. Good for deciding velocity.
func _player_physics_process(_delta:float): pass


## -- HELPER FUNCTIONS -- ##

## Whether this state is the current one.
func is_current() -> bool:
	return _player.get_current_state() == self

## Pushes out a transition request to the player.
## Purely for more simple state code.
func _transition(to:PlayerState, ...args:Array) -> void:
	# Call the function of the same name on the player, with the same args.
	_player.transition.callv([to] + args) # Callv supports trailing args.
