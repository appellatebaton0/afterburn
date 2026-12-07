class_name ParallaxManager extends Node

@export var cam :Camera

@onready var world :World = $".."
@onready var backdrop   := $Backdrop
@onready var seam_hider := $Backdrop/SeamHider
@onready var sky_grad_rect := $Sky/SkyGradient
var sky_gradient :Gradient

func _ready() -> void:
	if sky_grad_rect.texture is GradientTexture2D:
		sky_gradient = sky_grad_rect.texture.gradient

func _process(_delta: float) -> void:
	
	var pos := cam.global_position.x + cam.offset.x
	
	# The X position at which it needs to fill it.
	var distance :float = world.get_nearest_bound_edge(pos)
	
	seam_hider.position.x = (distance - (seam_hider.size.x / 2.)) * backdrop.scroll_scale.x
	
	#for i in 3:
		#sky_gradient.set_color(i, Color(randf(), randf(), randf(), 1.0))
