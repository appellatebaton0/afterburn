class_name GadgetIcon extends PanelContainer
## A simple panel that displays the rect.texture for a gadget in a given slot.
## Similar to [GadgetButton]

@export var index := 0 ## The index in GameState's equipped gadgets this is for.

@onready var rect :TextureRect = $TextureRect

var _gadget :Gadget:
	get():
		
		if not GameState.is_gadget_equipped(_gadget) \
		or _gadget == null:
			_gadget = GameState.get_equipped_gadgets()[index]
			update_display()
		
		return _gadget

func update_display() -> void:
	
	if not _gadget: 
		rect.texture = null
		return
	
	rect.texture = _gadget.get_texture()

func _ready() -> void:
	update_display()
