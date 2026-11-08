class_name Player extends CharacterBody2D
## The main player controller. Implements 
## whatever the current PlayerState is.

## -- State Management -- ##

# The state the player's in by default.
@export var _default_state :PlayerState

# The player's current state.
var _current_state :PlayerState:
	get = get_current_state

# All the states this player's responsible for.
var _states :Array[PlayerState]

# The local copies of the states for each equipped gadget.
var _local_gadgets :Array[Gadget]

# When getting, if there's no given current 
# state, use the default state instead.
func get_current_state() -> PlayerState:
	if _current_state:
		return _current_state
	return _default_state

func _ready() -> void:
	
	# Make this the game-wide player.
	GameState.player = self
	
	# Clear out the states list.
	_states.clear()
	
	## Add the equipped gadgets.
	for gadget in GameState.get_equipped_gadgets():
		
		if not gadget: 
			_local_gadgets.append(null)
			continue # Empty slot.
		
		var copy := gadget.duplicate() as Gadget
		
		_local_gadgets.append(copy)
		
		add_child(copy)
		
		_states.append(copy) # Add the copy to the list.
	
	## Find and register all the other states.
	for state :PlayerState in find_children("", "PlayerState"):
		_states.append(state)

func _physics_process(delta: float) -> void:
	
	#print("Processing")
	
	# Process all the states.
	for _state in _states:
		
		#print("\t", _state.get_script().get_global_name())
		
		# INFO: We don't filter for the current state, so states can run
		# processing even when inactive, if needed.
		
		_state._player_physics_process(delta)
	
	# Process the physics frame.
	move_and_slide() 

func _input(event: InputEvent) -> void:
	
	## Toggle collision w/ the semisolids when pressing down.
	if event.is_action_pressed("Down") or event.is_action_released("Down"):
		collision_mask ^= 0b1000 # XOR with the layer.
	
	## Try transitioning to gadgets
	for idx in GameState.GADGET_EQUIP_LIMIT:
		if event.is_action_pressed("Gadget" + str(idx + 1)):
			transition(_local_gadgets[idx])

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

## Find a state by type (ex, PlatformingPlayerState) or direct comparison.
func find_state(type :Variant) -> PlayerState:
	
	# Make sure there are states to draw from.
	if _states.is_empty():
		_states.assign(find_children("", "PlayerState"))
	
	
	# Look in the _states.
	for _state in _states:
		
		if type is GDScript:
			if is_instance_of(_state, type):
				return _state # Found one! Return it.
		
		# Found the state directly asked for.
		# return it.
		if _state == type:
			return _state
		
	# Didn't find any of this type...
	return null
