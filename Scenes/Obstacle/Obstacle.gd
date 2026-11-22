@tool
class_name Obstacle extends RigidBody2D
## An obstacle the player should avoid. Hitting it causes
## the player to slow down.

## -- Const Settings -- ##
const HALF_WIDTH        := 296.0 # How far this obstacle goes in the x direction, both ways. For snapping.
const SPAWN_OFFSET      := 5400. # The spacing between obstacles.
const SPAWN_DIST_FACTOR := 0.7 # A multiplier on the distance before the first obstacle.
const SPAWN_VARIANCE    := 2000.0 # The variance in the above.
const SCENE             := preload("res://Scenes/Obstacle/Obstacle.tscn")

## Make a queue for Obstacles.
static func get_queue() -> SpawnQueue:
	return SingleSpawnQueue.new(SCENE, SpawnQueue.DEFAULT_SPAWN_DISTANCE * SPAWN_DIST_FACTOR, -1, SPAWN_OFFSET, SPAWN_VARIANCE)

## The minimum force applied when the player runs into this obstacle.
@export var force_base := 3200.0
## The random variance on the above.
@export var force_variance := 500.0
## The scalar applied to the player's force before it's compared to the force_base minimum.
@export var force_scalar := 0.5

## The scalar on how much rotational force is applied, multiplied on the linear force.
@export var torque_scalar := 50.0

## The angle to launch the obstacle.
@export_range(0.0, PI) var angle := 0.3
## The variance on the above.
@export_range(0.0, PI) var angle_variance := 0.1

@onready var area         :Area2D = $Area2D
@onready var anim_player  :AnimatedSprite2D   = $Sprite
@onready var colliders    :Array[CollisionPolygon2D] = [$Collider, $Area2D/Collider]

## Whether this obstacle has already been hit.
var _hit := false

func _ready() -> void:
	area.body_entered.connect(_on_body_entered)


## Hit the player if it touches this.
func _on_body_entered(body :Node2D) -> void:
	
	# Didn't collide w/ player, don't hit.
	if not body is Player: return
	
	# Already hit, don't do it again.
	if _hit: return
	
	# Tell the player it's hit.
	body.hit(self)
	
	# Apply a random force to this obstacle (regardless
	# of whether the player actually took a hit).
	var force = max(Utils.vrand(force_base, force_variance),
		body.velocity.distance_to(Vector2.ZERO) * force_scalar)
	
	apply_impulse(Vector2.from_angle(-Utils.vrand(angle, angle_variance)) * force)
	apply_torque_impulse(force * torque_scalar)
	
	Camera.shake(0.1, 30.0, 0.05)
	
	_hit = true # Register the hit.


## Set up this obstacle at a distance.
func setup(distance :float, world :World) -> void:
	
	if not world: return

	# Get the region this obstacle's in.
	var region := world.get_region_at(distance)
	
	## Set the values necessary from the region.
	if region and not region.obstacle_pool.is_empty():
		
		# Get a random pair from the pool.
		var key :SpriteFrames = region.obstacle_pool.keys().pick_random()
		var value :PackedVector2Array = region.obstacle_pool[key]
		
		# Set up the obstacle.
		anim_player.sprite_frames = key
		for collider in colliders: 
			collider.polygon = value
	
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
		if solid.global_position.x + solid.width < distance + Obstacle.HALF_WIDTH:
			position.x = solid.global_position.x + solid.width - Obstacle.HALF_WIDTH
		
		# Solid's left edge is past obstacle's left edge.
		# Snap to the left edge of the solid.
		elif solid.global_position.x > distance - Obstacle.HALF_WIDTH:
			position.x = solid.global_position.x + Obstacle.HALF_WIDTH
	
	# Figure out the bottom edge of this obstacle.
	var bottom := INF
	for point in colliders[0].polygon:
		bottom = minf(point.y, bottom)
	
	
	# Set the height to that of the semisolid it's on / the ground.
	position.y = (height + 1) * -SemiSolid.HEIGHT
	position.y += bottom # Offset so the bottom's on the bottom.
	
	# Reset velocity.
	linear_velocity = Vector2.ZERO
	angular_velocity = 0.0
	rotation = 0.0
	
	# Unhit the obstacle.
	_hit = false
