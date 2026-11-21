@tool
class_name SemiSolid extends StaticBody2D
## A semisolid of a given width, and in a given region.

## -- Const Settings -- ##

const WIDTH          := 6400.0 # How wide each semisolid is.
const WIDTH_VARIANCE := 2800.0 # The variance in the above.
const WIDTH_SNAP     := 640.0  # The step the semisolid's width snaps to.
const HEIGHT         := 800.0  # How tall each semisolid is.
const SCENE          := preload("res://Scenes/SemiSolid/SemiSolid.tscn")

const DESPAWN_OFFSET := 36000. # How far behind the spawn boundary to despawn.
const SPAWN_OFFSET   := 3550.0 # The spacing between semisolids.
const SPAWN_VARIANCE := 4000.0 # The variance in the above.

## The highest stack of SemiSolids allowed.
const MAX_HEIGHT_INDEX := 3

const BAR_WIDTH := 25.0

## Make a queue for SemiSolids.
static func get_queue() -> SpawnQueue:
	return SingleSpawnQueue.new(SCENE, -1, DESPAWN_OFFSET, SPAWN_OFFSET, SPAWN_VARIANCE)

@onready var _polygon :Polygon2D = $Polygon

@onready var _collider :CollisionShape2D = $Collider
@onready var _shape :RectangleShape2D

@export var width :float:
	set(to):
		width = to
		regenerate()



func _ready() -> void:
	_shape = _collider.shape.duplicate()
	_collider.shape = _shape
	_polygon.position.y = -HEIGHT

## Regenerate the polygon and collider for this semisolid.
func regenerate() -> void:
	
	if not is_node_ready():
		await ready
	
	# Regenerate the polygon.
	var new_poly := [Vector2(-BAR_WIDTH, HEIGHT * 5.), Vector2(width + BAR_WIDTH, HEIGHT * 5), Vector2(width + BAR_WIDTH, 0.0), Vector2(-BAR_WIDTH, 0.)]
	
	_polygon.polygon = new_poly
	
	# Regenerate the collider.
	_collider.position = Vector2(width, -HEIGHT) / 2.0
	_shape.size = Vector2(width, HEIGHT)

func get_height() -> int:
	return int(global_position.y / -HEIGHT)

## Spawning functions.
var _available :bool = false
func is_available() -> bool: return _available
func despawn() -> void:
	_available = true 

## Set up this semisolid at a distance.
func setup(distance :float, world :World) -> void:
	
	var height_index := world.get_semisolid_low_height(distance, self)
	
	if height_index < MAX_HEIGHT_INDEX:
	
		# Place it where it goes; SemiSolids stack 
		# atop each other.
		global_position.x = round(distance / WIDTH_SNAP) * WIDTH_SNAP
		global_position.y = SemiSolid.HEIGHT * -height_index
		
		# Randomize the width, and snap it.
		width = roundf(Utils.vrand(WIDTH, WIDTH_VARIANCE) / WIDTH_SNAP) * WIDTH_SNAP
		
		# Make sure the semisolid is stored, 
		# for the helper functions that need it.
		world.store_semisolid(self)
		
		_available = false
		show()
		
		z_index = -1 - get_height()
	
	else:
		_available = true
		hide()
