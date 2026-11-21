class_name TestGadget4 extends PlayerState

func get_texture() -> Texture2D:  return null
func get_gadget_name() -> String: return "Test Gadget"
func get_gadget_desc() -> String: return ""
func get_material_cost() -> int:  return 3
func get_energy_step() -> int: return 0

func get_cooldown() -> float: return 10.0
func get_duration() -> float: return 3.0

func _player_physics_process(_delta:float):
	
	if not is_current(): return
	
	_player.velocity.y = (randf() - 0.5) * 800.0
