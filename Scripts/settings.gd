extends PanelContainer
@onready var controls = $HBoxContainer/Buttons/Controls
@onready var sound = $"HBoxContainer/Buttons/Sound&Effects"
@onready var main = $HBoxContainer/Buttons/Main
@onready var contents = $HBoxContainer/ScrollContainer
@export var controls_scene:PackedScene
@export var sound_scene:PackedScene
@onready var fishing = get_node_or_null("../FishingMinigame")
@onready var shop = get_node_or_null("../Shop")
@onready var inventory = get_node_or_null("../Inventory")
@onready var status = get_node_or_null("../Status")
@onready var credits = get_node_or_null("../../Credits")
var currentType = "None"
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hide()
	controls.pressed.connect(changeContents.bind("controls"))
	sound.pressed.connect(changeContents.bind("sound"))
	main.pressed.connect(goToMenu)
	pass # Replace with function body.



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("settings"):
		if fishing and fishing.visible:
			return
		if shop and shop.visible:
			return
		if status and status.visible:
			return
		if inventory and inventory.visible:
			inventory.toggleInventory()
			return
		if credits and credits.visible:
			credits.hide()
		toggleSettings()
		
func toggleSettings():
	visible = not visible
func goToMenu():
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")

	
func changeContents(type):
	if type == currentType:
		type = "None"
	match type:
		"controls":
			for n in contents.get_children():
				n.queue_free()
			var new_con = controls_scene.instantiate()
			contents.add_child(new_con)
			currentType = type
		"sound":
			for n in contents.get_children():
				n.queue_free()
			var new_con = sound_scene.instantiate()
			contents.add_child(new_con)
			currentType = type
		"None":
			for n in contents.get_children():
				n.queue_free()
			currentType = type

			
