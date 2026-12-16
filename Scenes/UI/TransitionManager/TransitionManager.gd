extends CanvasLayer
## The global transition manager. Only manages the transition,
## and makes the user implement the actual transition.

signal transition_started
signal transition_out # Emitted when the screen is completely obscured by the transition.
signal transition_finished # Emitted when the transition is over.

## The toggle for all the overlays, to make sure nothin' goes wrong.
@onready var overlay_toggle :Control = $OverlayToggle

## The ColorRect used for the classic fade.
@onready var fade_overlay :ColorRect = $OverlayToggle/FadeOverlay

## The material and its owner used for the lined fade.
@onready var line_backdrop :ColorRect = $OverlayToggle/LineOverlay
@onready var line_material :ShaderMaterial = line_backdrop.material

## The video player & its parent for the intro.
@onready var intro_backdrop :ColorRect = $OverlayToggle/Intro
@onready var intro_player :VideoStreamPlayer = $OverlayToggle/Intro/VideoStreamPlayer

## The options for the preset transitions.
enum Type {FADE, LINE, INTRO}

var _in_transition := false:
	get = is_transitioning,
	set = _set_transitioning
func is_transitioning() -> bool:
	return _in_transition
func _set_transitioning(to :bool) -> void:
	_in_transition = to

## The tween used for the current transition.
var _tween :Tween
## Kill and restart the transition tween.
func renew_tween(leave_dead := false) -> Tween:
	# Kill the tween if it's running.
	if _tween and _tween.is_running():
		_tween.kill()
	# Create a new tween!
	if !leave_dead:
		_tween = create_tween().set_ignore_time_scale()
	return _tween

## Starts a transition with the given specifications. This function can be
## awaited to run code when the transition is completely faded out.
func transition(type :Type = Type.LINE, await_scene_change := true, out_time := 0.35, in_time := 0.55):
	
	print("asked transition")
	
	if not is_node_ready():
		await ready
	
	renew_tween()
	
	overlay_toggle.show()
	transition_started.emit()
	
	match type:
		Type.FADE: # Do the fade transition.
			
			_tween.set_trans(Tween.TRANS_SINE)
			
			## Fade out.
			_tween.tween_property(fade_overlay, "self_modulate:a", 1.0, out_time)
			_tween.tween_callback(transition_out.emit)
			
			if await_scene_change:
				await get_tree().scene_changed
			
			## Fade in.
			_tween.tween_property(fade_overlay, "self_modulate:a", 0.0, in_time)
		Type.LINE: # Do the lined transition.
			
			_tween.tween_callback(line_backdrop.show)
			_tween.set_trans(Tween.TRANS_SINE)
			
			var set_threshold := func(a):
				line_material.set_shader_parameter("threshold", a)
			
			## Fade out.
			_tween.tween_method(set_threshold, 0.0, 0.5, out_time)
			_tween.tween_callback(transition_out.emit)
			
			if await_scene_change:
				_tween.tween_await(get_tree().scene_changed)
				_tween.tween_await(get_tree().current_scene.ready)
			
			## Fade in.
			_tween.tween_method(set_threshold, 0.5, 1.0, out_time)
			_tween.tween_callback(line_backdrop.hide)
		Type.INTRO: # Do the intro transition.
			
			print("playing intro.")
			
			intro_backdrop.color.a = 0.0
			
			## Start.
			_tween.tween_callback(intro_player.play)
			_tween.tween_await(get_tree().create_timer(0.05).timeout)
			_tween.tween_callback(intro_backdrop.show)
			_tween.parallel().tween_property(intro_backdrop, "color:a", 1.0, 0.1)
			_tween.tween_callback(transition_out.emit)
			
			## Finish & cleanup.
			_tween.tween_await(get_tree().create_timer(2.8).timeout)
			#_tween.tween_await(get_tree().create_timer(0.05).timeout)
			#_tween.tween_await(get_tree().create_timer(10.0).timeout)
			_tween.tween_callback(intro_backdrop.hide)
	
	_tween.tween_callback(overlay_toggle.hide)
	_tween.tween_callback(transition_finished.emit)
	_tween.tween_callback(func(): print("Finished!"))
	
	await transition_out

func _trans_out() -> void:
	transition_out.emit()

## Starts a transition, but allows the requestee to provide the implementation
## of said transition via a tween.
func custom_transition(use_tween :Tween):
	
	overlay_toggle.show()
	transition_started.emit()
	
	_tween = use_tween
	
	_tween.tween_callback(overlay_toggle.hide)
	_tween.tween_callback(transition_finished.emit)
	
	await transition_out

func _ready() -> void:
	transition_started .connect(_set_transitioning.bind(true))
	transition_finished.connect(_set_transitioning.bind(false))
	
	overlay_toggle.hide()
