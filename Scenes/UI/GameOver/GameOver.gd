@tool
class_name GameOverScreen extends CanvasLayer

@onready var main := $MarginContainer
@onready var retry_button := $MarginContainer/PanelContainer/VBoxContainer/HBoxContainer/Replay

@export var opacity :float = 0.0:
	set(to):
		
		if not main:
			await ready
		
		main.modulate.a = to
		opacity = to

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	if Engine.is_editor_hint(): return
	
	retry_button.pressed.connect(GameState.start_run)
