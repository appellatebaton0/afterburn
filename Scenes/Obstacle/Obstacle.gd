class_name Obstacle extends Area2D
## An obstacle the player should avoid. Hitting it causes
## the player to slow down.

## -- Const Settings -- ##
const HALF_WIDTH        := 296.0 # How far this obstacle goes in the x direction, both ways. For snapping.
const SPAWN_OFFSET      := 5400. # The spacing between obstacles.
const SPAWN_DIST_FACTOR := 5.0 # A multiplier on the distance before the first obstacle.
const SPAWN_VARIANCE    := 2000.0 # The variance in the above.
const SCENE             := preload("res://Scenes/Obstacle/Obstacle.tscn")

## Make a queue for Obstacles.
static func get_queue() -> SpawnQueue:
	return SpawnQueue.new(SCENE, SpawnQueue.DEFAULT_SPAWN_DISTANCE * SPAWN_DIST_FACTOR, -1, SPAWN_OFFSET, SPAWN_VARIANCE)

@onready var anim_player :AnimatedSprite2D   = $Sprite
@onready var collider    :CollisionPolygon2D = $Collider

## Whether this obstacle has already been hit.
var _hit := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)


## Hit the player if it touches this.
func _on_body_entered(body :Node2D) -> void:
	
	# Didn't collide w/ player, don't hit.
	if not body is Player: return
	# Already hit, don't do it again.
	if _hit: return
	
	var _player :Player = body
	
	## Put the player back in the default state.
	if GameState.in_run:
		_player.transition(PlatformingPlayerState)
	
	## Slow the player down.
	_player.velocity.x /= 5.0
	
	_hit = true


## Set up this obstacle at a distance.
func setup(distance :float) -> void:
	
	if not GameState.world: return

	# Get the region this obstacle's in.
	var region := GameState.world.get_region_at(distance)
	
	## Set the values necessary from the region.
	if region and not region.obstacle_pool.is_empty():
		
		# Get a random pair from the pool.
		var key :SpriteFrames = region.obstacle_pool.keys().pick_random()
		var value :PackedVector2Array = region.obstacle_pool[key]
		
		# Set up the obstacle.
		anim_player.sprite_frames = key
		collider.polygon = value
	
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
	position.y = (height + 1) * -SemiSolid.HEIGHT
	
	# Unhit the obstacle.
	_hit = false
