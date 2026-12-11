extends Node2D

@onready var timer = $Timer
@onready var planting_minigame: PlantingMinigame = $"UI/Planting Minigame"

func _ready() -> void:
	AudioManager.play_music("res://Audio/BGM/day.ogg")
	Inventory.time = "day"
	timer.one_shot = true
	timer.wait_time = 120
	timer.timeout.connect(turnNight)
	timer.start()

func turnNight():
	if planting_minigame.minigame_active:
		planting_minigame.cancel()

	$FarmingController.save_farm_state()
	get_tree().change_scene_to_file("res://Scenes/night.tscn")
