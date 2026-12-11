extends PanelContainer


const upgrades:Dictionary = {"Max Health":{"maxLevel":10,"effect":20,"initialCost":10,"costMult":1.5},"Speed":{"maxLevel":5,"effect":15,"initialCost":50,"costMult":2},"Luck":{"maxLevel":5,"effect":0.01,"initialCost":100,"costMult":1.25},"Regen":{"maxLevel":5,"effect":0.1,"initialCost":50,"costMult":1.5}}
@onready var shop_list = $ShopList

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	buildShop()
	hide()
		
func closeShop():
	hide()
	AudioManager.play_sfx("res://Audio/SFX/UI/menu_close.wav", -18.0)

func openShop():
	show()
	AudioManager.play_sfx("res://Audio/SFX/UI/shop_open.wav", -15.0)


func buyUpgrade(id):
	var money = Inventory.getCoins()
	print(id)
	if id not in upgrades:
		return false
	var upgrade = upgrades[id]
	if Inventory.current_levels[id] >= upgrade["maxLevel"]:
		return false
	var cost = upgrade["initialCost"] + (upgrade["initialCost"] * upgrade["costMult"] * Inventory.current_levels[id])
	if money <= cost:
		AudioManager.play_sfx("res://Audio/SFX/UI/not_enough_money.wav", -14.0)
		return false
	Inventory.updateCoins(cost * -1)
	Inventory.current_levels[id] += 1
	Player.increaseBattleStat(id, upgrade["effect"])
	AudioManager.play_sfx("res://Audio/SFX/UI/purchase.wav", -12.0)
	buildShop()
	return true

	
func buildShop():
	for child in shop_list.get_children():
		#Delete any current items
		child.queue_free()
	for i in upgrades:
		var upgrade = upgrades[i]
		var button = Button.new()
		button.text = "%s Upgrade %s / %s. Cost: £ %s" % [i,Inventory.current_levels[i],upgrade["maxLevel"],upgrade["initialCost"] + (upgrade["initialCost"] * upgrade["costMult"] * Inventory.current_levels[i])]
		button.pressed.connect(buyUpgrade.bind(i))
		if Inventory.current_levels[i] >= upgrade["maxLevel"]:
			button.disabled = true
		shop_list.add_child(button)
