class_name PlatformingPlayerState extends PlayerState
## The [Player]'s default state, with the normal running & jumping.

const JUMP_SFX := preload("res://Assets/SFX/Skateboard/SkateboardJump.wav")
const LAND_SFX := preload("res://Assets/SFX/Skateboard/SkateboardLand.wav")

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

@export_group("SFX")
@export var rolling   :AudioStreamPlayer2D
@export var jump_land :AudioStreamPlayer2D

@export_group("Particles")
@export var fire :GPUParticles2D

#endregion

# Get the states being transitioned to.
@onready var _dash_state :DashingPlayerState = find_state(DashingPlayerState)
@onready var _slide_state :SlidingPlayerState = find_state(SlidingPlayerState)

## -- STATE -- ##

# The BufferedInput that manages the jump condition.
@onready var _jump_input := BufferedInput.new("Jump", _player.is_on_floor, jump_buffering, jump_coyote_time)

var _was_on_floor := true

func _player_physics_process(delta:float):
	
	_jump_input.process(delta)
	
	## Only do the platforming if this's the current state.
	if not is_current(): return
	
	manage_accel(delta)
	manage_gravity(delta)
	
	## Jumping. All leniencies handled by the input itself.
	try_jump()
	
	manage_sfx(delta)
	
	# Transition to dashing if needed.
	if _dash_state and _dash_state.just_pressed():
		_transition(_dash_state, self)
	
	# Transition to sliding if needed (and possible)
	if _slide_state and _slide_state.just_pressed():
		_transition(_slide_state, self)

func on_exit(..._args:Array) -> void:
	if rolling:
		rolling.stop()
	if fire:
		fire.emitting = false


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

## Manage the landing sfx.
func manage_sfx(delta :float, land := true, roll := true) -> void:
	
	if land and jump_land:
		if _player.is_on_floor() and not _was_on_floor:
			jump_land.stop()
			jump_land.stream = LAND_SFX
			jump_land.pitch_scale = Utils.vrand(1.0, 0.2)
			jump_land.play()
	
	_was_on_floor = _player.is_on_floor()
	
	if roll and rolling:
		# Playing the rolling SFX while on the ground.
		if _was_on_floor != rolling.playing:
			rolling.playing = _was_on_floor
		
		# Fades out if not on floor instead of just cutting out.
		var target_volume := 0.0
		
		if _was_on_floor:
			# Account for timescale so the rolling pauses during timefreezes.
			target_volume = clampf((_player.velocity.x / move_speed) * Engine.time_scale, 0.0, 0.8)
		
		rolling.volume_linear = move_toward(rolling.volume_linear, target_volume, delta / max(Engine.time_scale, 0.0001))
	
	if fire and not fire.emitting:
		fire.emitting = true

## Manage the player's gravity.
func manage_gravity(delta :float) -> void:
	if not _player.is_on_floor():
		_player.velocity.y += get_gravity() * delta

func get_default_animation() -> String:
	
	if not _player: return super()
	
	if _player.is_on_floor() or abs(_player.velocity.y) < 870.0:
		return "Idle"
	
	if _player.velocity.y < 0.0:
		return "Up"
	
	return "Down"

## If trying to jump, do that.
func try_jump() -> bool:
	if _jump_input.just_pressed():
		
		if not is_current():
			_transition(self)
		
		_player.velocity.y = -get_jump_force()
		
		jump_land.stop()
		jump_land.stream = JUMP_SFX
		jump_land.pitch_scale = Utils.vrand(1.0, 0.2)
		jump_land.play()
		
		return true
	return false

func can_pass_semisolids() -> bool:
	return BufferedInput.is_pressed("Down")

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
