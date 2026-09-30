class_name Player extends CharacterBody2D
## The main player controller. Implements 
## whatever the current PlayerState is.

## Semi-singleton for the player, allowing access from anywhere.
static var _instance :Player
static func get_instance() -> Player:
	return _instance
func _init() -> void:
	# If there's no stored instance or it's invalid when this node's created,
	# make this the global player instance.
	if not is_instance_valid(_instance):
		_instance = self

## -- State Management -- ##

# The state the player's in by default.
@export var _default_state :PlayerState

# The player's current state.
var _current_state :PlayerState:
	get = get_current_state

# All the states this player's responsible for.
var _states :Array[PlayerState]

# When getting, if there's no given current 
# state, use the default state instead.
func get_current_state() -> PlayerState:
	if _current_state:
		return _current_state
	return _default_state

func _ready() -> void:
	
	## Find and register all the states.
	if _states.is_empty():
		_states.assign(find_children("", "PlayerState"))

func _physics_process(delta: float) -> void:
	
	# Process all the states.
	for _state in _states:
		
		# INFO: We don't filter for the current state, so states can run
		# processing even when inactive, if needed.
		
		_state._player_physics_process(delta)
	
	# Process the physics frame.
	move_and_slide() 
	
	## Update the global store of the distance travelled.
	GameState.update_distance_travelled()


## -- HELPER FUNCTIONS -- ##

## Transition from this state to some other state. Takes in a
## GDScript Class (like PlatformingPlayerState) or a state object.
## Extra arguments are passed to [member to]'s [method PlayerState.on_enter]
func transition(to:Variant, ...args:Array) -> void:
	
	## Make sure [member to] is a PlayerState object.
	
	# Turn a class type into a PlayerState.
	if to is GDScript:
		to = find_state(to)
	
	if not is_instance_of(to, PlayerState): return # Not a PlayerState...
	
	## Do the actual transition.
	
	# Exit the current state.
	if _current_state:
		_current_state.on_exit()
	
	# Change the state.
	_current_state = to
	
	# Enter the new state.
	if _current_state:
		_current_state.on_enter.callv(args)

## Find a state by type (ex, PlatformingPlayerState).
func find_state(type:GDScript) -> PlayerState:
	
	# Make sure there are states to draw from.
	if _states.is_empty():
		_states.assign(find_children("", "PlayerState"))
	
	# Look in the _states.
	for _state in _states:
		if is_instance_of(_state, type):
			return _state # Found one! Return it.
	
	# Didn't find any of this type...
	return null
