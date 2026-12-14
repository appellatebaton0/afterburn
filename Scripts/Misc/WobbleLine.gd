@tool
class_name WobbleLine extends Line2D

@export var subdivisions := 4

@export var speed := 1.0
@export var magnitude := 10.0

var _real_points :PackedVector2Array
var _rands  :Array[float]

func get_rand(i :int) -> float:
	while _rands.size() < i + 1:
		_rands.append(randf())
	return _rands[i]

var t := 0.0

func _ready() -> void:
	if not Engine.is_editor_hint():
		_real_points = points.duplicate()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	t += delta * speed
	
	if Engine.is_editor_hint():
		queue_redraw()
	else:
		points = get_lightning_line(_real_points)

## Doing this division every single time is more computationally
## expensive, but ultimately worth it for a better-looking effect.
func _draw() -> void:
	
	if Engine.is_editor_hint():
		#print("drawing ", get_lightning_line(points))
		var draw_points := get_lightning_line(points)
		
		if draw_points.size() < 2: return
		
		if closed: draw_points.append(draw_points[0])
		
		draw_polyline(draw_points, default_color, width)

func get_lightning_line(arr :PackedVector2Array) -> PackedVector2Array:
	var _points := arr.duplicate()
	
	for i in subdivisions:
		_points = subdivide(_points)
	
	for i in _points.size():
		
		var t_coefficient := (t + i) * (0.7 + (0.2 * get_rand(i + 1)))
		var _magnitude := magnitude * (0.9 + (0.2 * get_rand(i)))
		
		_points[i] += (Vector2.ONE.rotated(t_coefficient) * _magnitude)
	
	return _points

func subdivide(arr :PackedVector2Array = points) -> PackedVector2Array:
	
	if arr.size() < 2: return arr
	
	var _new_points :Array[Vector2]
	
	for i in arr.size():
		var a := arr[i]
		var b := arr[wrapi(i + 1, 0, arr.size())]
		
		_new_points.append(a)
		_new_points.append(a.lerp(b, 0.4 + (get_rand(i) / 5)))
	
	return PackedVector2Array(_new_points)
