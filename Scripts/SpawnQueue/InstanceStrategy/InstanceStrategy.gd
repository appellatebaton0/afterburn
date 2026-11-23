@abstract class_name InstanceStrategy extends Resource
## Provides a single method (get_new_instance) to manage finding
## an instance to spawn at a given point. Completely contains
## object pooling as well.

## Returns an instance to be spawned.
func get_new_instance() -> Node2D:
	
	# Decide the scene to spawn from.
	var scene := decide_scene()
	
	# Look in the existing objects for an available copy of that scene.
	for object in _objects:
		# Only allow available objects from the same scene.
		if is_obj_available(object) and \
		   object.scene_file_path == scene.resource_path:
			return object # Found one! Reuse it.
	
	# Otherwise, make a new instance from the scene.
	
	var new := scene.instantiate()
	
	_objects.append(new)
	
	return new

## Decide which scene to spawn from.
@abstract func decide_scene() -> PackedScene 

## All the objects currently spawned by this [InstanceStrategy].
var _objects :Array[Node]

# Getter for the above.
func get_objects() -> Array[Node]:
	return _objects

## Returns whether a given object is available to reuse.
static func is_obj_available(object :Node) -> bool:
	
	# Try to use the function.
	if object.has_method("is_available"): 
		return object.call("is_available")
	
	# Use metadata if it doesn't have a function.
	return object.get_meta("available", false)
