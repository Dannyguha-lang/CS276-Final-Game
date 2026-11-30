extends Node2D

@onready var timer = $Timer

func _ready() -> void:
	Inventory.time = "day"
	timer.one_shot = true
	timer.wait_time = 500
	timer.timeout.connect(turnNight)
	timer.start()

func turnNight():
	$FarmingController.save_farm_state()
	get_tree().change_scene_to_file("res://Scenes/night.tscn")
	
