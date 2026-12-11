extends Node
var battle_stats:Dictionary = {"Max Health":100,"Regen":0.5,"Speed":300,"Drop Chance":0.05,"Damage":10}
var skill_stats:Dictionary = {"Fishing Speed":1.0,"Fishing Luck":1.0,"Harvest Speed":1.0,"Harvest Luck":1.0}
var current_health: float = float(battle_stats["Max Health"])
var equipped_weapon = -1
var equipped_rod = -1
var equipped_hoe = -1
var saved_position: Vector2 = Vector2.ZERO
var has_saved_position: bool = false

func resetPlayer():
	battle_stats = {"Max Health":100,"Regen":0.5,"Speed":300,"Drop Chance":0.05,"Damage":10}
	skill_stats = {"Fishing Speed":1.0,"Fishing Luck":1.0,"Harvest Speed":1.0,"Harvest Luck":1.0}
	saved_position = Vector2.ZERO
	has_saved_position= false
	equipped_weapon = -1
	equipped_rod = -1
	equipped_hoe = -1
	current_health = float(battle_stats["Max Health"])
	
# Called when the node enters the scene tree for the first time.
func takeDamage(amount: float) -> void:
	print()
	current_health = maxf(current_health - maxf(amount, 0.0), 0.0)

func heal(amount: float) -> void:
	current_health = minf(current_health + maxf(amount, 0.0), float(battle_stats["Max Health"]))

func increaseBattleStat(stat:String,amount:int)-> bool:
	if stat in battle_stats:
		battle_stats[stat] += amount
		return true
	return false

func _ready() -> void:
	pass # Replace with function body.

func equipWeapon(id):
	if id in Inventory.weapons:
		equipped_weapon = id
		return true
	
	return false
	
func equipHoe(id):
	if id in Inventory.hoes:
		equipped_hoe = id
		return true
	
	return false
	
func equipRod(id):
	if id in Inventory.rods:
		equipped_rod = id
		return true
	
	return false
	
func getWeapon():
	if equipped_weapon in Inventory.weapons:
		return Inventory.weapons[equipped_weapon]
	return null
	
func getHoe():
	if equipped_hoe in Inventory.hoes:
		return Inventory.hoes[equipped_hoe]
	return null

func getRod():
	if equipped_hoe in Inventory.hoes:
		return Inventory.rod[equipped_rod]
	return null

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
