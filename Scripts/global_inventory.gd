extends Node
var coins: int = 0
var seeds: Dictionary = {"tomato":100,"cucumber":100,"corn":100,"pumpkin":100,"onion":100,"chilli":100,"radish":100,"potato":100,"carrot":100}
var seed_images: Dictionary = {"tomato":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/01_tomato/tomato_seeds_icon.png","cucumber":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/02_cucumber/cucumber_seeds_icon.png","corn":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/04_corn/corn_seeds_icon.png","pumpkin":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/05_pumpkin/pumpkin_seeds_icon.png","onion":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/08_onion/onion_seeds_icon.png","chilli":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/10_red_chili/red_chili_seeds_icon.png","radish":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/13_purple_radish/purple_radish_seeds_icon.png","potato":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/14_potato/potato_seeds_icon.png","carrot":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/17_carrot/carrot_seeds_icon.png"}
var ammo: Dictionary = {"tomato":100,"cucumber":100,"corn":100,"pumpkin":0,"onion":0,"chilli":0,"radish":0,"potato":0,"carrot":0}
var ammo_images: Dictionary = {"tomato":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/01_tomato/tomato_produce_normal.png","cucumber":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/02_cucumber/cucumber_produce_normal.png","corn":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/04_corn/corn_produce_golden.png","pumpkin":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/05_pumpkin/pumpkin_produce_golden.png","onion":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/08_onion/onion_produce_normal.png","chilli":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/10_red_chili/red_chili_produce_normal.png","radish":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/13_purple_radish/purple_radish_produce_normal.png","potato":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/14_potato/potato_produce_normal.png","carrot":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/17_carrot/carrot_produce_normal.png"}
var base_gun_stats:Dictionary = {"pistol":{"damage":10,"fire rate":1.0,"multishot":1,"range":100,"precision":1.0},"shotgun":{"damage":2,"fire rate":1.0,"multishot":5,"range":50,"precision":0.5},"sniper":{"damage":20,"fire rate":0.5,"multishot":1,"range":200,"precision":1.0},"automatic":{"damage":5,"fire rate":2.0,"multishot":1,"range":100,"precision":0.5},"machine gun":{"damage":2,"fire rate":5.0,"multishot":1,"range":100,"precision":0.2}}
var sell_values: Dictionary = {"tomato":10,"cucumber":10,"corn":10,"pumpkin":10,"onion":10,"chilli":10,"radish":10,"potato":10,"carrot":10}
var weapons:Array = []
var fish:Array = []
var selected_seed = "None"
var selected_ammo = "None"
var time = "day"
var current_cycle = 0

# Called when the node enters the scene tree for the first time.

func addFish(catch,rarity):
	if catch == "weapon":
		weapons.append(rarity)
	else:
		fish.append(rarity)
		print(fish)

func addSeeds(type:String,number:int) -> bool:
	if type not in seeds:
		return false
	seeds[type] += number
	if time == "day":
		get_tree().current_scene.get_node("UI/SideBar/SeedButtons").updateType(type,seeds[type])
	return true
	
func useSeeds(type:String,number:int) -> bool:
	if type not in seeds:
		return false
	if seeds[type] < number:
		return false
	seeds[type] -= number
	if time == "day":
		get_tree().current_scene.get_node("UI/SideBar/SeedButtons").updateType(type,seeds[type])
	return true
	
func addAmmo(type:String,number:int) -> bool:
	if type not in ammo:
		return false
	ammo[type] += number
	if time == "night":
		get_tree().current_scene.get_node("UI/SideBar/SeedButtons").updateType(type,ammo[type])
	return true
	
func useAmmo(type:String,number:int) -> bool:
	if type not in ammo:
		return false
	if ammo[type] < number:
		return false
	ammo[type] -= number
	if time == "night":
		get_tree().current_scene.get_node("UI/SideBar/SeedButtons").updateType(type,ammo[type])
	return true
	
func sellSeeds(type:String,number:int) -> bool:
	if type not in sell_values:
		return false
	if useSeeds(type,number):
		coins += sell_values[type]
		return true
	return false


func _ready() -> void:
	pass # Replace with function body.

func getCoins():
	return coins

func updateCoins(amount):
	coins += amount
# Called every frame. 'delta' is the elapsed time since the previous frame.
func addCycle():
	current_cycle += 1
	
func spawnLoot():
	var rng = randf()
	if rng < 0.1:
		var pool = ["tomato","cucumber","corn","pumpkin","onion","chilli","radish","potato","carrot"]
		rng = randi_range(0,len(pool)-1)
		var loot = pool[rng]
		addSeeds(loot,1)
	rng = randi_range(0,3)
	updateCoins(rng)
		
