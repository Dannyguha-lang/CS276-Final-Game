
extends Node

var music_player: AudioStreamPlayer
var minigame_player: AudioStreamPlayer


const MUSIC_FULL_DB := -20.0

func _music_db() -> float:
	if Inventory.music_volume <= 0.001:
		return -80.0                                   # effectively muted
	return MUSIC_FULL_DB + linear_to_db(Inventory.music_volume)

func _ready() -> void:
	Inventory.music_volume_changed.connect(update_music_volume)
	music_player = AudioStreamPlayer.new()
	add_child(music_player)
	music_player.volume_db = _music_db()
	music_player.finished.connect(_on_music_finished)
	print("music_volume=", Inventory.music_volume, "  player db=", music_player.volume_db)
	minigame_player = AudioStreamPlayer.new()
	add_child(minigame_player)
	minigame_player.volume_db = _music_db()
	minigame_player.finished.connect(_on_minigame_finished)


func update_music_volume() -> void:
	music_player.volume_db = _music_db()
	minigame_player.volume_db = _music_db()


func play_music(path: String) -> void:
	if not ResourceLoader.exists(path):
		push_warning("Music not found: " + path)
		return

	stop_minigame_music()

	if music_player.stream != null:
		if music_player.stream.resource_path == path:
			if music_player.playing:
				return

	music_player.stream = load(path)
	music_player.play()


func stop_music() -> void:
	stop_minigame_music()
	music_player.stop()


func _on_music_finished() -> void:
	music_player.play()


func play_minigame_music(path: String) -> void:
	if not ResourceLoader.exists(path):
		push_warning("Music not found: " + path)
		return

	if minigame_player.stream != null:
		if minigame_player.stream.resource_path == path:
			if minigame_player.playing:
				return

	music_player.stream_paused = true
	minigame_player.stream = load(path)
	minigame_player.play()


func stop_minigame_music(path: String = "") -> void:
	if path != "":
		if minigame_player.stream == null:
			return
		if minigame_player.stream.resource_path != path:
			return

	minigame_player.stop()
	minigame_player.stream = null
	music_player.stream_paused = false


func _on_minigame_finished() -> void:
	minigame_player.play()


func play_sfx(
	path: String,
	volume: float = -5.0,
	pitch: float = 1.0
) -> void:
	if not ResourceLoader.exists(path):
		push_warning("SFX not found: " + path)
		return

	var sfx_player := AudioStreamPlayer.new()
	add_child(sfx_player)

	var gain: float = volume * Inventory.effect_volume     
	if gain <= 0.001:
		sfx_player.queue_free()                           
		return

	sfx_player.stream = load(path)
	sfx_player.volume_db = linear_to_db(gain)              
	sfx_player.pitch_scale = pitch
	sfx_player.finished.connect(sfx_player.queue_free)
	sfx_player.play()


func play_footstep() -> void:
	var index := randi_range(0, 4)
	var path := "res://Audio/SFX/Player/footstep_grass_%03d.ogg" % index

	play_sfx(path, -20.0, randf_range(0.9, 1.1))
