@tool
class_name Drone extends Enemy
## A robot that runs across the screen, and attacks in front of themself wildly.

## -- Const Settings -- ##
const START_FACTOR  := 13.0 # How much farther, as a multiplier, drones start spawning.
const OFFSET_FACTOR := 2.6 # How much farther apart, as a multiplier, drones are than default.
const SCENE := preload("res://Scenes/Enemy/Drone/Drone.tscn")

## Get a queue for Drones.
static func get_queue() -> SpawnQueue:
	return SingleSpawnQueue.new(SCENE, SpawnQueue.DEFAULT_SPAWN_DISTANCE * START_FACTOR,
		   -1, SpawnQueue.DEFAULT_SPAWN_DISTANCE * OFFSET_FACTOR)

@onready var detector :Area2D = $PlayerDetector

## The max speed the robot can run with.
@export var max_speed := 2200.0

## How fast the robot accelerates to that max speed.
@export var acceleration := 1200.0

@export var amplitude := 196.0

## How fast the drone sways up and down.
@export var frequency := 50.0

## The y position this drone tries to be in.
var _anchor_y := 0.0

var _dir := 1.0

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint(): return
	
	# Simple flying'
	velocity.x = move_toward(velocity.x, -max_speed, acceleration * delta)
	
	var new_dir := signf(_anchor_y - global_position.y)
	if new_dir: _dir = new_dir
	
	if is_stood_on():
		velocity.y += ((_anchor_y + amplitude) - global_position.y) * 30.0 * delta
	else:
		velocity.y += frequency * _dir
	
	# Move 'n slide!
	move_and_slide()
	
	queue_redraw()
	
	#if is_stood_on():
		#GameState.player.global_position.y = global_position.y - 384

var ty :float
func _draw() -> void:
	draw_line(Vector2(-10000.0, ty - position.y), Vector2(10000.0, ty - position.y), Color.FIREBRICK, 15.0)


## Returns whether the player is standing on the drone.
func is_stood_on() -> bool:
	return detector.has_overlapping_bodies() and GameState.player and GameState.player.velocity.y <= 0

## Set up this drone at a distance.
func setup(distance :float, world :World) -> void:
	
	if not world: return
	
	# Place this atop a random semisolid at this distance.
	var options :Array[int] = [-1]
	
	for height in world.get_semisolid_heights(distance, null, []):
		
		for i in height + 1:
			options.append(height)
	
	var height = options.pick_random()
	
	# Set the position.
	global_position.x = distance
	global_position.y = (height + 1.5) * -SemiSolid.HEIGHT
	
	velocity = Vector2.ZERO 
	_anchor_y = global_position.y
	global_position.y += amplitude
