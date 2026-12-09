class_name Obstacle extends RigidBody2D
## An obstacle the player should avoid. Hitting it causes
## the player to slow down.

## -- Const Settings -- ##
const HALF_WIDTH        := 256.0 # How far this obstacle goes in the x direction, both ways. For snapping.

## The sets of obstacle SpriteFrames and the colliders for those obstacles
@export var sprite_set :Dictionary[SpriteFrames, PackedVector2Array]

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

## Whether this Obstacle is being used without a SpawnQueue (ie, part of the tutorial).
## If so, it'll have to manage its own set up.
@export var standalone := false

@onready var area        :Area2D = $Area2D
@onready var anim_player :AnimatedSprite2D   = $Sprite
@onready var colliders   :Array[CollisionPolygon2D] = [$Collider, $Area2D/Collider]
@onready var player      :AudioStreamPlayer2D = $AudioStreamPlayer2D

## Whether this obstacle has already been hit.
var _hit := false

func _ready() -> void:
	area.body_entered.connect(_on_body_entered)
	
	if standalone:
		setup(global_position.x, GameState.world)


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
	
	player.play()
	
	apply_impulse(Vector2.from_angle(-Utils.vrand(angle, angle_variance)) * force)
	apply_torque_impulse(force * torque_scalar)
	
	
	
	Camera.shake(0.1, 60.0, 0.02)
	
	_hit = true # Register the hit.

var _last_velo := linear_velocity
func _physics_process(delta: float) -> void:
	if _hit:
		print(_last_velo.normalized().dot(linear_velocity.normalized()))
	
	if _last_velo.normalized().dot(linear_velocity.normalized()) < -0.8:
		player.play()
	_last_velo = linear_velocity

## Set up this obstacle at a distance.
func setup(distance :float, world :World) -> void:
	
	# Get a random pair from the pool.
	var key :SpriteFrames = sprite_set.keys().pick_random()
	var value :PackedVector2Array = sprite_set[key]
	
	# Set up the obstacle's sprites.
	anim_player.sprite_frames = key
	anim_player.play("default")
	for collider in colliders: 
		collider.polygon = value
	
	if not standalone:
		
		# Figure out the bounds of this obstacle.
		var bottom := INF
		var left := INF
		var right := -INF
		for point in colliders[0].polygon:
			bottom = minf(point.y, bottom)
			left = minf(point.x, left)
			right = maxf(point.x, right)

		# Place this atop a random semisolid at this distance.
		var height := world.get_random_semisolid_height(distance)

		# Find said semisolid.
		var solid := world.find_semisolid(distance, height)

		# Default the position to the distance.
		position.x = distance

		# If we're on a semisolid and not the floor, make sure we're
		# all the way on that semisolid.
		if solid:
			
			# Solid's right edge ends before obstacle's left edge.
			# Snap to the right edge of the solid.
			if solid.global_position.x + solid.get_width() < distance + left:
				position.x = solid.global_position.x + solid.get_width() - right
			
			# Solid's left edge is past obstacle's right edge.
			# Snap to the left edge of the solid.
			elif solid.global_position.x > distance + right:
				position.x = solid.global_position.x - left

		# Set the height to that of the semisolid it's on / the ground
		# (Plus a little margin to stop the oneway collider from letting it through).
		position.y = (height + 1) * -SemiSolid.HEIGHT + 10.0
		position.y += bottom # Offset so the bottom's on the bottom.
	
	
	# Unhit the obstacle.
	_hit = false
	
	freeze = false

func despawn() -> void:
	freeze = true
	
	# Remove all velocity and rotation.
	linear_velocity = Vector2.ZERO
	angular_velocity = 0.0
	rotation = 0.0
