
extends PanelContainer
class_name PlantingMinigame

signal finished(perfect: bool)
signal cancelled

@onready var title_label: Label = $Contents/Title
@onready var bar: ColorRect = $Contents/Bar
@onready var target: ColorRect = $Contents/Bar/Target
@onready var cursor: ColorRect = $Contents/Bar/Cursor

var minigame_active: bool = false
var minigame_t: float = 0.0


func _ready() -> void:
	hide()
	set_process(false)
	set_process_input(false)


func start(seed_name: String) -> void:
	AudioManager.play_minigame_music("res://Audio/BGM/planting.ogg")

	minigame_active = true
	minigame_t = 0.0

	title_label.text = "PLANTING %s · Stop the marker in gold!" % seed_name.to_upper()

	show()
	_update_cursor()

	set_process(true)
	set_process_input(true)


func _process(delta: float) -> void:
	minigame_t += delta
	_update_cursor()


func _update_cursor() -> void:
	var phase := 0.5 + 0.5 * sin(minigame_t * 4.3)
	cursor.position.x = (bar.size.x - cursor.size.x) * phase


func _input(event: InputEvent) -> void:
	if not minigame_active:
		return

	if not event is InputEventKey:
		return

	if not event.pressed or event.echo:
		return

	if event.keycode == KEY_SPACE or event.is_action_pressed("farm_interact"):
		get_viewport().set_input_as_handled()
		_finish_minigame()

	elif event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		cancel()


func _finish_minigame() -> void:
	var phase := 0.5 + 0.5 * sin(minigame_t * 4.3)
	var perfect := absf(phase - 0.5) <= 0.105

	_close_minigame()
	finished.emit(perfect)


func cancel() -> void:
	if not minigame_active:
		return

	_close_minigame()
	cancelled.emit()


func _close_minigame() -> void:
	AudioManager.stop_minigame_music("res://Audio/BGM/planting.ogg")

	minigame_active = false
	hide()
	set_process(false)
	set_process_input(false)
