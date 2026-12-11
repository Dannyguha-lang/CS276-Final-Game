extends PanelContainer

const DIFFICULTIES := ["Easy", "Normal", "Hard", "Hardcore"]

@onready var day: PackedScene = preload("res://Scenes/day.tscn")

@onready var start: Button = $MarginContainer/VBoxContainer/Start
@onready var quit: Button = $MarginContainer/VBoxContainer/Quit
@onready var tutorial: Button = $MarginContainer/VBoxContainer/Tutorial
@onready var select_difficulty: Button = $MarginContainer/VBoxContainer/Difficulty
@onready var difficulty_prev: Button = $MarginContainer/VBoxContainer/Difficulty/Row/Prev
@onready var difficulty_next: Button = $MarginContainer/VBoxContainer/Difficulty/Row/Next
@onready var difficulty_value: Label = $MarginContainer/VBoxContainer/Difficulty/Row/Value/DifficultyValue
@onready var credits_button: Button = $MarginContainer/VBoxContainer/Credits
@onready var settings_button: Button = $MarginContainer/VBoxContainer/Settings
@onready var credits: PanelContainer = $"../Credits"
@onready var settings: PanelContainer = $"../UIRoot/Settings"
@onready var highScores: PanelContainer = $"../HighScores"
@onready var ropes = $"../Ropes"
var difficulty_index := 0

func _ready() -> void:
	AudioManager.play_music("res://Audio/BGM/menu.mp3")
	start.pressed.connect(_on_start_pressed)
	quit.pressed.connect(_on_quit_pressed)
	tutorial.pressed.connect(goToTutorial)
	select_difficulty.pressed.connect(changeDifficulty.bind(1))
	select_difficulty.gui_input.connect(_on_difficulty_gui_input)
	difficulty_prev.pressed.connect(changeDifficulty.bind(-1))
	difficulty_next.pressed.connect(changeDifficulty.bind(1))
	settings_button.pressed.connect(_on_settings_pressed)
	credits_button.pressed.connect(_on_credits_pressed)
	credits.hide()
	difficulty_index = maxi(DIFFICULTIES.find(Difficulty.difficulty), 0)
	difficulty_value.text = DIFFICULTIES[difficulty_index]
	start.grab_focus()
	setHighScores()

func setHighScores():
	$"../HighScores/VBox/easy".text = "Easy: " + str(Inventory.high_scores["Easy"])
	$"../HighScores/VBox/normal".text = "Normal: " + str(Inventory.high_scores["Normal"])
	$"../HighScores/VBox/hard".text = "Hard: " + str(Inventory.high_scores["Hard"])
	$"../HighScores/VBox/hardcore".text = "Hardcore: " + str(Inventory.high_scores["Hardcore"])
	
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("settings"):
		toggleMenu()
func goToTutorial():
	get_tree().change_scene_to_file("res://Scenes/tutorial.tscn")
	
func _on_start_pressed() -> void:
	AudioManager.play_sfx("res://Audio/SFX/UI/button_click.wav", -15.0)

	FarmingState.reset()
	Inventory.resetInventory()
	Player.resetPlayer()
	get_tree().change_scene_to_packed(day)

func _on_credits_pressed() -> void:
	AudioManager.play_sfx("res://Audio/SFX/UI/button_click.wav", -15.0)

	credits.visible = not credits.visible
	
func toggleMenu():
	visible = not visible
	ropes.visible = not ropes.visible
	highScores.visible = not highScores.visible
	if visible:
		start.grab_focus()

func _on_quit_pressed() -> void:
	get_tree().quit()

func _on_settings_pressed() -> void:
	toggleMenu()
	settings.toggleSettings()
	if credits.visible:
		credits.hide()

func _on_difficulty_gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_left"):
		changeDifficulty(-1)
		select_difficulty.accept_event()
	elif event.is_action_pressed("ui_right"):
		changeDifficulty(1)
		select_difficulty.accept_event()

func changeDifficulty(step: int) -> void:
	setDifficulty(wrapi(difficulty_index + step, 0, DIFFICULTIES.size()))

func setDifficulty(i):
	AudioManager.play_sfx("res://Audio/SFX/UI/button_click.wav", -15.0)

	difficulty_index = i
	difficulty_value.text = DIFFICULTIES[i]
	Difficulty.setDifficulty(DIFFICULTIES[i])
