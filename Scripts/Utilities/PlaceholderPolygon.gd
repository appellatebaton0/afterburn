class_name PlaceholderPolygon extends Polygon2D
## A very simple tool to make very quick terrain. Generates
## collision that matches the polygon at runtime.

func _ready() -> void:
	_make_collider()


func _make_collider() -> void:
	# Make and add the StaticBody.
	var static_body := StaticBody2D.new()
	
	add_child(static_body)
	
	# Make and add the collider.
	var collider := CollisionPolygon2D.new()
	
	collider.polygon = polygon # Make its polygon match the visual.
	
	static_body.add_child(collider)
