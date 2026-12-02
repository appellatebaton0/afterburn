class_name DeadPlayerState extends PlayerState
## The state the player is in whilest dead.

@onready var _platformer :PlatformingPlayerState = find_state(PlatformingPlayerState)

func on_enter(..._args:Array) -> void:
	Camera.shake(0.24, 100.0, 0.08)

func _player_physics_process(delta:float):
	
	if not is_current(): return
	
	_player.velocity.x = move_toward(_player.velocity.x, 0.0, 2100. * delta)
	
	if not _player.is_on_floor():
		_player.velocity.y += _platformer.get_gravity() * delta

func can_pass_semisolids() -> bool:
	return false
