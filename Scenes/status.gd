extends PanelContainer
@onready var weapon = $Status/Status/Player/Equipment/Weapon
@onready var hoe = $Status/Status/Player/Equipment/Hoe
@onready var rod = $Status/Status/Player/Equipment/Rod
@onready var health = $Status/Status/BattleStats/Health
@onready var damage = $Status/Status/BattleStats/Damage
@onready var fire_rate = $Status/Status/BattleStats/FireRate
@onready var speed = $Status/Status/BattleStats/Speed
@onready var luck = $Status/Status/BattleStats/Luck
@onready var h_speed = $Status/Status/SkillStats/HarvestSpeed
@onready var h_luck = $Status/Status/SkillStats/HarvestLuck
@onready var f_speed = $Status/Status/SkillStats/FishingSpeed
@onready var f_luck = $Status/Status/SkillStats/FishingLuck

var blank = "/Users/DannyG/cs-276-final-game/Art/Enemy sprites/slimeBlock_hit.png"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hide()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func toggleStatus():
	if visible:
		hide()
	else:
		buildStatus()
		show()
	
func buildStatus():
	var gun = Player.getWeapon()
	if gun:
		weapon.get_child(0).texture = load(Inventory.weapon_images[gun["type"]])
		weapon.get_child(1).text = gun["type"]
		weapon.get_child(1).add_theme_color_override("font_color", Color(Inventory.rarity_colours[gun["rarity"]]))
	else:
		weapon.get_child(0).texture = load(blank)
		weapon.get_child(1).text = "None"
		weapon.get_child(1).remove_theme_color_override("font_color")
		
	var c_hoe = Player.getHoe()
	if c_hoe:
		hoe.get_child(0).texture = load(Inventory.weapon_images[c_hoe["type"]])
		hoe.get_child(1).text = c_hoe["type"]
		hoe.get_child(1).add_theme_color_override("font_color", Color(Inventory.rarity_colours[c_hoe["rarity"]]))
		h_speed.text = "Harvest Speed: " + str(Player.skill_stats["Harvest Speed"]) + " + " + str(hoe["Harvest Speed"])
		h_luck.text = "Harvest Luck: " + str(Player.skill_stats["Harvest Luck"]) + " + " +str( hoe["Harvest Luck"])
	else:
		hoe.get_child(0).texture = load(blank)
		hoe.get_child(1).text = "None"
		hoe.get_child(1).remove_theme_color_override("font_color")
		h_speed.text = "Harvest Speed: " + str(Player.skill_stats["Harvest Speed"]) 
		h_speed.text = "Harvest Luck: " + str(Player.skill_stats["Harvest Luck"])
	var c_rod = Player.getRod()
	if c_rod:
		rod.get_child(0).texture = load(Inventory.weapon_images[c_rod["type"]])
		rod.get_child(1).text = c_rod["type"]
		rod.get_child(1).add_theme_color_override("font_color", Color(Inventory.rarity_colours[c_rod["rarity"]]))
		f_speed.text = "Fishing Speed: " + str(Player.skill_stats["Fishing Speed"]) + " + " + str(rod["Fishing Speed"])
		f_luck.text = "Fishing Luck: " + str(Player.skill_stats["Fishing Luck"]) + " + " + str(rod["Fishing Luck"])
	else:
		rod.get_child(0).texture = load(blank)
		rod.get_child(1).text = "None"
		rod.get_child(1).remove_theme_color_override("font_color")
		f_speed.text = "Fishing Speed: " + str(Player.skill_stats["Fishing Speed"])
		f_luck.text = "Fishing Luck: " + str(Player.skill_stats["Fishing Luck"])
	health.text = "Health: %s / %s" % [Player.current_health,Player.battle_stats["Max Health"]]
	damage.text = "Damage: " + str(Player.battle_stats["Damage"]) + " + " + str(gun["damage"])
	fire_rate.text = "Fire Rate: " + str(gun["fire rate"])
	speed.text = "Speed: " + str(Player.battle_stats["Speed"])
	luck.text = "Drop Chance: " + str(Player.battle_stats["Drop Chance"])
	
	
	
	
	
