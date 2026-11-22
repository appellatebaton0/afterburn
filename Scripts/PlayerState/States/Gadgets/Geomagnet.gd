class_name GeomagnetState extends HoverchipState
## Pulls in-range crystals towards the player (just sets them
## to follow). Movement similar to the Hoverchip, but more sluggish.

@export var magnet_radius := 450.0

func _notification(what: int) -> void:
	if what == NOTIFICATION_EXIT_TREE:
		print("Exiting tree?!")

func _player_physics_process(delta:float):
	
	if not is_current(): return
	
	super(delta)
	
	for crystal :Crystal in get_tree().get_nodes_in_group("Crystal"):
		
		# Make sure the crystal isn't already collected / following.
		if crystal.is_collected() or crystal.get_state() == Crystal.State.FOLLOWING:
			continue
		
		var dist := crystal.global_position.distance_to(_player.global_position)
		
		if dist <= magnet_radius:
			crystal.set_state(Crystal.State.FOLLOWING)
