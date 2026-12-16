@tool @abstract 
class_name AttackDrone extends Drone
## A drone that attacks for some period of time after being 
## onscreen for some period of time (ie, DroneBeam and DroneBomb).

## Turn on the beam [start_offset] seconds after coming onscreen.
@export var start_offset := 1.2
## Turn off the beam [end_offset] seconds after turning on.
@export var end_offset := 0.8

@export_group("Warning")
## An optional warning indicator for the drone being about to come onscreen.
@export var warning :Control
## Show the warning on the edge of the screen [warning_offset]
## seconds before the drone is onscreen.
@export var warning_offset := 2.0

@onready var _timer :Timer = make_timer()

var _attacking :bool = false

func make_timer() -> Timer:
	var new = Timer.new()
	new.one_shot = true
	add_child(new)
	
	return new

var _fired := false

func _process(delta: float) -> void:
	
	if Engine.is_editor_hint(): return
	
	super(delta)
	
	update_warning_indicator()
	
	if Camera.is_point_onscreen(global_position):
		fire()

## Fire the attack.
func fire() -> void:
	
	# Only allow this to be called once per spawn, 
	# so it doesn't override itself / fire multiple times.
	if _fired: return
	_fired = true
	
	# Wait for [start_offset] seconds.
	_timer.start(start_offset)
	await _timer.timeout
	
	# TODO: Play and wait for the incoming animation.
	
	# Do the actual attack.
	on_attack_start()
	_attacking = true
	
	# Wait for [end_offset] seconds.
	_timer.start(end_offset)
	await _timer.timeout
	
	# Clean up the attack.
	on_attack_end()
	_attacking = false

@abstract func on_attack_start() -> void
@abstract func on_attack_end() -> void

## Updates the position & visibility of the warning label.
func update_warning_indicator() -> void:
	
	if not warning: return
	
	var rect := Camera.get_camera_rect()
	
	# Put at the edge of the screen at the drone's height.
	warning.global_position = Vector2(rect.position.x + rect.size.x, global_position.y)
	
	# Offset by size so it's onscreen.
	warning.global_position -= warning.size * Vector2(1.0, 0.5)
	
	warning.visible = global_position.x > rect.position.x + rect.size.x

## Also reset state during setup.
func setup(distance :float, world :World) -> void:
	super(distance, world)
	_fired = false
