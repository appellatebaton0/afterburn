class_name RegionData extends Resource
## A unified place to store all the data needed to construct a Region.

## The looping texture used for the ground in this region.
@export var ground_texture :Texture2D

## The looping texture used for [SemiSolid]s in this region.
@export var semisolid_texture :Texture2D

## All the backdrop textures for the region.
@export var backdrop_textures :Array[Texture2D]

## All the [Obstacle]s, as a pair of the animation and the collider polygon for the obstacle.
@export var obstacle_pool :Dictionary[SpriteFrames, PackedVector2Array]
