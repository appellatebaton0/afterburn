@tool
class_name Ground extends StaticBody2D
## A ground collider of a given width, and in a given region.

@onready var _polygon :Polygon2D = $Polygon

@onready var _collider :CollisionShape2D = $Collider
@onready var _shape :RectangleShape2D

@export var width :float:
	set(to):
		width = to
		regenerate()

const HEIGHT := 2400.0

func _ready() -> void:
	_shape = _collider.shape.duplicate()
	_collider.shape = _shape

## Regenerate the polygon and collider for this semisolid.
func regenerate() -> void:
	
	if not is_node_ready():
		await ready
	
	# Regenerate the polygon.
	var new_poly := [Vector2.ZERO, Vector2.RIGHT * width, Vector2(width, HEIGHT), Vector2.DOWN * HEIGHT]
	
	_polygon.polygon = new_poly
	
	# Regenerate the collider.
	_collider.position = Vector2(width, HEIGHT) / 2.0
	_shape.size = Vector2(width, HEIGHT)

## Update the ground texture to a new region's.
func update_texture(from :RegionData) -> void:
	if not from or not from.ground_texture: return
	_polygon.texture = from.ground_texture
