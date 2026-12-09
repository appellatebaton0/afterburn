class_name ParallaxManager extends Node

@export var cam :Camera

@onready var world :World = $".."
@onready var backdrop   := $Backdrop
@onready var seam_hider := $Backdrop/SeamHider
@onready var sky_grad_rect := $Sky/SkyGradient
var sky_gradient :Gradient

## How long the transition between sky colors is.
const TRANSITION_LENGTH := 50 * Utils.UNITS_PER_METER # 50m.

func _ready() -> void:
	if sky_grad_rect.texture is GradientTexture2D:
		sky_gradient = sky_grad_rect.texture.gradient

func _process(_delta: float) -> void:
	
	var pos := cam.global_position.x + cam.offset.x
	
	# The X position it needs to cover.
	var distance :float = world.get_nearest_bound_edge(pos)
	
	seam_hider.position.x = (distance - (seam_hider.size.x / 2.)) * backdrop.scroll_scale.x
	
	var dist :float = world.get_bound_at(GameState.distance_traveled).y - GameState.distance_traveled
	for i in 3:
		
		
		var region_a := world.get_region_at(GameState.distance_traveled)
		if not region_a: region_a = world.get_current_region()
		
		var color_a := region_a.sky_colors[i]
		
		
		
		if dist < TRANSITION_LENGTH:
			
			var region_b := world.get_region_at(GameState.distance_traveled + World.REGION_WIDTH)
			
			if region_b:
				var color_b = region_b.sky_colors[i]
				
				sky_gradient.set_color(i, color_b.lerp(color_a, dist / TRANSITION_LENGTH))
		#
		else:
			sky_gradient.set_color(i, color_a)
	
	print(seam_hider.global_position.x - GameState.distance_traveled)
	if dist < 2000 and dist >= -10:
		print("using nxt color: ", sky_gradient.colors)
	else:
		print("using ths color: ", sky_gradient.colors)
