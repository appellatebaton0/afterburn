@tool
class_name InputBlocker extends Node2D
# Prevents the player from Jumping/Dashing/Sliding
# or using gadgets within a certain area.

@export_group("Toggles")
@export var can_jump   := false
@export var can_slide  := false
@export var can_dash   := false
@export var can_gadget := false

enum Shape {CIRCLE, RECTANGLE}
@export_group("Area Settings")
@export var show_overlay := true:
	set(to):
		show_overlay = to
		queue_redraw()
@export var shape := Shape.CIRCLE:
	set(to):
		shape = to
		queue_redraw()
@export var dimensions := Vector2(1000., 1000.):
	set(to):
		dimensions = to
		queue_redraw()
		max_dim = max(dimensions.x, dimensions.y)
@export_storage var max_dim:float
@export var radius := 1000.0:
	set(to):
		radius = to
		queue_redraw()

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
	
	match shape:
		Shape.CIRCLE:
			return player_position.distance_to(global_position) <= radius
		Shape.RECTANGLE:
			return Utils.point_within_rect(player_position, Rect2(global_position - (dimensions / 2.), dimensions))
	
	return false

# Draw the debug overlay for where input gets blocked.
func _draw() -> void:
	
	# Only show in-editor when asked to.
	if not Engine.is_editor_hint() or not show_overlay: return
	
	var color := Color(1.0, 0.0, 0.0, 0.4)
	
	match shape:
		Shape.CIRCLE:
			draw_circle(Vector2.ZERO, radius, color)
		Shape.RECTANGLE:
			draw_rect(Rect2(-dimensions / 2.0, dimensions), color)
	
	
	
	
	
