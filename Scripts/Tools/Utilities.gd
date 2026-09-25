class_name Utils extends Node

## Defines a set of static utility functions for
## use in other places.

## A framerate-dependent (safe) lerp that uses Halflife
## & Delta instead of a T value. Great for easing.
## As per Freya Holmer; https://youtu.be/LSNQuFEDOyQ?t=2921
func hl_lerp(from: Variant, to: Variant, halflife:float, delta:float) -> Variant:
	
	# Turn the halflife and delta into a T value.
	var _t := 1.0 - pow(2.0, -delta / halflife)
	
	# Lerp between the values with the newly-made T.
	return lerp(from, to, _t) 

func _process(delta: float) -> void:
	## Process all the special inputs.
	BufferedInput.process_all(delta)
