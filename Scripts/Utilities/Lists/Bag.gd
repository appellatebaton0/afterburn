class_name Bag extends List
## A simple helper for a bag, where every time an item is retrieved it's
## removed.

## The default storage of items and their amounts.
@export var _default_storage :Dictionary[Variant, int]

## The current items and the amounts of each in the bag.
var _storage :Dictionary[Variant, int]

## The last item retrieved.
var _last :Variant

## Updates the default storage from a dictionary.
func store_from_dict(dict :Dictionary[Variant, int]) -> void:
	_default_storage = dict.duplicate()
	refill()

## Updates the default storage from a list and an amount for all items.
func store_from_array(arr :Array[Variant], amount :int) -> void:
	_default_storage.clear()
	
	for item in arr:
		_default_storage[item] = amount
	
	refill()

## Refill the bag.
func refill() -> void:
	_storage = _default_storage.duplicate()

## Whether the bag is empty.
func is_empty() -> bool:
	
	for weight in _storage.values():
		if weight > 0: # There's an item with a weight,
			return false # so the storage isn't empty.
	
	return true

## Get an item from the bag.
func pick_item(auto_refill := true) -> Variant:
	
	
	if auto_refill and is_empty():
		refill()
	
	# Make a copy of the storage w/o any copies of the last index.
	var this_storage :Dictionary[Variant, int] = _storage.duplicate()
	if _storage.values().size() > 1:
		this_storage.erase(_last)
	
	## The sum of all the weights.
	var sum := 0
	
	for weight in this_storage.values():
		sum += weight
	
	## The index to get.
	var idx := randi_range(0, sum)
	
	## Actually get the item from storage.
	for item in this_storage:
		var weight := this_storage[item]
		
		# Subtract the index by the distance travelled through
		# the set by this item.
		idx -= weight
		
		# If the index hits 0, we've reached the item 
		# we're looking for.
		if idx <= 0:
			_storage[item] -= 1
			_last = item
			return item
	
	_last = null
	
	## Something went wrong.
	return null

func _to_string() -> String: return str(_storage)
