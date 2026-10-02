class_name Region extends Resource
## Defines a category of [Sections] that make up a whole region,
## as well as the transitions from other regions to this region.

## The [Section]s used to transition from a given [Region] to this one.
@export var transitions :Dictionary[Region, PackedScene]:
	set = set_transitions

## The sections within this [Region].
@export var sections :Array[PackedScene]:
	set = set_sections

## Set up the transitions when they're set.
func set_transitions(to :Dictionary[Region, PackedScene]) -> void:
	
	## Remove the meta data from the current set.
	assign_metadata(transitions.values(), true)
	
	transitions = to
	
	## Set the meta data on the new set.
	assign_metadata(transitions.values())
## Set up the sections when they're set.
func set_sections(to :Array[PackedScene]) -> void:
	
	## Remove the meta data from the current set.
	assign_metadata(sections, true)
	
	sections = to
	
	## Set the meta data on the new set.
	assign_metadata(sections)

## Return a given queue with some length of this section added onto it.
func queue_up(minimum_width :float, existing_queue :Array[PackedScene] = []) -> Array[PackedScene]:
	
	## Getting the previous region.
	
	var previous_region :Region = null
	
	# Try to read from the front of the current queue.
	if existing_queue.size() > 0:
		var front :PackedScene = existing_queue.front()
		
		if front and front.has_meta("Region"): # Make sure it has a region.
			previous_region = front.get_meta("Region") # Use that region.
	
	## Try to queue up a transition from that region, if possible + necessary.
	
	#if previous_region:
		#print(previous_region.resource_path, " -> ", transitions.has(previous_region.resource_path))
		#print(transitions)
	if previous_region and transitions.has(previous_region):
		
		var transition := transitions[previous_region]
		
		if transition:
			existing_queue.append(transition)
			
			minimum_width -= get_width(transition)
	
	## Add the rest of the queue, until the width runs out.
	
	var bag := Bag.new(sections, 2)
	while minimum_width > 0:
		
		# Get the section to add.
		var this :PackedScene = bag.pick_item()
		# Add it to the queue.
		existing_queue.append(this)
		
		# Get its width.
		var width := get_width(this)
		# Subtract its width from the remaining distance to fill.
		minimum_width -= width
	
	## Return the new queue.
	
	return existing_queue

## Assign / unassign the region metadata from a set of packed scenes.
func assign_metadata(to_set :Array[PackedScene], removal := false):
	for packed_scene :PackedScene in to_set:
		
		if removal: # Remove the metadata.
			if not packed_scene.has_meta("Region"): continue
			packed_scene.remove_meta("Region")
		
		else: # Set the metadata.
			if packed_scene.has_meta("Region"): continue
			packed_scene.set_meta("Region", self)

## Get the width of a Section PackedScene from its SceneState.
func get_width(of :PackedScene) -> float:
	
	var state := of.get_state()
	
	# 0 is the root - we're always looking at the root.
	# Look for the width property.
	for i in state.get_node_property_count(0):
		
		var property_name := state.get_node_property_name(i, 0)
		
		# Found it; return it.
		if property_name == "width":
			return state.get_node_property_value(i, 0)
	
	# Didn't find what we needed - return 0.
	return 0.0
