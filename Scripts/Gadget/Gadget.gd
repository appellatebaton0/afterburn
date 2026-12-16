class_name Gadget extends Resource
## Gadgets are effectively a timer tacked onto 
## PlayerStates to turn them into a powerup.

## How much energy using a gadget costs for each step.
## Not sure about this as a mechanic, so it's all 0.0 for now.
const ENERGY_STEPS :Array[float] = [0.,0.,0.]#[1., 3., 6.]

@export_group("Display")
@export_placeholder("Name") var gadget_name   :String
@export_multiline("Description") var gadget_desc :String
@export var texture :Texture2D # Icon texture

@export_group("Cost")
@export var material_cost :int = 3 # Crafting cost.
@export_range(0, 2) var energy_step   :int = 0 # See ENERGY_STEPS.

@export_group("Time")
@export var cooldown      :float
@export var duration      :float

@export_group("")
@export var state_class :GDScript

enum BREAK_TYPE {NONE, ENEMIES_ONLY, OBSTACLES_ONLY, BOTH}
var _break_types :Array[Array] = [[], [Enemy], [Obstacle], [Enemy, Obstacle]]
@export var break_type := BREAK_TYPE.BOTH

## Whether this gadget is unlocked.
var _unlocked := false

## The timer used for the duration and cooldown.
## Marks the end point of whatever duration it's 
## representing right now.
var _timer :Timer

## Whether this gadget is currently active.
func is_active() -> bool: 
	return state and state.is_current(true)

## The state this is currently tacked onto.
var state :PlayerState:
	set = register_state

## Gadget timers get made and stored under the GameState global.
func _init() -> void:
	_timer = Timer.new()
	_timer.one_shot = true
	GameState.add_child(_timer)
	_timer.timeout.connect(cancel)

## -- Addons -- ##
# Bits of code added somewhere within the PlayerState's functionality.

## Reset the cooldown when the gadget ends.
func on_exit(...args :Array) -> void:
	
	# If the exit is marked to be temporary,
	# don't go on cooldown.
	for arg in args:
		if arg is TemporaryPlayerState:
			return
	
	_timer.start(cooldown)

## Start the duration when the gadget starts.
func on_enter(...args :Array) -> void:
	
	# If the enter is marked to be temporary,
	# don't reset the duration.
	for arg in args:
		if arg is TemporaryPlayerState:
			return
	
	_timer.start(duration)

## Break out of the gadget when hit.
func on_hit(by :Node) -> bool:
	
	var _types :Array[GDScript]
	_types.assign(_break_types[break_type as int])
	
	for type in _types:
		if is_instance_of(by, type):
			cancel(true)
			return true
	
	return false

## Register some state as the one this gadget is tacked onto.
func register_state(to :PlayerState) -> bool:
	
	# Class has to match.
	if not is_state_valid(to): return false
	
	state = to
	state.gadget_data = self
	
	return true


## -- Helper Functions -- ##

## Cancel the gadget and return to the default state.
func cancel(from_hit := false) -> void:
	if not state: 
		return
	
	var player := GameState.player
	
	if not player.get_current_state() is TemporaryPlayerState and not state.is_current(): 
		return
	
	# If in a temp state, leave it first.
	if player.get_current_state() is TemporaryPlayerState:
		player.transition(state)
	
	# Break from this gadget back to the platformer.
	player.transition(player.default_state, "GadgetBreak")
	
	# Do a little extra spice if this is from getting hit.
	if from_hit:
		# Play the breaking sfx.
		player.gadget_break_sfx.play()
		
		# Hitstop for a lil bit.
		GameState.frame_freeze(0.3)

## Unlock this gadget.
func unlock() -> void:
	_unlocked = true

## Whether this gadget is unlocked.
func is_unlocked() -> bool:
	return _unlocked

## Returns whether a state is of this gadget's class.
func is_state_valid(value :PlayerState) -> bool:
	if state_class == null: return false
	return state_class.get_global_name() == value.get_script().get_global_name()

## Returns the time remaining on this gadget's cooldown, in seconds.
func remaining_cooldown() -> float:
	return _timer.time_left

## Resets the remaining cooldown to zero.
func reset_cooldown() -> void:
	_timer.stop()
	_timer.timeout.emit()

## Returns the amount of energy it costs to use this gadget.
func get_energy_cost() -> float:
	return ENERGY_STEPS[energy_step]

func _to_string() -> String:
	return (get_script() as Script).get_global_name() + ":" + str(get_instance_id()).right(3)
