class_name DashingPlayerState extends PlayerState
## Allows the [Player] to dash a certain distance. While dashing,
## the [Player] is unaffected by gravity and moves faster.

#region -- SETTINGS -- ##

@export_group("Movement")
@export var _time :float ## How long the dash lasts.
@export var _speed :float ## How fast the player moves during the dash.
@export var _cooldown :float ## How long the player has to wait before they can dash again.

#endregion

@onready var _platformer :PlatformingPlayerState = find_state(PlatformingPlayerState)

## The input wrapper for the dashing input.
var _input :CooldownInput

## The name of the input used for the cooldown; overridable.
func get_input_name() -> String: return "Dash"

func _ready() -> void:
	_input = CooldownInput.new(get_input_name(), 0.1, _cooldown + _time)

# Push out the just_pressed function for other
# classes' transitioning.
func just_pressed() -> bool:
	return _input.just_pressed()

func on_enter(..._args:Array) -> void:
	_player.velocity.y = 0.0

func _player_physics_process(delta:float):
	
	$"../../Label".text = str(_input.cooldown_remaining()) + "\n" + str(_player.velocity.x)
	
	
	if not is_current(): return
	
	# If the distance's been travelled, transition back.
	if should_stop():
		_transition(_platformer)
		return # Return so the velocity isn't set after the reset.
	
	# Do the dash movement.
	_player.velocity.x = _speed
	
	# Gravity.
	if not _player.is_on_floor():
		_player.velocity.y += get_gravity() * delta
	

func get_gravity() -> float:
	return -3000.0

func should_stop() -> bool:
	return _input.cooldown_remaining() <= _cooldown

func reset_cooldown() -> void:
	_input.reset_cooldown()

## On the way back, slow back down to the platforming move speed.
#func on_exit() -> void:
	#_player.velocity = Vector2(_platformer.move_speed, 0.0)
