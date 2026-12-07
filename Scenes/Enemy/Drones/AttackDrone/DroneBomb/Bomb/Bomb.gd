class_name Bomb extends RigidBody2D
## A bomb that blows up a set period of time after spawning.

## Explodes [explosion_delay] seconds after spawning.
@export var explosion_delay  :float = 1.3

@onready var area :Area2D = $PlayerDetector
@onready var explosion_particles :GPUParticles2D = $ExplosionParticles

var _exploded := false
var _timer := 0.0 # The timer for the explosion.

func _ready() -> void:
	
	hide()

func _process(delta: float) -> void:
	
	if _timer > 0:
		_timer = move_toward(_timer, 0.0, delta)
		
		#print(self, " -> ", global_position)
		
		if _timer == 0.0:
			explode()

# Explode and try to damage the player.
func explode() -> void:
	
	if _exploded: return
	_exploded = true
	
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
	
	hide()

# Reset the bomb for reuse.
func reset(starting_force :Vector2 = Vector2.ZERO, starting_torque :float = 0.0) -> void:
	
	linear_velocity  = starting_force
	angular_velocity = starting_torque
	
	_timer = explosion_delay
	_exploded = false
	
	show()
