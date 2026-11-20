@tool
class_name Robot extends Enemy
## A robot that runs across the screen, and attacks in front of themself wildly.

## -- Const Settings -- ##
const SPAWN_FACTOR  := 8.0
const OFFSET_FACTOR := 2.6 # How much farther apart, as a multiplier, robots are than default.
const SCENE := preload("res://Scenes/Enemy/Robot/Robot.tscn")

static func get_queue() -> SpawnQueue:
	return SingleSpawnQueue.new(SCENE, SpawnQueue.DEFAULT_SPAWN_DISTANCE * SPAWN_FACTOR, -1, SpawnQueue.DEFAULT_SPAWN_DISTANCE * OFFSET_FACTOR)

## The max speed the robot can run with.
@export var max_speed := 2200.0

## How fast the robot accelerates to that max speed.
@export var acceleration := 1200.0

## The amount of gravity applied to this enemy.
@export var gravity_scale := 1700.0

const HEIGHT := 1024.

func _physics_process(delta: float) -> void:
	
	if Engine.is_editor_hint(): return
	
	# Simple gravity.
	if not is_on_floor():
		velocity += Vector2.DOWN * gravity_scale * delta
	
	
	
	# Simple runnin'
	velocity.x = move_toward(velocity.x, -max_speed, acceleration * delta)
	
	# Move 'n slide!
	move_and_slide()


## Set up this robot at a distance.
func setup(distance :float, world :World) -> void:
	
	if not world: return
	
	# Place this atop a random semisolid at this distance.
	var options :Array[int] = [-1]
	
	for height in world.get_semisolid_heights(distance, null, []):
		
		for i in height + 1:
			options.append(height)
	
	var height = options.pick_random()
	
	# Set the position.
	position.x = distance
	position.y = (height) * -SemiSolid.HEIGHT - (HEIGHT / 2.0)
	
	velocity = Vector2.ZERO 
