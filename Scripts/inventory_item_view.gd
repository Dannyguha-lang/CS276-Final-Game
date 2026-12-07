extends CenterContainer

@onready var item_image = $InventoryItemView/ItemImage
@onready var item_name = $InventoryItemView/ItemName
@onready var item_amount = $InventoryItemView/ItemAmount
@onready var item_value = $InventoryItemView/ItemValue
@onready var item_sell = $InventoryItemView/SellItem
@onready var item_damage = $InventoryItemView/ItemDamage
@onready var item_fire = $InventoryItemView/ItemFire
var current_item = "None"
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func changeItem(item,image,iamount,value, id):
	if visible and (item == current_item or item == "None"):
		hide()
		await get_tree().process_frame
		get_parent().get_parent().get_parent().reset_size() 
		current_item = "None"
		return
		
	current_item = item
	item_image.texture = image
	item_name.text = "Name: "+ item
	item_amount.text = "Amount: " + str(iamount)
	item_value.text = "Value: " + str(value)
	if id != -2:
		var gun = Inventory.weapons[id]
		item_name.add_theme_color_override("font_color", Color(Inventory.rarity_colours[gun["rarity"]]))
		item_amount.hide()
		item_damage.show()
		item_fire.show()
		item_fire.text = "Fire Rate: " + str(gun["fire rate"])
		item_damage.text = "Damage: " + str(gun["damage"])
		
	else:
		item_name.remove_theme_color_override("font_color")
		item_amount.show()
		item_damage.hide()
		item_fire.hide()
		
	show()
