extends Node

@export var interaction_distance: float = 85.0
@export var heal_per_second: float = 20.0

@onready var player: CharacterBody2D = $"../Player"
@onready var prompt_bar: PanelContainer = $"../UI/PromptBar"
@onready var prompt_label: Label = $"../UI/PromptBar/Prompt"

var selected_plot: FarmPlot = null
var status_message = "None"
var status_time = 0.0

func _process(delta: float) -> void:
	update_selected_plot()
	if status_time > 0:
		update_prompt()
		status_time -= delta
		
	
	if not is_instance_valid(selected_plot):
		return

	# Reuse the same repair action and plot healing method.
	if Input.is_action_pressed("farm_heal"):
		if selected_plot.health < selected_plot.max_health:
			selected_plot.heal(heal_per_second * delta)
	
	update_prompt()


func update_selected_plot() -> void:
	var nearest: FarmPlot = null
	var nearest_distance: float = interaction_distance

	for node in get_tree().get_nodes_in_group("farm_plots"):
		var plot := node as FarmPlot

		if plot == null or plot.is_destroyed:
			continue

		if not plot.is_visible_in_tree():
			continue

		var distance: float = player.global_position.distance_to(
			plot.global_position
		)

		if distance < nearest_distance:
			nearest_distance = distance
			nearest = plot

	if nearest == selected_plot:
		return

	# Remove the highlight from the previous selection.
	if is_instance_valid(selected_plot):
		selected_plot.set_highlighted(false)

	selected_plot = nearest

	# Highlight the newly selected plot.
	if is_instance_valid(selected_plot):
		selected_plot.set_highlighted(true)


func update_prompt() -> void:
	# Hide health information for untouched, invulnerable plots.

	prompt_bar.show()
	if status_time > 0:
		prompt_label.text = status_message
		return
	
	if not Difficulty.attack_plots:
		if selected_plot.health >= selected_plot.max_health:
			return
			
	var health_text: String = "Plot HP: %d/%d" % [
		ceili(selected_plot.health),
		ceili(selected_plot.max_health)
	]

	if selected_plot.health >= selected_plot.max_health:
		prompt_label.text = health_text + " | Fully repaired"
		return

	if not Difficulty.repair_plots:
		prompt_label.text = health_text + " | Repair disabled"
		return

	# Display the currently assigned repair input.
	var events: Array[InputEvent] = InputMap.action_get_events("farm_heal")
	var key_text: String = "repair key"

	if not events.is_empty():
		key_text = events[0].as_text()

	prompt_label.text = health_text + " | Hold " + key_text + " to repair"

func show_status(message: String) -> void:
	status_message = message
	status_time = 0.5
