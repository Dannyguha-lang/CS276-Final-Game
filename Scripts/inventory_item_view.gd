extends CenterContainer

@onready var item_image = $InventoryItemView/ItemImage
@onready var item_name = $InventoryItemView/ItemName
@onready var item_amount = $InventoryItemView/ItemAmount
@onready var item_value = $InventoryItemView/ItemValue
@onready var item_sell = $InventoryItemView/SellItem
@onready var item_damage = $InventoryItemView/ItemDamage
@onready var item_fire = $InventoryItemView/ItemFire
@onready var equip_item = $InventoryItemView/Equip
@onready var inventory = $"../.."
var current_item = "None"
var current_id = -1
var current_type = "None"
var current_image = "None"
var current_amount = "None"
var current_value = "None"

func _ready() -> void:
	item_sell.pressed.connect(sellItem)
	equip_item.pressed.connect(equipItem)
func sellItem():
	print(current_item)
	match current_type:
		"seeds":
			if Inventory.sellSeeds(current_item,1):
				current_amount = str(int(current_amount) - 1)
				item_amount.text = "Amount: " + current_amount
				inventory.buildInventory(false)
		"ammo":
			if Inventory.sellAmmo(current_item,1):
				current_amount = str(int(current_amount) - 1)
				item_amount.text = "Amount: " + current_amount
				inventory.buildInventory(false)			
		"weapons":
			if Inventory.sellGun(current_id):
				inventory.buildInventory(true)
		"fish":
			if Inventory.sellFish(current_item,1):
				current_amount = str(int(current_amount) - 1)
				item_amount.text = "Amount: " + current_amount
				inventory.buildInventory(false)
	

func equipItem():
	Player.equipWeapon(current_id)
func changeItem(item,image,iamount,value, id,type):
	current_type = type
	current_image = image
	current_amount = iamount
	current_value = value
	if visible and (item == current_item or item == "None"):
		hide()
		await get_tree().process_frame
		get_parent().get_parent().get_parent().reset_size() 
		current_item = "None"
		current_id = -1
		return
	
	current_item = item
	item_image.texture = image
	item_name.text = "Name: "+ item
	item_amount.text = "Amount: " + str(iamount)
	item_value.text = "Value: " + str(value)
	
	if id == -1:
		var gun = Inventory.weapons[id]
		item_name.add_theme_color_override("font_color", Color(Inventory.rarity_colours[gun["rarity"]]))
		item_sell.hide()
		item_amount.hide()
		item_damage.show()
		item_fire.show()
		equip_item.show()
		item_fire.text = "Fire Rate: " + str(gun["fire rate"])
		item_damage.text = "Damage: " + str(gun["damage"])
		current_id = id
	elif id != -2:
		var gun = Inventory.weapons[id]
		item_name.add_theme_color_override("font_color", Color(Inventory.rarity_colours[gun["rarity"]]))
		item_amount.hide()
		item_damage.show()
		item_sell.show()
		item_fire.show()
		equip_item.show()
		item_fire.text = "Fire Rate: " + str(gun["fire rate"])
		item_damage.text = "Damage: " + str(gun["damage"])
		current_id = id
	else:
		item_name.remove_theme_color_override("font_color")
		item_amount.show()
		item_sell.show()
		item_damage.hide()
		item_fire.hide()
		equip_item.hide()
		current_id = -1
		
	show()
