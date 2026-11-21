class_name GadgetEntry extends Button
## An entry for a gadget on the gadget screen.

@onready var icon_tex   :TextureRect     = $HBoxContainer/IconOutline/Icon
@onready var name_label :Label           = $HBoxContainer/Name
@onready var stam_cost  :ProgressBar     = $HBoxContainer/StaminaCost
@onready var mat_cost   :MaterialCounter = $HBoxContainer/MaterialCounter

## The gadget being displayed.
var gadget :Gadget:
	set = set_gadget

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
		stam_cost.value = gadget.energy_step + 1 # Stamina cost
		mat_cost.value  = gadget.material_cost   # Material cost
		name_label.text = gadget.gadget_name     # Gadget name
	
