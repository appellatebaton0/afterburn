class_name World extends Node2D
## Manages loading in sections of the world, and their contents.

## -- Constants -- ##
#region

# - Spawning Settings - #

# How far in front of the player to spawn things.
# This should be offscreen
const SPAWN_OFFSET := 19000.0

# An additional buffer added to the above to ensure
# floors are always spawned before anything else.
const REGION_BUFFER := 3000.0

# How much the textures of region backdrops get scaled up.
const BACKDROP_SCALAR := 4.0

# How long a region is.
const REGION_WIDTH := 100.0 * Utils.UNITS_PER_METER # 500m.

# - Preloads & Paths - #
const REGION_PATH    := "res://Assets/Resources/Regions/"
const QUEUE_PATH     := "res://Assets/Resources/SpawnQueues/"
const GROUND_SCENE   := preload("res://Scenes/Ground/Ground.tscn")
const TUTORIAL_SCENE := preload("res://Scenes/Tutorial/Tutorial.tscn")

#endregion

@onready var backdrop_parallax :Parallax2D = $ParallaxManager/Backdrop

## The current RegionData stack, with an array for the data
## and one for the minimum and maximum bounds of the region.
var _regions :Array[RegionData]
var _bounds  :Array[Vector2]
var _grounds :Array[Ground] # The ground for each region.
var _backdrop_sets :Array[ColorRect]

## The semisolids currently in the world.
var _semisolids :Array[SemiSolid]:
	get(): 
		_semisolids.clear()
		_semisolids.assign(get_tree().get_nodes_in_group("SemiSolid"))
		return _semisolids

## - The queues for the objects that should spawn.
@onready var _queues := load_spawn_queues()

## The distance the level generation starts from.
var start_distance := 320.0
## The distance the region generation starts from.
const REGION_START_DISTANCE := -6000.0


func _ready() -> void:
	HUD.opacity = 1.0 
	HUD.show()
	
	## Make the tutorial if necessary.
	if not TutorialOverlay.is_trigger_complete("gameplay") and not Engine.is_editor_hint():
		
		# Make and add the scene.
		var tut :Tutorial = TUTORIAL_SCENE.instantiate()
		add_child(tut)
		
		# Offset the normal spawning by the tutorial width.
		start_distance += tut.width
		
	for queue in _queues:
		queue.add_offset(start_distance)
	
	

func _process(_delta: float) -> void:
	
	if Engine.is_editor_hint(): return
	
	## The regions aren't guaranteed to be covering 
	##  the whole screen - make a new region.
	if get_current_bound().x < get_spawn_boundary() + REGION_BUFFER:
		
		make_new_region()
		
		if _bounds.size() > 1:
		
			## Pop regions that are way off screen so we have less info
			## to search through.
			if _bounds.front().y < get_spawn_boundary() - SPAWN_OFFSET:
				_bounds.pop_front()
				_regions.pop_front()
				_grounds.pop_front().queue_free()
				_backdrop_sets.pop_front().queue_free()
	
	## Update all the spawning queues.
	for queue:SpawnQueue in _queues:
		if not queue:
			continue
		queue.update(get_spawn_boundary(), self)
	
	
	queue_redraw()

## Makes a new region and adds it to the stack.
func make_new_region() -> void:
	#if not GameState.region_bag: return
	
	# Get the new region from the bag.
	var new_region :RegionData = GameState.region_bag.pick_item() if not Engine.is_editor_hint() else load_region_set().pick_random()
	
	if new_region:
		
		# Add it to the stack.
		var min_bound := get_current_bound().y
		var max_bound := ceilf((min_bound / REGION_WIDTH) + 1) * REGION_WIDTH
		
		_regions.append(new_region)
		_bounds.append(Vector2(min_bound, max_bound))
		
		# Make the ground and add that to the stack too.
		
		var new_ground :Ground = GROUND_SCENE.instantiate()
		
		ensure_parent(new_ground)
		
		new_ground.update_texture(new_region)
		
		new_ground.global_position.x = min_bound
		new_ground.width = max_bound - min_bound
		
		# Make the backdrop here.
		var backdrop_set := make_new_backdrop(new_region, Vector2(min_bound, max_bound))
		
		_backdrop_sets.append(backdrop_set)
		
		_grounds.append(new_ground)

## Make a new backdrop, and return its encompassing ColorRect.
func make_new_backdrop(region :RegionData, bounds :Vector2) -> ColorRect:
	
	# Turn the bounds into bounds relative to the parallax.
	var texture_bounds := bounds * backdrop_parallax.scroll_scale.x
	
	# Make a ColorRect that will clip the backdrop textures,
	# to ensure the player never sees two textures overlap.
	var backdrop_set :ColorRect
	backdrop_set = ColorRect.new()
	
	backdrop_parallax.add_child(backdrop_set)
	
	backdrop_set.size = Vector2(texture_bounds.y - texture_bounds.x, 12500)
	backdrop_set.position = Vector2(texture_bounds.x, -backdrop_set.size.y)
	backdrop_set.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	
	# Add all the textures to the backdrop set.
	var texture_distance := texture_bounds.x
	while texture_distance < texture_bounds.y:
		var texture := region.backdrop_bag.pick_item() as Texture2D
		
		if not texture: continue
		
		var width := texture.get_width() * BACKDROP_SCALAR
		var height := texture.get_height() * BACKDROP_SCALAR
		
		var texture_node := Sprite2D.new()
		texture_node.texture = texture
		texture_node.scale = Vector2.ONE * BACKDROP_SCALAR
		
		backdrop_set.add_child(texture_node)
		
		texture_node.global_position.x = texture_distance + (width / 2.0)
		texture_node.global_position.y = -height / 2.0
		
		texture_distance += width
	
	return backdrop_set

#var colors :Dictionary[Vector2, Color]
#func _draw() -> void:
	#
	#draw_line(Vector2(get_spawn_boundary(), -800.0) - position, Vector2(get_spawn_boundary(), 800.0) - position, Color.BLUE, 20.0)
	#
	#for bound in _bounds:
		#var rect := Rect2(bound.x, -4000.0, bound.y - bound.x, 4000.0)
		#
		#rect.position -= position
		#
		#if not colors.has(bound):
			#colors[bound] = Color(randf(), randf(), randf(), 0.8)
		#
		#draw_rect(rect, colors[bound], false, 64.0)

#endregion

## -- Helper Functions -- ##
#region

## Ensures a node is a child of this one.
func ensure_parent(node :Node) -> void:
	
	var target := $EditorRoot if Engine.is_editor_hint() else self
	
	var parent := node.get_parent()
	
	if parent == target: return # Already is.
	
	# Has no parent, add it to this.
	if parent == null: 
		target.add_child(node)
	
	# Has a parent, reparent to this.
	else:
		node.reparent(target)

## Get the current region.
func get_current_region() -> RegionData:
	return _regions.back()

## Get the current region's bound.
func get_current_bound() -> Vector2:
	if _bounds.is_empty(): 
		# Return a blank bound when there are none,
		# so the regions are made behind the player's spawn.
		return Vector2.ONE * REGION_START_DISTANCE
	return _bounds.back()

## Get the upcoming region.
func get_upcoming_region() -> RegionData:
	return _regions[_regions.size() - 2]
	
## Get the upcoming region's bound.
func get_upcoming_region_bound() -> Vector2:
	if _bounds.is_empty(): 
		# Return a negative bound when there are none,
		# so the regions are made behind the player's spawn.
		return Vector2.ONE * REGION_START_DISTANCE
	return _bounds[_bounds.size() - 2]

## Get the bound edge nearest to a point.
func get_nearest_bound_edge(to :float) -> float:
	
	var closest :float = -INF
	
	for bound in _bounds:
		if abs(bound.y - to) < abs(closest - to):
			closest = bound.y
	
	return closest

## Get the region at a given position.
func get_region_at(distance :float) -> RegionData:
	
	for i in _bounds.size():
		var bound := _bounds[i]
		
		# If this bound contains the distance, we've
		# found our region.
		if distance > bound.x and distance <= bound.y:
			
			# Make sure the region exists rq.
			if not _regions.size() > i:
				return null
			
			return _regions[i]
	
	# None contain this point.
	return null

## Get the bound at a given position.
## Get the region at a given position.
func get_bound_at(distance :float) -> Vector2:
	
	for i in _bounds.size():
		var bound := _bounds[i]
		
		# If this bound contains the distance, we've
		# found our region.
		if distance > bound.x and distance <= bound.y:
			
			# Make sure the region exists rq.
			if not _bounds.size() > i:
				return -Vector2.INF
			
			return _bounds[i]
	
	# None contain this point.
	return -Vector2.INF

## Get the heights of the semisolids at a given point.
func get_semisolid_heights(distance :float, ignore :SemiSolid = null, base_heights :Array[int] = [-1]) -> Array[int]:
	
	var heights :Array[int] = base_heights
	
	for solid in _semisolids:
		if solid == ignore: continue
		
		
		if solid.global_position.x <= distance and solid.global_position.x + solid.get_width() >= distance:
			heights.append(solid.get_height())
	
	return heights

## Get a random height value based on the semisolids at a point.
func get_random_semisolid_height(distance :float) -> int:
	
	# Just pick one from the options.
	var height = get_semisolid_heights(distance).pick_random()
	
	# No semisolids. Return -1.
	if height == null: return -1
	
	return height

## Find a semisolid by height and distance.
func find_semisolid(distance :float, height :int) -> SemiSolid:
	
	for solid in _semisolids:
		
		if solid.get_height() != height: continue
		
		if solid.global_position.x <= distance and solid.global_position.x + solid.get_width() >= distance:
			return solid
	
	return null

## Gets the position of the boundary at which Objects
## spawn into the world.
func get_spawn_boundary() -> float:
	return GameState.distance_traveled + SPAWN_OFFSET

## Get all the possible regions.
static func load_region_set() -> Array[RegionData]:
	
	var arr :Array[RegionData]
	var dir = DirAccess.open(REGION_PATH)
	
	## Iterate through the files in the directory.
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if not dir.current_is_dir():
				
				# Load the file.
				var file = load(REGION_PATH + file_name)
				
				# If it's a region, add it to the list.
				if file is RegionData:
					arr.append(file)
					
			file_name = dir.get_next()
	else:
		print("An error occurred when trying to access the path.")
	
	return arr

## Get all the SpawnQueues
static func load_spawn_queues() -> Array[SpawnQueue]:
	
	var dir = DirAccess.open(QUEUE_PATH)
	
	var queues :Array[SpawnQueue]
	
	if dir:
		dir.list_dir_begin()
		var file_name :String
		while true:
			file_name = dir.get_next()
			if file_name == "":
				break
			
			# Skip directories
			if dir.current_is_dir(): continue
			
			# Make sure it's a Resource.
			if not file_name.ends_with(".tres"): continue
			
			var file :Resource = load(QUEUE_PATH + file_name)
			
			if file is SpawnQueue:
				queues.append(file)
			
	else:
		print("An error occurred when trying to access the path.")
	
	return queues

#endregion
