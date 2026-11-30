
extends Node

@export var interaction_distance: float = 85.0

const HARVEST_AMMO = {
	"tomato": 10,
	"cucumber": 10,
	"corn": 20,
	"pumpkin": 10,
	"onion": 10,
	"chilli": 10,
	"radish": 10,
	"potato": 10,
	"carrot": 10
}

@onready var player: CharacterBody2D = $"../Player"
@onready var prompt_bar: PanelContainer = $"../UI/Prompt Bar"
@onready var prompt_label: Label = $"../UI/Prompt Bar/Prompt"

var selected_plot: FarmPlot = null

var status_time: float = 0.0
var status_text: String = ""

func _ready() -> void:
	for node in get_tree().get_nodes_in_group("farm_plots"):
		var plot := node as FarmPlot

		if plot != null and plot.is_visible_in_tree():
			plot.harvested.connect(_on_harvested)
			
	restore_farm_state()

func _process(delta: float) -> void:
	update_selected_plot()
	status_time = maxf(0.0, status_time - delta)
	update_prompt()

func update_selected_plot() -> void:
	var nearest: FarmPlot = null
	var nearest_distance: float = interaction_distance

	for node in get_tree().get_nodes_in_group("farm_plots"):
		var plot := node as FarmPlot

		if plot == null or not plot.is_visible_in_tree():
			continue

		var distance: float = player.global_position.distance_to(plot.global_position)

		if distance < nearest_distance:
			nearest_distance = distance
			nearest = plot

	if selected_plot == nearest:
		return

	if is_instance_valid(selected_plot):
		selected_plot.set_highlighted(false)

	selected_plot = nearest

	if is_instance_valid(selected_plot):
		selected_plot.set_highlighted(true)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("farm_interact") and not event.is_echo():
		if $"../UI/UIRoot/Inventory".visible:
			return

		update_selected_plot()
		interact_with_plot()
		get_viewport().set_input_as_handled()


func try_plant() -> void:
	if not is_instance_valid(selected_plot):
		return

	if not selected_plot.can_plant():
		return

	var seed_name: String = Inventory.selected_seed

	if not Inventory.seeds.has(seed_name):
		show_status("Select a seed (1-9)")
		return

	if Inventory.seeds[seed_name] <= 0:
		show_status("Not enough " + seed_name.capitalize() + " seeds")
		return

	if Inventory.useSeeds(seed_name, 1):
		if selected_plot.plant(seed_name):
			show_status("Planted " + seed_name.capitalize() + "!")
		else:
			Inventory.addSeeds(seed_name, 1)
			show_status("Planting failed!")

func interact_with_plot() -> void:
	if not is_instance_valid(selected_plot):
		show_status("Move closer to a farm plot")
		return

	if selected_plot.has_weed:
		show_status(selected_plot.interact())
	elif selected_plot.can_plant():
		try_plant()
	else:
		selected_plot.interact()

func _on_harvested(crop_type: String, bonus: int) -> void:
	var amount: int = int(HARVEST_AMMO.get(crop_type, 10)) + bonus
	Inventory.addAmmo(crop_type, amount)

	show_status("Harvested %s! +%d Ammo" % [crop_type.capitalize(), amount])

	print("Harvested ", crop_type, ": +", amount, " ammo")

func show_status(message: String) -> void:
	status_text = message
	status_time = 2.2

func update_prompt() -> void:
	if $"../UI/UIRoot/Inventory".visible:
		prompt_bar.hide()
		return

	prompt_bar.show()

	if status_time > 0.0:
		prompt_label.text = status_text
		return

	if not is_instance_valid(selected_plot):
		prompt_label.text = "Move closer to a farm plot"
		return

	if selected_plot.has_weed:
		prompt_label.text = "Press F to clear weeds"
		return

	if selected_plot.is_grown:
		prompt_label.text = "Press F to harvest " + selected_plot.crop_type.capitalize()
		return

	if not selected_plot.crop_type.is_empty():
		var progress: int = int(clampf(selected_plot.growth_time / maxf(selected_plot.grow_seconds, 0.1), 0.0, 1.0) * 100.0)
		prompt_label.text = "%s is growing... %d%%" % [selected_plot.crop_type.capitalize(), progress]
		return

	var seed_name: String = Inventory.selected_seed

	if not Inventory.seeds.has(seed_name):
		prompt_label.text = "Select a seed (1-9)"
		return

	var amount: int = int(Inventory.seeds[seed_name])

	if amount <= 0:
		prompt_label.text = "Not enough " + seed_name.capitalize() + " seeds"
		return

	prompt_label.text = "Press F to plant %s (%d seeds)" % [seed_name.capitalize(), amount]

func save_farm_state() -> void:
	var states: Dictionary = {}

	for node in get_tree().get_nodes_in_group("farm_plots"):
		var plot := node as FarmPlot

		if plot == null or not plot.is_visible_in_tree():
			continue

		var plot_id: String = str(get_parent().get_path_to(plot))
		states[plot_id] = plot.get_save_data()

	FarmingState.plot_states = states

	print("Saved ", states.size(), " farm plots")

func restore_farm_state() -> void:
	for node in get_tree().get_nodes_in_group("farm_plots"):
		var plot := node as FarmPlot

		if plot == null or not plot.is_visible_in_tree():
			continue

		var plot_id: String = str(get_parent().get_path_to(plot))

		if FarmingState.plot_states.has(plot_id):
			plot.load_save_data(FarmingState.plot_states[plot_id])

	print("Farm state restored")
