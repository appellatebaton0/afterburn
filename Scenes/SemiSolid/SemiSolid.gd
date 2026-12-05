@tool
class_name SemiSolid extends StaticBody2D
## A semisolid of a given width, and in a given region.

## -- Const Settings -- ##

const WIDTH          := 6400.0 # How wide each semisolid is.
const WIDTH_VARIANCE := 2800.0 # The variance in the above.
const WIDTH_SNAP     := 730.0  # The step the semisolid's width snaps to.
const HEIGHT         := 800.0  # How tall each semisolid is.

## The highest stack of SemiSolids allowed.
const MAX_HEIGHT_INDEX := 3

const BAR_WIDTH := 30.0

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
					print("setting legs to ", dupli)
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
		sprite.hide()
		legs.hide()
		collider.set_deferred("disabled", true)
		in_use = false
	
	## Enable this section.
	func enable() -> void:
		sprite.show()
		legs.show()
		sprite.play("Normal" if not can_collapse else "Fragile")
		legs.play("Normal" if not can_collapse else "Fragile")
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


func try_collapse(body :Node2D, section :Section):
	
	if no_collapsing: return
	
	if body.position.y + 512. > global_position.y - HEIGHT or body.velocity.y < 0.0:
		return
	
	section.collapse()

func _on_collapse(of :Section):
	var i := _sections.find(of)
	
	var a := _sections[wrapi(i - 1, 0, _sections.size())]
	var b := _sections[wrapi(i + 1, 0, _sections.size())]
	
	a.collapse(0.075)
	b.collapse(0.075)

var _sections :Array[Section]

## Can only despawn if there's no chance of it coming back onscreen.
func can_despawn() -> bool:
	return not Camera.is_point_onscreen(global_position + Vector2(get_width() + 2400.0, 0))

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
		
	
	for i in width:
		
		var section := _sections[i]
		
		if randf() < 0.1:
		
			section.can_collapse = true
		
			var a := _sections[wrapi(i - 1, 0, _sections.size())]
			var b := _sections[wrapi(i + 1, 0, _sections.size())]
			
			if randf() < 0.7:
				a.can_collapse = true
			if randf() < 0.7:
				b.can_collapse = true
			
	#
	#if not is_node_ready():
		#await ready
	#
	#var real_width := width * WIDTH_SNAP
	#
	## Regenerate the polygon.
	#var new_poly := [Vector2(-BAR_WIDTH, HEIGHT * 5.), Vector2(real_width + BAR_WIDTH, HEIGHT * 5), Vector2(real_width + BAR_WIDTH, 0.0), Vector2(-BAR_WIDTH, 0.)]
	#
	#_polygon.polygon = new_poly
	#
	## Regenerate the collider.
	#_collider.position = Vector2(real_width, -HEIGHT) / 2.0
	#_shape.size = Vector2(real_width, HEIGHT)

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

func get_height() -> int:
	return int(global_position.y / -HEIGHT)
func get_width() -> float:
	return width * WIDTH_SNAP

func _process(_delta: float) -> void:
	
	# Make sure we're not overlapping w/ another semisolid.
	for semisolid :SemiSolid in get_tree().get_nodes_in_group("SemiSolid"):
		if semisolid == self: continue
		
		if semisolid._height != _height: continue
		
		if global_position.x > semisolid.global_position.x and global_position.x < (semisolid.global_position.x + semisolid.get_width()):
			_height += 1

## Spawning functions.
var _available :bool = false
func is_available() -> bool: return _available
func despawn() -> void:
	_available = true 

## Set up this semisolid at a distance.
func setup(distance :float, world :World) -> void:
	
	var height_index := world.get_semisolid_low_height(distance, self)
	
	if height_index < MAX_HEIGHT_INDEX:
	
		# Place it where it goes; SemiSolids stack 
		# atop each other.
		global_position.x = round(distance / WIDTH_SNAP) * WIDTH_SNAP
		global_position.y = SemiSolid.HEIGHT * -height_index
		
		# Randomize the width, and snap it.
		width = roundi(Utils.vrand(WIDTH, WIDTH_VARIANCE) / WIDTH_SNAP)
		
		_available = false
		show()
		
		z_index = -1 - get_height()
	
	else:
		_available = true
		width = 0
		hide()
