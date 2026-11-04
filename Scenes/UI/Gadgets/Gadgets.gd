class_name GadgetsScreen extends ColorRect
## The screen where the player can manage their equipped and unlocked gadgets.

const ENTRY_SCENE := preload("res://Scenes/UI/GadgetEntry/GadgetEntry.tscn")

@onready var entry_box := $MarginContainer/VBoxContainer2/EntryBox

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	make_gadget_entries()


## Make an entry in the container for each gadget the player can have.
func make_gadget_entries() -> void:
	
	for gadget in GameState.get_gadgets():
		
		var instance :GadgetEntry = ENTRY_SCENE.instantiate()
		
		instance.gadget = gadget
		
		entry_box.add_child(instance)
		
		
