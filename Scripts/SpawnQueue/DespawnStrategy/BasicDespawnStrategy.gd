class_name BasicDespawnStrategy extends DespawnStrategy
## Just despawn it if it's some distance from where it spawned
## (ideally more than the screen length at its largest).

@export var despawn_offset :float = 24000.0

func should_despawn(instance :Node2D, distance :float):
	
	
	var _can_despawn := true
	
	# Allow instances to dictate whether they can despawn via a [can_despawn]
	# method. No method = can always despawn.
	if instance.has_method("can_despawn"):
		_can_despawn = instance.call("can_despawn")
	
	#if instance.name == "@CharacterBody2D@106":
		#print("Trying to despawn -> ", _can_despawn, " \n\t ", instance.global_position.x, " vs ", distance - despawn_offset)
	
	return instance.global_position.x < distance - despawn_offset and _can_despawn
