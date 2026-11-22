class_name Camera extends Camera2D
## The game's camera. Keeps the player completely onscreen,
## and shows most of the upcoming danger.

## The node this camera is following. The player.
@export var target :CharacterBody2D

## The ideal location of the player onscreen, as an offset from the bottom left corner.
@export var screen_offset := Vector2(2200, -1270)
@export var dead_offset := Vector2(1100, -1200)
var _offset :Vector2 = screen_offset

## Get the offset of the camera from the corner of the player.
func get_screen_offset(delta :float) -> Vector2:
	
	var to_offset :Vector2
	
	# If in the run, use the regular screen offset.
	if GameState.in_run:
		to_offset = screen_offset  
	
	# Otherwise, use the one for being dead.
	else:
		# The dead_offset's Y is relative to the player's Y.
		to_offset = dead_offset - Vector2(0, GameState.player.global_position.y)
	
	# Get the T value.
	var t := Utils.get_halflife_weight(1.5, delta)
	
	# Lerp to the target offset.
	_offset = lerp(_offset, to_offset, t)
	
	# Return it.
	return _offset

## Controls how far ahead of the player the camera shows. The camera shows where
## the player will be after this number of seconds.
@export var view_distance_seconds := 3.0

var next_x := 0.0
var time := 0.0

var t_zoom:Vector2
func _process(delta: float) -> void:
	
	if not target: 
		global_position = Vector2.ZERO
		return
	
	## TEST: Data for the visual line that shows the camera is showing 
	## the correct distance based on [view_distance_seconds]
	time += delta
	if time > view_distance_seconds:
		time = 0.0
		next_x = target.global_position.x + (target.velocity.x * view_distance_seconds)
	
	# Get some frame-independed weights for lerping. (Halfway to goal after 0.1 seconds).
	var t := Utils.get_halflife_weight(0.5, delta)
	
	global_position = Vector2(target.global_position.x, 0.0)
	
	## Update the zoom amount.
	zoom = lerp(zoom, get_target_zoom(), t)
	
	## Make sure the camera doesn't zoom out or in too much.
	zoom = zoom.clampf(0.11, 0.2)
	
	## Get the camera rect for the new zoom.
	var rect := get_camera_rect(self)
	
	## Move the offset so the camera always shows the bottom left corner + the screen offset.
	## NOTE: Lerping this causes the player to go offscreen when [zoom] changes too fast, so it's just set.
	offset = (Vector2(0.5, -0.5) * rect.size) - get_screen_offset(delta)
	
	#queue_redraw()

## Get the bounds of what the camera is showing.
static func get_camera_rect(with :Node) -> Rect2:
	var cam :Camera2D
	
	if with is Camera2D:
		cam = with
	else:
		cam = with.get_viewport().get_camera_2d()
	
	var rect := cam.get_viewport_rect()
	
	rect.size /= (cam.zoom)
	rect.position -= (rect.size / 2)
	
	rect.position += (cam.position + cam.offset)
	
	return rect

## Get the amount the camera should currently be zoomed in by.
func get_target_zoom() -> Vector2:
	# Two points should be kept on screen; Where the player is,
	# and where the player will be in [view_distance_seconds] seconds.
	# Both are offset horizontally by the screen offset.
	var _left_bound := target.global_position.x - screen_offset.x
	var _right_bound := target.global_position.x + absf(target.velocity.x * view_distance_seconds) + screen_offset.x
	
	# Figure out what the zoom needs to be to fit both onscreen.
	var _target_zoom := get_viewport_rect().size.x / (_right_bound - _left_bound)
	
	# Turn the float into a vector; the zoom axes are always the same.
	return _target_zoom * Vector2.ONE

#func _draw() -> void:
	#var rect := get_camera_rect(self)
	#
	#rect.position -= position
	#
	#if target:
		#var a := to_local(target.global_position)
		#draw_line(a + 10000 * Vector2.UP, a + 10000 * Vector2.DOWN, Color.RED, 8.0)
		#
		#draw_rect(rect, Color.RED, false, 17.0)
		#
		#draw_line(Vector2(next_x, -100.0) - position, Vector2(next_x, 100) - position, Color.AQUA, 5.0)
		#
		#draw_circle(Vector2(target.global_position.x + (target.velocity.x * view_distance_seconds), 0) - position, 20.0, Color.REBECCA_PURPLE, false, 10.0)
