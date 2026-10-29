class_name Robot extends Enemy
## A robot that runs across the screen, and attacks in front of themself wildly.

## The max speed the robot can run with.
@export var max_speed := 2200.0

## How fast the robot accelerates to that max speed.
@export var acceleration := 1200.0

## The amount of gravity applied to this enemy.
@export var gravity_scale := 1700.0

const HEIGHT := 1024.

func _physics_process(delta: float) -> void:
	
	# Simple gravity.
	if not is_on_floor():
		velocity += Vector2.DOWN * gravity_scale * delta
	
	
	
	# Simple runnin'
	velocity.x = move_toward(velocity.x, -max_speed, acceleration * delta)
	
	# Move 'n slide!
	move_and_slide()

## Spawning functions.
func spawn() -> void:
	velocity = Vector2.ZERO 
