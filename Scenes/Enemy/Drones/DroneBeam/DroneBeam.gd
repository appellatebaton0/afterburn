@tool
class_name DroneBeam extends Drone
## A drone that shoots out a beam in both directions.

@onready var beam_collider :CollisionShape2D = $Hurtbox/BeamCollider
@onready var beam :CanvasItem = $Beam
@onready var warning :Control = $Warning

## Show the warning on the edge of the screen [warning_offset]
## seconds before the drone is onscreen.
@export var warning_offset := 2.0
## Turn on the beam [start_offset] seconds after coming onscreen.
@export var start_offset := 1.2
## Turn off the beam [end_offset] seconds after turning on.
@export var end_offset := 0.8

var _transition_timer := 0.0:
	set(to):
		if _transition_timer > 0 and to == 0:
			transition()
		_transition_timer = to

## The states the beam can be in.
enum State {OFF, INCOMING, ON, OUTGOING}
var _state := State.OFF

func _process(delta: float) -> void:
	
	super(delta)
	
	update_warning_indicator()
	
	match _state:
		State.OFF:
			if Camera.is_point_onscreen(global_position) and _transition_timer == 0.0:
				_transition_timer = start_offset
		State.INCOMING:
			# TODO: Play and wait for the animation.
			_state = State.ON
		State.ON:
			if _transition_timer == 0.0:
				_transition_timer = end_offset
			if not Camera.is_point_onscreen(global_position):
				_state = State.OUTGOING
		State.OUTGOING:
			# TODO: Play and wait for the animation.
			pass # Don't reset state - only one beam per spawn.
	
	_transition_timer = move_toward(_transition_timer, 0.0, delta)
	
	beam_collider.disabled = _state != State.ON
	beam.visible           = _state == State.ON
	
	modulate.g = 0.0 if _state == State.ON else 1.0

## Transitioning to the next state is literally just moving the index up one.
## Cannot go from State.OUTGOING back to State.OFF to prevent looping.
func transition() -> void:
	_state = clampi(_state + 1, 0, 3) as State

## Updates the position & visibility of the warning label.
func update_warning_indicator() -> void:
	
	var rect := Camera.get_camera_rect()
	
	# Put at the edge of the screen at the drone's height.
	warning.global_position = Vector2(rect.position.x + rect.size.x, global_position.y)
	
	# Offset by size so it's onscreen.
	warning.global_position -= warning.size * Vector2(1.0, 0.5)
	
	warning.visible = global_position.x > rect.position.x + rect.size.x

## Also reset state during setup.
func setup(distance :float, world :World) -> void:
	super(distance, world)
	_state = State.OFF

## Beam drones always spawn in the higher layers. 
func get_new_offset() -> int:
	return randi_range(2, SemiSolid.MAX_HEIGHT_INDEX + 1 - size) 
