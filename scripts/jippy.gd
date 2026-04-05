extends AudioStreamPlayer2D

@export var game_manager: Node
@export var library: Node

var song: Dictionary
var begin_vol_tween: Tween
var end_vol_tween: Tween

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if 'loop_end_point' in song and get_playback_position() > song.loop_end_point:
		play(song.loop_start_point)

func begin_song():
	begin_vol_tween = create_tween()
	
	volume_linear = song.start_vol * song.vol_multiplier
	stream = load("res://audio/jippy/" + song.name + ".wav")
	play(song.start)
	
	begin_vol_tween.tween_property(self, "volume_linear", 1 * song.vol_multiplier, song.fade_time)

func end_song():
	end_vol_tween = create_tween()
	end_vol_tween.tween_property(self, "volume_linear", 0.1 * song.vol_multiplier, 2)
	
	await game_manager.force_song_end
	
	end_vol_tween.pause()
	end_vol_tween.custom_step(9999999)
