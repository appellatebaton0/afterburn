@tool
class_name BasicOffsetStrategy extends OffsetStrategy
## Takes in literally just the distance and variance for the offset,
## along with an optional separate argument for the first spawn.
## (A majority of this is complex editor abuse to give it some 
## extra utility for iteration).

# Most of these are referenced w/ get(), so the engine doesn't know they're used.
@warning_ignore_start("unused_private_class_variable")

@export var _default_base := 6000.0
@export var _default_variance := 1200.0

enum Type {VALUE, FACTOR}

@export var _unique_first_offset := true:
	set(to):
		_unique_first_offset = to
		notify_property_list_changed()

var _is_first := true

func get_offset():
	
	if _unique_first_offset and _is_first:
		print("Getting' first... -> ", _unique_first_offset, _is_first)
		_is_first = false
		return _get_value("_first_offset")
	
	return _get_value("_offset")

func _get_value(prefix :String) -> float:
	
	var type :Type  = get(prefix + "_type")
	var base :float = get(prefix + "_base")
	var vari :float = get(prefix + "_variance")
	
	match type:
		Type.VALUE:
			return Utils.vrand(base, vari)
		Type.FACTOR:
			return Utils.vrand(_default_base * base, vari)
	
	return 0.0

#region EXTRA EDITOR FUNCTIONALITY

## All the specially-managed properties are stored in a dict,
## so we can run them through _get and _set.
var ext_properties :Dictionary[String, Variant] = {
	"_first_offset_type": Type.VALUE,
	"_first_offset_base": -1.,
	"_first_offset_variance": 0.0,

	"_offset_type": Type.VALUE,
	"_offset_base": -1.,
	"_offset_variance": -1.
}

# Shared prefixes and suffixes for easier searching.
var prefixes :Array[String] = ["_offset"]:
	get():
		if _unique_first_offset:
			return ["_first_offset"] + prefixes
		return prefixes
const SUFFIXES :Array[String] = ["_type", "_base", "_variance"]

## Export all the properties from the dict to the editor
## (only export _first_offsets if _unique_first_offset is true)
func _get_property_list() -> Array[Dictionary]:
	
	var properties :Array[Dictionary]
	
	for prefix in prefixes:
		
		# Make a group for this prefix.
		properties.append({
				"name": prefix.capitalize(),
				"type": TYPE_INT,
				"hint_string": prefix,
				"usage": PROPERTY_USAGE_GROUP,
			})
		
		# Export each value by suffix.
		for suffix in SUFFIXES:
			match suffix:
				"_type":
					properties.append({
						"name": prefix + suffix,
						"type": TYPE_INT,
						"hint": PROPERTY_HINT_ENUM,
						"hint_string": "Value,Factor",
					})
				_:
					properties.append({
						"name": prefix + suffix,
						"type": TYPE_FLOAT,
					})
	
	return properties

## Give the dict properties default values 
# Tell the editor they all have defaults.
func _property_can_revert(property: StringName) -> bool:
	for prefix in prefixes:
		for suffix in SUFFIXES:
			if property == prefix + suffix:
				return true
	return false
# Tell it their defaults.
func _property_get_revert(property: StringName) -> Variant:

	for suffix in SUFFIXES:
		if not property.contains(suffix): continue
		
		match suffix:
			"_type":
				return 0
			_:
				return get("_default" + suffix)
	return null

# Set properties to the dict.
func _set(property: StringName, value: Variant) -> bool:
	for prefix in prefixes:
		for suffix in SUFFIXES:
			
			if not property == prefix + suffix: continue
			
			ext_properties[property] = value
	
	return false

# Get properties from the dict. Secretly sets values that 
# match the default to -1, and switches them back out when they're
# retrieved, so changing the default changes all the values set to it.
func _get(property: StringName) -> Variant:
	for prefix in prefixes:
		for suffix in SUFFIXES:
			
			if not property == prefix + suffix: continue
			
			var value = ext_properties[property] if \
				ext_properties.has(property) else null
			
			if suffix == "_type":
				return value
			
			var default :float = get("_default" + suffix)
			
			var type :Type = get(prefix + "_type")
			
			if type == Type.VALUE or suffix == "_variance":
				if value == default:
					set(property, -1.0)
				
				#if property == "_first_offset_base":
					#print(get(prefix + "_type") == Type.VALUE)
				
				if value < 0 or value == null:
					return get("_default" + suffix)
			
			return value
	
	return null

#endregion
