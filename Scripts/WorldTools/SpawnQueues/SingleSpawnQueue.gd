class_name SingleSpawnQueue extends SpawnQueue
## A SpawnQueue for some singular scene.

## Literally just return the set given scene.
func get_instance_scene() -> PackedScene:
	return _instance_scene

var _instance_scene :PackedScene

# Require the scene used as a parameter, and store it for reference.
func _init(instance_scene :PackedScene,
		   spawn_distance :float = -1, despawn_offset :float = -1,   
		   spawn_offset   :float = -1, spawn_variance :float = -1) -> void:
	super(spawn_distance, despawn_offset, spawn_offset, spawn_variance)
	_instance_scene = instance_scene
