@tool
class_name Drone extends Enemy
## A robot that runs across the screen, and attacks in front of themself wildly.

## -- Const Settings -- ##
const START_FACTOR  := 1.0 # How much farther, as a multiplier, drones start spawning.
const OFFSET_FACTOR := 2.6 # How much farther apart, as a multiplier, drones are than default.
const SCENES :Dictionary[Variant, int] = {
	#preload("res://Scenes/Enemy/Drones/DroneBasic.tscn"): 0,
	#preload("res://Scenes/Enemy/Drones/DroneSpeed.tscn"): 0,
	#preload("res://Scenes/Enemy/Drones/DroneWave.tscn"): 0,
	#preload("res://Scenes/Enemy/Drones/AttackDrone/DroneBeam/DroneBeam.tscn"): 0,
	preload("res://Scenes/Enemy/Drones/AttackDrone/DroneBomb/DroneBomb.tscn"): 4
	}

## Get a queue for Drones.
static func get_queue() -> SpawnQueue:
	return ListSpawnQueue.new(WeightedList.new(SCENES), SpawnQueue.DEFAULT_SPAWN_DISTANCE * START_FACTOR,
		   -1, SpawnQueue.DEFAULT_SPAWN_DISTANCE * OFFSET_FACTOR)

## How fast the drone moves towards its target position / to the left..
@export var speed := Vector2(-3000.0, 10.0)
## How many levels this drone travels between.
@export var size := 0:
	set(to):
		size = clampi(to, 0, SemiSolid.MAX_HEIGHT_INDEX + 1)
		regenerate_wave()
## The frequency of the wave the drone follows.
@export var frequency := 0.0:
	set(to):
		frequency = to
		regenerate_wave()

## The amplitude and bottom edge of the wave.
## All that's needed to recreate it.
var _amplitude :float
var _from :float

func _physics_process(_delta: float) -> void:
	
	if Engine.is_editor_hint(): return
	
	var target := get_wave_height(global_position.x)
	
	velocity.y = (target - global_position.y) * speed.y
	
	velocity.x = speed.x
	
	move_and_slide()
	
	queue_redraw()

## Draw the wave being followed whilest in-editor
func _draw() -> void:
	
	if not Engine.is_editor_hint(): return
	
	var points :Array[Vector2]
	for i in 220:
		var x = 25.0 * i
		
		points.append(Vector2(x, get_wave_height(x)) - position)
	
	draw_polyline(points, Color.RED, 30.0)

## Set up this drone at a distance.
func setup(distance :float, world :World) -> void:
	
	if not world: return
	
	regenerate_wave()
	
	# Set the position.
	global_position.x = distance
	global_position.y = get_wave_height(distance)
	
	

## Regenerate the information for the wave this drone follows.
## As per https://www.desmos.com/calculator/pqxedowont
func regenerate_wave() -> void:
	
	var o := get_new_offset() if not Engine.is_editor_hint() else 0
	var h := -SemiSolid.HEIGHT
	
	var from := o
	var to := o + size
	
	# Snap from and to.
	from = h * (round(from + 0.5) - 0.5)
	to   = h * (round(to   + 0.5) - 0.5)
	
	# Calculate amplitude and store the new from.
	_amplitude = (from - to) / -2.0
	_from      = from
	
	if Engine.is_editor_hint():
		queue_redraw()

func get_new_offset() -> int:
	return randi_range(0, SemiSolid.MAX_HEIGHT_INDEX + 1 - size) 

func get_wave_height(at :float) -> float:
	return (_amplitude * sin(deg_to_rad(frequency * at))) + _from + _amplitude
