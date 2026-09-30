class_name DashingPlayerState extends PlayerState
## Allows the [Player] to dash a certain distance. While dashing,
## the [Player] is unaffected by gravity and moves a little faster.

#region -- SETTINGS -- ##

@export var dash_time :float ## How long the dash lasts.
@export var dash_distance :float ## How far the dash goes.
@export var dash_cooldown :float ## How far the player has to travel before they can dash again.

#endregion

@onready var _platformer :PlatformingPlayerState = find_state(PlatformingPlayerState)

## The input wrapper for the dashing input.
@onready var _input := DistanceInput.new("Dash", 0.1, dash_cooldown + dash_distance)

# Push out the just_pressed function for other
# classes' transitioning.
func just_pressed() -> bool:
	return _input.just_pressed()

func _player_physics_process(delta:float):
	
	if not is_current(): return
	
	# If the distance's been travelled, transition back.
	if _input.cooldown_remaining() <= dash_cooldown:
		_transition(_platformer)
		return # Return so the velocity isn't set after the reset.
	
	# Do the dash movement.
	_player.velocity = Vector2(dash_distance / dash_time, 0.0)

## On the way back, slow back down to the platforming move speed.
func on_exit() -> void:
	_player.velocity = Vector2(_platformer.get_move_speed(), 0.0)
