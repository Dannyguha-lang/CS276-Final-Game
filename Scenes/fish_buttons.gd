extends VBoxContainer
var collapsed = false
func updateType(type,num):
	var node = get_node(type)
	if node:
		node.get_node("ButtonContents/Label").text = str(num)
		node.disabled = num <= 0

func chooseFish(type):
	if type == Inventory.selected_fish:
		Inventory.selected_fish = "None"
		AudioManager.play_sfx("res://Audio/SFX/UI/button_click.wav", -18.0)
		ExpandCollapse()
	elif type in Inventory.fish and Inventory.fish[type] > 0:
		Inventory.selected_fish = type
		AudioManager.play_sfx("res://Audio/SFX/UI/button_click.wav", -18.0)
		ExpandCollapse()
	
func ExpandCollapse():
	if collapsed:
		for type in Inventory.fish:
			var node = get_node(type)
			node.get_child(0).get_child(1).text = str(Inventory.fish[type])
			if Inventory.fish[type] <= 0:
				node.disabled = true
			else:
				node.disabled = false
			if type != Inventory.selected_fish:
				node.hide()
				node.button_pressed = false
			else:
				node.show()
				node.button_pressed = true
	else:
		for type in Inventory.fish:
			var node = get_node(type)
			node.get_child(0).get_child(1).text = str(Inventory.fish[type])
			if Inventory.fish[type] <= 0:
				node.disabled = true
			else:
				node.disabled = false
			if type != Inventory.selected_fish:
				node.show()
				node.button_pressed = false

			else:
				node.show()
				node.button_pressed = true

func ExpandCollapsePress():
	collapsed = not collapsed
	ExpandCollapse()
	if collapsed:
		$VBox/ExpandCollapse.text = "↓"
	else:
		$VBox/ExpandCollapse.text = "↑"
		
func _ready() -> void:
	$common.pressed.connect(chooseFish.bind("common"))
	$uncommon.pressed.connect(chooseFish.bind("uncommon"))
	$rare.pressed.connect(chooseFish.bind("rare"))
	$epic.pressed.connect(chooseFish.bind("epic"))
	$legendary.pressed.connect(chooseFish.bind("legendary"))
	$VBox/ExpandCollapse.pressed.connect(ExpandCollapsePress)
	ExpandCollapse()
	
func _input(event: InputEvent) -> void:
	if event.is_action_pressed('common'):
		chooseFish("common")
	elif event.is_action_pressed('uncommon'):
		chooseFish("uncommon")
	elif event.is_action_pressed('rare'):
		chooseFish("rare")
	elif event.is_action_pressed('epic'):
		chooseFish("epic")
	elif event.is_action_pressed('legendary'):
		chooseFish("legendary")
