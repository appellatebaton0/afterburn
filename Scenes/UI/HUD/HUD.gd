extends CanvasLayer
## The heads-up-display for being in a run.

## Define Control nodes.
@onready var main := $HUD
@onready var pause_button :Button = $HUD/PauseButton
@onready var pause_popup   :ColorRect = $PauseScreen
@onready var resume_button :Button    = $PauseScreen/PanelContainer/VBoxContainer/HBoxContainer/Resume
@onready var quit_button   :Button    = $PauseScreen/PanelContainer/VBoxContainer/HBoxContainer/Quit

@export var opacity :float = 0.0:
	set(to):
		main.modulate.a = to
		opacity = to

@onready var _pause_menu_open := pause_popup.visible

func _ready() -> void:
	hide()
	
	
	
	pause_button .pressed.connect(open_pause_menu)
	resume_button.pressed.connect(close_pause_menu.bind(false))
	quit_button  .pressed.connect(close_pause_menu.bind(true))
	
	await SaveSystem.loaded
	
	TutorialOverlay.triggered.connect(_update)
	_update()

func _update() -> void:
	print(TutorialOverlay.is_trigger_complete("gameplay"))
	pause_button.visible = TutorialOverlay.is_trigger_complete("gameplay")

func open_pause_menu() -> void:
	
	if _pause_menu_open: return
	_pause_menu_open = true
	
	## No transitioning whilest already transitioning.
	if TransitionManager.is_transitioning(): return
	
	## Stop the pause menu from opening while the player's dead.
	if not GameState.in_run: return
	
	var tween :Tween = TransitionManager.renew_tween().set_trans(Tween.TRANS_SINE)
	
	pause_popup.offset_transform_scale    = Vector2.ZERO
	pause_popup.offset_transform_rotation = 0.0
	
	tween.tween_callback(func(): get_tree().paused = true)
	
	tween.tween_callback(pause_popup.show)
	
	tween.tween_property(pause_popup, "offset_transform_scale", Vector2.ONE * 1.1, 0.2)
	#tween.parallel().tween_property(pause_popup, "offset_transform_rotation", 0.05, 0.2)

	tween.tween_property(pause_popup, "offset_transform_scale", Vector2.ONE, 0.05)
	#tween.parallel().tween_property(pause_popup, "offset_transform_rotation", 0.0, 0.05)
	
	TransitionManager.custom_transition(tween)

func close_pause_menu(kill_player :bool) -> void:
	
	if not _pause_menu_open: return
	_pause_menu_open = false
	
	## No transitioning whilest already transitioning.
	if TransitionManager.is_transitioning(): return
	
	var tween :Tween = TransitionManager.renew_tween().set_trans(Tween.TRANS_SINE)
	
	
	tween.tween_callback(func(): get_tree().paused = false)
	
	pause_popup.offset_transform_scale    = Vector2.ONE
	pause_popup.offset_transform_rotation = 0.0
	
	tween.tween_property(pause_popup, "offset_transform_scale", Vector2.ONE * 1.1, 0.05)
	#tween.parallel().tween_property(pause_popup, "offset_transform_rotation", 0.05, 0.05)

	tween.tween_property(pause_popup, "offset_transform_scale", Vector2.ZERO, 0.2)
	tween.parallel().tween_property(pause_popup, "offset_transform_rotation", PI, 0.2)
	
	tween.tween_callback(pause_popup.hide)
	
	TransitionManager.custom_transition(tween)
	
	if kill_player:
		await TransitionManager.transition_finished
		GameState.end_run()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and visible:
		if _pause_menu_open:
			close_pause_menu(false)
		else:
			open_pause_menu()
