class_name MaterialPile extends Area2D
## A pile of material(s) the player can collect during a run.

## The height of the crystal.
const HEIGHT := 512.0

## How many actual materials collecting this pile gives the player.
@export var worth := 1

@onready var pickup_sfx :AudioStreamPlayer2D = $Pickup

var _collected := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body :Node) -> void:
	
	## Make sure this pile is still up for collection.
	if InstanceStrategy.is_obj_available(self) or _collected: return
	
	## Make sure the incoming body is actually the player.
	if not body is Player: return
	
	## Collect the materials.
	
	_collected = true
	GameState.gain_materials(worth)
	pickup_sfx.play()
	
	hide() # TODO: Replace with minor animation.

## Set up this crystal at some distance.
func setup(distance :float, world :World) -> void:
	
	if not world: return
	
	# Place this atop a random semisolid at this distance.
	var height := world.get_random_semisolid_height(distance)
	
	# Find said semisolid.
	var solid := world.find_semisolid(distance, height)
	
	# Default the position to the distance.
	position.x = distance
	
	# If we're on a semisolid and not the floor, make sure we're
	# all the way on that semisolid.
	if solid:
		
		# Solid's right edge ends before obstacle's right edge.
		# Snap to the right edge of the solid.
		if solid.global_position.x + solid.get_width() < distance - Obstacle.HALF_WIDTH:
			position.x = solid.global_position.x + solid.get_width() - (2. * Obstacle.HALF_WIDTH)
		
		# Solid's left edge is past obstacle's left edge.
		# Snap to the left edge of the solid.
		elif solid.global_position.x > distance + Obstacle.HALF_WIDTH:
			position.x = solid.global_position.x + (2. * Obstacle.HALF_WIDTH)
	
	# Set the height to that of the semisolid it's on / the ground.
	position.y = (height + 1) * -SemiSolid.HEIGHT - (HEIGHT / 2.0)
