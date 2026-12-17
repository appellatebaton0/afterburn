class_name WeightedList extends List
## A list where each item has a corresponding weight, and
## values can be retrieved based on the weight.

## Each item in the list, with a value of its weight.
@export var _items :Dictionary[Variant, int]
var _weight_sum :int # The sum of all the weights.

# Workaround to exports not being initialized during init,
# as per https://github.com/godotengine/godot-proposals/issues/296.
func _init(items :Dictionary[Variant, int] = {}) -> void:
	call_deferred("_ready", items)
func _ready(items :Dictionary[Variant, int]) -> void:
	
	if _items == null:
		_items = items
	
	_weight_sum = 0
	for count in _items.values():
		_weight_sum += count

func pick_item() -> Variant:
	
	# Treat it like an array where each item shows up [its weight] times,
	# but start by figuring out the index via a random number.
	var value := randi_range(0, _weight_sum)
	
	for item in _items:
		var count := _items[item]
		
		## The value lands on this item, return it.
		if value <= count:
			return item
		
		## Otherwise, subtract by the count and move on.
		value -= count
	
	## Something went wrong; use a random one.
	## (should be unreachable)
	return _items.keys().pick_random()
