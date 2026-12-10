extends CharacterBody2D

var status_open = false
@onready var player = get_node("../Player")
@onready var status = get_node("../UI/UIRoot/Status")
@onready var settings = get_node("../UI/UIRoot/Settings")
@onready var inventory = get_node("../UI/UIRoot/Inventory")

func _process(delta: float) -> void:
	if position.distance_to(player.position) <= 80 and not status_open:
		status_open = true
		status.showStatus()
		settings.hide()
		inventory.hide()
	elif position.distance_to(player.position) > 80 and status_open:
		status_open = false
		status.hideStatus()
