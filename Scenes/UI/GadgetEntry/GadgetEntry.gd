class_name GadgetEntry extends Button
## An entry for a gadget on the gadget screen.

@onready var icon_tex   :TextureRect     = %Icon
@onready var name_label :Label           = %Name
@onready var mat_cost   :MaterialCounter = %MaterialCounter
@onready var indicator  :PanelContainer  = %Indicator
@onready var slot_label :Label           = %Slot

## The gadget being displayed.
var gadget :Gadget:
	set = set_gadget

func _ready() -> void:
	GameState.gadgets_changed.connect(_update_indicator)
	_update_indicator()

func set_gadget(to :Gadget):
	
	## If we're not ready the control refs will be invalid,
	## so wait until we are.
	if not is_node_ready():
		await ready
	
	## Update the stored gadget value.
	
	gadget = to
	
	## Update all the display controls with the new value.
	if gadget:
		icon_tex.texture    = gadget.texture     # Icon texture
		mat_cost.set_value(gadget.material_cost)   # Material cost
		name_label.text = gadget.gadget_name     # Gadget name
	
	_update_indicator()

func _update_indicator() -> void:
	
	indicator.modulate = Color(0.25, 0.082, 0.082, 1.0)
	
	slot_label.text = ""
	
	if gadget:
		if GameState.is_gadget_equipped(gadget):
			indicator.modulate = Color(0.33, 0.743, 1.0, 1.0)
			
			for i in GameState.get_equipped_gadgets().find(gadget) + 1:
				slot_label.text += "."
			slot_label.text = slot_label.text.replace("..", ".\n.")
			
		elif gadget.is_unlocked():
			indicator.modulate = Color(0.036, 0.082, 0.11, 1.0)
	
	
