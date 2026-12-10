extends VBoxContainer
var collapsed = false
func updateType(type,num):
	var node = get_node(type)
	if node:
		node.get_node("ButtonContents/Label").text = str(num)
		node.disabled = num <= 0

func chooseSeed(type):
	if type == Inventory.selected_seed:
		Inventory.selected_seed = "None"
		AudioManager.play_sfx("res://Audio/SFX/UI/button_click.wav", -18.0)
		ExpandCollapse()
	elif type in Inventory.seeds and Inventory.seeds[type] > 0:
		Inventory.selected_seed = type
		AudioManager.play_sfx("res://Audio/SFX/UI/button_click.wav", -18.0)
		ExpandCollapse()
	
func ExpandCollapse():
	if collapsed:
		for type in Inventory.seeds:
			var node = get_node(type)
			node.get_child(0).get_child(1).text = str(Inventory.seeds[type])
			if Inventory.seeds[type] <= 0:
				node.disabled = true
			else:
				node.disabled = false
			if type != Inventory.selected_seed:
				node.hide()
				node.button_pressed = false
			else:
				node.show()
				node.button_pressed = true
	else:
		for type in Inventory.seeds:
			var node = get_node(type)
			node.get_child(0).get_child(1).text = str(Inventory.seeds[type])
			if Inventory.seeds[type] <= 0:
				node.disabled = true
			else:
				node.disabled = false
			if type != Inventory.selected_seed:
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
	$tomato.pressed.connect(chooseSeed.bind("tomato"))
	$cucumber.pressed.connect(chooseSeed.bind("cucumber"))
	$corn.pressed.connect(chooseSeed.bind("corn"))
	$pumpkin.pressed.connect(chooseSeed.bind("pumpkin"))
	$onion.pressed.connect(chooseSeed.bind("onion"))
	$chilli.pressed.connect(chooseSeed.bind("chilli"))
	$radish.pressed.connect(chooseSeed.bind("radish"))
	$potato.pressed.connect(chooseSeed.bind("potato"))
	$carrot.pressed.connect(chooseSeed.bind("carrot"))
	$VBox/ExpandCollapse.pressed.connect(ExpandCollapsePress)
	ExpandCollapse()
	
func _input(event: InputEvent) -> void:
	if event.is_action_pressed('tomato'):
		chooseSeed("tomato")
	elif event.is_action_pressed('cucumber'):
		chooseSeed("cucumber")
	elif event.is_action_pressed('corn'):
		chooseSeed("corn")
	elif event.is_action_pressed('pumpkin'):
		chooseSeed("pumpkin")
	elif event.is_action_pressed('chilli'):
		chooseSeed("chilli")
	elif event.is_action_pressed('onion'):
		chooseSeed("onion")
	elif event.is_action_pressed('radish'):
		chooseSeed("radish")
	elif event.is_action_pressed('potato'):
		chooseSeed("potato")
	elif event.is_action_pressed('carrot'):
		chooseSeed("carrot")
