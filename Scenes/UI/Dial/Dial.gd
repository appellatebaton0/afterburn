@tool
extends Label

@export var max_value := 0.5
@export var value := 0.5:
	set(to):
		value = clampf(to, 0.0, max_value)

var _show_value := value

@export var thickness := 3.0
@export var point_count := 30
@export_range(0.0, TAU) var angle_margin := 0.0

@export var under_color :Color = Color.BLACK
@export var progress_color :Color = Color.DARK_GREEN

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	_show_value = lerp(_show_value, value, Utils.get_halflife_weight(0.1, delta))
	
	queue_redraw()
	text = Utils.digitize(round(_show_value), 2)

func _draw() -> void:
	
	# Angle measures.
	var from := PI / 2. + angle_margin
	var to   := 5. * PI / 2. - angle_margin
	
	var radius := (minf(size.x, size.y) - thickness) / 2.0
	var center := size / 2.
	
	var t := _show_value / max_value

	draw_arc(center, radius, from, to, point_count, under_color, thickness)
	if lerp(0, point_count, t) > 1:
		draw_arc(center, radius, from, lerp(from, to, t), max(2, lerp(0, point_count, t)), progress_color, thickness)
