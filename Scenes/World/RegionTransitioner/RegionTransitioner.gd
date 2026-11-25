@tool
class_name RegionTransitioner extends ColorRect
## Acts as a border to transition between two region.

@export var world :World

@export var cam :Camera

func _process(_delta: float) -> void:
	
	# The width the rect needs to fill.
	var fill_width :float = cam.get_viewport_rect().size.x / cam.zoom.x
	
	var pos := cam.global_position.x + cam.offset.x
	
	# The X position at which it needs to fill it.
	var distance :float = world.get_nearest_bound_edge(pos)
	
	# The distance from the fill position from which the transition starts.
	var offset :float = fill_width / 2. # Half the width keeps the transition perfectly smooth.
	
	var t := clampf(abs(pos - distance) / offset, 0.0, 1.0)
	
	var dir := signf(pos - distance)
	if dir == 0: dir = 1.
	
	var x1 := distance + (lerpf(fill_width, 0.0, t) / 2. * dir)
	var x2 := distance + (dir * minf(absf(distance - pos) - fill_width / 2., 0.0))
	
	position.x = min(x1, x2)
	size.x = abs(x1 - x2)
