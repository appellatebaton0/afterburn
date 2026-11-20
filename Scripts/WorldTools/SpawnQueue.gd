@abstract class_name SpawnQueue extends RefCounted
## A minor data-storing class that recognizes when to spawn something new
## based on distance travelled.

const DEFAULT_SPAWN_DISTANCE := 6000.0
const DEFAULT_SPAWN_VARIANCE := 1200.0

## The next distance to spawn an object at.
var _spawn_distance :float
## The variance added to the spawn distance on spawn,
## to make things seem more natural.
var _spawn_variance :float
## The offset from the _spawn_distance that objects 
## are despawned at. Negative.
var _despawn_offset :float
## How far apart objects spawn.
var _offset :float
## The pool of spawned objects.
var _objects :Array[Node2D]

## Some default stuff all SpawnQueues need.
func _init(spawn_distance :float = -1, despawn_offset :float = -1,   
		   spawn_offset   :float = -1, spawn_variance :float = -1) -> void:
	_spawn_distance = spawn_distance if spawn_distance != -1 else DEFAULT_SPAWN_DISTANCE
	_despawn_offset = despawn_offset if despawn_offset != -1 else _spawn_distance * 3.0
	_spawn_variance = spawn_variance if spawn_variance != -1 else DEFAULT_SPAWN_VARIANCE
	_offset         = spawn_offset   if spawn_offset   != -1 else DEFAULT_SPAWN_DISTANCE

## Get a PackedScene used to make a new scene.
@abstract func get_instance_scene() -> PackedScene

func update(distance :float, world :World) -> void:
	
	## If we should spawn a new one, do that,
	## and set it up.
	while should_spawn(distance):
		
		
		var inst := find_instance()
		
		# Setup the parent.
		world.ensure_parent(inst)
		
		# Do other general setup.
		if inst.has_method("setup"):
			inst.call("setup", _spawn_distance, world)
		
		if not inst.has_method("is_available"):
			inst.set_meta("available", false)
		
		# Update distance.
		_spawn_distance += _offset + (_spawn_variance * 2 * (randf() - 0.5))
		
	## Make sure none of the existing objects should be despawned.
	## the objects have to have [method despawn] to work.
	for object in _objects:
		if should_despawn(object):
			
			if not object.has_method("is_available"):
				object.set_meta("available", true)
			
			if not object.has_method("despawn"): 
				continue
			object.call("despawn")

## Returns whether a new object should be spawned, 
## given a distance travelled.
func should_spawn(dist :float) -> bool:
	return dist > _spawn_distance

## Find a usuable instance of the object.
func find_instance() -> Node2D:
	
	# Look in the existing ones first.
	# They have to have a [method available] to work.
	for object in _objects:
		if is_obj_available(object):
			return object
		
	
	var new := get_instance_scene().instantiate()
	
	_objects.append(new)
	
	## Use metadata if it doesn't have a function.
	if not new.has_method("is_available"):
		new.set_meta("available", false)
	
	# None found, return a new instance.
	return new

static func is_obj_available(object :Node) -> bool:
	
	# Try to use the function.
	if object.has_method("is_available"): 
		return object.call("is_available")
	
	# Use metadata if it doesn't have a function.
	return object.get_meta("available", false)

## Returns whether a given object should be 'despawned'.
func should_despawn(object :Node2D) -> bool:
	
	var is_under_bound := object.global_position.x < _spawn_distance - absf(_despawn_offset)
	var is_available := is_obj_available(object)
	
	return is_under_bound and is_available
