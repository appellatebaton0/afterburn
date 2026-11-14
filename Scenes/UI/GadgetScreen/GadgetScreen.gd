class_name GadgetsScreen extends ColorRect
## The screen where the player can manage their equipped and unlocked gadgets.

const ENTRY_SCENE := preload("res://Scenes/UI/GadgetEntry/GadgetEntry.tscn")

@onready var entry_box   :VBoxContainer  = $MarginContainer/VBoxContainer2/HBoxContainer/ScrollContainer/PanelContainer/EntryBox
@onready var back_button :Button         = $MarginContainer/VBoxContainer2/TitleBar/Back
@onready var overview    :GadgetOverview = $MarginContainer/VBoxContainer2/HBoxContainer/GadgetOverview

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	make_gadget_entries()
	
	back_button.pressed.connect(_exit)

## Make an entry in the container for each gadget the player can have.
func make_gadget_entries() -> void:
	
	for gadget in GameState.get_gadgets():
		
		var instance :GadgetEntry = ENTRY_SCENE.instantiate()
		
		instance.gadget = gadget
		
		entry_box.add_child(instance)
		
		## Connect pressing this instance to updating the overview.
		instance.pressed.connect(overview.set_gadget.bind(gadget))

## Go back to the main menu.
func _exit() -> void:
	
	## Save any changes to the equipped gadgets.
	SaveSystem.save_game()
	
	await TransitionManager.transition()
	
	get_tree().change_scene_to_packed(preload("res://Scenes/UI/MainMenu/MainMenu.tscn"))
