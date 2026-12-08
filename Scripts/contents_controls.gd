extends VBoxContainer

var current_pressed = "None"
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	updateButtons()
	current_pressed = "None"
	

func _input(event: InputEvent) -> void:
	if current_pressed == "None":
		return
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE:      
			current_pressed = "None"
			updateButtons()
		else:
			var conflict := find_conflict(current_pressed, event)
			if conflict != &"":
				print("%s is already bound to %s" % [event.as_text(), conflict])
				get_viewport().set_input_as_handled()
				return
			InputMap.action_erase_events(current_pressed)
			InputMap.action_add_event(current_pressed, event)
			current_pressed = "None"
			updateButtons()
		get_viewport().set_input_as_handled()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func changeAction(action) -> void:
	if current_pressed == action:
		current_pressed = "None"
	else:
		current_pressed = action
	updateButtons()

func updateButtons() -> void:
	for i in InputMap.get_actions():
		var node := get_node_or_null(NodePath(i))
		if node:
			var text = InputMap.action_get_events(i)[0].as_text_physical_keycode()
			text = text.substr(0, 3).to_upper()
			if current_pressed == i:
				text = "<" + text + ">"
			node.get_child(1).text = text
			if not node.get_child(1).pressed.is_connected(changeAction):
				node.get_child(1).pressed.connect(changeAction.bind(i))
		
	
	
func find_conflict(action: StringName, event: InputEvent) -> StringName:
	for other in InputMap.get_actions():
		if other == action or other.begins_with("ui_"):
			continue
		if InputMap.action_has_event(other, event):
			return other
	return &""
