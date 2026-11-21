class_name SapperGadget extends PlayerState
## Simplified platformer, where the player will sap
## energy from the robots if they get in range.

var _sap_radius := 1800.0

func _player_physics_process(_delta:float):
	
	if not is_current(): return
	
	## For every enemy.
	for enemy :Enemy in get_tree().get_nodes_in_group("Enemy"):
		
		## If they're within range.
		if enemy.global_position.distance_to(_player.global_position) <= _sap_radius:
			
			## Try to kill the enemy, and gain energy if sucessful.
			if enemy.kill():
				GameState.change_energy(1.0)

func get_texture() -> Texture2D:  return null
func get_gadget_name() -> String: return "Sapper"
func get_material_cost() -> int:  return 3
func get_energy_step() -> int: return 2
func get_gadget_desc() -> String:
	return "This gadget will sap energy away from any nearby enemies, decommissioning them."

func get_cooldown() -> float: return 18.0
func get_duration() -> float: return 9.0
