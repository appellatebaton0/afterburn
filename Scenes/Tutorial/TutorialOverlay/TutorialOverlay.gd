@tool
class_name TutorialOverlay extends CanvasLayer
## A overlay that allows for sections of the screen to be highlighted,
## and for text to be scrolled on at any point on the screen.

## Allows for laying out what an overlay config looks like,
## then getting a print output of the code to achieve it.
## I didn't feel like making a whole OO system to
## pass in saveable configs.
@export var define_root :Control
@export_tool_button("Define") var define := func():
	
	print("open_overlay()")
	print("await reset_configuration()")
	for child in define_root.get_children():
		
		if child is RichTextLabel:
			print("request_label(Vector2%s, \"%s\")" % [child.global_position, child.text])
		else:
			print("request_cutout(Vector2%s, Vector2%s)" % [child.global_position + (child.size / 2.), child.size])
		
		pass
	
	pass

## Control node definition.
@onready var master          :Control       = $Master
@onready var cutout_template :Control       = $Master/CutoutTemplate
@onready var label_template  :RichTextLabel = $Master/LabelTemplate

# The tween used for the animations.
var tween :Tween
func reset_tween() -> Tween:
	
	if tween and tween.is_running():
		tween.kill()
	
	tween = create_tween().set_parallel()
	
	return tween

# Pools for the two types of control on the overlay.
var _cutouts :Array[Control]
var _labels  :Array[RichTextLabel]

## Do some initial control setup.
func _ready() -> void:
	
	if Engine.is_editor_hint(): return
	
	# Hide EVERYTHING.
	
	master.modulate.a = 0.0
	master.hide()
	
	cutout_template.hide()
	cutout_template.size = Vector2.ZERO
	
	label_template.text = ""
	label_template.hide()

## Open the overlay.
func open_overlay() -> void:
	
	if tween and tween.is_running():
		await tween.finished
	
	
	reset_tween().tween_callback(master.show)
	tween.chain().tween_property(master, "modulate:a", 1.0, 0.1)

## Close the overlay.
func close_overlay() -> void:
	
	clear_overlay()
	
	if tween and tween.is_running():
		await tween.finished
	
	reset_tween().tween_property(master, "modulate:a", 0.0, 0.1)
	tween.chain().tween_callback(master.hide)

## Mark all the controls as unused.
func reset_configuration() -> void:
	
	if tween and tween.is_running():
		await tween.finished
	
	for item :Control in _cutouts + _labels:
		item.set_meta("in_use", false)
	
	reset_tween()

## Clear all the labels and cutouts from the overlay.
func clear_overlay() -> void:
	
	if tween and tween.is_running():
		await tween.finished
	
	reset_tween()
	
	for cutout in _cutouts:
		cutout.set_meta("in_use", false)
		
		tween.tween_property(cutout, "global_position", cutout.position + (cutout.size / 2.), 0.3)
		tween.tween_property(cutout, "size", Vector2.ZERO, 0.3)
		
	for label in _labels:
		label.set_meta("in_use", false)
		
		tween.tween_property(label, "visible_ratio", 0.0, 0.15)
		tween.chain().tween_property(label, "text", "", 0)

## Request a cutout with some size centered on some position.
func request_cutout(position :Vector2, size :Vector2) -> void:
	
	var cutout := _find_cutout()
	
	cutout.show()
	cutout.modulate.a = 1.0
	cutout.set_meta("in_use", true)
	
	if cutout.size == Vector2.ZERO:
		cutout.global_position = position
	
	if not tween:
		reset_tween()
	
	tween.tween_property(cutout, "global_position", position - (size / 2.), 0.3)
	tween.tween_property(cutout, "size", size, 0.3)

## Request a label with some text at some position.
func request_label(position :Vector2, text :String) -> void:
	
	var label := _find_label()
	
	label.show()
	label.modulate.a = 1.0
	label.set_meta("in_use", true)
	
	if not tween:
		reset_tween()
	
	if not label.text.is_empty():
		tween.tween_property(label, "visible_ratio", 0.0, 0.15)
		tween.chain().tween_property(label, "text", "", 0)
		
		tween.chain().tween_property(label, "global_position", position, 0.0)
	
		tween.chain().tween_property(label, "text", text, 0)
		tween.tween_property(label, "visible_ratio", 1.0, 0.15)
	
	else:
		label.visible_ratio = 0.0
		
		tween.tween_property(label, "global_position", position, 0.0)
		
		tween.chain().tween_property(label, "text", text, 0)
		tween.tween_property(label, "visible_ratio", 1.0, 0.3)

## Find a cutout to use.
func _find_cutout() -> Control:
	
	var response :Control = _find_existing(_cutouts)
	
	# Absolutely none available. Gotta make another.
	if response == null:
		
		response = cutout_template.duplicate()
		master.add_child(response)
		_cutouts.append(response)
	
	return response

## Find a label to use.
func _find_label() -> RichTextLabel:
	
	var response :RichTextLabel = _find_existing(_labels)
	
	# Absolutely none available. Gotta make another.
	if response == null:
		
		response = label_template.duplicate()
		master.add_child(response)
		_labels.append(response)
	
	return response

## Find a usable copy of some control from a list.
func _find_existing(list :Array) -> Control:
	
	var fallback :Control = null
	
	for item:Control in list:
		if item.get_meta("in_use", false): continue
		
		# Try using the already visible ones, so we appear to
		# be reusing Controls.
		if item.visible:
			return item
		
		# Fallback to an invisible, available one.
		elif fallback == null:
			fallback = item
	
	return fallback
