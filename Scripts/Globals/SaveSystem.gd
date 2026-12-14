extends Node
## Manages the save state of the game.

## Emitted when the game saves (and the save dictionary updates)
signal saved 
## Emitted when the game is done loading to the dict.
signal loaded

const SAVE_PATH := "user://savefile.json"

## The dictionary representing the player's save data as it was last known.
var _dict :Dictionary[String, Dictionary]

## The various functions that want to save something, as a dict of their ID
## to the functions that define how they save and load.
var _savers  :Dictionary[String, Callable]
var _loaders :Dictionary[String, Callable]

## Load when the game starts.
func _ready() -> void: 
	load_game()
	process_mode = Node.PROCESS_MODE_ALWAYS

## -- DICTIONARY INTERACTION -- ##

## Register a global function to save/load some piece of data.
## Using 'set' as a dummy callable since 'null' is disallowed.
func register_listener(id :String, save_method :Callable = set, load_method :Callable = set):
	if save_method != set: _savers[id]  = save_method
	if load_method != set: _loaders[id] = load_method
	
	## Load the data immediately, in case we're out of date somehow.
	try_load(id)

## Try to load the save data for one id.
func try_load(id :String) -> void:
	
	if not _loaders.has(id): return # No loader.
	
	var load_method :Callable = _loaders[id]
	
	## Load the data immediately, in case we're out of date somehow.
	if _dict.has(id):
		
		var data :Dictionary[String, Variant]
		data.assign(_dict[id])
		
		load_method.call(data)

## Updates the save data for a single section of the file.
## The user is responsible for saving this update to file if [autosave] is off.
func save_id_data(id :String, data :Dictionary, autosave := true) -> void:
	_dict[id] = data
	
	if autosave:
		save_game()

## Updates the save data for a single line in a single section of the file.
## Ex, id = "A", key = "B" saves to "A": {"B" = value}
## The user is responsible for saving this update to file if [autosave] is off.
func save_key_data(id :String, key :String, value :Variant, autosave := true):
	
	var existing_data := _dict[id] if _dict.has(id) else {}
	
	existing_data[key] = value
	
	save_id_data(id, existing_data, autosave)

## Get the save data for a given key.
func get_save_data(id :String) -> Dictionary:
	if not _dict.has(id): return {}
	
	return _dict[id]

## -- FILE INTERACTION -- ##

## Save the game to the SAVE_PATH.
func save_game() -> void:
	
	## Open the file we're writing to.
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	
	## Make sure that happened.
	if not file: 
		push_error("Couldn't Save: File Error ", FileAccess.get_open_error())
	
	## Save all the information that needs to be saved.
	for key in _savers:
		## Make sure the callable is valid.
		if not _savers[key].is_valid(): continue
		
		## Save the data to the dictionary.
		_dict[key] = _savers[key].call()
	
	## Convert the dictionary to a JSON string.
	var json_string := JSON.stringify(_dict, "\t")# Use \t to have normal indentation.
	
	## Store it in the file.
	file.store_line(json_string)
	
	## Tell the world we're done.
	saved.emit()

## Load the game from SAVE_PATH.
func load_game() -> void:
	
	## No save file exists, cancel.
	if not FileAccess.file_exists(SAVE_PATH): return
	
	## Open the file.
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	
	## Make sure that happened.
	if not file: 
		push_error("Couldn't Load: File Error ", FileAccess.get_open_error())
	
	## Load all the information from the file into the dictionary.
	
	# Turn the file into one long string.
	var json_string :String = ""
	while file.get_position() < file.get_length():
		json_string += file.get_line()
	
	# Parse the JSON string into a dict and check for errors.
	var json := JSON.new()
	var parse := json.parse(json_string)
	
	# Make sure nothing went wrong w/ the parsing.
	if not parse == OK:
		push_warning("JSON Parse Error: ", json.get_error_message(), " in ", json_string, " at line ", json.get_error_line())
	
	if json.data:
		_dict.assign(json.data)
	
	## Tell all the loaders.
	for key in _loaders:
		## Make sure the callable is valid.
		if not _loaders[key].is_valid(): continue
		
		# No data for this loader, call it with empty.
		if not _dict.has(key):
			_loaders[key].call({} as Dictionary[String, Variant])
			continue
		
		## Typecast so we can do the same for the load functions.
		var data :Dictionary[String, Variant]
		data.assign(_dict[key])
		
		## Load the data from the dictionary.
		_loaders[key].call(data)
	
	loaded.emit()
