@abstract class_name PlayerState extends Node
## Defines and implements a state the player can be in.

@onready var _player :Player = find_player() ## The player this is a state for.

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

## Whether this state is the current one.
func is_current() -> bool:
	return _player.get_current_state() == self

## Pushes out a transition request to the player.
## Purely for more simple state code.
func _transition(to:Variant, ...args:Array) -> void:
	# Call the function of the same name on the player, with the same args.
	_player.transition.callv([to] + args) # Callv supports trailing args.

## Pulls in the state finder from the player.
## Also for simpler state code.
func find_state(type:GDScript) -> PlayerState:
	return _player.find_state(type)

## Find the player this state belongs to, by looking recursively up the tree.
func find_player(with:Node = self, depth := 5) -> Player:
	
	if with == null: return null # This isn't a valid node, return null.
	if depth <= 0:   return null # Too far up the SceneTree, return null
	
	## Found one! Return it.
	if is_instance_of(with, Player): return with
	
	# Failed, try again with the current node's parent.
	return find_player(with.get_parent(), depth - 1)
