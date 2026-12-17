class_name MainMenu extends Control
## The main menu for the game.

@onready var button_box :HBoxContainer = $MarginContainer/VBoxContainer
@onready var start_button      :Button = $MarginContainer/VBoxContainer/Start
@onready var replay_button     :Button = $MarginContainer/VBoxContainer/Replay
@onready var settings_button   :Button = $MarginContainer/VBoxContainer/Settings
@onready var gadgets_button    :Button = $MarginContainer/VBoxContainer/Gadgets
@onready var quit_button       :Button = $MarginContainer/VBoxContainer/Quit

@onready var highscore_lab   :Label  = $MarginContainer2/HBoxContainer/VBoxContainer2/Highscore

var _tween :Tween
func reset_tween() -> Tween:
	if _tween and _tween.is_running():
		_tween.kill()
	
	_tween = create_tween().set_parallel().set_trans(Tween.TRANS_QUART)
	
	return _tween

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	start_button.pressed.connect(GameState.start_run.bind(TransitionManager.Type.INTRO))
	quit_button .pressed.connect(_quit)
	settings_button.pressed.connect(_leave_for.bind(preload("res://Scenes/UI/Settings/Settings.tscn")))
	gadgets_button .pressed.connect(_leave_for.bind(preload("res://Scenes/UI/GadgetScreen/GadgetScreen.tscn")))
	
	replay_button.visible = TutorialOverlay.is_trigger_complete("gameplay")
	replay_button.pressed.connect(TutorialOverlay.detrigger.bind("gameplay"))
	replay_button.pressed.connect(GameState.start_run.bind(TransitionManager.Type.INTRO))
	
	highscore_lab.text = Utils.to_meters_string(GameState.distance_highscore)
	
	for control in button_box.get_children():
		if control is Button: 
			control.mouse_entered.connect(_update_tween)
			control.mouse_exited.connect(_update_tween)

func _update_tween() -> void:
	
	reset_tween()
	
	for control in button_box.get_children():
		if control is Button: 
			_tween.tween_property(control, "offset_transform_position:y", -10.0 if control.is_hovered() else 0.0, 0.1)

## Quit out of the game.
func _quit() -> void:
	
	## Save first.
	SaveSystem.save_game()
	
	get_tree().quit()

## Leave the main menu for another scene, like the Gadgets menu.
func _leave_for(scene :PackedScene) -> void:
	
	await TransitionManager.transition()
	get_tree().change_scene_to_packed(scene)
