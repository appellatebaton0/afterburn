class_name WindowMode extends PanelContainer
## Allows the player to change the current window mode.

@onready var selector :OptionButton = $OptionButton

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	selector.selected = DisplayServer.window_get_mode()
	selector.item_selected.connect(_item_selected)

func _item_selected(index:int):
	print("! -> ", index)
	DisplayServer.window_set_mode(index as DisplayServer.WindowMode)
