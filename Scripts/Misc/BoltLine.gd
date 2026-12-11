@tool
class_name BoltLine extends Line2D
## Creates a trail as its global_position changes.

@export var interval := 0.01

@export var snap_step := 60.0
@export var snap_variance := 20.0

var _timer := 0.0
var _last_position :Vector2

var _position_delta :Vector2

func _ready() -> void:
	_last_position = global_position

func _process(delta: float) -> void:
	
	
	_position_delta = _last_position - global_position
	_last_position = global_position
	
	if not visible: return
	
	# Effectively make the points in global space instead of local space.
	for i in get_point_count():
		set_point_position(i, get_point_position(i) + _position_delta)
	
	_timer += delta
	
	if _timer >= interval:
		
		register_position()
		
		_timer = 0

## Register the current global position to the list.
func register_position() -> void:
	
	var _points := Array(points)
	
	_points.pop_front()
	
	if snap_step <= 0.0:
		_points.append(Vector2.ZERO)
	
	else:
		
		var from :Vector2 = _points.back()
		var additor := -from
		
		var variance := randf() * snap_variance
		
		additor = additor.normalized() * (roundf((additor.distance_to(Vector2.ZERO) + variance) / snap_step) * snap_step - variance)
		
		_points.append(from + additor)
		
	
	points = PackedVector2Array(_points)
	
