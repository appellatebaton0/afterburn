class_name GadgetEntry extends Button
## An entry for a gadget on the gadget screen.

@onready var icon_tex   :TextureRect     = $HBoxContainer/IconOutline/Icon
@onready var name_label :Label           = $HBoxContainer/Name
@onready var stam_cost  :ProgressBar     = $HBoxContainer/StaminaCost
@onready var mat_cost   :MaterialCounter = $HBoxContainer/MaterialCounter
@onready var button     :Button          = $HBoxContainer/Activate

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
		icon_tex.texture    = gadget.get_texture()          # Icon texture
		stam_cost.value = gadget.get_energy_step() + 1 # Stamina cost
		print("setting visible cost for ", gadget.get_script().get_global_name(), " to ", stam_cost.value)
		mat_cost.value  = gadget.get_material_cost()    # Material cost
		name_label.text = gadget.get_gadget_name()      # Gadget name
		print("\t name: ", name_label.text, " ag ", gadget.get_gadget_name())
		
	update_button_state()

func _ready() -> void:
	button.pressed.connect(_on_button_pressed)
	
	update_button_state()
	
	## Update the button state when the player gains/loses materials.
	GameState.materials_changed.connect(update_button_state)
	
	## Update the button state when something changes with the gadgets equipped/unlocked.
	GameState.gadgets_changed.connect(update_button_state)
	

func update_button_state(..._args :Array) -> void:
	
	## If this gadget's unlocked, the button is a toggle for equipping,
	## that only disables if not equipped and all slots are full.
	if unlocked():
		var equipped := GameState.is_gadget_equipped(gadget)
		
		button.disabled = not (equipped or GameState.can_equip_gadget(gadget))
		
		button.text = "Equipped" if equipped else "Equip"
	
	## If this gadget isn't unlocked, the button is a buy button, and
	## is disabled if the player can't purchase it.
	else:
		
		if gadget:
			button.disabled = GameState.materials < gadget.get_material_cost()
		else:
			button.disabled = true
		
		button.text = "Locked" if button.disabled else "Unlock"
	

func _on_button_pressed() -> void:
	
	## If this gadget is unlocked, we're trying to equip/unequip it.
	if unlocked():
		
		## Already equipped - unequip.
		if GameState.is_gadget_equipped(gadget):
			GameState.unequip_gadget(gadget)
		
		## Not equipped - equip.
		else:
			GameState.equip_gadget(gadget)
	
	## It's not unlocked; we're trying to unlock it.
	else:
		GameState.unlock_gadget(gadget)
	
	## Update the button's state since something's definitely changed.
	update_button_state()

func unlocked() -> bool:
	return GameState.unlocked_gadgets.has(gadget)
