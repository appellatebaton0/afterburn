class_name EnergyConverterState extends PlayerState
## Snaps the player to the nearest level, and allows them
## to zip between them as a bolt of electricity. Each change
## in elevation gives them a minor speed boost.

## How close the player has to be to the target to snap.
const SNAP_MARGIN := 100.0

## How long it takes to transfer between layers.
@export var transfer_time := 0.3

## The max speed the player can go in this state.
@export var max_speed := 4500.0

## How fast the player accelerates in this state.
@export var accel := 500.0
## How much friction the player experiences in this state.
@export var friction := 300.0

## How much of a boost switching tracks earns the player.
@export var switch_boost := 300.0

## Hitboxes to enable once gadget's done.
@export var default_hitboxes :Array[Node]
## Hitboxes to enable when gadget starts.
@export var energy_hitboxes :Array[Node]

## The sprite displayed whilest in this state.
@export var sprite :CanvasItem

## Make the inputs for up and down.
@onready var up_input := BufferedInput.new("Jump", is_at_goal)
@onready var dn_input := BufferedInput.new("Down", is_at_goal)

var _level :int = 0:
	set(to):
		to = clampi(to, 1, 5)
		
		if to != _level and _player:
			
			_player.velocity.x += switch_boost
			
			_level = to

func get_target_y() -> float:
	return (_level - 0.5) * -SemiSolid.HEIGHT

func get_default_animation() -> String:
	return "Blank"

## Figure out the starting level from the player's starting position.
func on_enter(..._args:Array) -> void:
	
	var offset := 0.5 * -SemiSolid.HEIGHT
	
	_level = roundi((_player.global_position.y + offset) / -SemiSolid.HEIGHT)
	
	toggle_hitboxes(default_hitboxes, false)
	toggle_hitboxes(energy_hitboxes,  true)
	
	sprite.show()

func on_exit(..._args:Array) -> void:
	toggle_hitboxes(default_hitboxes, true)
	toggle_hitboxes(energy_hitboxes,  false)
	sprite.hide()

func _player_physics_process(delta:float):
	
	up_input.process(delta)
	dn_input.process(delta)
	
	if not is_current(): return
	
	
	var dist := distance_from_goal()
	
	## Simple "go HEIGHT units in TRANSFER_TIME seconds in SIGN(DIST) direction".
	## This isn't long enough to really warrant anything fancier.
	_player.velocity.y = sign(dist) * SemiSolid.HEIGHT / transfer_time
	
	## Snap to the goal pos if close enough
	if is_at_goal():
		
		# Snap
		_player.global_position.y = get_target_y()
		_player.velocity.y = 0.0
		
		# Allow changing to a different level.
		if   dn_input.just_pressed(): _level -= 1
		elif up_input.just_pressed(): _level += 1
	
	var acceleration := accel if _player.velocity.x < max_speed else friction
	_player.velocity.x = move_toward(_player.velocity.x, max_speed, acceleration * delta)

func distance_from_goal() -> float:
	if not _player: return INF
	return get_target_y() - _player.global_position.y

func is_at_goal() -> bool:
	return abs(distance_from_goal()) < SNAP_MARGIN

## Can always pass through semisolids.
func can_pass_semisolids() -> bool:
	return true

## The acceleration to use vertically, as derived from the
## kinematics equation dx = vi*t + 0.5 * a * t^2, solving for a.
func get_acceleration() -> float:
	var dx = SemiSolid.HEIGHT
	
	## vi is always 0, so we can ignore it.
	return dx / (0.5 * transfer_time * transfer_time)
