@tool
class_name GadgetButton extends Button
## A button that reflects the state and allows the usage of an equipped gadget.

signal activated

@export var particles :Array[GPUParticles2D]
@onready var icon_rect := $Icon
@onready var overlay   := $Overlay

@export var index := 0 ## The index in GameState's equipped gadgets this is for.

var _gadget :Gadget

func update_display() -> void:
	
	if not _gadget: 
		icon_rect.texture = null
		overlay.material.set_shader_parameter("threshold", 1.0)
		return
	
	icon_rect.texture = _gadget.texture

func _ready() -> void:
	
	if Engine.is_editor_hint(): return
	
	overlay.material = overlay.material.duplicate(true)

func _pressed() -> void:
	
	if not GameState.in_run: return
	
	GameState.player.activate_gadget(_gadget)
	activated.emit()

func _process(delta: float) -> void:
	
	if Engine.is_editor_hint(): 
		queue_redraw()
		return
	
	if _gadget == null or not GameState.is_gadget_equipped(_gadget):
		_gadget = GameState.get_equipped_gadgets()[index]
		
		update_display()

	if not _gadget: 
		set_emitting(false)
		return
	
	if overlay.material is ShaderMaterial:
	
		var _from :float = overlay.material.get_shader_parameter("threshold")
		var _goal :float
		
		## If the gadget is running, show the remaining *duration*,
		## otherwise show the cooldown if there is one.
		if _gadget.state and _gadget.is_active():
			_goal = _gadget.remaining_cooldown() / _gadget.duration
			set_emitting(true)
		else:
			_goal = _gadget.remaining_cooldown() / _gadget.cooldown
			set_emitting(false)
		
		overlay.material.set_shader_parameter("threshold", lerp(_from, _goal, Utils.get_halflife_weight(0.1, delta)))
	
	disabled = _gadget.remaining_cooldown() > 0
	
	queue_redraw()

func set_emitting(to :bool):
	for emitter in particles:
		emitter.emitting = to

func _draw() -> void:
	var width := 2.0
	draw_arc(size / 2., (min(size.x, size.y) - width) / 2., 0.0, TAU, 30, Color.REBECCA_PURPLE, false, width)


# Using the number keys
func _input(event: InputEvent) -> void:
	
	if not Player.can_use_gadgets: return 
	
	if not _gadget: return
	
	## Make sure player's trying to transition.
	if event.is_action_pressed("Gadget" + str(index)):
		_pressed()
