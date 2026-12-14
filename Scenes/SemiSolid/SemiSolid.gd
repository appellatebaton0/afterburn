@tool
class_name SemiSolid extends StaticBody2D
## A semisolid of a given width, and in a given region.

signal setup_finished
var setting_up = false

## -- Const Settings -- ##

const WIDTH          := 6400.0 # How wide each semisolid is.
const WIDTH_VARIANCE := 2800.0 # The variance in the above.
const WIDTH_SNAP     := 730.0  # The step the semisolid's width snaps to.
const HEIGHT         := 800.0  # How tall each semisolid is.

## The highest stack of SemiSolids allowed.
const MAX_HEIGHT_INDEX := 3

@onready var _template :Node2D = $Template

@export var no_collapsing := false

@export var width :int:
	set(to):
		width = max(to,0)
		regenerate()

# Lil tool for snapping to SemiSolid heights.
@export var _height :int:
	set(to):
		_height = to
		global_position.y = -HEIGHT * _height


## Regenerate the polygon and collider for this semisolid.
func regenerate() -> void:
	
	if not is_node_ready():
		await ready
	
	# Disable all.
	for section in _sections:
		section.disable()
	
	# Place the necessary ones.
	for i in width:
		
		var section := find_section()
		
		section.place(i)
		
		section.can_collapse = false
	
	if no_collapsing: return
	
	# Decide whether each section can collapse.
	for i in width:
		
		var section := _sections[i]
		
		# This percent of semisolids just decide to be fragile.
		if randf() < 0.08:
		
			section.can_collapse = true
		
			var a := _sections[wrapi(i - 1, 0, _sections.size())]
			var b := _sections[wrapi(i + 1, 0, _sections.size())]
			
			# There's a much higher chance for sections next to collapsing
			# ones to collapse as well. This makes sparse groups of collapsing
			# scaffolding.
			if randf() < 0.75:
				a.can_collapse = true
			if randf() < 0.75:
				b.can_collapse = true

## -- SPAWNING -- ##

## Set up this semisolid at a distance.
func setup(distance :float, _world :World) -> void:
	
	setting_up = true
	
	distance = round(distance / WIDTH_SNAP) * WIDTH_SNAP
	
	# Randomize the width, and snap it.
	width = roundi(Utils.vrand(WIDTH, WIDTH_VARIANCE) / WIDTH_SNAP)
	
	_height = 0
	
	while true:
		
		# Place it where it goes.
		global_position.x = distance
		
		# If it's overlapping another, move it up one and try again.
		if overlaps_any():
			_height += 1
			continue
		
		break
	
	
	if _height < MAX_HEIGHT_INDEX:
		
		set_meta("available", false)
		show()
		
		z_index = -1 - get_height()
	else:
		set_meta("available", true)
		width = 0
		hide()
	
	setting_up = false
	setup_finished.emit()

## Can only despawn if there's no chance of it coming back onscreen.
func can_despawn() -> bool:
	return not Camera.is_point_onscreen(global_position + Vector2(get_width() + 2400.0, 0))

## -- SECTIONS -- ##

var _sections :Array[Section]


class Section extends RefCounted:
	
	signal collapsed
	
	# Nodes
	var sprite   :AnimatedSprite2D
	var legs     :AnimatedSprite2D
	var collider :CollisionShape2D
	var area     :Area2D
	
	# Offsets
	var _offsets :Dictionary[Node, Vector2]
	
	# State
	var in_use := false
	var can_collapse := false:
		set(to):
			can_collapse = to
			
			if sprite:
				sprite.play("Normal" if not can_collapse else "Fragile")
				legs.play("Normal" if not can_collapse else "Fragile")
	
	func _init(with :Array[Node], root :SemiSolid) -> void:
		
		for node in with:
			
			var dupli := node.duplicate()
			
			root.add_child(dupli)
			
			if   node is AnimatedSprite2D:
				if sprite == null:
					sprite = dupli
				else:
					legs = dupli
			
			elif node is CollisionShape2D:
				collider = dupli
			
			elif node is Area2D:
				area = dupli
				area.body_entered.connect(root.try_collapse.bind(self))
			
			if node is Node2D:
				_offsets[dupli] = node.position
		
		collapsed.connect(root._on_collapse.bind(self))
	
	## Place this section at some local distance, in steps..
	func place(at :int):
		
		var pos := Vector2(WIDTH_SNAP * at, 0)
		
		for node :Node2D in [sprite, collider, area, legs]:
			node.position = pos
			if _offsets.has(node):
				node.position += _offsets[node]
		
		enable()
	
	## Disable this section.
	func disable() -> void:
		for anim_sprite :AnimatedSprite2D in [sprite, legs]:
			anim_sprite.hide()
		collider.set_deferred("disabled", true)
		in_use = false
	
	## Enable this section.
	func enable() -> void:
		for anim_sprite :AnimatedSprite2D in [sprite, legs]:
			anim_sprite.show()
			anim_sprite.play("Normal" if not can_collapse else "Fragile")
		
		collider.set_deferred("disabled", false)
		in_use = true
	
	## Collapse this section after some delay.
	func collapse(delay :float = 0.2) -> void:
		
		if not (in_use and can_collapse): return
		
		await sprite.get_tree().create_timer(delay).timeout
		
		in_use = false
		collider.set_deferred("disabled", true)
		sprite.play("Collapse")
		
		collapsed.emit()

## Find a section to use.
func find_section() -> Section:
	
	# Look in the existing ones.
	for section in _sections:
		if not section.in_use:
			# Found an unused one - return it!
			return section
	
	# Make a new one.
	var new := Section.new(_template.get_children(), self)
	
	_sections.append(new)
	
	return new

## A section is trying to collapse; decide if it can.
func try_collapse(body :Node2D, section :Section):
	
	if no_collapsing: return
	
	if body.position.y + 512. > global_position.y - HEIGHT or body.velocity.y < 0.0:
		return
	
	section.collapse()

## When a section collapses, collapse its neighbors.
func _on_collapse(of :Section):
	var i := _sections.find(of)
	
	var a := _sections[wrapi(i - 1, 0, _sections.size())]
	var b := _sections[wrapi(i + 1, 0, _sections.size())]
	
	a.collapse(0.075)
	b.collapse(0.075)

## -- HELPER FUNCTIONS -- ##

func get_height() -> int:
	return int(global_position.y / -HEIGHT)
func get_width() -> float:
	return width * WIDTH_SNAP

## Returns whether this semisolid overlaps with some other semisolid.
func overlaps_with(other :SemiSolid) -> bool:
	
	# Heights are different, can't be overlapping.
	if _height != other._height: 
		return false
	
	# Turn them both into Vector2s of (left edge, right edge)
	
	var a_bound := Vector2.ONE * global_position.x
	a_bound.y += get_width()
	var b_bound := Vector2.ONE * other.global_position.x
	b_bound.y += other.get_width()
	
	# Return whether the bounds overlap.
	return a_bound.y >= b_bound.x and a_bound.x <= b_bound.y

## Returns whether this semisolid overlaps with any others.
func overlaps_any() -> bool:
	
	for _semisolid :SemiSolid in get_tree().get_nodes_in_group("SemiSolid"):
		if _semisolid == self: continue
		
		if overlaps_with(_semisolid):
			return true
	
	return false

func _to_string() -> String:
	return str(name.right(6)) + ": %s x %s @ %s" % [width, _height, global_position.x / WIDTH_SNAP]
