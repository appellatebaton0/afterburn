class_name BasicDespawnStrategy extends DespawnStrategy
## Just despawn it if it's some distance from where it spawned
## (ideally more than the screen length at its largest).

@export var despawn_offset :float = 18000.0

func should_despawn(instance :Node2D, distance :float):
	return instance.global_position.x < distance - despawn_offset and InstanceStrategy.is_obj_available(instance)
