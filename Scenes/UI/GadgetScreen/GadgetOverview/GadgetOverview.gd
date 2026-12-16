class_name GadgetOverview extends PanelContainer
## An overview of a single specific gadget. Also allows for crafting/equipping.

## The path to the material icon.
const MATERIAL_ICON_PATH := "res://Assets/Textures/Collectables/Material.svg"

## Define all the Control nodes.
@onready var title      := %Title
@onready var icon       := %Icon
@onready var duration   := %Duration
@onready var cooldown   := %Cooldown
@onready var desc       := %Description
@onready var button     := %Button
@onready var button_lab := %ButtonLabel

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
		title.text     = "// %s //" % gadget.gadget_name # Gadget name
		icon.texture   = gadget.texture     # Icon texture
		desc.text      = gadget.gadget_desc # Gadget description.
		duration.value = gadget.duration    # Gadget duration
		cooldown.value = gadget.cooldown    # Gadget cooldown
		
	update_button_state()

func _ready() -> void:
	button.pressed.connect(_on_button_pressed)
	
	update_button_state()
	
	## Update the button state when the player gains/loses materials.
	GameState.materials_changed.connect(update_button_state)
	
	## Update the button state when something changes with the gadgets equipped/unlocked.
	GameState.gadgets_changed.connect(update_button_state)
	

func update_button_state(..._args :Array) -> void:
	
	## If no gadget's selected, failsafe.
	if not gadget:
		button_lab.text = "No Gadget Selected"
		button.disabled = true
		button.text = "-"
		return
	
	## If this gadget's unlocked, the button is a toggle for equipping,
	## that only disables if not equipped and all slots are full.
	if gadget.is_unlocked():
		var equipped := GameState.is_gadget_equipped(gadget)
		
		button.disabled = not (equipped or GameState.can_equip_gadget(gadget))
		
		var full_slots := GameState.get_full_gadget_slots()
		
		## No slots to equip to.
		if full_slots == GameState.GADGET_EQUIP_LIMIT and not equipped:
			button_lab.text = "No Empty Slots"
		else:
			button_lab.text = "Equipped" if equipped else "Not Equipped"
		
		button.text = "Unequip" if equipped else "Equip"
		button_lab.text += " (%s/%s)" % [GameState.get_full_gadget_slots(), GameState.GADGET_EQUIP_LIMIT]
		
		
	
	## If this gadget isn't unlocked, the button is a buy button, and
	## is disabled if the player can't purchase it.
	else:
		
		button.disabled = GameState.materials < gadget.material_cost
		
		button_lab.text = "Not Enough" if button.disabled else "Available"
		button_lab.text += "  ([img=20x20]%s[/img] %s)" % [MATERIAL_ICON_PATH, gadget.material_cost]
		
		button.text = "Craft"
	

func _on_button_pressed() -> void:
	
	## If this gadget is unlocked, we're trying to equip/unequip it.
	if gadget and gadget.is_unlocked():
		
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
