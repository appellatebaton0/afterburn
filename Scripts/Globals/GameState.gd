
extends Node
## Stores global data about the player's progression and the game state.

## -- Runs -- ##
#region

signal run_ended # Emitted when a run ends.
signal run_began # Emitted when a run begins.

const WORLD_PATH := "res://Scenes/World/World.tscn"

## Alias for the loaded World, if there is one.
var world :World

## The bag of RegionData to load new regions from. Put here so it 
## loads once w/ the game, since the textures are hefty.
var region_bag :Bag

func _ready() -> void:
	region_bag = Bag.new()
	region_bag.store_from_array(World.load_region_set(), 1)
	
	## Register this with the save system.
	SaveSystem.register_listener("GameState", save, load_state)

## Start a new run.
func start_run(transition_type :TransitionManager.Type = TransitionManager.Type.LINE) -> void:
	
	if in_run: 
		return
	if TransitionManager.is_transitioning(): 
		return
	
	player = null
	world = null
	camera = null
	
	# Change the music.
	MusicDriver.transition(0)
	
	await TransitionManager.transition(transition_type)
	
	if get_tree().current_scene.scene_file_path == WORLD_PATH:
		get_tree().reload_current_scene()
	else:
		get_tree().change_scene_to_file(WORLD_PATH)
	
	run_began.emit()
	
	# Don't reset some things until the scene changes,
	# otherwise the existing player will interfere.
	await get_tree().scene_changed
	
	world = get_tree().current_scene
	
	if transition_type == TransitionManager.Type.INTRO:
		player.process_mode = Node.PROCESS_MODE_DISABLED
		await TransitionManager.transition_finished
		player.process_mode = Node.PROCESS_MODE_INHERIT
	
	# Mark the game as running.
	in_run = true
	
	# Reset the player's energy.
	energy_remaining = MAX_ENERGY
	
	# Reset the distance travelled.
	distance_traveled = 0.0
	
	# Reset the materials gathered.
	materials_this_run = 0


## Ends a run.
func end_run() -> void:
	
	# Can't end a run if there isn't one.
	if not in_run: return
	in_run = false
	
	player.transition(DeadPlayerState)
	
	## Update the distance highscore.
	distance_highscore = maxf(distance_highscore, distance_traveled)
	
	## Reset all the gadgets' cooldowns.
	for gadget in get_gadgets():
		gadget.reset_cooldown()
	
	run_ended.emit()
	
	# Change the music.
	MusicDriver.transition(1)

# Whether the player is currently in a run.
var in_run :bool 

# The current player.
var player :Player

# The current camera.
var camera :Camera

# - Distance - #

var distance_traveled :float: # How far the player has gone.
	set(to):
		# Update the distance delta.
		distance_delta = to - distance_traveled
		
		# Set the variable to what it should be.
		distance_traveled = to
var distance_delta :float # How much the distance has changed since last update.

var distance_highscore :float # The farthest the player has gone.

## Update the distance the player has travelled in this run.
func _update_distance_travelled() -> void:
	if not player: return
	if not in_run: return
	
	# Distance travelled is just the furthest the player's gone.
	distance_traveled = max(player.global_position.x, distance_traveled)

# - Energy - #

var energy_remaining :float = 0.0   # How much energy the player has left.
const MAX_ENERGY     :float = 13.0 # How much energy the player can have, total.

func change_energy(amount :float) -> void:
	
	## Can only change energy whilest in a run 
	## (no gaining energy once the player's already dead).
	if not in_run: return
	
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

# - Materials 

signal materials_changed(to :int)

## How many materials the player has.
var materials := 0:
	set(to):
		materials = to
		materials_changed.emit(to)

## How many materials the player's gathered this run.
var materials_this_run := 0

## Add some amount to the material count.
func gain_materials(count :int):
	materials += count
	materials_this_run += count

## Remove some amount from the material count if that 
## amount exists, returning if it succeeds or not.
func lose_materials(count :int) -> bool:
	
	if materials >= count:
		materials -= count
		return true
	
	return false

# - Gadgets

 ## Something changed; a gadget was unlocked, equipped, unequipped.
signal gadgets_changed

## The path to all the gadget scripts.
const GADGET_PATH := "res://Assets/Resources/Gadgets/"

## The maximum number of gadgets the player can equip.
const GADGET_EQUIP_LIMIT := 3

## All the possible gadgets.
@onready var _gadgets := create_gadgets()

## The gadgets the player currently has equipped.
var _equipped_gadgets :Array[Gadget]:
	get = get_equipped_gadgets

## Get the currently equipped gadgets.
func get_equipped_gadgets() -> Array[Gadget]:
	
	# Make sure the array size is correct.
	while _equipped_gadgets.size() < GADGET_EQUIP_LIMIT:
		_equipped_gadgets.append(null)
	
	return _equipped_gadgets

## Get the number of filled slots in the equipped gadgets.
func get_full_gadget_slots() -> int:
	var count := 0
	
	for gadget in _equipped_gadgets:
		if gadget != null: count += 1
	
	return count

## Returns if a gadget is equipped.
func is_gadget_equipped(gadget :Gadget) -> bool:
	if gadget == null: return false
	return _equipped_gadgets.has(gadget)

## Returns if a gadget can be equipped.
func can_equip_gadget(gadget :Gadget) -> bool:
	
	## Already equipped, so no.
	if is_gadget_equipped(gadget): return false
	
	## All the slots are filled, so no.
	if find_empty_gadget_slot() == -1: return false
	
	## Otherwise, we're all good.
	return true

## Equip a new gadget, if possible. Returns
## if the equip was successful.
func equip_gadget(gadget :Gadget, slot :int = -1) -> bool:
	
	## Gadget's alr equipped; fail.
	if is_gadget_equipped(gadget): 
		return false
	
	slot = find_empty_gadget_slot(slot)
	
	## Couldn't equip; no slots or the given is full.
	if slot == -1: 
		return false
	
	# Equip the gadget!
	_equipped_gadgets[slot] = gadget
	
	# Make sure it's unlocked.
	unlock_gadget(gadget, true)
	
	# Tell the world!
	gadgets_changed.emit()
	
	# Return a success.
	return true

## Finds an empty gadget slot, or returns if a given one is empty.
func find_empty_gadget_slot(slot :int = -1) -> int:
	
	# No slot given, so we're gonna try
	# to use the first open slot.
	if slot == -1:
		
		for idx in GADGET_EQUIP_LIMIT:
			
			# Found an empty slot!
			if _equipped_gadgets[idx] == null:
				return idx
	
	# Slot given, so try there.
	else:
		# If it's empty, sucess!
		if _equipped_gadgets[slot] == null:
			return slot
		
	
	# Couldn't find a place to put it. Fail.
	return -1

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
	
	gadgets_changed.emit()
	
	return true

## Unlock some gadget.
func unlock_gadget(gadget :Gadget, force := false) -> void:
	
	## If the instance is invalid, skip.
	if not gadget: return
	
	## If this gadget is already unlocked, skip.
	if gadget.is_unlocked(): return
	
	## Try to pay the cost (if not forcing); return if not enough materials.
	if not force and not lose_materials(gadget.material_cost): return
	
	## Unlock the given gadget.
	gadget.unlock()
	
	## Tell the world.
	gadgets_changed.emit()

func create_gadgets() -> Array[Gadget]:
	var gadgets :Array[Gadget]
	
	## Load an instance of the options from the directory.
	var dir = DirAccess.open(GADGET_PATH)
	
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			
			## Found a file in the directory;
			if !dir.current_is_dir():
				
				## Make sure it's actually a Resource.
				if not file_name.contains(".tres"):
					file_name = dir.get_next()
					continue
				
				## Load an instance of this gadget, and add it to the list.
				
				# Load the gadget.
				var gadget :Resource = load(GADGET_PATH + file_name.replace(".remap", ""))
				
				# Only add to the list if this is a Gadget.
				if gadget is Gadget: gadgets.append(gadget)
				
			file_name = dir.get_next()
	else:
		print("An error occurred when trying to access the gadget path: ", GADGET_PATH)
	
	return gadgets

## Returns all the gadgets the player can possibly obtain.
func get_gadgets() -> Array[Gadget]:
	return _gadgets

## Find an existing instance of a gadget by its script's path.
## If none, makes a new one.
func find_gadget(path :String) -> Gadget:
	
	if path == "": return null
	
	for gadget in get_gadgets():
		if gadget.resource_path == path:
			return gadget

	return load(path)

## Get all the gadgets currently unlocked.
func get_unlocked_gadgets() -> Array[Gadget]:
	var gadgets :Array[Gadget]
	
	for gadget in _gadgets:
		if gadget and gadget.is_unlocked():
			gadgets.append(gadget)
	
	return gadgets

#endregion

## -- Save State -- ##

## The save function for the game state. 
## See res://Scripts/Globals/SaveSystem.gd
func save() -> Dictionary[String, Variant]:
	
	# Store the distance and the materials.
	var dict :Dictionary[String, Variant] = {
		"distance_highscore": distance_highscore,
		"materials":          materials,
		
		# Temp storage
		"unlocked_gadgets": get_unlocked_gadgets(),
		"equipped_gadgets": _equipped_gadgets
	}
	
	# Turn the gadget lists into gadget resource paths instead of instances.
	for item in ["unlocked_gadgets", "equipped_gadgets"]:
		
		# Figure out the paths for all the gadgets in this list.
		var gadget_paths :Array[String]
		
		for gadget :Gadget in dict[item]:
			if not gadget: continue
			
			gadget_paths.append(gadget.resource_path)
		
		# Store them.
		dict[item] = gadget_paths
	
	# Return this save data.
	return dict

## The load function for the game state. 
## See res://Scripts/Globals/SaveSystem.gd
func load_state(data :Dictionary[String, Variant]) -> void:
	
	## Load each key.
	for key in data:
		
		var value = data[key]
		
		match key:
			
			## Load the basic stats by just setting 'em.
			"distance_highscore":
				distance_highscore = value
			"materials":
				materials = value
			
			## Unlock and equip the gadgets that are.
			"unlocked_gadgets":
				for path :String in value:
					unlock_gadget(find_gadget(path), true)
			"equipped_gadgets":
				for path :String in value:
					equip_gadget(find_gadget(path))
	
	gadgets_changed.emit()

## -- Other -- ##

var _freeze_timer :SceneTreeTimer
func frame_freeze(length := 0.2, repeat := 1, interval := length) -> void:
	if _freeze_timer and length > _freeze_timer.time_left:
		_freeze_timer = get_tree().create_timer(length, true, false, true)
		return
	
	for i in repeat:
		get_tree().paused = true
		_freeze_timer = get_tree().create_timer(length, true, false, true)
		await _freeze_timer.timeout
		_freeze_timer = null
		
		# Don't unpause if we're in the pause menu, otherwise
		# bad things will happen.
		if not HUD.paused():
			get_tree().paused = false
		
		if repeat > 1:
			await get_tree().create_timer(interval, true, false, true).timeout
