extends PanelContainer
## The screen where the player can adjust their settings.

const MAIN_MENU_PATH := "res://Scenes/UI/MainMenu/MainMenu.tscn"

## Define Control Nodes.
# Store the volume sliders as Bus: Node.
@onready var vol_sliders :Dictionary[String, VolumeSlider]
@onready var window_mode :WindowMode = $VBoxContainer/VBoxContainer/VBoxContainer2/WindowMode
@onready var back_button :Button = $Back

func _ready() -> void:
	
	for slider :VolumeSlider in find_children("", "VolumeSlider"):
		vol_sliders[slider.bus] = slider
	
	load_settings()
	
	back_button.pressed.connect(_leave)

## Leave back to the main menu.
func _leave() -> void:
	
	# Save any potential setting changes.
	save_settings()
	
	await TransitionManager.transition()
	get_tree().change_scene_to_file(MAIN_MENU_PATH)


## Saving & Loading.
func save_settings() -> void:
	
	var data :Dictionary[String, Variant]
	
	## Save the volume information.
	var vol_data :Dictionary[String, float]
	for slider in vol_sliders.values():
		vol_data[slider.bus] = slider.slider.value
	data["Volume"] = vol_data
	
	## Save the window mode.
	data["WindowMode"] = window_mode.selector.selected
	
	SaveSystem.save_id_data("Settings", data)
func load_settings() -> void:
	
	var data :Dictionary[String, Variant]
	data.assign(SaveSystem.get_save_data("Settings"))
	
	## IF the node isn't ready, the volume slides will be invalid.
	if not is_node_ready():
		await ready
	
	for key in data:
		
		var value = data[key]
		
		match key:
			"Volume":
				for bus :String in value:
					vol_sliders[bus].slider.value = value[bus]
			
			"WindowMode":
				## Load the window mode.
				window_mode.selector.select(value)
