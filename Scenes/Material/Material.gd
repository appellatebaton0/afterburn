class_name MaterialPile extends Area2D
## A pile of material(s) the player can collect during a run.

## The height of the crystal.
const HEIGHT := 512.0
const SCENE := preload("res://Scenes/Material/Material.tscn")
const SPAWN_DISTANCE := 32000.0 # How far from the start piles start spawning.
const SPAWN_OFFSET := 86000.0 # How far apart the piles are.
const SPAWN_VARIANCE := 16000.0 # The variance in the above.

## Get the queue for spawning crystals.
static func get_queue() -> SpawnQueue:
	return SpawnQueue.new(SCENE, SPAWN_DISTANCE, -1, SPAWN_OFFSET, SPAWN_VARIANCE)


## How many actual materials collecting this pile gives the player.
@export var worth := 1

var _collected := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body :Node) -> void:
	
	print("HIT!")
	
	## Make sure this pile is still up for collection.
	if SpawnQueue.is_obj_available(self) or _collected: return
	
	print(0)
	
	## Make sure the incoming body is actually the player.
	if not body is Player: return
	
	print(1)
	
	## Collect the materials.
	
	_collected = true
	GameState.gain_materials(worth)
	
	hide() # TODO: Replace with minor animation.
	
	print("Collected.")

## Set up this crystal at some distance.
func setup(distance :float) -> void:
	
	if not GameState.world: return
	
	# Place this atop a random semisolid at this distance.
	var height := GameState.world.get_random_semisolid_height(distance)
	
	# Find said semisolid.
	var solid := GameState.world.find_semisolid(distance, height)
	
	# Default the position to the distance.
	position.x = distance
	
	# If we're on a semisolid and not the floor, make sure we're
	# all the way on that semisolid.
	if solid:
		
		# Solid's right edge ends before obstacle's right edge.
		# Snap to the right edge of the solid.
		if solid.global_position.x + solid.width < distance + Obstacle.HALF_WIDTH:
			position.x = solid.global_position.x + solid.width - Obstacle.HALF_WIDTH
		
		# Solid's left edge is past obstacle's left edge.
		# Snap to the left edge of the solid.
		elif solid.global_position.x > distance - Obstacle.HALF_WIDTH:
			position.x = solid.global_position.x + Obstacle.HALF_WIDTH
	
	# Set the height to that of the semisolid it's on / the ground.
	position.y = (height + 1) * -SemiSolid.HEIGHT - (HEIGHT / 2.0)
