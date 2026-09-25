class_name Camera extends Camera2D
## The game's camera. Keeps the player completely onscreen,
## and shows most of the upcoming danger.

## The node this camera is following. The player.
@export var target :Node2D

## The ideal location of the player onscreen, as a percent.
@export var screen_percent :Vector2

var t_zoom:Vector2
func _process(delta: float) -> void:
	var rect := get_camera_rect()
	
	var t := Utils.get_halflife_weight(0.2, delta)
	
	
	global_position = Vector2(target.global_position.x, 0.0)
	
	# Turn the percent from 0-1 into a -0.5 to 0.5 range.
	# Also, flip it
	var screen_multiplier :=  (Vector2.ONE * 0.5) - screen_percent
	
	offset = lerp(offset, (rect.size * screen_multiplier), 0.3)
	
	
	zoom = lerp(zoom, Vector2.ONE * clampf(get_viewport().get_mouse_position().x / 1152, 0.1, 1.1), t)
	
	queue_redraw()

## Get the bounds of what the camera is showing.
func get_camera_rect() -> Rect2:
	var rect := get_viewport_rect()
	
	rect.size /= (zoom)
	rect.position -= (rect.size / 2)
	
	rect.position += (position + offset)
	
	return rect

func _draw() -> void:
	var rect := get_camera_rect()
	
	rect.position -= position
	
	var a := to_local(target.global_position)
	draw_line(a + 10000 * Vector2.UP, a + 10000 * Vector2.DOWN, Color.RED, 8.0)
	
	draw_rect(rect, Color.RED, false, 17.0)
