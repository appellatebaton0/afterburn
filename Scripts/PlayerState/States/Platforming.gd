class_name PlatformingPlayerState extends PlayerState
## The [Player]'s default state, with the normal running & jumping.

#region ## -- SETTINGS -- ##

@export_group("Movement")
@export var move_base_speed :float ## How fast the player moves to the right at the start. (b in y = mx+b)
@export var move_ramp_up :float ## How fast the player speeds up as the game continues.
@export var move_speed_cap :float ## The fastest the player can be going.
@export var move_accel :float ## How fast the player's speed gets to what it should be, in u/s.

@export_group("Jumping & Gravity")
@export var jump_coyote_time :float ## How long the player can still jump after leaving the ground.
@export var jump_buffering   :float ## How long the jump input is remembered after it's pressed.
@export var jump_height      :float ## How high the player jumps, in units.
@export var jump_up_time     :float ## How long the player stays in the air, in seconds.
@export var jump_down_time   :float ## How long the player stays in the air, in seconds.

#endregion

# Get the states being transitioned to.
@onready var _dash_state :DashingPlayerState = find_state(DashingPlayerState)
@onready var _slide_state :SlidingPlayerState = find_state(SlidingPlayerState)

## -- STATE -- ##

# The BufferedInput that manages the jump condition.
@onready var _jump_input := BufferedInput.new("Jump", _player.is_on_floor, jump_buffering, jump_coyote_time)


func _player_physics_process(delta:float):
	
	#print(_player._current_state)
	## Only do the platforming if this's the current state.
	if not is_current(): return
	
	## Accelerate/Decelerate towards the target move speed.
	_player.velocity.x = move_toward(_player.velocity.x, get_move_speed(), move_accel * delta)
	
	$"../../Label".text = str(_dash_state._input.cooldown_remaining())
	
	## Gravity
	if not _player.is_on_floor():
		_player.velocity.y += get_gravity() * delta
	
	## Jumping. All leniencies handled by the input itself.
	if _jump_input.just_pressed():
		_player.velocity.y = -get_jump_force()
	
	# Transition to dashing if needed.
	if _dash_state.just_pressed():
		_transition(_dash_state)
	
	# Transition to sliding if needed (and possible)
	if _slide_state.just_pressed() and _player.is_on_floor():
		_transition(_slide_state)
	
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


## Get the current max speed as a function of the distance travelled.
func get_move_speed() -> float:
	
	## This is effectively a rational function where [move_speed_cap]
	## is the horizontal asymptote, and [move_ramp_up] determines the
	## sharpness of the curve.
	## https://www.desmos.com/calculator/ckwr2wesic
	
	var x := GameState.distance_traveled # The input is the dist travelled.
	var b := move_base_speed # The y-intercept is the base speed.
	
	# The horizontal asymptote is at the speed cap (subtracted by 
	# base speed since it's added back at the end).
	var h := move_speed_cap - move_base_speed 
	
	# The vertical asymptote is based on the ramp up - this determines the
	# sharpness of the curve.
	var v := 1000.0 / move_ramp_up # Using 1000.0 because the in-game scale is *massive*.
	
	## Calculate the speed, and return it.
	return (h * x) / (x + v) + b
