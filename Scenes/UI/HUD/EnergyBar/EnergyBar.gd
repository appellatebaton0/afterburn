class_name EnergyBar extends PanelContainer
## The bar that displays the player's remaining energy.

@export var normal_color :Color
@export var normal_border_color :Color

@export var danger_color :Color
@export var danger_border_color :Color

@onready var shader :ShaderMaterial = material

# The easing applied to the remaining energy. See get_eased_energy.
const EASING := 0.8

var value := 0.0

func _process(delta: float) -> void:
	# Update the value of the progressbar.
	value = lerp(value, get_eased_energy(), Utils.get_halflife_weight(0.1, delta))
	
	# Update the shader running the actual progressbar.
	shader.set_shader_parameter("threshold", value / GameState.MAX_ENERGY)
		

## Returns the energy remaining, with it eased a little bit
## so the energy seems to go down slower as it nears zero, to
## create extra tension. 
## https://www.desmos.com/calculator/ct1pmgfymf
func get_eased_energy() -> float:
	
	var x := GameState.energy_remaining
	var m := GameState.MAX_ENERGY
	var e := EASING
	
	return m - ( pow(abs(x - m), e) / pow(m, e - 1) )
