@tool
class_name Crystal extends Node2D
## A crystal that the player can pick up, which restores energy.

## The height of the crystal.
const HEIGHT := 364.0

signal collected # Emits when the crystal is collected.

## The sprite for this crystal.
@onready var _sprite :Node2D = $Sprite
## The particle emitter for this crystal.
@onready var particles :GPUParticles2D = $Sprite/GPUParticles2D
## The sfx to play when this crystal is picked up.
@onready var player :AudioStreamPlayer2D = $Pickup

## The amount of energy this crystal is worth.
@export var energy :float = 1.5

## When the player is this close to the crystal, it'll be collected.
@export var collection_radius :float = 430.:
	set(to):
		collection_radius = to
		queue_redraw()

## Once the player gets this close to the crystal, it'll follow 
## them with increasingly high speed until it catches them.
@export var follow_radius :float = 900.:
	set(to):
		follow_radius = to
		queue_redraw()
## How fast the crystal moves to start.
@export var follow_starting_speed :float = 496.
## How fast the crystal speeds up while following the player.
@export var follow_acceleration :float = 45.
var _follow_speed := follow_starting_speed

## When the player is this close to the crystal, it'll visually move a bit towards them.
@export var ease_radius :float = 1700.:
	set(to):
		ease_radius = to
		queue_redraw()
## How many units it moves towards the player by.
@export var ease_amount :float = 128.
## The halflife for the easing.
@export var ease_halflife :float = 0.3

## Do a basic state machine for the crystal.
enum State {STILL, EASING, FOLLOWING}
var _state := State.STILL

func get_state() -> State:
	return _state
func set_state(to :State):
	_state = to

## Whether this crystal's been collected already.
var _collected := false

func is_collected() -> bool: 
	return _collected

func _process(delta: float) -> void:
	
	if Engine.is_editor_hint(): return # In-game only.
	
	## Resets.
	if _state != State.EASING:
		var t := Utils.get_halflife_weight(0.6, delta)
		_sprite.position = _sprite.position.slerp(Vector2.ZERO, t)
	if _state != State.FOLLOWING:
		_follow_speed = follow_starting_speed
	
	# Particle togglin'
	particles.emitting = _state == State.STILL
	
	# State machine!
	match _state:
		State.STILL:
			
			## Transition to easing if possible.
			if player_distance() <= ease_radius:
				_state = State.EASING
				return
			
		State.EASING:
			
			## Transition to following if possible.
			if player_distance() <= follow_radius:
				_state = State.FOLLOWING
				return
			
			if not GameState.player: return # Player must exist.
			
			# Ease the sprite towards the player.
			
			
			var dir := global_position.direction_to(GameState.player.global_position)
			
			var t := Utils.get_halflife_weight(ease_halflife, delta)
			
			_sprite.position = _sprite.position.slerp(dir * ease_amount, t)
			
		State.FOLLOWING:
			
			## Collect if possible.
			if player_distance() <= collection_radius:
				collect()
				return
			
			if not GameState.player: return # Player must exist.
			
			# Move towards the player.
			
			global_position = global_position.move_toward(GameState.player.global_position, _follow_speed * delta)
			
			# Speed up.
			_follow_speed += follow_acceleration

func collect() -> void: 
	
	if _collected: return
	
	## Tell the GameState we got some energy.
	GameState.change_energy(energy)
	
	collected.emit()
	
	_collected = true
	
	player.play()
	
	_sprite.hide() # Hides, for reuse later.

# Can't despawn Crystals that are going to be collected in the future.
func can_despawn() -> bool:
	return _state != State.FOLLOWING and not _collected

func player_distance() -> float:
	
	if not GameState.player:
		return INF
	
	return GameState.player.global_position.distance_to(global_position)

## Draw some editor things for the radii.
func _draw() -> void:
	
	if not Engine.is_editor_hint(): return
	
	draw_circle(Vector2.ZERO, collection_radius, Color(1, 0.0, 0.0, 0.4), false, 45.0)
	draw_circle(Vector2.ZERO, follow_radius,     Color(0, 1.0, 0.0, 0.4), false, 45.0)
	draw_circle(Vector2.ZERO, ease_radius,       Color(1, 1.0, 0.0, 0.4), false, 45.0)

## Set up this crystal at some distance.
func setup(distance :float, world :World) -> void:
	
	if not world: return
	
	# Figure out how high to place this to be atop
	# a random semisolid at this distance.
	var semisolid_offset := -SemiSolid.HEIGHT * (world.get_random_semisolid_height(distance) + 1)
	
	# Place it where it should be.
	position.x = distance
	position.y = -Crystal.HEIGHT + semisolid_offset
