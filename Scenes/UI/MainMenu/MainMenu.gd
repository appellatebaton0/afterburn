class_name MainMenu extends Control
## The main menu for the game.

@onready var button_box :VBoxContainer = $MarginContainer/VBoxContainer
@onready var start_button      :Button = $MarginContainer/VBoxContainer/Start
@onready var replay_button     :Button = $MarginContainer/VBoxContainer/Start/Replay
@onready var settings_button   :Button = $MarginContainer/VBoxContainer/Settings
@onready var gadgets_button    :Button = $MarginContainer/VBoxContainer/Gadgets
@onready var quit_button       :Button = $MarginContainer/VBoxContainer/Quit

@onready var highscore_lab   :Label  = $MarginContainer/VBoxContainer2/Highscore

var _tween :Tween
func reset_tween() -> Tween:
	if _tween and _tween.is_running():
		_tween.kill()
	
	_tween = create_tween().set_parallel().set_trans(Tween.TRANS_QUART)
	
	return _tween

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	start_button.pressed.connect(GameState.start_run)
	quit_button .pressed.connect(_quit)
	settings_button.pressed.connect(_leave_for.bind(preload("res://Scenes/UI/Settings/Settings.tscn")))
	gadgets_button .pressed.connect(_leave_for.bind(preload("res://Scenes/UI/GadgetScreen/GadgetScreen.tscn")))
	
	replay_button.visible = TutorialOverlay.is_trigger_complete("gameplay")
	replay_button.pressed.connect(TutorialOverlay.detrigger.bind("gameplay"))
	replay_button.pressed.connect(GameState.start_run)
	
	highscore_lab.text = Utils.to_meters_string(GameState.distance_highscore)
	
	for button :Button in [start_button, quit_button, settings_button, gadgets_button]:
		button.mouse_entered.connect(_update_tween)
		button.mouse_exited.connect(_update_tween)

func _update_tween() -> void:
	
	print("UPD")
	
	reset_tween()
	
	print("?")
	
	for control in button_box.get_children():
		print(control)
		if control is Button: 
			print(control, " -> ", control.is_hovered())
			_tween.tween_property(control, "offset_transform_position:x", 30.0 if control.is_hovered() else 0.0, 0.1)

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
