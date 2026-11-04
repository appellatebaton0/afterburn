class_name World extends Node2D
## Manages loading in sections of the world, and their contents.

## -- Constants -- ##
#region

# - Spawning Settings - #

# How far in front of the player to spawn things.
# This should be offscreen
const SPAWN_OFFSET := 19000.0

# How long a region is.
const REGION_WIDTH := 64000.0
# The +- variance in the region width.
const REGION_WIDTH_VARIANCE := 6400.0

# - Semisolid Spawn Settings.
const SEMISOLID_DESPAWN_OFFSET := 36000. # How far behind the spawn boundary to despawn.
const SEMISOLID_SPAWN_OFFSET   := 5400.0 # The spacing between semisolids.
const SEMISOLID_SPAWN_VARIANCE := 4800.0 # The variance in the above.

const SEMISOLID_WIDTH          := 7500.0 # How wide each semisolid is.
const SEMISOLID_WIDTH_VARIANCE := 1600.0 # The variance in the above.
const SEMISOLID_WIDTH_SNAP     := 640.0   # The step the semisolid's width snaps to.

# - Obstacle Spawn Settings.
const OBSTACLE_SPAWN_OFFSET   := 5400. # The spacing between obstacles.
const OBSTACLE_SPAWN_VARIANCE := 2000.0 # The variance in the above.

# - Preloads & Paths - #
const REGION_PATH     := "res://Assets/Resources/Regions/"
const OBSTACLE_SCENE  := preload("res://Scenes/Obstacle/Obstacle.tscn")
const CRYSTAL_SCENE   := preload("res://Scenes/Crystal/Crystal.tscn")
const SEMISOLID_SCENE := preload("res://Scenes/SemiSolid/SemiSolid.tscn")
const GROUND_SCENE    := preload("res://Scenes/Ground/Ground.tscn")
const ROBOT_SCENE     := preload("res://Scenes/Enemy/Robot/Robot.tscn")
const DRONE_SCENE     := preload("res://Scenes/Enemy/Drone/Drone.tscn")

#endregion

## The bag for the possible regions
@onready var region_bag :Bag
@onready var backdrop_parallax :Parallax2D = $Backdrop
@onready var game_over :GameOverScreen = $GameOver

## The current RegionData stack, with an array for the data
## and one for the minimum and maximum bounds of the region.
var _regions :Array[RegionData]
var _bounds  :Array[Vector2]
var _grounds :Array[Ground] # The ground for each region.
var _backdrop_sets :Array[Array]

## The semisolids currently in the world.
var _semisolids :Array[SemiSolid]

## - The queues for the objects that should spawn.
@onready var _obstacle_queue  := SpawnQueue.new(_setup_obstacle, OBSTACLE_SCENE, -1, -1, OBSTACLE_SPAWN_OFFSET, OBSTACLE_SPAWN_VARIANCE)
@onready var _crystal_queue   := SpawnQueue.new(_setup_crystal, CRYSTAL_SCENE, SpawnQueue.DEFAULT_SPAWN_DISTANCE * 1.5)
@onready var _robot_queue     := SpawnQueue.new(_setup_robot, ROBOT_SCENE, -1, -1, SpawnQueue.DEFAULT_SPAWN_DISTANCE * 2.6)
@onready var _drone_queue     := SpawnQueue.new(_setup_drone, DRONE_SCENE, SpawnQueue.DEFAULT_SPAWN_DISTANCE * 3.0, -1, SpawnQueue.DEFAULT_SPAWN_DISTANCE * 2.6)
@onready var _semisolid_queue := SpawnQueue.new(_setup_semi_solid, SEMISOLID_SCENE, -1,
	SEMISOLID_DESPAWN_OFFSET, SEMISOLID_SPAWN_OFFSET, SEMISOLID_SPAWN_VARIANCE)

func _ready() -> void:
	region_bag = Bag.new(load_region_set(), 1)
	
	game_over.hide()
	HUD.opacity = 1.0 
	HUD.show()
	
	GameState.run_ended.connect(_on_run_end)

func _process(_delta: float) -> void:
	
	
	## The regions aren't guaranteed to be covering 
	##  the whole screen - make a new region.
	#print(_bounds)
	#print(get_current_bound().x, " - ", get_spawn_boundary())
	if get_current_bound().x < get_spawn_boundary():
		
		print("Making new")
		
		make_new_region()
		
		print("Bound: ", get_spawn_boundary())
		print("Under: ", get_spawn_boundary() - SPAWN_OFFSET)
		
		if _bounds.size() > 1:
		
			## Pop regions that are way off screen so we have less info
			## to search through.
			if _bounds.front().y < get_spawn_boundary() - SPAWN_OFFSET:
				print("Despawning region @ ", _bounds.front().y)
				_bounds.pop_front()
				_regions.pop_front()
				_grounds.pop_front().queue_free()
				for sprite :Sprite2D in _backdrop_sets.pop_front():
					sprite.queue_free()
	
	## Update all the spawning queues.
	for queue:SpawnQueue in [_obstacle_queue, _crystal_queue, 
							_semisolid_queue, _robot_queue, _drone_queue]:
		queue.update(get_spawn_boundary())
	
	
	queue_redraw()

## Makes a new region and adds it to the stack.
func make_new_region() -> void:
	if not region_bag: return
	
	# Get the new region from the bag.
	var new_region :RegionData = region_bag.pick_item() 
	
	#print(new_region)
	if new_region:
		
		# Add it to the stack.
		var min_bound := get_current_bound().y
		var max_bound := min_bound + vrand(REGION_WIDTH, REGION_WIDTH_VARIANCE)
		
		_regions.append(new_region)
		_bounds.append(Vector2(min_bound, max_bound))
		
		# Make the ground and add that to the stack too.
		
		var new_ground :Ground = GROUND_SCENE.instantiate()
		
		_ensure_parent(new_ground)
		
		new_ground.update_texture(new_region)
		
		new_ground.global_position.x = min_bound
		new_ground.width = max_bound - min_bound
		
		print("Made new ground at ", min_bound, " to ", max_bound)
		
		
		var backdrop_set :Array[Sprite2D]
		
		# Add all the textures to the backdrop.
		var texture_distance := min_bound * backdrop_parallax.scroll_scale.x
		while texture_distance < max_bound * backdrop_parallax.scroll_scale.x:
			var texture := new_region.backdrop_textures.pick_random() as Texture2D
			
			var width := texture.get_width()
			var height := texture.get_height()
			
			var texture_node := Sprite2D.new()
			texture_node.texture = texture
			
			backdrop_parallax.add_child(texture_node)
			
			texture_node.position.x = texture_distance + (width / 2.0)
			texture_node.position.y = -height / 2.0
			
			texture_distance += width
			
			backdrop_set.append(texture_node)
		
		_backdrop_sets.append(backdrop_set)
		
		_grounds.append(new_ground)

var colors :Dictionary[Vector2, Color]
func _draw() -> void:
	
	draw_line(Vector2(get_spawn_boundary(), -800.0) - position, Vector2(get_spawn_boundary(), 800.0) - position, Color.BLUE, 20.0)
	
	for bound in _bounds:
		var rect := Rect2(bound.x, -4000.0, bound.y - bound.x, 4000.0)
		
		rect.position -= position
		
		if not colors.has(bound):
			colors[bound] = Color(randf(), randf(), randf(), 0.8)
		
		draw_rect(rect, colors[bound], false, 64.0)

## Open the Game Over menu when the run ends.
func _on_run_end() -> void:
	
	game_over.show()
	game_over.opacity = 0.
	
	var tween := create_tween()
	
	tween.tween_property(game_over, "opacity", 1.0, 0.3)
	tween.parallel().tween_property(HUD, "opacity", 0.0, 0.3)
	tween.tween_callback(HUD.hide)
	
	await TransitionManager.custom_transition(tween)
	
	

## -- Setting Up Objects -- ##
#region

## - Obstacles
func _setup_obstacle(node :Node2D, distance :float) -> void:
	
	#print("setting up ", node)
	
	_ensure_parent(node)
	
	if node is Obstacle:
		
		# Get the region this obstacle's in.
		var region := get_region_at(distance)
		
		## Set the values necessary from the region.
		if region and not region.obstacle_pool.is_empty():
			
			#print("updating!?")
			
			# Get a random pair from the pool.
			var key :SpriteFrames = region.obstacle_pool.keys().pick_random()
			var value :PackedVector2Array = region.obstacle_pool[key]
			
			# Set up the obstacle.
			node.update(key, value)
		
		# Place this atop a random semisolid at this distance.
		var height := get_random_semisolid_height(distance)
		
		# Find said semisolid.
		var solid := find_semisolid(distance, height)
		
		# Default the position to the distance.
		node.position.x = distance
		
		# If we're on a semisolid and not the floor, make sure we're
		# all the way on that semisolid.
		if solid:
			
			# Solid's right edge ends before obstacle's right edge.
			# Snap to the right edge of the solid.
			if solid.global_position.x + solid.width < distance + Obstacle.HALF_WIDTH:
				node.position.x = solid.global_position.x + solid.width - Obstacle.HALF_WIDTH
			
			# Solid's left edge is past obstacle's left edge.
			# Snap to the left edge of the solid.
			elif solid.global_position.x > distance - Obstacle.HALF_WIDTH:
				node.position.x = solid.global_position.x + Obstacle.HALF_WIDTH
		
		# Set the height to that of the semisolid it's on / the ground.
		node.position.y = (height + 1) * -SemiSolid.HEIGHT

## - Crystals
func _setup_crystal(node :Node2D, distance :float) -> void:
	
	_ensure_parent(node)
	
	if node is Crystal:
		
		# Figure out how high to place this to be atop
		# a random semisolid at this distance.
		var semisolid_offset := -SemiSolid.HEIGHT - get_random_semisolid_height(distance)
		
		# Place it where it should be.
		node.position.x = distance
		node.position.y = -Crystal.HEIGHT + semisolid_offset

## - SemiSolids
func _setup_semi_solid(node :Node2D, distance :float) -> void:
	_ensure_parent(node)
	
	if node is SemiSolid:
		
		# Place it where it goes; SemiSolids stack 
		# atop each other.
		node.position.x = distance
		node.position.y = SemiSolid.HEIGHT * -get_semisolid_low_height(distance, node)
		
		# Randomize the width.
		var width := vrand(SEMISOLID_WIDTH, SEMISOLID_WIDTH_VARIANCE)
		
		# Snap it.
		width = roundf(width / SEMISOLID_WIDTH_SNAP) * SEMISOLID_WIDTH_SNAP
		
		# Update the semisolid.
		node.width = width
		
		# Make sure the semisolid is stored, 
		# for the helper functions that need it.
		if not _semisolids.has(node):
			_semisolids.append(node)

## - Robots
func _setup_robot(node :Node2D, distance :float):
	
	_ensure_parent(node)
	
	if node is Robot:
		
		# Place this atop a random semisolid at this distance.
		var options :Array[int] = [-1]
		
		for height in get_semisolid_heights(distance, null, []):
			
			for i in height + 1:
				options.append(height)
		
		var height = options.pick_random()
		
		# Set the position.
		node.position.x = distance
		node.position.y = (height) * -SemiSolid.HEIGHT - (Robot.HEIGHT / 2.0)

## - Drones
func _setup_drone(node :Node2D, distance :float):
	
	_ensure_parent(node)
	
	if node is Drone:
		
		# Place this atop a random semisolid at this distance.
		var options :Array[int] = [-1]
		
		for height in get_semisolid_heights(distance, null, []):
			
			for i in height + 1:
				options.append(height)
		
		var height = options.pick_random()
		
		# Set the position.
		node.position.x = distance
		node.position.y = (height + 1.5) * -SemiSolid.HEIGHT

#endregion

## -- Helper Functions -- ##
#region

## Ensures a node is a child of this one.
func _ensure_parent(node :Node) -> void:
	
	var parent := node.get_parent()
	
	if parent == self: return # Already is.
	
	# Has no parent, add it to this.
	if parent == null: 
		add_child(node)
	
	# Has a parent, reparent to this.
	else:
		node.reparent(self)

## Get the current region.
func get_current_region() -> RegionData:
	return _regions.back()

## Get the current region's bound.
func get_current_bound() -> Vector2:
	if _bounds.is_empty(): 
		# Return a negative bound when there are none,
		# so the regions are made behind the player's spawn.
		return Vector2.ONE * -3000.0
	return _bounds.back()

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

## Get the heights of the semisolids at a given point.
func get_semisolid_heights(distance :float, ignore :SemiSolid = null, base_heights :Array[int] = [-1]) -> Array[int]:
	
	var heights :Array[int] = base_heights
	
	for solid in _semisolids:
		if solid == ignore: continue
		
		if solid.global_position.x <= distance and solid.global_position.x + solid.width >= distance:
			heights.append(solid.get_height())
	
	return heights

## Get a random height value based on the semisolids at a point.
func get_random_semisolid_height(distance :float) -> int:
	
	# Just pick one from the options.
	#print("pick from ", get_semisolid_heights(distance))
	var height = get_semisolid_heights(distance).pick_random()
	
	# No semisolids. Return -1.
	if height == null: return -1
	
	return height

## Get the lowest point that doesn't have any semisolids at a point.
func get_semisolid_low_height(distance :float, ignore :SemiSolid = null) -> int:
	
	var heights :Array[int] = get_semisolid_heights(distance, ignore)
	
	var low_height := 0
	
	while heights.has(low_height):
		low_height += 1
	
	return low_height

## Find a semisolid by height and distance.
func find_semisolid(distance :float, height :int) -> SemiSolid:
	
	for solid in _semisolids:
		
		if solid.get_height() != height: continue
		
		if solid.global_position.x <= distance and solid.global_position.x + solid.width >= distance:
			return solid
	
	return null

## Gets the position of the boundary at which Objects
## spawn into the world.
func get_spawn_boundary() -> float:
	return GameState.distance_traveled + SPAWN_OFFSET

## Get all the possible regions.
func load_region_set() -> Array[RegionData]:
	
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

## Random value ranging from base - variance to base + variance
static func vrand(base :float, variance :float) -> float:
	return base + randf_range(-variance, variance)

#endregion
