class_name DeadPlayerState extends PlayerState
## The state the player is in whilest dead.

@export var particle :GPUParticles2D
@export var sfx :AudioStreamPlayer2D

@onready var _platformer :PlatformingPlayerState = find_state(PlatformingPlayerState)

func on_enter(..._args:Array) -> void:
	if particle:
		particle.restart()
	if sfx:
		sfx.play()
	
	await particle.finished
	
	_player.hide()

func on_hit(_by :Node) -> bool: 
	return false

func get_default_animation() -> String:
	return "Blank"

func _player_physics_process(delta:float):
	
	if not is_current(): return
	
	_player.velocity.x = move_toward(_player.velocity.x, 0.0, 2100. * delta)
	
	if not _player.is_on_floor():
		_player.velocity.y += _platformer.get_gravity() * delta

func can_pass_semisolids() -> bool:
	return false
