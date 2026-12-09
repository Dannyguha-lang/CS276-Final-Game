extends Node

# Keep plot state throughout the current game session.
var plot_states: Dictionary = {}


func remember_plot(plot: FarmPlot) -> void:
	plot_states[plot.get_plot_id()] = plot.get_save_data()


func save_farm_state() -> void:
	for node in get_tree().get_nodes_in_group("farm_plots"):
		var plot := node as FarmPlot

		if plot == null:
			continue

		if not plot.is_visible_in_tree() or plot.is_destroyed:
			continue

		remember_plot(plot)


func restore_farm_state() -> void:
	for node in get_tree().get_nodes_in_group("farm_plots"):
		var plot := node as FarmPlot

		if plot == null or not plot.is_visible_in_tree():
			continue

		var plot_id: String = plot.get_plot_id()

		if plot_states.has(plot_id):
			plot.load_save_data(plot_states[plot_id])


func reset() -> void:
	plot_states.clear()
