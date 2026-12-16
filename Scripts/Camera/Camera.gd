class_name Camera extends Camera2D
## The game's camera. Keeps the player completely onscreen,
## and shows most of the upcoming danger.

## The node this camera is following. The player.
@export var target :CharacterBody2D

## The ideal location of the player onscreen, as an offset from the bottom left corner.
@export var screen_offset := Vector2(2200, -1270)
@export var dead_offset := Vector2(1100, -1200)

## Controls how far ahead of the player the camera shows. The camera shows where
## the player will be after this number of seconds.
@export var view_distance_seconds := 3.0

## The min and max clamps on the zoom.
@export var zoom_clamps := Vector2(0.11, 0.2)
## The halflife used for the zoom easing.
@export var zoom_halflife := 0.5

## The halflife used for the vertical easing.
@export var vert_halflife := 1.5

var next_x := 0.0
var time := 0.0
var _offset :Vector2 = screen_offset
var y_target :float = -INF

# Make this the game-wide camera.
func _init() -> void:
	GameState.camera = self


func _process(delta: float) -> void:
	
	
	if not target: 
		global_position = Vector2.ZERO
		return
	
	for item in _camera_shakes:
		item.update(delta)
	
	# Get some frame-independed weights for lerping. (Halfway to goal after 0.5 seconds).
	var zoom_t := Utils.get_halflife_weight(zoom_halflife, delta)
	
	## Update the zoom amount.
	zoom = lerp(zoom, get_target_zoom(), zoom_t)
	
	## Get the camera rect for the new zoom.
	var rect := get_camera_rect(self)
	
	var vert_t := Utils.get_halflife_weight(vert_halflife, delta)
	
	if target.is_on_floor() or is_inf(y_target):
		y_target = (target.global_position.y + (rect.size.y / 4.)) / 2.0
	
	global_position = Vector2(target.global_position.x, lerp(global_position.y, y_target, vert_t))
	
	## Move the offset so the camera always shows the bottom left corner + the screen offset.
	## NOTE: Lerping this causes the player to go offscreen when [zoom] changes too fast, so it's just set.
	offset = (Vector2(0.5, -0.5) * rect.size) - get_screen_offset(delta) + get_shake_offset()

## -- Camera Shake -- ## 

## Camera shake is stored as.
var _camera_shakes :Array[CameraShake]

class CameraShake extends RefCounted:
	var _duration :float # How long the shake lasts.
	var _severity :float # How strong the shake is.
	var _interval :float # The interval between the shake updating.
	var _remaints :float # The remaining time in the timer for the above.
	var _vector :Vector2 # The last calculated vector of this shake's offset.
	
	func _init(duration :float, severity :float, interval :float) -> void:
		restart(duration, severity, interval)
	
	func restart(duration :float, severity :float, interval :float) -> void:
		_duration = duration
		_severity = severity
		_interval = interval
		_remaints = _interval
		_update_vector()
	
	func update(delta :float) -> void:
		
		if is_done(): return
		
		_duration = move_toward(_duration, 0.0, delta)
		_remaints = move_toward(_remaints, 0.0, delta)
		
		if _remaints == 0.0:
			_update_vector()
			
			_remaints = _interval
	
	func is_done() -> bool:
		return _duration <= 0.0
	
	func _update_vector() -> void:
		_vector = (Vector2(randf(), randf()) - (Vector2.ONE * 0.5)) * 2. * _severity
	
	func get_vector() -> Vector2:
		return _vector
	
	func compare(to :CameraShake):
		return _severity > to._severity
	
	func _to_string() -> String:
		return str(_duration) + ":" + str(_severity)

static func shake(duration :float, severity :float, interval :float, camera :Camera = GameState.camera):
	
	if not camera: return
	
	# Use existing ones.
	for item in camera._camera_shakes:
		if item.is_done():
			item.restart(duration, severity, interval)
			return
	
	var new := CameraShake.new(duration, severity, interval)
	camera._camera_shakes.append(new)

## Get the current strongest shake, and return a vector with its severity.
## also, tick down all the timers.
func get_shake_offset() -> Vector2:
	
	var best :CameraShake = null
	
	for item in _camera_shakes:
		if item.is_done(): continue
		
		if best == null or item.compare(best):
			best = item
	
	# No camera shakes, no offset.
	if not best: return Vector2.ZERO
	
	return best.get_vector() 

## -- Helper Functions -- ##

## Get the bounds of what the camera is showing.
static func get_camera_rect(with :Camera2D = GameState.camera) -> Rect2:
	
	if with == null: return Rect2(Vector2.ZERO, Vector2.ZERO)
	
	var rect := with.get_viewport_rect()
	
	rect.size /= (with.zoom)
	rect.position -= (rect.size / 2)
	
	rect.position += (with.position + with.offset)
	
	return rect

## Get whether a given global point is onscreen.
static func is_point_onscreen(point :Vector2, camera :Camera = GameState.camera):
	return Utils.point_within_rect(point, get_camera_rect(camera))


## Get the amount the camera should currently be zoomed in by.
func get_target_zoom() -> Vector2:
	
	## Hard-coded zoom for when the target is disabled
	## (ie, the very start of the game whilest it's loaded).
	if target.process_mode == PROCESS_MODE_DISABLED:
		return Vector2.ONE * 0.5
	
	# Don't update the zoom if the tree is paused.
	if get_tree().paused:
		return zoom
	
	# Two points should be kept on screen; Where the player is,
	# and where the player will be in [view_distance_seconds] seconds.
	# Both are offset horizontally by the screen offset.
	var _left_bound := target.global_position.x - screen_offset.x
	var _right_bound := target.global_position.x + absf(target.velocity.x * view_distance_seconds) + screen_offset.x
	
	# Figure out what the zoom needs to be to fit both onscreen.
	var _target_zoom := get_viewport_rect().size.x / (_right_bound - _left_bound)
	
	# Make sure the zoom is within acceptable bounds.
	_target_zoom = clampf(_target_zoom, zoom_clamps.x, zoom_clamps.y)
	
	# Turn the float into a vector; the zoom axes are always the same.
	return _target_zoom * Vector2.ONE

## Draw the bounds of the screen in global space.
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

## Get the offset of the camera from the corner of the player.
func get_screen_offset(delta :float) -> Vector2:
	
	## Hard-coded screen offset for when the target is disabled
	## (ie, the very start of the game whilest it's loaded).
	if target.process_mode == PROCESS_MODE_DISABLED:
		_offset = get_camera_rect(self).size / Vector2(2. ,-2.) + Vector2(190., 420.)
		return _offset
		
	var to_offset :Vector2
	
	# If in the run, use the regular screen offset.
	if GameState.in_run or not GameState.player:
		to_offset = screen_offset  
	
	# Otherwise, use the one for being dead.
	else:
		# The dead_offset's Y is relative to the player's Y.
		to_offset = dead_offset - Vector2(0, GameState.player.global_position.y)
	
	# Get the T value.
	var t := Utils.get_halflife_weight(1.5, delta / Engine.time_scale)
	
	# Lerp to the target offset.
	_offset = lerp(_offset, to_offset, t)
	
	# Return it.
	return _offset
