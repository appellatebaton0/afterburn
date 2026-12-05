class_name BoosterPlayerState extends PlatformingPlayerState
## Jumping is replaced with a longer, decreasing-strength boost upwards,
## and downwards gravity is increased. Generally good player controller.

## The up-time used whilest jumping for gravity ([member jump_up_time] is used
## otherwise while moving upwards.
@export var jumping_up_time := 0.2
## Each consecutive jump gets this percentage of the force of the last one.
@export_range(0.0, 1.0, 0.01) var jump_decay := 0.7

var ease_off :float

var _delta :float 

func _player_physics_process(delta:float):
	
	_jump_input.process(delta)
	
	## Only do the platforming if this's the current state.
	if not is_current(): return
	
	manage_accel(delta)
	
	if _player.is_on_floor():
		ease_off = 1.0
	
	_delta = delta
	
	if not try_jump():
		manage_gravity(delta)
	
	
	
	# Transition to dashing if needed.
	if _dash_state.just_pressed():
		_transition(_dash_state, self)
	
	# Transition to sliding if needed (and possible)
	if _slide_state.just_pressed():
		_transition(_slide_state, self)

func try_jump() -> bool:
	if BufferedInput.is_pressed("Jump", true) and ease_off >= 0.1:
		_player.velocity.y = -get_jump_force() * (ease_off)
		ease_off *= jump_decay
		return true
	
	return false

## Figure out which jump time to use for calculations.
func get_jump_time() -> float:
	if BufferedInput.is_pressed("Jump") and ease_off >= 0.1:
		return jumping_up_time
	return jump_up_time if _player.velocity.y <= 0 else jump_down_time
