@tool
class_name InputBlocker extends Polygon2D
# Prevents the player from Jumping/Dashing/Sliding
# or using gadgets within a certain area.

@export_group("Toggles")
@export var can_jump   := false
@export var can_slide  := false
@export var can_dash   := false
@export var can_gadget := false
@export var can_pass   := false

const DISPLAY_COLOR := Color(1.0, 0.56, 0.09, 0.18)

func _ready() -> void:
	if Engine.is_editor_hint():
		color = DISPLAY_COLOR
	else:
		color = Color.TRANSPARENT

var was_blocking := false
func _process(_delta: float) -> void:
	
	if Engine.is_editor_hint(): return
	
	
	# If supposed to start blocking, do that.
	if within_block() and not was_blocking:
		
		
		print(self, " Blocking.")
		
		was_blocking = true
		
		Player.can_use_gadgets          = can_gadget
		PlatformingPlayerState.can_jump = can_jump
		DashingPlayerState.can_dash     = can_dash
		SlidingPlayerState.can_slide    = can_slide
	
	# If supposed to stop blocking, do that.
	elif not within_block() and was_blocking:
		
		print(self, " Unblocking.")
		
		was_blocking = false
		
		Player.can_use_gadgets          = true
		PlatformingPlayerState.can_jump = true
		DashingPlayerState.can_dash     = true
		SlidingPlayerState.can_slide    = true

# Whether the player is within the bounds of this InputBlocker.
func within_block() -> bool:
	
	var player_position := GameState.player.global_position
	

	
	return Geometry2D.is_point_in_polygon(to_local(player_position), polygon)
