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
	match current_type:
		"weapons":
			if Player.equipWeapon(current_id):
				equip_item.disabled = true
				AudioManager.play_sfx("res://Audio/SFX/UI/confirm.wav", -15.0)
		"rods":
			if Player.equipRod(current_id):
				equip_item.disabled = true
				AudioManager.play_sfx("res://Audio/SFX/UI/confirm.wav", -15.0)
		"hoes":
			if Player.equipHoe(current_id):
				equip_item.disabled = true
				AudioManager.play_sfx("res://Audio/SFX/UI/confirm.wav", -15.0)
				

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
	
	if type == "weapons":
		var gun = Inventory.weapons[id]
		item_name.add_theme_color_override("font_color", Color(Inventory.rarity_colours[gun["rarity"]]))
		item_amount.hide()
		item_damage.show()
		item_sell.disabled = false
		item_fire.show()
		equip_item.show()
		item_fire.text = "Fire Rate: " + str(snapped(gun["fire rate"],0.01))
		item_damage.text = "Damage: " + str(snapped(gun["damage"],0.01))
		current_id = id
		equip_item.disabled = false
	elif type == "hoes":
		var hoe = Inventory.hoes[id]
		item_name.add_theme_color_override("font_color", Color(Inventory.rarity_colours[hoe["rarity"]]))
		item_amount.hide()
		item_damage.show()
		item_sell.disabled = false
		item_fire.show()
		equip_item.show()
		item_fire.text = "Harvest Speed: +" + str(snapped(hoe["Harvest Speed"],0.01))
		item_damage.text = "Harvest Luck: +" + str(snapped(hoe["Harvest Luck"],0.01))
		current_id = id
		equip_item.disabled = false
	elif type == "rods":
		var rod = Inventory.rods[id]
		item_name.add_theme_color_override("font_color", Color(Inventory.rarity_colours[rod["rarity"]]))
		item_amount.hide()
		item_damage.show()
		item_sell.disabled = false
		item_fire.show()
		equip_item.show()
		item_fire.text = "Fishing Speed: +" + str(snapped(rod["Fishing Speed"],0.01))
		item_damage.text = "Fishing Luck: +" + str(snapped(rod["Fishing Luck"],0.01))
		current_id = id
		equip_item.disabled = false
	else:
		item_name.remove_theme_color_override("font_color")
		item_amount.show()
		item_sell.disabled = false
		item_damage.hide()
		item_fire.hide()
		equip_item.hide()
		current_id = -1
		equip_item.disabled = false
	if id == -1:
		item_sell.disabled = true
	if id == Player.equipped_weapon and type == "weapons":
		equip_item.disabled = true
	if id == Player.equipped_hoe and type =="hoes":
		equip_item.disabled = true
	if id == Player.equipped_rod and type == "rods":
		equip_item.disabled = true
	show()
