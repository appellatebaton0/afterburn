@abstract
class_name Gadget extends PlayerState
## The abstract class for gadgets, which are functionally
## just [PlayerState]

const ENERGY_STEPS :Array[float] = [0.,0.,0.]#[1., 3., 6.]

## Get the texture icon for this gadget.
@abstract func get_texture() -> Texture2D

## Get the name of this gadget.
@abstract func get_gadget_name() -> String

## Get the description for this gadget.
@abstract func get_gadget_desc() -> String

## Get how many materials it costs to craft this gadget.
@abstract func get_material_cost() -> int

## Get what step of energy it costs to use this gadget. See ENERGY_STEPS.
@abstract func get_energy_step() -> int

## Get the cooldown for this gadget.
@abstract func get_cooldown() -> float

## Get the duration of this gadget.
@abstract func get_duration() -> float

## The timer used for the duration and cooldown.
var _timer := 0.0

func _process(delta: float) -> void:
	# Tick down the timer.
	_timer = move_toward(_timer, 0.0, delta)
	
	# Ending the gadget.
	if _timer <= 0.0 and is_current():
		if can_end(): _transition(PlatformingPlayerState)

## Reset the cooldown when the gadget ends.
func on_exit() -> void:
	_timer = get_cooldown()

## Start the duration when the gadget starts.
func on_enter(..._args:Array) -> void:
	_timer = get_duration()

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
