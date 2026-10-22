class_name Obstacle extends Area2D
## An obstacle the player should avoid. Hitting it causes
## the player to slow down.

## How far this obstacle goes in the x direction, both ways.
const HALF_WIDTH := 296.0 

@onready var anim_player :AnimatedSprite2D   = $Sprite
@onready var collider    :CollisionPolygon2D = $Collider

## Whether this obstacle has already been hit.
var _hit := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func update(new_frames :SpriteFrames, new_collider :PackedVector2Array) -> void:
	anim_player.sprite_frames = new_frames
	collider.polygon = new_collider

## Hit the player if it touches this.
func _on_body_entered(body :Node2D) -> void:
	
	# Didn't collide w/ player, don't hit.
	if not body is Player: return
	# Already hit, don't do it again.
	if _hit: return
	
	var _player :Player = body
	
	## Put the player back in the platforming state.
	_player.transition(PlatformingPlayerState)
	
	## Slow the player down.
	_player.velocity.x *= 0.2
	
	_hit = true

## Spawning functions.
var _available :bool = false
func is_available() -> bool: return _available
func despawn() -> void:
	_available = true 
func spawn() -> void:
	_available = false
	_hit = false
