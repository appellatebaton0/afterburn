class_name ArrayInstanceStrategy extends InstanceStrategy
## Literally just pick a random scene from an array.
## It's not that hard.

@export var _options :Array[PackedScene]

func decide_scene() -> PackedScene:
	return _options.pick_random()
