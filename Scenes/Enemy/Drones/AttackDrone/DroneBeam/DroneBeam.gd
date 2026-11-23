@tool
class_name DroneBeam extends AttackDrone
## A drone that shoots out a beam in both directions.

@onready var beam_collider :CollisionShape2D = $Hurtbox/BeamCollider
@onready var beam :CanvasItem = $Beam

# Turn on the beam collider + sprite.
func on_attack_start() -> void:
	
	beam_collider.disabled = false
	beam.visible           = true
	
	modulate.g = 1.0

# Turn off the beam collider + sprite.
func on_attack_end() -> void:
	
	beam_collider.disabled = true
	beam.visible           = false
	
	modulate.g = 1.0

## Beam drones always spawn in the higher layers. 
func get_new_offset() -> int:
	return randi_range(2, SemiSolid.MAX_HEIGHT_INDEX + 1 - size) 
