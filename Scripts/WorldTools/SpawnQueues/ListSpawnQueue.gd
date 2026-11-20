class_name ListSpawnQueue extends SpawnQueue
## A SpawnQueue that uses one of the List classes (like a Bag or 
## WeightedList) to get a random PackedScene for each new spawn.
## NOTE: Since objects in the queue are reused by default, they 
## need to be freed by themselves for there to be true randomness.

var _list :List 

func get_instance_scene() -> PackedScene:
	# Assumes the list is all PackedScenes.
	# If not, we've got bigger problems.
	return _list.pick_item() 

func _init(list :List,
		   spawn_distance :float = -1, despawn_offset :float = -1,   
		   spawn_offset   :float = -1, spawn_variance :float = -1) -> void:
	_list = list
	super(spawn_distance, despawn_offset, spawn_offset, spawn_variance)
