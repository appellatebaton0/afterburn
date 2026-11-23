class_name ListInstanceStrategy extends InstanceStrategy
## Delegate to one of the fancy List Resources to pick an
## instance. Much more controllable!

@export var _list :List

func decide_scene() -> PackedScene:
	return _list.pick_item()
