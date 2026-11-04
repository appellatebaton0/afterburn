@tool
class_name MaterialCounter extends HBoxContainer
## A simple counter that indicates an amount of materials.

## Whether to use the materials the player has, instead of some given value.
@export var use_material_count := true

## The value to display if [use_material_count] is false.
@export var value :int:
	set = set_value

## The size of the texture of the icon.
@export var texture_size := 20:
	set(to):
		
		if not is_node_ready():
			await ready
		
		texture.custom_minimum_size = Vector2.ONE * to
		
		texture_size = to

## The digits of the label.
@export var digits := 4:
	set(to):
		if not is_node_ready():
			await ready
		
		digits = to
		
		label.text = Utils.digitize(value, digits)

## The size of the font of the label.
@export var font_size := 20:
	set(to):
		
		if not is_node_ready():
			await ready
		
		label.add_theme_font_size_override("font_size", to)
		
		font_size = to

@onready var texture := $Texture
@onready var label   := $Count

func _ready() -> void:
	
	## If using material count, set that up.
	if use_material_count and not Engine.is_editor_hint(): 
		GameState.materials_changed.connect(set_value)
		set_value(GameState.materials)

func set_value(to :int):
	
	if not is_node_ready():
		await ready
	
	value = to
	
	label.text = Utils.digitize(value, digits)
