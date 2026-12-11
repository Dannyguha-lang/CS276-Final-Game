extends PanelContainer

@onready var itemView = $InventoryContainer/CenterContainer
@onready var rows = $InventoryContainer/MainInventory/InventoryRows
@onready var buttons = $InventoryContainer/MainInventory/InventoryButtons
@onready var fishing = get_node_or_null("../FishingMinigame")
@onready var shop = get_node_or_null("../Shop")
@onready var settings = $"../Settings"
@onready var status = get_node_or_null("../Status")
var row_width: int = 6
var currentItem = "None"
var currentType = "seeds"
const rarity_colours := {"common":"#b9b4b0","uncommon":"#8bcb27","rare":"#3b9bf0","epic":"#b05cf0","legendary":"#f2c230"}
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		if fishing and fishing.visible:
			return
		if shop and shop.visible:
			return
		if status and status.visible:
			return
		if settings.visible:
			settings.toggleSettings()
		buildInventory(true)
		toggleInventory()
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hide()
	itemView.changeItem("None","None","None","None",-2,"None")
	var types = ["seeds","ammo","fish","weapons","hoes","rods"]
	for t in types:
		var button = Button.new()
		button.pressed.connect(func(): AudioManager.play_sfx("res://Audio/SFX/UI/button_click.wav", -18.0))
		
		button.text = t
		button.custom_minimum_size = Vector2(96, -1)
		button.pressed.connect(func(): changeType(t))
		buttons.add_child(button)

func toggleInventory():
	visible = not visible
	AudioManager.play_sfx("res://Audio/SFX/UI/inventory_open.wav", -15.0)

func changeType(type:String):
	AudioManager.play_sfx("res://Audio/SFX/UI/category_switch.wav", -16.0)

	currentType = type
	buildInventory(true)
	
func buildInventory(flag):
	if itemView.visible and flag:
		itemView.changeItem("None","None","None","None",-2,"None")
	for row in rows.get_children():
		row.queue_free()
	var amounts
	var images
	match currentType:
		"seeds":
			amounts = Inventory.seeds
			images = Inventory.seed_images
		"ammo":
			amounts = Inventory.ammo
			images = Inventory.ammo_images
		"weapons":
			amounts = Inventory.weapons
			images = Inventory.weapon_images
		"fish":
			amounts = Inventory.fish
			images = Inventory.fish_images
		"hoes":
			amounts = Inventory.hoes
			images = Inventory.weapon_images
		"rods":
			amounts = Inventory.rods
			images = Inventory.weapon_images
		
	var row
	var x = 0
	if currentType in ["weapons","rods","hoes"]:
		for id in amounts:
			var k = amounts[id]
			if x % row_width == 0:
				if row:
					rows.add_child(row)
				row = HBoxContainer.new()
			var button = Button.new()
			button.pressed.connect(func(): AudioManager.play_sfx("res://Audio/SFX/UI/button_click.wav", -18.0))
			var image = TextureRect.new()
			var text = Label.new()
			var box = VBoxContainer.new()
			
			image.texture = load(images[k["type"]])
			image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			image.custom_minimum_size = Vector2(32, 32)
			image.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			
			text.text = k["type"] + " ( #" + str(id) + ")"
			text.autowrap_mode = TextServer.AUTOWRAP_WORD
			text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			text.add_theme_color_override("font_color", Color(Inventory.rarity_colours[k["rarity"]]))
			text.add_theme_font_size_override("font_size",14)
			
			box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			box.alignment = BoxContainer.ALIGNMENT_CENTER
			button.pressed.connect(func(): itemView.changeItem(text.text, image.texture, 1, Inventory.sell_values[k["rarity"]] * 5,id,currentType))
			
			box.add_child(image)
			box.add_child(text)
			button.add_child(box)
			button.custom_minimum_size = Vector2(96, 96)
			row.add_child(button)
			print()
			x +=1
		if row:
			rows.add_child(row)
			
	else:
		for k in amounts:
			if x % row_width == 0:
				if row:
					rows.add_child(row)
				row = HBoxContainer.new()
				
			var button = Button.new()
			button.pressed.connect(func(): AudioManager.play_sfx("res://Audio/SFX/UI/button_click.wav", -18.0))
			var image = TextureRect.new()
			var text = Label.new()
			var amount = Label.new()
			var box = VBoxContainer.new()
			image.texture = load(images[k])
			image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			image.custom_minimum_size = Vector2(32, 32)
			image.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			
			text.text = k
			amount.text = str(amounts[k])
			text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			text.add_theme_font_size_override("font_size",14)
			amount.add_theme_font_size_override("font_size",14)
			
			box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			box.alignment = BoxContainer.ALIGNMENT_CENTER
			box.add_theme_constant_override("separation", 0)
			
			button.pressed.connect(func(): itemView.changeItem(text.text, image.texture, amount.text, Inventory.sell_values[k],-2,currentType))
			
			box.add_child(image)
			box.add_child(text)
			box.add_child(amount)
			button.add_child(box)
			button.custom_minimum_size = Vector2(96, 96)
			row.add_child(button)
			
			x +=1
		if row:
			rows.add_child(row)
