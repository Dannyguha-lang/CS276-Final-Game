extends PanelContainer
@onready var controls = $HBoxContainer/Buttons/Controls
@onready var display = $HBoxContainer/Buttons/Display
@onready var sound = $"HBoxContainer/Buttons/Sound&Effects"
@onready var main = $HBoxContainer/Buttons/Main
@onready var contents = $HBoxContainer/ScrollContainer

@export var controls_scene:PackedScene

var currentType = "None"
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hide()
	controls.pressed.connect(changeContents.bind("controls"))
	main.pressed.connect(goToMenu)
	
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("settings"):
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
		"None":
			for n in contents.get_children():
				n.queue_free()
			currentType = type
			
