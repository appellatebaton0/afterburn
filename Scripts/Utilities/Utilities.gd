class_name Utils
## Defines a set of static utility functions for
## use in other places.

## A framerate-dependent (safe) T value for lerps made from
##  Halflife & Delta instead of a T value. Great for easing.
## As per Freya Holmer; https://youtu.be/LSNQuFEDOyQ?t=2921
static func get_halflife_weight(halflife:float, delta:float) -> float:
	# Turn the halflife and delta into a T value, and return it.
	return 1.0 - pow(2.0, -delta / halflife)

## Turns a given integer into a string with some amount of digits.
## Ex, 4 with 5 digits returns "00004"
static func digitize(value :int, digits :int) -> String:
	
	var string := str(clampi(value, 0, 10 ** digits - 1))
	
	while string.length() < digits:
		string = "0" + string
	
	return string

## Random value ranging from base - variance to base + variance
static func vrand(base :float, variance :float) -> float:
	return base + randf_range(-variance, variance)

const UNITS_PER_METER := 440.0
## Turn any given distance into 'meters' via a constant.
static func to_meters(units :float) -> float:
	return units / UNITS_PER_METER

## Turn any given distance into meters, formatted as '1000m'.
static func to_meters_string(units :float) -> String:
	return str(int(Utils.to_meters(units))) + "m"

## Returns whether a given point falls within the bounds of a rectangle.
static func point_within_rect(point :Vector2, rect :Rect2) -> bool:
	return point.x >= rect.position.x and point.x <= rect.position.x + rect.size.x and \
		   point.y >= rect.position.y and point.y <= rect.position.y + rect.size.y
