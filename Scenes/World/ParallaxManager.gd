class_name ParallaxManager extends Node

@export var cam :Camera

@onready var world :World = $".."
@onready var backdrop   := $Backdrop
@onready var seam_hider := $Backdrop/SeamHider

func _process(_delta: float) -> void:
	
	var pos := cam.global_position.x + cam.offset.x
	
	# The X position at which it needs to fill it.
	var distance :float = world.get_nearest_bound_edge(pos)
	
	seam_hider.position.x = (distance - (seam_hider.size.x / 2.)) * backdrop.scroll_scale.x
	
