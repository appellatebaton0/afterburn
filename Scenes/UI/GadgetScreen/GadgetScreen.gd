class_name GadgetsScreen extends ColorRect
## The screen where the player can manage their equipped and unlocked gadgets.

const ENTRY_SCENE := preload("res://Scenes/UI/GadgetEntry/GadgetEntry.tscn")

@onready var entry_box   :VBoxContainer  = $MarginContainer/VBoxContainer2/HBoxContainer/PanelContainer/ScrollContainer/EntryBox
@onready var back_button :Button         = $MarginContainer/VBoxContainer2/TitleBar/Back
@onready var overview    :GadgetOverview = $MarginContainer/VBoxContainer2/HBoxContainer/GadgetOverview

var _entries :Array[GadgetEntry]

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
		_entries.append(instance)
		
		## Connect pressing this instance to updating the overview.
		instance.pressed.connect(_on_entry_pressed.bind(instance))
		
		# Make the overview show this entry if it's empty.
		if overview.gadget == null:
			_on_entry_pressed(instance)

func _on_entry_pressed(entry :GadgetEntry) -> void:
	
	## Update all the entries' disable states.
	for ent in _entries:
		ent.disabled = ent == entry
	
	## Notify the GadgetOverview.
	overview.set_gadget(entry.gadget)
	

## Go back to the main menu.
func _exit() -> void:
	
	## Save any changes to the equipped gadgets.
	SaveSystem.save_game()
	
	await TransitionManager.transition()
	
	get_tree().change_scene_to_file("res://Scenes/UI/MainMenu/MainMenu.tscn")
