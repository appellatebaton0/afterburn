@tool
class_name InputBlocker extends Polygon2D
# Prevents the player from doing any actions
# unless a TimeStop allows it.

## The timestops that can make exceptions to the block.
@export var time_stops :Array[TimeStop]

const DISPLAY_COLOR := Color(1.0, 0.56, 0.09, 0.18)

func _ready() -> void:
	if Engine.is_editor_hint():
		color = DISPLAY_COLOR
	else:
		color = Color.TRANSPARENT
	queue_redraw()

const BLOCKED_INPUTS := ["Jump", "Slide", "Dash", "Down"]

var was_blocking := false
func _process(_delta: float) -> void:
	
	if Engine.is_editor_hint(): return
	
	
	# If blocking, update the state.
	if within_block():
		
		was_blocking = true
		
		var disabled :Dictionary[String, bool]
		for input in BLOCKED_INPUTS:
			disabled[input] = true
		
		# Allow the disable input for a TimeStop if it has the player.
		for stop in time_stops:
			if stop.has_player() and not TutorialOverlay.is_tweening():
				disabled[stop.disable_input] = false
		
		for i in GameState.GADGET_EQUIP_LIMIT:
			BufferedInput.set_disable("Gadget" + str(i), true)
		
		for input in disabled:
			BufferedInput.set_disable(input, disabled[input])
		#Player.can_use_gadgets                 = false
		#PlatformingPlayerState.can_jump        = allowed["Jump"]
		#PlatformingPlayerState.can_passthrough = allowed["Down"]
		#DashingPlayerState.can_dash            = allowed["Dash"]
		#SlidingPlayerState.can_slide           = allowed["Slide"]
	
	# If supposed to stop blocking, do that.
	elif not within_block() and was_blocking:
		
		was_blocking = false
		
		for i in GameState.GADGET_EQUIP_LIMIT:
			BufferedInput.set_disable("Gadget" + str(i), false)
		
		for input in BLOCKED_INPUTS:
			BufferedInput.set_disable(input, false)

# Whether the player is within the bounds of this InputBlocker.
func within_block() -> bool:
	
	if not GameState.player: return false
	
	var player_position := GameState.player.global_position
	
	return Geometry2D.is_point_in_polygon(to_local(player_position), polygon)
