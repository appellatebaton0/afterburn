@tool
class_name SemiSolid extends StaticBody2D
## A semisolid of a given width, and in a given region.

@onready var _polygon :Polygon2D = $Polygon

@onready var _collider :CollisionShape2D = $Collider
@onready var _shape :RectangleShape2D

@export var width :float:
	set(to):
		width = to
		regenerate()

const HEIGHT := 800.0

func _ready() -> void:
	_shape = _collider.shape.duplicate()
	_collider.shape = _shape
	_polygon.position.y = -HEIGHT

## Regenerate the polygon and collider for this semisolid.
func regenerate() -> void:
	
	if not is_node_ready():
		await ready
	
	# Regenerate the polygon.
	var new_poly := [Vector2.DOWN * HEIGHT * 5, Vector2(width, HEIGHT * 5), Vector2(width, 0.0), Vector2.ZERO]
	
	_polygon.polygon = new_poly
	
	# Regenerate the collider.
	_collider.position = Vector2(width, -HEIGHT) / 2.0
	_shape.size = Vector2(width, HEIGHT)

## Turn off the collider if holding down.
func _input(event: InputEvent) -> void:
	
	if event.is_action_pressed("Down"):
		_collider.disabled = true
	elif event.is_action_released("Down"):
		_collider.disabled = false

func get_height() -> int:
	return int(global_position.y / -HEIGHT)

## Spawning functions.
var _available :bool = false
func is_available() -> bool: return _available
func despawn() -> void:
	_available = true 
func spawn() -> void:
	_available = false
	
	z_index = -1 - get_height()
