class_name Bomb extends RigidBody2D
## A bomb that blows up a set period of time after spawning.

## Explodes [explosion_delay] seconds after spawning.
@export var explosion_delay  :float = 1.3

@onready var area :Area2D = $PlayerDetector
@onready var explosion_particles :GPUParticles2D = $ExplosionParticles
@onready var explosion_sfx  :AudioStreamPlayer2D = $ExplosionSFX

var _exploded := false
var _timer := 0.0 # The timer for the explosion.

func _ready() -> void:
	
	hide()

func _process(delta: float) -> void:
	
	if _timer > 0:
		_timer = move_toward(_timer, 0.0, delta)
		
		if _timer == 0.0:
			explode()

# Explode and try to damage the player.
func explode() -> void:
	
	if _exploded: return
	_exploded = true
	
	if explosion_particles.emitting:
		await explosion_particles.finished
	
	# Hit the player if they're overlapping.
	for body in area.get_overlapping_bodies():
		if body is Player:
			body.hit(self)
	
	# Make sure the particle's on this node's parent
	# so it's not hidden with this.
	if explosion_particles.get_parent() == self:
		explosion_particles.reparent(get_parent())
	
	# Start the actual particles.
	
	explosion_particles.restart()
	explosion_particles.global_position = global_position
	
	# Play the sfx.
	explosion_sfx.play()
	
	hide()
	
	# Defer showing the particles by a frame to avoid 
	# showing the end of the last explosion (desync issue)
	await get_tree().process_frame
	explosion_particles.show()
	# Hide the particles again once the animation finishes
	await explosion_particles.finished
	explosion_particles.hide()

# Reset the bomb for reuse.
func reset(starting_force :Vector2 = Vector2.ZERO, starting_torque :float = 0.0) -> void:
	
	linear_velocity  = starting_force
	angular_velocity = starting_torque
	
	_timer = explosion_delay
	_exploded = false
	
	show()
