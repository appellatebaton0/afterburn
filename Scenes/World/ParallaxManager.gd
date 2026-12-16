class_name ParallaxManager extends Node

@export var cam :Camera

@onready var world :World = $".."
@onready var backdrop   := $Backdrop
@onready var seam_hider := $Backdrop/SeamHider
@onready var sky := $Sky
@onready var sky_grad_rect := $Sky/SkyGradient
@onready var clouds :Array[CanvasItem] = find_clouds()
var sky_gradient :Gradient

func find_clouds() -> Array[CanvasItem]:
	
	var _clouds :Array[CanvasItem]
	
	for node in sky.get_children():
		if node == sky_grad_rect: continue
		if not node is CanvasItem: continue
		
		_clouds.append(node)
	
	return _clouds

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
	
	var region_a := world.get_region_at(GameState.distance_traveled)
	var region_b := world.get_region_at(GameState.distance_traveled + World.REGION_WIDTH)
	
	if not region_a: region_a = world.get_current_region()
	
	## Set the sky colors.
	for i in 3:
		
		var color_a := region_a.sky_colors[i]
		
		if dist < TRANSITION_LENGTH and region_b:
			
			var color_b = region_b.sky_colors[i]
			
			sky_gradient.set_color(i, color_b.lerp(color_a, dist / TRANSITION_LENGTH))
		else:
			sky_gradient.set_color(i, color_a)
	
	## Set the cloud tint.
	if dist < TRANSITION_LENGTH and region_b:
		set_cloud_tint(region_b.cloud_tint.lerp(region_a.cloud_tint, dist / TRANSITION_LENGTH))
	else:
		set_cloud_tint(region_a.cloud_tint)

func set_cloud_tint(to :Color):
	for cloud in clouds:
		cloud.modulate = to
