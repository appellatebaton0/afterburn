class_name VolumeSlider extends Control
## A slider that controls the volume of one of the audio buses.

## The bus this slider controls.
@export_enum("SFX", "Music", "Master") var bus :String = "SFX"
@onready var bus_idx := AudioServer.get_bus_index(bus)

## Define the Control nodes
@onready var bus_label :Label   = %BusName
@onready var vol_label :Label   = %Volume
@onready var slider    :HSlider = %Slider
@onready var player    :AudioStreamPlayer = $AudioStreamPlayer

func _ready() -> void:
	
	# Connect the slider's signal to the update function.
	slider.value_changed.connect(_on_slider_changed)
	
	# Update the slider amount from the AudioServer.
	slider.value = AudioServer.get_bus_volume_linear(bus_idx)
	
	# Update the bus label to match the bus.
	bus_label.text = bus
	
	
	

## When the slider's value changes, update the AudioServer.
func _on_slider_changed(value :float) -> void:
	
	player.play()
	
	# Set the bus's volume.
	AudioServer.set_bus_volume_linear(bus_idx, value)
	if bus == "SFX":
		AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("UISFX"), value)
	
	# Set the volume label.
	var volume := roundf(value * 10.0) / 10.0 # Round to the tenths place.
	vol_label.text = str(volume)
	
	await player.finished
	player.volume_db = -6.
	
