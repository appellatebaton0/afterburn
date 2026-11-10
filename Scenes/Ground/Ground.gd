@tool
class_name Ground extends StaticBody2D
## A ground collider of a given width, and in a given region.

@onready var _polygon :Polygon2D = $Polygon

@onready var _lower_collider :CollisionShape2D = $LowerBound
@onready var _upper_collider :CollisionShape2D = $UpperBound
@onready var _shape :RectangleShape2D

@export var width :float:
	set(to):
		width = to
		regenerate()

const HEIGHT := 2400.0
const SCREEN_HEIGHT := 14000.0

func _ready() -> void:
	## Duplicate the shape and reassign it.
	_shape = _lower_collider.shape.duplicate()
	
	_lower_collider.shape = _shape
	_upper_collider.shape = _shape

## Regenerate the polygon and collider for this semisolid.
func regenerate() -> void:
	
	if not is_node_ready():
		await ready
	
	# Regenerate the polygon.
	var new_poly := [Vector2.ZERO, Vector2.RIGHT * width, Vector2(width, HEIGHT), Vector2.DOWN * HEIGHT]
	
	_polygon.polygon = new_poly
	
	# Regenerate the colliders.
	_lower_collider.position = Vector2(width, HEIGHT) / 2.0
	_upper_collider.position = Vector2(width, HEIGHT - SCREEN_HEIGHT) / 2.0
	_shape.size = Vector2(width, HEIGHT)

## Update the ground texture to a new region's.
func update_texture(from :RegionData) -> void:
	if not from or not from.ground_texture: return
	_polygon.texture = from.ground_texture
