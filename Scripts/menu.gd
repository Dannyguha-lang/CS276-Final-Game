extends PanelContainer

@onready var day: PackedScene = preload("res://Scenes/day.tscn")

@onready var start: Button = $MarginContainer/VBoxContainer/Start
@onready var quit: Button = $MarginContainer/VBoxContainer/Quit
@onready var select_difficulty: Button = $MarginContainer/VBoxContainer/Difficulty
@onready var credits_button: Button = $MarginContainer/VBoxContainer/Credits
@onready var credits: PanelContainer = $"../Credits"
func _ready() -> void:
	start.pressed.connect(_on_start_pressed)
	quit.pressed.connect(_on_quit_pressed)
	select_difficulty.item_selected.connect(setDifficulty)
	credits_button.pressed.connect(_on_credits_pressed)
	credits.hide()

func _on_start_pressed() -> void:
	if Player.current_health <= 0:
		Player.current_health = float(Player.battle_stats["Max Health"])
	get_tree().change_scene_to_packed(day)

func _on_credits_pressed() -> void:
	credits.visible = not credits.visible

func _on_quit_pressed() -> void:
	get_tree().quit()
	
func setDifficulty(i):
	Difficulty.setDifficulty(select_difficulty.get_item_text(i))
