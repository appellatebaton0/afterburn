class_name GameOverScreen extends CanvasLayer



## - Define Control Nodes -
@onready var main := $MarginContainer

# The buttons that lead to other screens.
@onready var retry_button    :Button = $MarginContainer/PanelContainer/VBoxContainer/HBoxContainer/Replay
@onready var gadgets_button  :Button = $MarginContainer/PanelContainer/VBoxContainer/HBoxContainer/Gadgets
@onready var settings_button :Button = $MarginContainer/PanelContainer/VBoxContainer/HBoxContainer/Settings
@onready var home_button     :Button = $MarginContainer/PanelContainer/VBoxContainer/HBoxContainer/Home

# Labels for the run results
@onready var dist_travelled :Label   = $MarginContainer/PanelContainer/VBoxContainer/HBoxContainer2/VBoxContainer/DistanceTravelled
@onready var new_best :RichTextLabel = $MarginContainer/PanelContainer/VBoxContainer/HBoxContainer2/VBoxContainer/Best
@onready var mats_collected :Label   = $MarginContainer/PanelContainer/VBoxContainer/HBoxContainer2/VBoxContainer/MaterialBox/Materials
@onready var mat_box  :HBoxContainer = $MarginContainer/PanelContainer/VBoxContainer/HBoxContainer2/VBoxContainer/MaterialBox

@export var opacity :float = 0.0:
	set(to):
		
		if not main:
			await ready
		
		main.modulate.a = to
		opacity = to

var _tween :Tween
func restart_tween() -> Tween:
	if _tween and _tween.is_running():
		_tween.kill()
	_tween = create_tween()
	return _tween

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	hide()
	
	# Connect all the external buttons to where they go.
	retry_button.pressed.connect(GameState.start_run)
	gadgets_button .pressed.connect(_exit.bind(preload("res://Scenes/UI/GadgetScreen/GadgetScreen.tscn")))
	home_button    .pressed.connect(_exit.bind(preload("res://Scenes/UI/MainMenu/MainMenu.tscn")))
	settings_button.pressed.connect(_exit.bind(preload("res://Scenes/UI/Settings/Settings.tscn")))
	
	GameState.run_ended.connect(open)

## Open the Game Over menu when the run ends.
func open() -> void:
	
	show()
	
	# Set a bunch of starting values.
	opacity = 0.
	new_best.modulate.a = 0.0
	dist_travelled.modulate.a = 0.0
	mat_box.modulate.a = 0.0
	
	# Update the text on the results.
	dist_travelled.text = str(int(Utils.to_meters(GameState.distance_traveled))) + "m"
	mats_collected.text = "+" + str(GameState.materials_this_run)
	
	
	restart_tween()
	
	_tween.tween_property(self, "opacity", 1.0, 0.3)
	_tween.parallel().tween_property(HUD, "opacity", 0.0, 0.3)
	_tween.tween_callback(HUD.hide)
	
	TransitionManager.custom_transition(_tween)
	await TransitionManager.transition_finished
	
	# After the menu's open, do *another* tween for the results.
	restart_tween().set_trans(Tween.TRANS_CUBIC)
	
	smack_down(dist_travelled)
	_tween.tween_interval(0.4)
	if GameState.distance_traveled >= GameState.distance_highscore:
		_tween.tween_interval(0.25)
		smack_down(new_best)
		_tween.tween_interval(0.4)
	smack_down(mat_box)


## Adds the tweening to make a control appear to be smacked down on the
## screen to the current tween.
func smack_down(control :Control) -> void:
	
	control.offset_transform_scale = Vector2.ONE * 4.0
	
	_tween.tween_property(control, "modulate:a", 1.0, 0.3)
	_tween.parallel().tween_property(control, "offset_transform_scale", Vector2.ONE * 0.9, 0.3)
	_tween.tween_property(control, "offset_transform_scale", Vector2.ONE, 0.1)

## Transition out of this scene to a given one.
func _exit(to :PackedScene):
	
	## Save any distance highscore / material gathering.
	SaveSystem.save_game()
	
	await TransitionManager.transition()
	
	get_tree().change_scene_to_packed(to)
