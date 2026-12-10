extends CharacterBody2D

var shop_open = false
@onready var player = get_node("../Player")
@onready var shop = get_node("../UI/UIRoot/Shop")
@onready var settings = get_node("../UI/UIRoot/Settings")
@onready var inventory = get_node("../UI/UIRoot/Inventory")

func _process(delta: float) -> void:
	if position.distance_to(player.position) <= 80 and not shop_open:
		shop_open = true
		shop.openShop()
		settings.hide()
		inventory.hide()
	elif position.distance_to(player.position) > 80 and shop_open:
		shop_open = false
		shop.closeShop()
