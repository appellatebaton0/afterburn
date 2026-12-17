class_name GameOverScreen extends CanvasLayer

const HITS :Array[AudioStream] = [
	preload("res://Assets/SFX/UI/OrchestraHit1.wav"), 
	preload("res://Assets/SFX/UI/OrchestraHit2.wav"), 
	preload("res://Assets/SFX/UI/OrchestraHit3.wav"), 
	]

## - Define Control Nodes -
@onready var master := $Master

# The buttons that lead to other screens.
@onready var retry_button    :Button = %Replay
@onready var gadgets_button  :Button = %Gadgets
@onready var settings_button :Button = %Settings
@onready var home_button     :Button = %Home

# Labels for the run results
@onready var dist_travelled :Label   = %DistanceTravelled
@onready var new_best :RichTextLabel = %Best
@onready var mats_collected :Label   = %MaterialBox/Materials
@onready var mat_box  :HBoxContainer = %MaterialBox

# AudioStreamPlayer for the orchestra hits.
@onready var hit_player := $HitPlayer

@export var opacity :float = 0.0:
	set(to):
		
		if not master:
			await ready
		
		master.self_modulate.a = to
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
	dist_travelled.text = Utils.to_meters_string(GameState.distance_traveled)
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
	_tween.tween_interval(0.5)
	smack_down(mat_box, 1)
	if GameState.distance_traveled >= GameState.distance_highscore:
		_tween.tween_interval(0.85)
		smack_down(new_best, 2)


## Adds the tweening to make a control appear to be smacked down on the
## screen to the current tween.
func smack_down(control :Control, hit_idx := 0) -> void:
	
	control.offset_transform_scale = Vector2.ONE * 4.0
	
	_tween.tween_callback(func():
		if hit_player.playing:
			hit_player.stop()
		hit_player.stream = HITS[hit_idx]
		hit_player.play()
		
		)
	_tween.tween_property(control, "modulate:a", 1.0, 0.3)
	_tween.parallel().tween_property(control, "offset_transform_scale", Vector2.ONE * 0.9, 0.3)
	_tween.tween_property(control, "offset_transform_scale", Vector2.ONE, 0.1)
	
	

## Transition out of this scene to a given one.
func _exit(to :PackedScene):
	
	## Save any distance highscore / material gathering.
	SaveSystem.save_game()
	
	await TransitionManager.transition()
	
	get_tree().change_scene_to_packed(to)
