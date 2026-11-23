class_name MainMenu extends Control
## The main menu for the game.

@onready var start_button    :Button = $MarginContainer/VBoxContainer/Start
@onready var settings_button :Button = $MarginContainer/VBoxContainer/Settings
@onready var gadgets_button  :Button = $MarginContainer/VBoxContainer/Gadgets
@onready var quit_button     :Button = $MarginContainer/VBoxContainer/Quit

@onready var highscore_lab   :Label  = $MarginContainer/VBoxContainer2/Highscore

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	start_button.pressed.connect(GameState.start_run)
	quit_button .pressed.connect(_quit)
	settings_button.pressed.connect(_leave_for.bind(preload("res://Scenes/UI/Settings/Settings.tscn")))
	gadgets_button .pressed.connect(_leave_for.bind(preload("res://Scenes/UI/GadgetScreen/GadgetScreen.tscn")))
	
	highscore_lab.text = Utils.to_meters_string(GameState.distance_highscore)

## Quit out of the game.
func _quit() -> void:
	
	## Save first.
	SaveSystem.save_game()
	
	print("quitting...")
	
	get_tree().quit()

## Leave the main menu for another scene, like the Gadgets menu.
func _leave_for(scene :PackedScene) -> void:
	
	await TransitionManager.transition()
	get_tree().change_scene_to_packed(scene)
