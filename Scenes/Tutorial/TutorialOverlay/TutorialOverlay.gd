@tool
extends CanvasLayer
## A overlay that allows for sections of the screen to be highlighted,
## and for text to be scrolled on at any point on the screen.

@export var lay_out :Dictionary[NodePath, Dictionary]

@export_tool_button("Save") var sve := func():
	lay_out = save()

@export_tool_button("Load") var lod := func():
	load_layout(lay_out)

@export_tool_button("Close") var cls := close_overlay

@onready var master :Control = $Master
 
enum Type {CUTOUT, TEXT, INDICATOR, NONE}

var _controls :Array[Control]

## How long it takes for a button to go down and up agains.
const BUTTON_INTERVAL := 1.5 
var _button_timer := 0.0

## How long it takes to load in a tutorial layout.
const TWEEN_LENGTH := 0.2

# The tweens used for the animations.
var _tweens :Dictionary[Node, Tween] = {}
func _reset_tween(for_node :Node) -> Tween:
	
	print("reset tween for ", for_node.name)
	
	var _tween :Tween
	
	if _tweens.has(for_node):
		_tween = _tweens[for_node]
	
	if _tween and _tween.is_running():
		_tween.kill()
	
	_tween = create_tween().set_parallel().set_ignore_time_scale()
	
	_tweens[for_node] = _tween
	
	return _tween

## Whether the overlay is currently loading a layout.
func is_tweening() -> bool:
	for tween :Tween in _tweens.values():
		if tween and tween.is_running():
			return true
	return false

func _ready() -> void:
	
	## Auto-register any added nodes.
	get_tree().node_added.connect(register)
	
	## Auto-register any existing nodes.
	for child in find_children("", "Control"):
		register(child)
	
	## Make sure the overlay's closed.
	close_overlay()

func _process(delta: float) -> void:
	_button_timer += delta / Engine.time_scale
	
	for control in _controls:
		if get_type(control) == Type.INDICATOR:
			control.button_pressed = _button_timer < BUTTON_INTERVAL / 2.
	
	if _button_timer >= BUTTON_INTERVAL:
		_button_timer = 0.0

## -- Overlay Management -- ##

## Returns a dictionary describing the state of each control, by NodePath.
func save() -> Dictionary[NodePath, Dictionary]:
	
	var dict :Dictionary[NodePath, Dictionary]
	
	for control in _controls:
		
		if control == null: continue
		
		var path := get_path_to(control)
		
		if path.is_empty(): continue
		if not control.visible: continue
		
		dict[path] = save_single(control)
	
	return dict

## Returns the state of a single control.
func save_single(control :Control) -> Dictionary[String, Variant]:
	
	var data :Dictionary[String, Variant]
	
	# If it's hidden, it's assumed unused; don't need any other info.
	if not control.visible:
		return {"used": false}
	
	data["used"] = true
	
	for property in ["position", "size", "text"]:
		if control.get(property) != null:
			data[property] = control.get(property)
	
	return data

## Loads a whole chunk of data in.
func load_layout(layout :Dictionary[NodePath, Dictionary], open := true) -> void:
	
	if open and not master.visible:
		open_overlay()
	
	var _remaining := _controls.duplicate()
	
	for path in layout:
		
		# Figure out the node and data.
		var control :Control = get_node(path)
		
		if not control: continue
		
		_remaining.erase(control)
		
		var data :Dictionary[String, Variant]
		data.assign(layout[path])
		
		# Load it.
		load_single(control, data)
	
	# Any that aren't noted down are considered unused.
	for control in _remaining:
		load_single(control, {"used": false})

## Loads the information for a single control. Tween must be running.
func load_single(control :Control, data :Dictionary[String, Variant]) -> void:
	
	var _tween = _reset_tween(control)
	
	var type := get_type(control)
	
	# This control is unused but visible. Tween out accordingly.
	if not data["used"] :
		
		if control.visible:
			# Each type's method for tweening out.
			match type:
				Type.CUTOUT:
					_tween.tween_property(control, "position", control.position + (control.size / 2.), TWEEN_LENGTH)
					_tween.tween_property(control, "size", Vector2.ZERO, TWEEN_LENGTH)
				Type.TEXT:
					_tween.tween_property(control, "visible_ratio", 0.0, TWEEN_LENGTH)
				_: # Buttons and unidentifieds both just fade out.
					_tween.tween_property(control, "self_modulate:a", 0.0, TWEEN_LENGTH)
			
		_tween.chain().tween_callback(control.hide)
		
		return
	
	# This control *is* used. Tween it in.
	
	# Wasn't visible before this. Place it where it goes.
	if not control.visible:
		match type:
			Type.CUTOUT:
				control.position = data["position"] + (data["size"] / 2.)
				control.size = Vector2.ZERO
			_:
				control.position = data["position"]
				control.size = data["size"]
				
				if type == Type.INDICATOR:
					control.self_modulate.a = 0.0
		control.show()
	
	# Make sure everything's tweened to where it should be.
	if type == Type.TEXT:
		
		if control.text != data["text"]:
			_tween.tween_property(control, "visible_ratio", 0.0, 0.1)
		_tween.tween_property(control, "position", data["position"], TWEEN_LENGTH)
		_tween.tween_property(control, "size", data["size"], TWEEN_LENGTH)
	
	else:
		_tween.tween_property(control, "position", data["position"], TWEEN_LENGTH)
		_tween.tween_property(control, "size", data["size"], TWEEN_LENGTH)
	
	# Do the other tweening in that's specific for each object.
	match type:
		Type.TEXT:
			_tween.chain().tween_property(control, "text", data["text"], 0.0)
			_tween.chain().tween_property(control, "visible_ratio", 1.0, 0.25)
		Type.CUTOUT:
			pass # Cutouts are already done.
		_:
			if data.has("text"):
				control.set("text", data["text"])
			_tween.tween_property(control, "self_modulate:a", 1.0, TWEEN_LENGTH)
	
	_ensure_data(control, data, _tween)

## Ensures that all a control's data is correct, in case of desync issues or 
## weird tween bugs.
func _ensure_data(control :Control, data :Dictionary[String, Variant], tween :Tween = null):
	if tween:
		await tween.finished
	
	for property in data:
			control.set(property, data[property])
	

## Returns whether the overlay is open.
func is_open() -> bool:
	return master.visible

## Brings up the overlay
func open_overlay() -> void:
	
	if master.visible: return
	
	var _tween := _reset_tween(master)
	
	master.modulate.a = 0.0
	_tween.tween_callback(master.show)
	_tween.tween_property(master, "modulate:a", 1.0, TWEEN_LENGTH)

## Closes the overlay.
func close_overlay() -> void:
	
	if not master.visible: return
	
	# Load a dataset to tween out all the controls.
	load_layout({})
	
	# Tween out the master node as well.
	var _tween := _reset_tween(master)
	
	_tween.tween_property(master, "modulate:a", 0.0, TWEEN_LENGTH + 0.1)
	_tween.chain().tween_callback(master.hide)

## -- Trigger Management -- ##

signal triggered(trigger_name :String)

## Returns whether a given trigger for the tutorial has been complete.
func is_trigger_complete(trigger_name :String) -> bool:
	
	var dict := SaveSystem.get_save_data("Tutorial")
	
	return dict.has(trigger_name) and dict[trigger_name]

## Triggers one of the triggers for the tutorial.
func trigger(trigger_name :String) -> void:
	SaveSystem.save_key_data("Tutorial", trigger_name, true, false)
	triggered.emit(trigger_name)

## Detriggers one of the triggers for the tutorial.
func detrigger(trigger_name :String) -> void:
	SaveSystem.save_key_data("Tutorial", trigger_name, false, false)
	triggered.emit(trigger_name)

## Bind the activation of a trigger to the loading of a layout on the overlay.
func bind_trigger(trigger_name :String, layout :Dictionary[NodePath, Dictionary], against := "") -> void:
	
	# If the against is empty, this is a request to connect the
	# trigger to the layout. Bind it back into this, with the 
	# trigger to check against passed into the 'against' field.
	if against == "":
		triggered.connect(bind_trigger.bind(layout, trigger_name))
	
	# If it's not empty, it's a check made by the 'triggered'
	# signal getting activated. Do the check, load the layout.
	elif trigger_name == against:
		load_layout(layout)

## -- Helper Functions -- ## 

## Get the type of a control according to the overlay's types.
## Used to decide how a node gets tweened.
func get_type(of :Control) -> Type:
	
	if of is Panel:
		return Type.CUTOUT
	if of is RichTextLabel or of is Label:
		return Type.TEXT
	if of is Button:
		return Type.INDICATOR
	
	return Type.NONE

## Try to register a control to the list.
func register(node :Node) -> void:
	
	if not node is Control: return
	
	# Don't register the master node.
	if node == master: return 
	
	# Make sure the control is a child of the overlay.
	var parent :Node = node.get_parent()
	
	while parent != self and parent != null:
		parent = parent.get_parent()
	
	# It's not, return.
	if parent != self: return
	
	if not _controls.has(node):
		_controls.append(node)
