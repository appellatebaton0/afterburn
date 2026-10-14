class_name World extends Node
## Manages loading in sections of the world, amongst other things.

const QUEUE_SIZE := 20
const LOAD_SIZE := 20
const REGION_WIDTH := 1500.0

## The possible regions within the world.
@export var regions :Array[Region]

## The queue of sections to load in.
var queue :Array[PackedScene]

## The x value for the next-loaded section.
var cursor := -1000.0

## The loaded sections.
var load_queue :Array[Section]

func _process(_delta: float) -> void:
	
	# Get the left and right bounds of the camera.
	var camera_rect := Camera.get_camera_rect(self)
	var camera_bounds := Vector2(camera_rect.position.x, camera_rect.position.x + camera_rect.size.x)
	
	## Make sure we have things loaded 200u in front of the right bound.
	while cursor < camera_bounds.y + 200.0:
		
		## Get the PackedScene from the queue, and instantiate it.
		var new :Section = get_queue_front().instantiate()
		
		add_child(new) # Add it to the scene.
		
		new.global_position.x = cursor # Put it at the cursor.
		
		cursor += new.width # Update the cursor.
		
		load_queue.append(new) # Update the loaded queue.
	
	## Unload existing sections that are offscreen.
	var new_queue :Array[Section]
	for section in load_queue:
		if section.global_position.x + section.width < camera_bounds.x:
			section.queue_free()
		else:
			new_queue.append(section)
	load_queue = new_queue

func get_queue_front() -> PackedScene:
	
	## If the size is low, add some to it.
	if queue.size() <= 1:
		var region :Region = regions.pick_random()
		
		queue = region.queue_up(REGION_WIDTH, queue)
	
	return queue.pop_front()
