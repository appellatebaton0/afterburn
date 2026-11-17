@tool
class_name GameOverScreen extends CanvasLayer

@onready var main := $MarginContainer

## The buttons that lead to other screens.
@onready var retry_button    :Button = $MarginContainer/PanelContainer/VBoxContainer/HBoxContainer/Replay
@onready var gadgets_button  :Button = $MarginContainer/PanelContainer/VBoxContainer/HBoxContainer/Gadgets
@onready var settings_button :Button = $MarginContainer/PanelContainer/VBoxContainer/HBoxContainer/Settings
@onready var home_button     :Button = $MarginContainer/PanelContainer/VBoxContainer/HBoxContainer/Home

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
	
	gadgets_button .pressed.connect(_exit.bind(preload("res://Scenes/UI/GadgetScreen/GadgetScreen.tscn")))
	home_button    .pressed.connect(_exit.bind(preload("res://Scenes/UI/MainMenu/MainMenu.tscn")))
	settings_button.pressed.connect(_exit.bind(preload("res://Scenes/UI/Settings/Settings.tscn")))

## Transition out of this scene to a given one.
func _exit(to :PackedScene):
	
	## Save any distance highscore / material gathering.
	SaveSystem.save_game()
	
	await TransitionManager.transition()
	
	get_tree().change_scene_to_packed(to)
