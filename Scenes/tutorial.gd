extends Node2D
var currentStep
const maxStep = 8

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	currentStep = 0
	setScene()
	$CanvasLayer/MainMenu.pressed.connect(goToMenu)

func goToMenu():
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")
		
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_right"):
		increaseStep()
	elif event.is_action_pressed("ui_left"):
		decreaseStep()
		
func setScene():
	match currentStep:
		0:
			$CanvasLayer/Fishing.show()
			$NightMap.hide()
		1:
			$CanvasLayer/Farming.show()
			$NightMap.hide()
		2:
			$CanvasLayer/Status.show()
			$NightMap.hide()
		3:
			$CanvasLayer/Shop.show()
			$NightMap.hide()
		4:
			$CanvasLayer/Inventory.show()
			$NightMap.hide()
		5:
			$CanvasLayer/Ammo.show()
			$NightMap.show()
		6:
			$CanvasLayer/Fish.show()
			$NightMap.show()
		7:
			$CanvasLayer/Enemies.show()
			$NightMap.show()
		8:
			$CanvasLayer/Elements.show()
			$NightMap.show()

func removeScene(step):
	match step:
		0:
			$CanvasLayer/Fishing.hide()
		1:
			$CanvasLayer/Farming.hide()
		2:
			$CanvasLayer/Status.hide()
		3:
			$CanvasLayer/Shop.hide()
		4:
			$CanvasLayer/Inventory.hide()
		5:
			$CanvasLayer/Ammo.hide()
		6:
			$CanvasLayer/Fish.hide()
		7:
			$CanvasLayer/Enemies.hide()
		8:
			$CanvasLayer/Elements.hide()
			


func increaseStep():
	removeScene(currentStep)
	if currentStep == maxStep:
		currentStep = 0
	else:
		currentStep += 1
	setScene()

func decreaseStep():
	removeScene(currentStep)
	if currentStep == 0:
		currentStep = maxStep
	else:
		currentStep -= 1
	setScene()
	
		
