class_name GadgetButton extends Button
## A button that reflects the state and allows the usage of an equipped gadget.

@export var index := 0 ## The index in GameState's equipped gadgets this is for.

var _gadget :Gadget

func update_display() -> void:
	
	if not _gadget: 
		icon = null
		material.set_shader_parameter("threshold", 1.0)
		return
	
	icon = _gadget.texture

func _ready() -> void:
	
	#print(GameState.get_equipped_gadgets())
	
	material = material.duplicate(true)

func _pressed() -> void:
	GameState.player.activate_gadget(_gadget)

func _process(delta: float) -> void:
	
	if _gadget == null or not GameState.is_gadget_equipped(_gadget):
		_gadget = GameState.get_equipped_gadgets()[index]
		
		update_display()

	if not _gadget: return
	
	if material is ShaderMaterial:
	
		var _from :float = material.get_shader_parameter("threshold")
		var _goal :float
		
		## If the gadget is running, show the remaining *duration*,
		## otherwise show the cooldown if there is one.
		if _gadget.state and _gadget.state.is_current():
			_goal = 1.0 - _gadget.remaining_cooldown() / _gadget.duration
		else:
			_goal = _gadget.remaining_cooldown() / _gadget.cooldown
		
		material.set_shader_parameter("threshold", lerp(_from, _goal, Utils.get_halflife_weight(0.3, delta)))
	
	disabled = _gadget.remaining_cooldown() > 0
