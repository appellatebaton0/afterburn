@tool
class_name SpawnQueue extends Resource
## Defines the rules for and manages the spawning of some
## category of objects (ie, Drones).

@export var despawn_strategy  :DespawnStrategy
@export var offset_strategy   :OffsetStrategy
@export var instance_strategy :InstanceStrategy

## The distance the next object will be spawned at.
var _distance :float


func _init() -> void:
	# If we don't defer, the export variables
	# won't be ready in time and everything is broken.
	call_deferred("_ready")

func _ready() -> void:
	
	## Make sure we at least *have* strategies,
	## even though something's already very wrong
	## if none exist.
	if despawn_strategy == null:
		despawn_strategy = BasicDespawnStrategy.new()
	if offset_strategy == null:
		offset_strategy = BasicOffsetStrategy.new()
	if instance_strategy == null:
		instance_strategy = ArrayInstanceStrategy.new()
	
	_distance += offset_strategy.get_offset()

func update(distance :float, world :World) -> void:
	
	## If we should spawn a new one, do that,
	## and set it up.
	while should_spawn(distance):
		
		var inst := instance_strategy.get_new_instance()
		
		# Setup the parent.
		world.ensure_parent(inst)
		
		# Do other general setup.
		if inst.has_method("setup"):
			inst.call("setup", _distance, world)
		
		if not inst.has_method("is_available"):
			inst.set_meta("available", false)
		
		# Update distance.
		_distance += offset_strategy.get_offset()
		
	## Make sure none of the existing objects should be despawned.
	## the objects have to have [method despawn] to work.
	for object in instance_strategy.get_objects():
		if despawn_strategy.should_despawn(object, distance):
			
			if not object.has_method("is_available"):
				object.set_meta("available", true)
			
			if object.has_method("despawn"): 
				object.call("despawn")

func should_spawn(dist :float) -> bool:
	return dist > _distance
