class_name Player extends CharacterBody2D
## The main player controller. Implements 
## whatever the current PlayerState is.

@onready var anim_player :AnimatedSprite2D = $AnimatedSprite2D
@onready var action_bar :ActionBar = $ActionBar
@onready var gadget_break_sfx :AudioStreamPlayer2D = $GadgetBreak

## -- State Management -- ##
#region

# The state the player's in by default.
@export var default_state :PlayerState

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
	return default_state

func _enter_tree() -> void:
	# Make this the game-wide player.
	GameState.player = self

func _ready() -> void:
	
	# Clear out the states list.
	_states.clear()
	
	## Find and register all the states.
	for state :PlayerState in find_children("", "PlayerState"):
		_states.append(state)
	
	## Register the Gadgets with their states..
	for gadget in GameState.get_gadgets():
		
		if gadget == null: continue
		
		for state in _states:
			# Try to register this gadget to this state.
			gadget.register_state(state)
	
	## Start at a fairly high speed so it seems like you were alr moving.
	velocity.x = 3000.
	
#endregion

## -- Damage & Invincibility -- ##

# How much longer the player is invincible for.
var _invincibility_timer := 0.0

func set_invincibility(amount :float):
	_invincibility_timer = max(_invincibility_timer, amount)

## Take damage (passed onto the current state).
func hit(by :Node) -> bool:
	if _invincibility_timer <= 0:
		if _current_state.on_hit(by):
			set_invincibility(1.5)
			return true
	return false

## -- Updating State -- ##
#region

# General Processing
func _physics_process(delta: float) -> void:
	
	_update_semisolid_collision()
	
	# Process all the states.
	for _state in _states:
		
		if not _state: continue
		# INFO: We don't filter for the current state, so states can run
		# processing even when inactive, if needed.
		
		_state._player_physics_process(delta)
	
	# Update the invincibility timer.
	_invincibility_timer = move_toward(_invincibility_timer, 0.0, delta)
	modulate.a = 1.0 if _invincibility_timer <= 0 else 0.7
	
	
	
	# Update the animation if not running a oneshot.
	var current_anim_loop_mode := anim_player.sprite_frames.get_animation_loop_mode(anim_player.animation)
	if _current_state and current_anim_loop_mode != SpriteFrames.LoopMode.LOOP_NONE:
		anim_player.play(_current_state.get_default_animation())
	
	# Process the physics frame.
	move_and_slide() 

# SemiSolid Passthrough
func _update_semisolid_collision() -> void:
	
	## Do a bunch of overcomplicated bitwise
	## operations to make the current state
	## decide whether the player collides w/
	## semisolids.
	
	# A full int of 1s.
	var layer := (1 << 32) - 1
	
	# If the state says we pass through, disable
	# the bit for the semisolid layer.
	if _current_state and _current_state.can_pass_semisolids():
		layer ^= 0b1000
	
	# Turn on the semi solid layer.
	collision_mask = collision_mask | (0b1000)
	
	# AND with the layer, setting the bit to its correct value.
	collision_mask = collision_mask & layer

#endregion

## -- Helper Functions -- ##
#region

## Activate one of the gadgets this player has equipped.
func activate_gadget(gadget :Gadget) -> void:
	
	if not gadget: return
	
	## Make sure the gadget isn't on cooldown.
	if gadget.remaining_cooldown() > 0: return
	
	## Make sure the player's alive.
	if is_instance_of(_current_state, DeadPlayerState): return
	
	## Make sure the player has enough energy.
	if gadget.get_energy_cost() > GameState.energy_remaining: return
	
	## Make sure we're not *already* mid gadget.
	if _current_state.gadget_data != null: return
	
	GameState.change_energy(-gadget.get_energy_cost())
	
	transition(gadget)

## Transition from this state to some other state. Takes in a
## GDScript Class (like PlatformingPlayerState) or a state object.
## Extra arguments are passed to [member to]'s [method PlayerState.on_enter]
func transition(to:Variant, ...args:Array) -> void:
	
	## Make sure [member to] is a PlayerState object.
	
	if to == null: return
	
	# No becoming undead.
	if _current_state is DeadPlayerState:
		return
	
	# Turn a class type into a PlayerState.
	if to is GDScript:
		to = find_state(to)
	
	# Turn a Gadget into a PlayerState.
	if to is Gadget:
		to = to.state
	
	# If coming from a temp state, there are conditions to meet for
	# moving to another state. Has to meet any of these;
	# - Is a gadget breaking?
	# - Is a gadget starting?
	# - Is the player dying?
	var temp_should_catch = not args.has("GadgetBreak") and not to is DeadPlayerState and not to.gadget_data != null
	if _current_state is TemporaryPlayerState and temp_should_catch:
		to = _current_state.get_return()
	
	if not is_instance_of(to, PlayerState): return # Not a PlayerState...
	
	## Do the actual transition.
	
	var _from := _current_state
	
	# Exit the current state.
	if _current_state:
		_current_state.on_exit.callv([_from, to] + args)
		
		if _current_state.gadget_data:
			_current_state.gadget_data.on_exit.callv([_from, to] + args)
			_current_state.exited.emit()
		
		if _current_state.get_exit_animation() != "":
			anim_player.play(_current_state.get_exit_animation())
			
	
	# Change the state.
	_current_state = to
	
	# Enter the new state.
	if _current_state:
		
		_current_state.on_enter.callv([_from, to] + args)
		
		if _current_state.gadget_data:
			_current_state.gadget_data.on_enter.callv([_from, to] + args)
			_current_state.entered.emit()
		
		if _current_state.get_enter_animation() != "":
			anim_player.play(_current_state.get_enter_animation())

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

## Turns an integer into a string of it in binary (2 -> 10, etc)
func binary(integer :int) -> String:
	
	var index  := 1
	var string := ""
	
	for i in 32:
		
		if integer & index:
			string = "1" + string
		else:
			string = "0" + string
		
		index *= 2
	
	return string


#endregion
