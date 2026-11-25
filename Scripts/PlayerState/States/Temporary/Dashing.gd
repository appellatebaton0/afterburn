class_name DashingPlayerState extends TemporaryPlayerState
## Allows the [Player] to dash a certain distance. While dashing,
## the [Player] is unaffected by gravity and moves faster.

## Whether the player can dash currently.
static var can_dash := true

## Dashing has inverted gravity.
@export var gravity := -3000.0

## The name of the input used for the cooldown; overridable.
func get_input_name() -> String: return "Dash"

func get_animation_name() -> String:
	return "Dash"

func on_enter(...args:Array) -> void:
	
	_player.velocity.y = 0.0
	
	super(args)

func _player_physics_process(delta:float):
	
	if not is_current(): return
	
	_return_state.manage_accel(delta)
	
	# Gravity.
	_player.velocity.y += gravity * delta
	
	super(delta)

func just_pressed() -> bool:
	return super() and can_dash

func should_stop() -> bool:
	return _input.cooldown_remaining() <= _cooldown

func reset_cooldown() -> void:
	_input.reset_cooldown()

## On the way back, slow back down to the platforming move speed.
#func on_exit() -> void:
	#_player.velocity = Vector2(_platformer.move_speed, 0.0)
