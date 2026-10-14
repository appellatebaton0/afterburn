extends CanvasLayer

@onready var retry_button := $ColorRect/MarginContainer/Button

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	retry_button.pressed.connect(GameState.start_run)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
