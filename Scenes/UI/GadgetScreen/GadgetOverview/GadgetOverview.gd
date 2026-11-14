class_name GadgetOverview extends PanelContainer
## An overview of a single specific gadget. Also allows for crafting/equipping.

## The path to the material icon.
const MATERIAL_ICON_PATH := "res://Assets/Textures/icon.svg"

## Define all the Control nodes.
@onready var title      := $VBoxContainer/Title
@onready var icon       := $VBoxContainer/IconContainer/Icon
@onready var desc       := $VBoxContainer/Description
@onready var button     := $VBoxContainer/Button
@onready var button_lab := $VBoxContainer/Button/ButtonLabel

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
		icon.texture    = gadget.get_texture()          # Icon texture
		title.text = gadget.get_gadget_name()      # Gadget name
		desc.text = gadget.get_gadget_desc()
		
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
		
		button_lab.text = "Deactivate" if equipped else "Activate"
		button_lab.text += " (%s/%s)" % [GameState.get_full_gadget_slots(), GameState.GADGET_EQUIP_LIMIT]
	
	## If this gadget isn't unlocked, the button is a buy button, and
	## is disabled if the player can't purchase it.
	else:
		
		if gadget:
			button.disabled = GameState.materials < gadget.get_material_cost()
		else:
			button.disabled = true
		
		button_lab.text = "Not Enough" if button.disabled else "Craft"
		if gadget:
			button_lab.text += "  ([img=20x20]%s[/img] %s)" % [MATERIAL_ICON_PATH, gadget.get_material_cost()]
	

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
