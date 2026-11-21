@abstract
class_name Gadget extends PlayerState
## The abstract class for gadgets, which are functionally
## just [PlayerState]

const ENERGY_STEPS :Array[float] = [0.,0.,0.]#[1., 3., 6.]

## The state to transition to when this gadget 
## gets cancelled. Platformer by default.
@export var cancel_state :PlayerState:
	get(): # Getter does the default value, to avoid making a _ready function in an abstract.
		if cancel_state == null:
			return find_state(PlatformingPlayerState)
		return cancel_state

## The state to transition to when this gadget ends
## naturally. Platformer by default.
@export var end_state :PlayerState:
	get(): # Getter does the default value, to avoid making a _ready function in an abstract.
		if end_state == null:
			return find_state(PlatformingPlayerState)
		return end_state

## Gadgets have a bunch of necessary extra cosmetic / functionality data
## they need to define as a class. Probably not the cleanest way to do this.
@abstract func get_texture() -> Texture2D # Icon texture
@abstract func get_gadget_name() -> String
@abstract func get_gadget_desc() -> String
@abstract func get_material_cost() -> int # Crafting cost.
@abstract func get_energy_step() -> int # See ENERGY_STEPS.
@abstract func get_cooldown() -> float
@abstract func get_duration() -> float

## The timer used for the duration and cooldown.
var _timer := 0.0

func _process(delta: float) -> void:
	# Tick down the timer.
	_timer = move_toward(_timer, 0.0, delta)
	
	# Ending the gadget.
	if _timer <= 0.0 and is_current():
		if can_end(): _transition(end_state)

## Reset the cooldown when the gadget ends.
func on_exit() -> void:
	_timer = get_cooldown()

## Start the duration when the gadget starts.
func on_enter(..._args:Array) -> void:
	_timer = get_duration()

## Gadgets break early when they get hit.
func on_hit(_by :Node) -> void: cancel()

## Break out of this gadget into some given state (default Platformer).
## Common use case is for when the player gets hit.
func cancel() -> void:
	_transition(cancel_state)

## -- Helper Functions -- ##

## Returns whether the gadget can end currently.
func can_end() -> bool:
	return true

## Returns the time remaining on this gadget's cooldown
func remaining_cooldown() -> float:
	return _timer 

## Returns the amount of energy it costs to use this gadget.
func get_energy_cost() -> float:
	return ENERGY_STEPS[get_energy_step()]

func _to_string() -> String:
	return (get_script() as Script).get_global_name() + ":" + str(get_instance_id()).right(3)
