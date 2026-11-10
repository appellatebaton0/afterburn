class_name MainMenu extends Control
## The main menu for the game.

@onready var start_button    :Button = $MarginContainer/VBoxContainer/Start
@onready var settings_button :Button = $MarginContainer/VBoxContainer/Settings
@onready var quit_button     :Button = $MarginContainer/VBoxContainer/Quit

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	start_button.pressed.connect(GameState.start_run)
	quit_button .pressed.connect(_quit)


## Quit out of the game.
func _quit() -> void:
	
	## Save first.
	SaveSystem.save_game()
	
	get_tree().quit()
