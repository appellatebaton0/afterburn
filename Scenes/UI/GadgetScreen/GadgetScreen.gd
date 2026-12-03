class_name GadgetsScreen extends ColorRect
## The screen where the player can manage their equipped and unlocked gadgets.

const ENTRY_SCENE := preload("res://Scenes/UI/GadgetEntry/GadgetEntry.tscn")

@onready var entry_box :VBoxContainer = $MarginContainer/VBoxContainer2/HBoxContainer/PanelContainer/ScrollContainer/EntryBox
@onready var back_button :Button      = $MarginContainer/VBoxContainer2/TitleBar/HBoxContainer/Back
@onready var replay_button :Button    = $MarginContainer/VBoxContainer2/TitleBar/HBoxContainer/Replay
@onready var overview :GadgetOverview = $MarginContainer/VBoxContainer2/HBoxContainer/GadgetOverview

@export var layouts :Array[Dictionary]
var tutorial_index := -1 ## How far along in the tutorial the player is.

## Progress the tutorial by one index.
func progress_tutorial() -> void:
	tutorial_index += 1
	
	# If we're all done, finish it.
	if tutorial_index > layouts.size() - 1:
		
		replay_button.show()
		
		TutorialOverlay.close_overlay()
		TutorialOverlay.trigger("gadgets")
		
		return
	
	replay_button.hide()
	
	var layout :Dictionary[NodePath, Dictionary]
	layout.assign(layouts[tutorial_index])
	
	TutorialOverlay.load_layout(layout)

var _entries :Array[GadgetEntry]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	make_gadget_entries()
	
	if not TutorialOverlay.is_trigger_complete("gadgets"):
		progress_tutorial()
	
	back_button.pressed.connect(_exit)
	replay_button.pressed.connect(_replay_tutorial)

func _replay_tutorial() -> void:
	tutorial_index = -1
	TutorialOverlay.detrigger("gadgets")
	TutorialOverlay.detrigger("hud")
	progress_tutorial()

## Make an entry in the container for each gadget the player can have.
func make_gadget_entries() -> void:
	
	for gadget in GameState.get_gadgets():
		
		var instance :GadgetEntry = ENTRY_SCENE.instantiate()
		
		instance.gadget = gadget
		
		entry_box.add_child(instance)
		_entries.append(instance)
		
		## Connect pressing this instance to updating the overview.
		instance.pressed.connect(_on_entry_pressed.bind(instance))

func _on_entry_pressed(entry :GadgetEntry) -> void:
	
	## Update all the entries' disable states.
	for ent in _entries:
		ent.disabled = ent == entry
	
	## Notify the GadgetOverview.
	overview.set_gadget(entry.gadget)
	
	if tutorial_index == 0:
		progress_tutorial()

## Go back to the main menu.
func _exit() -> void:
	
	TutorialOverlay.close_overlay()
	
	## Save any changes to the equipped gadgets.
	SaveSystem.save_game()
	
	await TransitionManager.transition()
	
	get_tree().change_scene_to_file("res://Scenes/UI/MainMenu/MainMenu.tscn")

func _input(event: InputEvent) -> void:
	
	if event.is_action_pressed("Jump") and tutorial_index == 1:
		progress_tutorial()
