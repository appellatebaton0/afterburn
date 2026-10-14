@tool
class_name Section extends Node2D
## A section of the world.

## The width of this section - used to figure out where
## to put the section after it.
@export var width :float:
	set(to):
		width = to
		#queue_redraw()
#
#func _draw() -> void:
	#draw_line(Vector2(-1.5, -10000), Vector2(-1.5, 10000), Color.BLUE, 3.0)
	#draw_line(Vector2(width + 1.5, -10000), Vector2(width + 1.5, 10000), Color.BLUE, 3.0)
