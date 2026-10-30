extends Node
## Stores global data about the player's progression and the game state.

## -- Runs -- ##
#region

signal run_ended # Emitted when a run ends.
signal run_began # Emitted when a run begins.

const WORLD_PATH := "res://Scenes/World/World.tscn"

# NOTE: TEMP STUFF
func _ready() -> void:
	# Temporary debug for starting a run off-rip.
	start_run()
	
	# Temp for gadgets.
	equip_gadget(preload("res://Scripts/PlayerState/States/Gadgets/TestGadget.gd").new())

## Start a new run.
func start_run() -> void:
	
	print("Checking")
	
	if in_run: return
	if TransitionManager.is_transitioning(): return
	
	print("Starting")
	
	await TransitionManager.transition()
	
	if get_tree().current_scene.scene_file_path == WORLD_PATH:
		get_tree().reload_current_scene()
	else:
		get_tree().change_scene_to_file(WORLD_PATH)
	
	run_began.emit()
	
	# Don't reset some things until the scene changes,
	# otherwise the existing player will interfere.
	await get_tree().scene_changed
	
	# Reset the player's energy.
	energy_remaining = MAX_ENERGY
	
	# Mark the game as running.
	in_run = true
	
	# Reset the distance travelled.
	distance_traveled = 0.0

## Ends a run.
func end_run() -> void:
	
	# Can't end a run if there isn't one.
	if not in_run: return
	in_run = false
	
	player.transition(DeadPlayerState)
	
	run_ended.emit()

# Whether the player is currently in a run.
var in_run :bool 

# The current player.
var player :Player

# - Distance - #

var distance_traveled :float: # How far the player has gone.
	set(to):
		# Update the distance delta.
		distance_delta = to - distance_traveled
		
		# Set the variable to what it should be.
		distance_traveled = to
var distance_delta :float # How much the distance has changed since last update.

## Update the distance the player has travelled in this run.
func _update_distance_travelled() -> void:
	if not player: return
	if not in_run: return
	
	# Distance travelled is just the furthest the player's gone.
	distance_traveled = max(player.global_position.x, distance_traveled)

# - Energy - #

var energy_remaining :float = 0.0   # How much energy the player has left.
const MAX_ENERGY     :float = 20.0 # How much energy the player can have, total.

func change_energy(amount :float) -> void:
	energy_remaining = clampf(energy_remaining + amount, 0.0, MAX_ENERGY)
	
	# If energy just hit zero, end the run.
	if energy_remaining == 0.0:
		end_run()

## Depletes the remaining energy by a set amount.
func _deplete_energy(delta :float) -> void:
	change_energy(-delta)

func _process(delta: float) -> void:
	
	# If we're in a run, do all the necessary maintenence.
	if in_run:
		_deplete_energy(delta)
		_update_distance_travelled()

#endregion

## -- Gadgets -- ## 
#region

## The maximum number of gadgets the player can equip.
const GADGET_EQUIP_LIMIT := 3

## All the gadgets the player has unlocked thus far.
var unlocked_gadgets :Array[Gadget]

## The gadgets the player currently has equipped.
var _equipped_gadgets :Array[Gadget]:
	get = get_equipped_gadgets

## Get the currently equipped gadgets.
func get_equipped_gadgets() -> Array[Gadget]:
	
	# Make sure the array size is correct.
	while _equipped_gadgets.size() < GADGET_EQUIP_LIMIT:
		_equipped_gadgets.append(null)
	
	return _equipped_gadgets

## Equip a new gadget, if possible. Returns
## if the equip was successful.
func equip_gadget(gadget :Gadget, slot :int = -1) -> bool:
	
	print("Equipping ", gadget)
	
	# No slot given, so we're gonna try
	# to use the first open slot.
	if slot == -1:
		
		for idx in GADGET_EQUIP_LIMIT:
			
			# Found an empty slot!
			if _equipped_gadgets[idx] == null:
				_equipped_gadgets[idx] = gadget
				return true
	
	# Slot given, so try to equip there.
	else:
		# If it's empty, sucess!
		if _equipped_gadgets[slot] == null:
			_equipped_gadgets[slot] = gadget
			return true
		
	
	# Couldn't find a place to put it. Fail.
	return true

## Unequip a currently equipped gadget. Returns whether
## the gadget was successfully unequipped.
func unequip_gadget(gadget :Gadget) -> bool:
	
	# Not equipped, can't unequip.
	if not _equipped_gadgets.has(gadget):
		return false
	
	# Replace the provided gadget with 
	# null in the array.
	
	var index := _equipped_gadgets.find(gadget)
	
	_equipped_gadgets[index] = null
	
	return true

#endregion
