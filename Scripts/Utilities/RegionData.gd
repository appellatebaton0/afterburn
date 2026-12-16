class_name RegionData extends Resource
## A unified place to store all the data needed to construct a Region.

## The looping texture used for the ground in this region.
@export var ground_texture :Texture2D

## The looping texture used for [SemiSolid]s in this region.
@export var semisolid_texture :Texture2D

## All the backdrop textures for the region.
@export var backdrop_textures :Array[Texture2D]
var backdrop_bag :Bag

## The colors used in the region's sky gradient.
@export var sky_colors :PackedColorArray
## The tint applied to the clouds in this region.
@export var cloud_tint :Color

func _init() -> void:
	call_deferred("_ready")
func _ready() -> void:
	backdrop_bag = Bag.new()
	backdrop_bag.store_from_array(backdrop_textures, 1)
