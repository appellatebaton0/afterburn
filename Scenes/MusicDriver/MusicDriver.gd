extends AudioStreamPlayer
## A basic driver for the game's music.


## How many beats it takes to fade in or out a track.
@export var transition_beats := 8

## The current track. 0 for in-game, 1 for in-menu.
var _current_track := 1

func transition(idx :int = 0):
	_current_track = idx

var bpm:float

var beat_delta:float
var beat := 0.0:
	set(to):
		beat_delta = abs(to - beat)
		beat = to

func _ready() -> void:
	
	if stream is AudioStreamSynchronized:
		for i in stream.get_stream_count():
			if not bpm:
				var beats_per = stream.get_sync_stream(i).get("bpm")
				if beats_per:
					bpm = beats_per
			stream.set_sync_stream_volume(i, -INF)
		
	play()

func _process(_delta: float) -> void:
	
	beat = (get_playback_position() +  AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency()) * bpm / 60
	
	# Update each stream's volume.
	for i in stream.get_stream_count():
		var from := db_to_linear(stream.get_sync_stream_volume(i))
		var to := float(_current_track == i)
		
		stream.set_sync_stream_volume(i, linear_to_db(move_toward(from, to, beat_delta / transition_beats)))
		
