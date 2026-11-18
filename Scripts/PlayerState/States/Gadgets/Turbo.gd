class_name TurboGadget extends Gadget
## The player moves faster than normal, and without gravity;
## Use Up & Down to move vertically.

var _move_speed := 4700.
var _move_accel := 2800.

var _vert_speed := 2700.
var _vert_accel := 8000.

func _player_physics_process(delta:float):
	
	if not is_current(): return
	
	print("Runnin' Turbio")
	
	_player.velocity.x = move_toward(_player.velocity.x, _move_speed, delta * _move_accel)
	
	var vert_dir := Input.get_axis("Jump", "Down")
	
	print("dir: ", vert_dir)
	
	_player.velocity.y = move_toward(_player.velocity.y, vert_dir * _vert_speed, delta * _vert_accel)

## This state ignores semisolids always.
func can_pass_semisolids() -> bool:
	return true

func get_texture() -> Texture2D:  return preload("res://Assets/Textures/icon.svg")
func get_gadget_name() -> String: return "Turbo"
func get_material_cost() -> int:  return 3
func get_energy_step() -> int: return 0
func get_gadget_desc() -> String:
	return "This gadget allows you to break free of the limitations of gravity, and fly up and down for its duration."

func get_cooldown() -> float: return 18.0
func get_duration() -> float: return 9.0
