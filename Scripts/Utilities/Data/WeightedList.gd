class_name WeightedList extends List
## A list where each item has a corresponding weight, and
## values can be retrieved based on the weight.

## Each item in the list, with a value of its weight.
var _items :Dictionary[Variant, int]

func _init(items :Dictionary[Variant, int]) -> void:
	_items = items

func pick_item() -> Variant:
	
	# Make an array where each item shows up [its weight] times.
	var array :Array[Variant]
	
	for item in _items:
		for i in _items[item]:
			array.append(item)
	
	# Return a random item from that array.
	return array.pick_random()
