extends Node

## Defines a set of static utility functions for
## use in other places.

## A framerate-dependent (safe) T value for lerps made from
##  Halflife & Delta instead of a T value. Great for easing.
## As per Freya Holmer; https://youtu.be/LSNQuFEDOyQ?t=2921
func get_halflife_weight(halflife:float, delta:float) -> float:
	# Turn the halflife and delta into a T value, and return it.
	return 1.0 - pow(2.0, -delta / halflife)
	
func _physics_process(delta: float) -> void:
	## Process all the special inputs.
	BufferedInput.process_all(delta)
