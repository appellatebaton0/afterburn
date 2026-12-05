@tool
class_name TimeStop extends Polygon2D
## Slows time to a stop and waits for a specific input from the player whilest
## showing a certain tutorial overlay. 

## The layout to show via the TutorialOverlay during this stop.
@export var tutorial_layout :Dictionary[NodePath, Dictionary]


## The input that this stop is waiting for.
@export_enum("Jump", "Dash", "Slide", "Down") var disable_input :String

func _ready() -> void:
	
	if not Engine.is_editor_hint():
		color = Color.TRANSPARENT
	else:
		color = Color(1.0, 0.0, 0.0, 0.4)
	
	if polygon.is_empty():
		
		var new :PackedVector2Array
		for dir in [Vector2.ONE, Vector2(1., -1.), -Vector2.ONE, Vector2(-1., 1.)]:
			new.append(dir * 300.0)
		
		polygon = new


enum State {OFF, ON, DISABLED}
var _state = State.OFF

func _process(_delta: float) -> void:
	
	if Engine.is_editor_hint(): return
	
	match _state:
		State.OFF:
			
			# Off but should be on; turn on.
			if has_player():
				Engine.time_scale = 0.0000001
				_state = State.ON
				
				if tutorial_layout:
					TutorialOverlay.load_layout(tutorial_layout)
				
		State.ON:
			
			if should_disable():
				_state = State.DISABLED
				Engine.time_scale = 1.0
	
	# If not off, turn off if the player's outside the bounds.
	if _state != State.OFF:
		if not has_player():
			_state = State.OFF
			Engine.time_scale = 1.0
			
			if tutorial_layout:
				TutorialOverlay.close_overlay()


func should_disable() -> bool:
	
	if TutorialOverlay.is_tweening():
		return false
	
	return BufferedInput.is_pressed(disable_input, true)

## Returns whether the player is within this polygon.
func has_player() -> bool:
	
	if not GameState.player: return false
	
	var player_position := GameState.player.global_position
	
	return Geometry2D.is_point_in_polygon(to_local(player_position), polygon)
