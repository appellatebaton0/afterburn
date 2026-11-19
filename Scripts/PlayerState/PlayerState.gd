@abstract class_name PlayerState extends Node
## Defines and implements a state the player can be in.

 ## The player this is a state for.
var _player :Player:
	get():
		return GameState.player

## ANIMATION DEFINITION

# The default animation whilest in this state.
func get_default_animation() -> String:
	return "Idle"

# The oneshot animation played when entering this state.
func get_enter_animation() -> String:
	return ""

# The oneshot animation played when exiting this state.
# The incoming state's get_enter_state will override this if it exists.
func get_exit_animation() -> String:
	return ""

## TRANSITION DETECTION

# Ran when transitioning to this state, with optional arguments.
func on_enter(..._args:Array) -> void: pass 
# Ran when transitioning from this state.
func on_exit() -> void: pass

## PROCESSING

# Ran by the player during its physics_process,
# but before move_and_slide. Good for deciding velocity.
func _player_physics_process(_delta:float): pass

## MISC

# Overridable function that defines when a player can
# pass through semisolids during this state.
func can_pass_semisolids() -> bool:
	return Input.is_action_pressed("Down")

## -- HELPER FUNCTIONS -- ##

# Whether this state is the current one.
func is_current() -> bool:
	if not _player: return false
	return _player.get_current_state() == self

# Pushes out a transition request to the player.
# Purely for more simple state code.
func _transition(to:Variant, ...args:Array) -> void:
	# Call the function of the same name on the player, with the same args.
	_player.transition.callv([to] + args) # Callv supports trailing args.

# Pulls in the state finder from the player.
# Also for simpler state code.
func find_state(type:GDScript) -> PlayerState:
	print(GameState.player)
	return _player.find_state(type)
