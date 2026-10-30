extends CanvasLayer
## The 

@onready var main := $MarginContainer

@export var opacity :float = 0.0:
	set(to):
		main.modulate.a = to
		opacity = to
