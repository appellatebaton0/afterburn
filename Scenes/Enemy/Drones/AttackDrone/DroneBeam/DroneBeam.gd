@tool
class_name DroneBeam extends AttackDrone
## A drone that shoots out a beam in both directions.

@onready var beam_collider :CollisionShape2D = $Hurtbox/BeamCollider
@onready var beam :Polygon2D = $Beam

# Turn on the beam collider + sprite.
func on_attack_start() -> void:
	beam_collider.disabled = false

# Turn off the beam collider + sprite.
func on_attack_end() -> void:
	beam_collider.disabled = true

func _process(delta: float) -> void:
	super(delta)
	
	if Engine.is_editor_hint(): return
	
	beam.scale.x = move_toward(beam.scale.x, float(_attacking), delta * 5.0)
	beam_collider.scale.x = beam.scale.x

## Beam drones always spawn in the higher layers. 
func get_new_offset() -> int:
	return randi_range(2, SemiSolid.MAX_HEIGHT_INDEX + 1 - size) 
