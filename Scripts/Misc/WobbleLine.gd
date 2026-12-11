@tool
class_name LightningLine extends Line2D

@export_tool_button("Subdivide") var subdivide := func():
	
	var _new_points :Array[Vector2]
	
	for i in points.size():
		var a := points[i]
		var b := points[wrapi(i + 1, 0, points.size())]
		
		_new_points.append(a)
		_new_points.append(a.lerp(b, Utils.vrand(0.5, 0.1)))
	
	points = PackedVector2Array(_new_points)

@export var wiggle := true:
	set(to):
		if not to and _points.size() >= get_point_count():
			for i in get_point_count():
				set_point_position(i, _points[i])
		else:
			_points = points
		
		wiggle = to

@export var speed := 1.0
@export var magnitude := 10.0

@onready var _points := points
var _rands :Array[float]

func get_rand(i :int) -> float:
	while _rands.size() < i + 1:
		_rands.append(randf() * TAU)
	return _rands[i]

var t := 0.0

func _notification(what: int) -> void:
	if what == NOTIFICATION_EDITOR_PRE_SAVE:
		wiggle = false
	elif what == NOTIFICATION_EDITOR_POST_SAVE:
		wiggle = true

func _ready() -> void:
	if not Engine.is_editor_hint():
		wiggle = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	if wiggle:
		
		for i in get_point_count():
			set_point_position(i, _points[i] + Vector2.ONE.rotated(t + get_rand(i)) * magnitude)
		
		t += delta * speed
	
	pass
