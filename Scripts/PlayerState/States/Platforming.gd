class_name PlatformingPlayerState extends PlayerState
## The [Player]'s default state, with the normal running & jumping.

## Whether the player can jump right now.
static var can_jump := true

#region ## -- SETTINGS -- ##

@export_group("Movement", "move_")
@export var move_speed :float ## The fastest the player can be going.

## How fast the player's speed goes [] towards [member movespeed] while on the floor.
@export_subgroup("Floor", "move_floor_")
@export var move_floor_accel :float ## Up.
@export var move_floor_friction :float ## Down.
## How fast the player's speed goes [] towards [member movespeed] while midair.
@export_subgroup("Air", "move_air_")
@export var move_air_accel :float ## Up.
@export var move_air_friction :float ## Down.

@export_group("Jumping & Gravity", "jump_")
@export var jump_coyote_time :float = 0.1 ## How long the player can still jump after leaving the ground.
@export var jump_buffering   :float = 0.1 ## How long the jump input is remembered after it's pressed.
@export var jump_height      :float ## How high the player jumps, in units.
@export var jump_up_time     :float = 0.8 ## How long the player stays in the air, in seconds.
@export var jump_down_time   :float = 0.9 ## How long the player stays in the air, in seconds.

#endregion

# Get the states being transitioned to.
@onready var _dash_state :DashingPlayerState = find_state(DashingPlayerState)
@onready var _slide_state :SlidingPlayerState = find_state(SlidingPlayerState)

## -- STATE -- ##

# The BufferedInput that manages the jump condition.
@onready var _jump_input := BufferedInput.new("Jump", _player.is_on_floor, jump_buffering, jump_coyote_time)


func _player_physics_process(delta:float):
	
	## Only do the platforming if this's the current state.
	if not is_current(): return
	
	manage_accel(delta)
	manage_gravity(delta)
	
	## Jumping. All leniencies handled by the input itself.
	try_jump()
	
	# Transition to dashing if needed.
	if _dash_state.just_pressed():
		_transition(_dash_state, self)
	
	# Transition to sliding if needed (and possible)
	if _slide_state.just_pressed():
		_transition(_slide_state, self)
	
## -- HELPER FUNCTIONS -- ##

## Manage the player's acceleration.
func manage_accel(delta :float) -> void:
	
	## Accelerate towards the target move speed.
	if _player.velocity.x < move_speed:
		var accel := move_floor_accel if _player.is_on_floor() else move_air_accel
		
		_player.velocity.x = move_toward(_player.velocity.x, move_speed, accel * delta)
	## Decelerate towards the target move speed.
	else:
		var friction := move_floor_friction if _player.is_on_floor() else move_air_friction
		
		_player.velocity.x = move_toward(_player.velocity.x, move_speed, friction * delta)

## Manage the player's gravity.
func manage_gravity(delta :float) -> void:
	if not _player.is_on_floor():
		_player.velocity.y += get_gravity() * delta

func get_default_animation() -> String:
	if _player.is_on_floor() or abs(_player.velocity.y) < 870.0:
		return "Idle"
	
	if _player.velocity.y < 0.0:
		return "Up"
	
	return "Down"

## If trying to jump, do that.
func try_jump() -> bool:
	if _jump_input.just_pressed() and can_jump:
		
		if not is_current():
			_transition(self)
		
		_player.velocity.y = -get_jump_force()
		
		return true
	return false

## Solve for the jump force using the jump height and time.
func get_jump_force() -> float:
	# This is inexact, but it's plenty close for these purposes.
	return (4.0 * jump_height) / get_jump_time()
## Solve for the gravity using the jump force and time.
func get_gravity() -> float:
	# Simplified from '-get_jump_force() / (0.5 * get_jump_time())'
	return (8.0 * jump_height) / (get_jump_time() ** 2.0)
## Figure out which jump time to use for calculations.
func get_jump_time() -> float:
	return jump_up_time if _player.velocity.y <= 0 else jump_down_time
