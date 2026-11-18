class_name GadgetButton extends Button
## A button that reflects the state and allows the usage of an equipped gadget.

@onready var duration_bar :ProgressBar = $Duration

@export var index := 0 ## The index in GameState's equipped gadgets this is for.

var _gadget :Gadget:
	get():
		
		if not GameState.is_gadget_equipped(_gadget) \
		or _gadget == null:
			_gadget = GameState.get_equipped_gadgets()[index]
			update_display()
		
		return _gadget

func update_display() -> void:
	
	if not _gadget: 
		icon = null
		return
	
	icon = _gadget.get_texture()

func _pressed() -> void:
	print("Activatin' ", _gadget)
	GameState.player.activate_gadget(_gadget)

func _process(_delta: float) -> void:
	
	if not _gadget: return
	
	## If the gadget is running, show the remaining *duration*,
	## otherwise show the cooldown if there is one.
	if _gadget.is_current():
		duration_bar.max_value = _gadget.get_duration()
	else:
		duration_bar.max_value = _gadget.get_cooldown()
	
	duration_bar.value = _gadget.remaining_cooldown()
	
	disabled = duration_bar.value > 0
