extends PanelContainer
## The screen where the player can adjust their settings.

# Store the volume sliders as Bus: Node.
@onready var vol_sliders :Dictionary[String, VolumeSlider]

@onready var window_mode :WindowMode = $VBoxContainer/VBoxContainer/VBoxContainer2/WindowMode

func _ready() -> void:
	
	for slider :VolumeSlider in find_children("", "VolumeSlider"):
		vol_sliders[slider.bus] = slider
	
	SaveSystem.register_saveable("Settings", save_settings, load_settings)



func save_settings() -> Dictionary[String, Variant]:
	
	var data :Dictionary[String, Variant]
	
	## Save the volume information.
	var vol_data :Dictionary[String, float]
	for slider in vol_sliders.values():
		vol_data[slider.bus] = slider.slider.value
	data["Volume"] = vol_data
	
	## Save the window mode.
	data["WindowMode"] = window_mode.selector.selected
	
	return data

func load_settings(data :Dictionary[String, Variant]) -> void:
	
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
