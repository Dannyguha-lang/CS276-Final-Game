
extends Node

@export var interaction_distance: float = 85.0

# Health restored per second while holding the repair action.
@export var heal_per_second: float = 20.0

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
@onready var prompt_bar: PanelContainer = $"../UI/PromptBar"
@onready var prompt_label: Label = $"../UI/PromptBar/Prompt"
@onready var planting_minigame: PlantingMinigame = $"../UI/Planting Minigame"
@onready var inventory_panel: Control = $"../UI/UIRoot/Inventory"
@onready var shop_panel: Control = $"../UI/UIRoot/Shop"
@onready var fishing_panel: Control = $"../UI/UIRoot/FishingMinigame"
@onready var sidebar: Control = $"../UI/SideBar"
@onready var seed_buttons: Control = $"../UI/SideBar/SeedButtons"

var selected_plot: FarmPlot = null
var planting_plot: FarmPlot = null
var planting_seed: String = ""
var sidebar_was_visible: bool = true

var status_time: float = 0.0
var status_text: String = ""

func _ready() -> void:
	for node in get_tree().get_nodes_in_group("farm_plots"):
		var plot := node as FarmPlot

		if plot != null and plot.is_visible_in_tree():
			plot.harvested.connect(_on_harvested)

	planting_minigame.finished.connect(_on_planting_finished)
	planting_minigame.cancelled.connect(_on_planting_cancelled)
	
	restore_farm_state()


func _process(delta: float) -> void:
	if planting_minigame.minigame_active:
		if shop_panel.visible or fishing_panel.visible:
			planting_minigame.cancel()
			return
		prompt_label.text = "SPACE or %s: stop | ESC: cancel" % [InputMap.action_get_events("farm_interact")[0].as_text_physical_keycode()]
		return

	update_selected_plot()
	update_plot_healing(delta)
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
	if planting_minigame.minigame_active:
		return

	if event.is_action_pressed("farm_interact") and not event.is_echo():
		if $"../UI/UIRoot/Inventory".visible:
			return

		update_selected_plot()
		interact_with_plot()
		get_viewport().set_input_as_handled()


func try_plant() -> void:
	if planting_minigame.minigame_active:
		return

	if inventory_panel.visible or shop_panel.visible or fishing_panel.visible:
		return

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

	planting_plot = selected_plot
	planting_seed = seed_name

	_set_planting_lock(true)
	planting_minigame.start(planting_seed)


func _on_planting_finished(perfect: bool) -> void:
	if not is_instance_valid(planting_plot):
		_clear_planting_data()
		return

	if player.global_position.distance_to(planting_plot.global_position) > interaction_distance:
		show_status("Move closer to a farm plot")
		_clear_planting_data()
		return

	if not planting_plot.can_plant():
		show_status("Planting failed!")
		_clear_planting_data()
		return

	if Inventory.useSeeds(planting_seed, 1):
		if planting_plot.plant(planting_seed, perfect):
			if perfect:
				AudioManager.play_sfx("res://Audio/SFX/Farming/plant_perfect.wav", -12.0)
				show_status("Perfect Plant! " + planting_seed.capitalize())
			else:
				AudioManager.play_sfx("res://Audio/SFX/Farming/plant_seed.wav", -15.0, randf_range(0.95, 1.05))
				show_status("Good Plant! " + planting_seed.capitalize())
		else:
			Inventory.addSeeds(planting_seed, 1)
			show_status("Planting failed!")
	else:
		show_status("Not enough seeds")

	_clear_planting_data()


func _on_planting_cancelled() -> void:
	show_status("Planting cancelled")
	_clear_planting_data()


func _clear_planting_data() -> void:
	planting_plot = null
	planting_seed = ""
	_set_planting_lock(false)


func interact_with_plot() -> void:
	if not is_instance_valid(selected_plot):
		show_status("Move closer to a farm plot")
		return

	if selected_plot.can_plant():
		try_plant()
	else:
		selected_plot.interact()


func _on_harvested(crop_type: String, bonus: int) -> void:
	var amount: int = int(HARVEST_AMMO.get(crop_type, 10)) + bonus
	Inventory.addAmmo(crop_type, amount)

	AudioManager.play_sfx("res://Audio/SFX/Farming/harvest.wav", -12.0, randf_range(0.95, 1.05))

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

	if selected_plot.is_grown:
		prompt_label.text = "Press %s to harvest " % [InputMap.action_get_events("farm_interact")[0].as_text_physical_keycode()] + selected_plot.crop_type.capitalize()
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

	prompt_label.text = "Press %s to plant %s (%d seeds)" % [InputMap.action_get_events("farm_interact")[0].as_text_physical_keycode(),seed_name.capitalize(), amount]

func save_farm_state() -> void:
	FarmingState.save_farm_state()


func restore_farm_state() -> void:
	FarmingState.restore_farm_state()

func _set_planting_lock(locked: bool) -> void:
	player.velocity = Vector2.ZERO
	player.set_physics_process(not locked)

	inventory_panel.set_process_input(not locked)
	seed_buttons.set_process_input(not locked)

	if locked:
		sidebar_was_visible = sidebar.visible
		sidebar.hide()
	else:
		sidebar.visible = sidebar_was_visible

func update_plot_healing(delta: float) -> void:
	# Block healing while another interface is open.
	if inventory_panel.is_visible_in_tree():
		return

	if shop_panel.is_visible_in_tree():
		return

	if fishing_panel.is_visible_in_tree():
		return

	if planting_minigame.minigame_active:
		return

	var settings_panel := get_parent().get_node_or_null(
		"UI/UIRoot/Settings"
	) as Control

	if settings_panel != null and settings_panel.is_visible_in_tree():
		return

	# Require a valid nearby plot.
	if not is_instance_valid(selected_plot):
		return

	if selected_plot.is_destroyed:
		return

	if selected_plot.health >= selected_plot.max_health:
		return

	# Restore health continuously while the action is held.
	if Input.is_action_pressed("farm_heal"):
		selected_plot.heal(heal_per_second * delta)
