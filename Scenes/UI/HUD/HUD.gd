extends CanvasLayer
## The heads-up-display for being in a run.

## Define Control nodes.
@onready var main := $HUD
@onready var pause_button   :Button    = $HUD/PauseButton
@onready var pause_popup    :ColorRect = $PauseScreen
@onready var resume_button  :Button    = $PauseScreen/PanelContainer/VBoxContainer/HBoxContainer/Resume
@onready var quit_button    :Button    = $PauseScreen/PanelContainer/VBoxContainer/HBoxContainer/Quit
@onready var gadget_box :HBoxContainer = $HUD/GadgetBox

@export var opacity :float = 0.0:
	set(to):
		main.modulate.a = to
		opacity = to

@export var layouts :Array[Dictionary]
var tutorial_index := -1 ## How far along in the tutorial the player is.

## Progress the tutorial by one index.
func progress_tutorial() -> void:
	tutorial_index += 1
	
	# If we're all done, finish it.
	if tutorial_index > layouts.size() - 1:
		
		Engine.time_scale = 1.0
		
		TutorialOverlay.close_overlay()
		TutorialOverlay.trigger("hud")
		
		return
	
	Engine.time_scale = 0.00001
	
	var layout :Dictionary[NodePath, Dictionary]
	layout.assign(layouts[tutorial_index])
	
	TutorialOverlay.load_layout(layout)

@onready var _pause_menu_open := pause_popup.visible

func _ready() -> void:
	hide()
	
	toggle_muffle(false)
	
	pause_button .pressed.connect(open_pause_menu)
	resume_button.pressed.connect(close_pause_menu.bind(false))
	quit_button  .pressed.connect(close_pause_menu.bind(true))
	
	await SaveSystem.loaded
	
	for button in gadget_box.get_children():
		if button is GadgetButton:
			button.activated.connect(_on_gadget_activated)
	
	for node :Node in find_children("", "Button"):
		SfxManager.register(node)
	
	GameState.run_began.connect(_update)

func _update(..._a) -> void:
	
	tutorial_index = -1
	
	pause_button.visible = TutorialOverlay.is_trigger_complete("gameplay")
	
	# Only do the HUD tutorial if it's not done, the gameplay one is, and the
	# player has gadgets equipped.
	if not TutorialOverlay.is_trigger_complete("hud") and \
	   TutorialOverlay.is_trigger_complete("gameplay") and GameState.get_full_gadget_slots() > 0:
		progress_tutorial()
	else:
		TutorialOverlay.close_overlay()

func _on_gadget_activated() -> void:
	if tutorial_index == 0:
		progress_tutorial()

func paused() -> bool:
	return _pause_menu_open

func open_pause_menu() -> void:
	
	# No pausing whilest in a tutorial.
	if TutorialOverlay.is_open() or not TutorialOverlay.is_trigger_complete("gameplay"): return
	
	if _pause_menu_open: return
	_pause_menu_open = true
	
	## No transitioning whilest already transitioning.
	if TransitionManager.is_transitioning(): return
	
	## Stop the pause menu from opening while the player's dead.
	if not GameState.in_run: return
	
	toggle_muffle(true)
	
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
	
	toggle_muffle(false)
	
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

var _muffle_enabled := false
func toggle_muffle(to :bool):
	_muffle_enabled = to

# The two hertz the muffle can be in; high when off, low when on.
const MUFFLE_ENDS := Vector2(20500., 500.)
# How fast the muffle effect moves towards its target, in hz/s
const MUFFLE_SPEED := 48000. 

# How much the counter-shake from the camera is dampened for the HUD.
const SHAKE_DAMPENING := 12.0

## Manage the pause-screen's audio muffle effect.
func _process(delta: float) -> void:
	# Figure out what effect to change, and what to change it to.
	var index := AudioServer.get_bus_index("Muffled")
	var effect := AudioServer.get_bus_effect(index, 0)
	var target = lerpf(MUFFLE_ENDS.x, MUFFLE_ENDS.y, float(_muffle_enabled))
	
	# Move its cutoff towards the target hertz.
	effect.set("cutoff_hz", move_toward(effect.get("cutoff_hz"), target, delta * MUFFLE_SPEED))
	
	
	# Counter-shake the HUD when the camera shakes.
	if GameState.camera:
		main.offset_transform_position = -GameState.camera.get_shake_offset() / SHAKE_DAMPENING

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and visible:
		if _pause_menu_open:
			close_pause_menu(false)
		else:
			open_pause_menu()
