class_name ActionBar extends ProgressBar
## A ProgressBar that takes in a duration, and will only make itself
## visible as long as it has some duration to show.

var _duration := 0.0

func activate(duration :float) -> void:
	_duration = duration
	value = 0.0
	show()

func deactivate() -> void:
	_duration = 0.0
	value = 0.0
	hide()

func _ready() -> void:
	max_value = 1.0
	step = 0.0001
	modulate.a = 0.0

func _process(delta: float) -> void:
	if _duration != -1.0:
		value = move_toward(value, 1.0, delta / _duration)
		if value == 1.0:
			_duration = -1.0
	modulate.a = move_toward(modulate.a, 0.0 if _duration == -1.0 else 1.0, delta * 5.0)
