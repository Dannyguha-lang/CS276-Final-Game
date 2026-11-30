extends Node2D

@onready var timer = $Timer

func _ready() -> void:
	Inventory.time = "night"
	timer.one_shot = true
	timer.wait_time = 30
	timer.timeout.connect(turnDay)
	$EnemySpawner.startTimer()
	timer.start()
	
	await get_tree().create_timer(3.0).timeout
	$Player.takeDamage(40.0, "none")
	await get_tree().create_timer(3.0).timeout
	Player.heal(25.0)

func turnDay():
	Inventory.addCycle()
	print(Inventory.current_cycle)
	$EnemySpawner.stopTimer()
	for enemy in get_tree().get_nodes_in_group("enemy"):
		enemy.queue_free()
	get_tree().change_scene_to_file("res://Scenes/day.tscn")
	
