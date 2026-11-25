@tool
class_name TutorialOverlay extends CanvasLayer
## A overlay that allows for sections of the screen to be highlighted,
## and for text to be scrolled on at any point on the screen.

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
@onready var label_template  :RichTextLabel = $Master/TextTemplate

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

func _ready() -> void:
	
	if Engine.is_editor_hint(): return
	
	master.modulate.a = 0.0
	master.hide()
	
	open_overlay()
	
	#open_overlay()
	await reset_configuration()
	request_label(Vector2(224.5, 181.5), "This is a test for whether the tut overlay's define function will work appropriately.")
	request_cutout(Vector2(643.0, 210.5), Vector2(206.0, 185.0))
	request_cutout(Vector2(330.0, 431.5), Vector2(206.0, 185.0))
	request_cutout(Vector2(729.0, 539.0), Vector2(102.0, 108.0))

	#asdjnaksnd
	#for i in 2:
		#print(i)
		#await reset_configuration()
		#request_label(Vector2(30.0, 200.0), "Test textasdnajsndajnskdanskdanskdan asdjnkas ansdk aksdjn akjsnd ")
		#request_cutout(Vector2(300, 120.0), Vector2(100, 150.0))
		#
		#await tween.finished
		#
		#await get_tree().create_timer(1.5).timeout
		#
		#await reset_configuration()
		#request_cutout(Vector2(400, 120.0), Vector2(300, 100.0))
		#request_label(Vector2(400.0, 300.0), "Second text test.")
		#
		#await get_tree().create_timer(1.5).timeout
		#clear_overlay()
	await get_tree().create_timer(1.5).timeout
	close_overlay()


func open_overlay() -> void:
	
	if tween and tween.is_running():
		await tween.finished
	
	
	reset_tween().tween_callback(master.show)
	tween.chain().tween_property(master, "modulate:a", 1.0, 0.1)

func close_overlay() -> void:
	
	clear_overlay()
	
	if tween and tween.is_running():
		await tween.finished
	
	reset_tween().tween_property(master, "modulate:a", 0.0, 0.1)
	tween.chain().tween_callback(master.hide)

func reset_configuration() -> void:
	
	if tween and tween.is_running():
		await tween.finished
	
	for item :Control in _cutouts + _labels:
		item.set_meta("in_use", false)
	
	reset_tween()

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
	

func _find_cutout() -> Control:
	
	var response :Control = _find_existing(_cutouts)
	
	# Absolutely none available. Gotta make another.
	if response == null:
		
		response = cutout_template.duplicate()
		master.add_child(response)
		_cutouts.append(response)
	
	return response

func _find_label() -> RichTextLabel:
	
	var response :RichTextLabel = _find_existing(_labels)
	
	# Absolutely none available. Gotta make another.
	if response == null:
		
		response = label_template.duplicate()
		master.add_child(response)
		_labels.append(response)
	
	return response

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
