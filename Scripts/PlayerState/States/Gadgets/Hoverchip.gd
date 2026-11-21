class_name Hoverchip extends PlatformingPlayerState
## The player moves faster than normal, and can freely 
## navigate vertically without gravity.

@export_group("Vertical", "vert_")
@export var vert_speed := 2500.
@export var vert_accel := 22000.

func _player_physics_process(delta:float):
	
	if not is_current(): return
	
	manage_accel(delta)
	
	if _slide_state.just_pressed():
		_transition(_slide_state, self, "Temporary")
	
	manage_gravity(delta)

## Do the flying as part of gravity so sliding, for example, will handle it as well.
func manage_gravity(delta :float) -> void:
	
	var vert_dir := Input.get_axis("Jump", "Down")
	
	_player.velocity.y = move_toward(_player.velocity.y, vert_dir * vert_speed, delta * vert_accel)

## This state ignores semisolids always.
func can_pass_semisolids() -> bool:
	return true
