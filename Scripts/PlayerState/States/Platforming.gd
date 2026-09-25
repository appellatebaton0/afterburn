class_name PlatformingPlayerState extends PlayerState
## The [Player]'s default state, with the normal running & jumping.

#region ## -- SETTINGS -- ##

@export_group("Movement")
@export var move_speed :float ## How fast the player moves to the right at the start. (b in y = mx+b)
@export var move_slope :float ## How fast the player speeds up as the game continues. (m in y = mx+b)
@export var move_accel :float ## How fast the player's speed gets to what it should be, in u/s.

@export_group("Jumping & Gravity")
@export var jump_coyote_time :float ## How long the player can still jump after leaving the ground.
@export var jump_buffering   :float ## How long the jump input is remembered after it's pressed.
@export var jump_height      :float ## How high the player jumps, in units.
@export var jump_up_time     :float ## How long the player stays in the air, in seconds.
@export var jump_down_time   :float ## How long the player stays in the air, in seconds.

#endregion

## -- STATE -- ##

# The BufferedInput that manages the jump condition.
@onready var _jump_input := BufferedInput.new("Jump", _player.is_on_floor, jump_buffering, jump_coyote_time)


func _player_physics_process(delta:float):
	
	_player.velocity.x = move_toward(_player.velocity.x, get_move_speed(), move_accel * delta)
	
	## Gravity
	if not _player.is_on_floor():
		_player.velocity.y += get_gravity() * delta
	
	## Jumping. All leniencies handled by the input itself.
	if _jump_input.just_pressed():
		_player.velocity.y = -get_jump_force()

## -- HELPER FUNCTIONS -- ##

## Solve for the jump force using the jump height and time.
func get_jump_force() -> float:
	# This is inexact, but it's plenty close for these purposes.
	return (4.0 * jump_height) / get_jump_time()
## Solve for the gravity using the jump force and time.
func get_gravity() -> float:
	# Simplified from '-get_jump_force() / (0.5 * jump_time)'
	return (8 * jump_height) / (get_jump_time() * get_jump_time())
## Figure out which jump time to use for calculations.
func get_jump_time() -> float:
	return jump_up_time if _player.velocity.y <= 0 else jump_down_time

func get_move_speed() -> float:
	return move_speed + (0.0 * move_slope)
