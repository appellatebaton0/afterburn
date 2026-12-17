extends Node
## A simple object-pool manager for the universal sfx, like
## clicking buttons.

const BUTTON_DOWN := preload("res://Assets/SFX/UI/ButtonDown.wav")
const BUTTON_UP := preload("res://Assets/SFX/UI/ButtonUp.wav")

var _players :Array[AudioStreamPlayer]

func _ready() -> void:
	get_tree().node_added.connect(register)
	recurs_register(get_tree().current_scene)

func recurs_register(root :Node) -> void:
	
	var queue :Array[Node] = [root]
	while queue.size() > 0:
		var this :Node = queue.pop_front() 
		
		register(this)
		
		queue.append_array(this.get_children())

func register(node :Node) -> void:
	
	if node is Button:
		node.button_down.connect(play.bind(BUTTON_DOWN, 0.7))
		node.button_up.connect(play.bind(BUTTON_UP, 0.7))

func play(stream :AudioStream, volume_linear := 1.0) -> void:
	
	var player := find_player()
	
	player.stream = stream
	player.volume_linear = volume_linear
	
	player.play()

func find_player() -> AudioStreamPlayer:
	
	for _player in _players:
		if not _player.playing:
			return _player # Found an unused player, use that.
	
	# None found; make a new one.
	var new := AudioStreamPlayer.new()
	
	new.bus = "UISFX"
	
	add_child(new)
	
	_players.append(new)
	
	return new
