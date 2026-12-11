extends Node
var coins: int = 0
var seeds: Dictionary = {"tomato":10,"cucumber":10,"corn":10,"pumpkin":10,"onion":10,"chilli":10,"radish":10,"potato":10,"carrot":10}
var seed_images: Dictionary = {"tomato":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/01_tomato/tomato_seeds_icon.png","cucumber":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/02_cucumber/cucumber_seeds_icon.png","corn":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/04_corn/corn_seeds_icon.png","pumpkin":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/05_pumpkin/pumpkin_seeds_icon.png","onion":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/08_onion/onion_seeds_icon.png","chilli":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/10_red_chili/red_chili_seeds_icon.png","radish":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/13_purple_radish/purple_radish_seeds_icon.png","potato":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/14_potato/potato_seeds_icon.png","carrot":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/17_carrot/carrot_seeds_icon.png"}
var ammo: Dictionary = {"tomato":0,"cucumber":0,"corn":0,"pumpkin":0,"onion":0,"chilli":0,"radish":0,"potato":0,"carrot":0}
var ammo_images: Dictionary = {"tomato":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/01_tomato/tomato_produce_normal.png","cucumber":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/02_cucumber/cucumber_produce_normal.png","corn":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/04_corn/corn_produce_golden.png","pumpkin":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/05_pumpkin/pumpkin_produce_golden.png","onion":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/08_onion/onion_produce_normal.png","chilli":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/10_red_chili/red_chili_produce_normal.png","radish":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/13_purple_radish/purple_radish_produce_normal.png","potato":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/14_potato/potato_produce_normal.png","carrot":"res://Art/cozy_harvest_crops_pack_v1.1/individual_crops_16.16/17_carrot/carrot_produce_normal.png"}
var base_damage = 20
var base_range = 300
var base_fire = 0.2
var weapon_images:Dictionary = {"pistol":"res://Art/Weapons/Tiles/tile_0001.png","shotgun":"res://Art/Weapons/Tiles/tile_0007.png","sniper":"res://Art/Weapons/Tiles/tile_0003.png","automatic":"res://Art/Weapons/Tiles/tile_0005.png","machine gun":"res://Art/Weapons/Tiles/tile_0002.png","rod":"res://Art/Weapons/fishing_icons_32x32_8.png","hoe":"res://Art/Weapons/tile_0087.png"}
var base_gun_stats:Dictionary = {"pistol":{"damage":base_damage,"fire rate":base_fire,"multishot":1,"range":base_range,"precision":1.0},"shotgun":{"damage":0.8 * base_damage,"fire rate":base_fire * 4,"multishot":5,"range":0.5 * base_range,"precision":0.5},"sniper":{"damage":2 * base_damage,"fire rate":base_fire * 2,"multishot":1,"range":2 * base_range,"precision":1.0},"automatic":{"damage":0.5 * base_damage,"fire rate":base_fire / 2,"multishot":1,"range":base_range,"precision":0.5},"machine gun":{"damage":0.2 * base_damage,"fire rate":base_fire / 5,"multishot":1,"range":base_range,"precision":0.2}}
var sell_values: Dictionary = {"tomato":10,"cucumber":10,"corn":10,"pumpkin":10,"onion":10,"chilli":10,"radish":10,"potato":10,"carrot":10,"common":10,"uncommon":50,"rare":100,"epic":200,"legendary":500}
var weapons:Dictionary = {-1:{"type": "pistol", "rarity": "common", "multishot": 1, "precision": 1.0, "range": 400, "damage": 20.0, "fire rate": 0.2 }}
var fish_images = {"common":"res://Art/Enemy sprites/fish_common.png","uncommon":"res://Art/Enemy sprites/fish_uncommon.png","rare":"res://Art/Enemy sprites/fish_rare.png","epic":"res://Art/Enemy sprites/fish_epic.png","legendary":"res://Art/Enemy sprites/fish_legendary.png"}
var fish:Dictionary = {"common":2,"uncommon":1,"rare":0,"epic":3,"legendary":0}
var selected_seed = "None"
var selected_ammo = "None"
var selected_fish = "None"
var time = "day"
var current_cycle = 0
var damage_range = {"common":1.0,"uncommon":1.5,"rare":2.0,"epic":2.5,"legendary":3.0}
var fire_range = {"common":1.0,"uncommon":1.25,"rare":1.5,"epic":1.75,"legendary":2.0}
var current_id = 0
const rarity_colours := {"common":"#b9b4b0","uncommon":"#8bcb27","rare":"#3b9bf0","epic":"#b05cf0","legendary":"#f2c230"}
var heal_values = {"common":2,"uncommon":4,"rare":10,"epic":20,"legendary":40}

var hoes = {}
var hoe_id = 0
var rods = {}
var rod_id = 0
var base_rod = {"Fishing Speed":0.25,"Fishing Luck":0.25}
var base_hoe = {"Harvest Speed":0.25,"Harvest Luck":0.25}

signal music_volume_changed
signal effect_volume_changed

var music_volume := 1.0:
	set(value):
		music_volume = clampf(value, 0.0, 1.0)
		music_volume_changed.emit()

var effect_volume := 1.0:
	set(value):
		effect_volume = clampf(value, 0.0, 1.0)
		effect_volume_changed.emit()

var status_effects = true
var bullet_effects = true

var current_levels:Dictionary = {"Max Health":0,"Speed":0,"Luck":0,"Regen":0,}

func resetInventory():
	seeds = {"tomato":10,"cucumber":10,"corn":10,"pumpkin":10,"onion":10,"chilli":10,"radish":10,"potato":10,"carrot":10}
	ammo = {"tomato":10000,"cucumber":10000,"corn":100000,"pumpkin":100000,"onion":10000,"chilli":100000,"radish":100000,"potato":100000,"carrot":1000000}
	weapons = {-1:{"type": "pistol", "rarity": "common", "multishot": 1, "precision": 1.0, "range": 400, "damage": 20.0, "fire rate": 0.2 }, 0:{"type": "shotgun", "rarity": "common", "damage":0.8 * base_damage,"fire rate":base_fire * 4,"multishot":5,"range":0.5 * base_range,"precision":0.5},1:{"type": "sniper", "rarity": "common", "damage":2 * base_damage,"fire rate":base_fire * 2,"multishot":1,"range":2 * base_range,"precision":1.0}}
	fish = {"legendary":0,"epic":3,"rare":0,"uncommon":1,"common":2}
	selected_seed = "None"
	selected_ammo = "None"
	selected_fish = "None"
	current_id = 0
	hoe_id = 0
	rod_id = 0
	rods = {}
	
	coins = 0
	current_cycle = 0
	current_levels = {"Max Health":0,"Speed":0,"Luck":0,"Regen":0,}

func heal():
	if useFish(selected_fish,1):
		Player.heal(heal_values[selected_fish])
		return true
	else:
		for f in fish:
			if heal_values[f] <= Player.battle_stats["Max Health"] - Player.current_health and useFish(f,1):
				Player.heal(heal_values[f])
				return true
	return false
		
func addFish(catch,rarity):
	if catch == "fish":
		fish[rarity] += 1
		get_tree().current_scene.get_node("UI/SideBar2/FishButtons").updateType(rarity,fish[rarity])
	else:
		createNewGun(catch,rarity)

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
	
func useFish(type:String,number:int) -> bool:
	if type not in fish:
		return false
	if fish[type] < number:
		return false
	fish[type] -= number
	get_tree().current_scene.get_node("UI/SideBar2/FishButtons").updateType(type,fish[type])
	return true
func sellSeeds(type:String,number:int) -> bool:
	if type not in sell_values:
		return false
	if useSeeds(type,number):
		coins += sell_values[type]
		AudioManager.play_sfx("res://Audio/SFX/UI/sell_coins.wav", -14.0)
		return true
	return false

func sellAmmo(type:String,number:int) -> bool:
	if type not in sell_values:
		return false
	if useAmmo(type,number):
		coins += sell_values[type] * 2
		AudioManager.play_sfx("res://Audio/SFX/UI/sell_coins.wav", -14.0)
		return true
	return false
	
func sellFish(type:String,number:int) -> bool:
	if type not in sell_values:
		return false
	if useFish(type,number):
		coins += sell_values[type] 
		AudioManager.play_sfx("res://Audio/SFX/UI/sell_coins.wav", -14.0)
		return true
	return false
	
func sellGun(id):
	if id in weapons:
		coins += sell_values[weapons[id]["rarity"]]
		weapons.erase(id)
		AudioManager.play_sfx("res://Audio/SFX/UI/sell_coins.wav", -14.0)
		return true
	return false

func getCoins():
	return coins

func updateCoins(amount):
	coins += amount
# Called every frame. 'delta' is the elapsed time since the previous frame.
func addCycle():
	current_cycle += 1
	
func spawnLoot():
	var rng = randf()
	var chance = Player.battle_stats["Drop Chance"]
	var message = ""
	if rng < 2 * chance:
		var rarity = calculateRarity()
		rng = randi_range(0,1)
		if rng == 1:
			message += "+ %s hoe," % rarity
			createNewHoe(rarity)
		else:
			message += "+ %s rod," % rarity
			createNewRod(rarity)
	rng = randf()	
	if rng < 10 * chance:
		var pool = ["tomato","cucumber","corn","pumpkin","onion","chilli","radish","potato","carrot"]
		rng = randi_range(0,len(pool)-1)
		var loot = pool[rng]
		message += "+ 1 %s seeds," % loot
		addSeeds(loot,1)
	rng = randi_range(1,3)
	message += "+ %s coins" % str(rng)
	updateCoins(rng)
	if time == "night":
		get_tree().current_scene.get_node("NightFarmingController").show_status(message)
		

func createNewGun(type,rarity):
	if type not in base_gun_stats:
		return 
	var base = base_gun_stats[type]
	var gun = {}
	gun["type"] = type
	gun["rarity"] = rarity
	gun["multishot"] = base["multishot"]
	gun["precision"] = base["precision"]
	gun["range"] = base["range"]
	var damage_mult = randf_range(max(1,damage_range[rarity] - 0.5),damage_range[rarity])
	gun["damage"] = base["damage"] * damage_mult
	var fire_mult = randf_range(max(1,fire_range[rarity] - 0.25),fire_range[rarity])
	gun["fire rate"] = base["fire rate"] * fire_mult
	weapons[current_id] = gun
	current_id += 1
	
func createNewHoe(rarity):
	var hoe = {}
	hoe["rarity"] = rarity
	hoe["type"] = "hoe"
	var speed_mult = randf_range(max(1,damage_range[rarity] - 0.5),damage_range[rarity])
	hoe["Harvest Speed"] = base_hoe["Harvest Speed"] * speed_mult
	var luck_mult = randf_range(max(1,damage_range[rarity] - 0.5),damage_range[rarity])
	hoe["Harvest Luck"] = base_hoe["Harvest Luck"] * luck_mult
	hoes[hoe_id] = hoe
	hoe_id += 1
	
func createNewRod(rarity):
	var rod = {}
	var speed_mult = randf_range(max(1,fire_range[rarity] - 0.5),fire_range[rarity])
	rod["rarity"] = rarity
	rod["type"] = "rod"
	rod["Fishing Speed"] = base_rod["Fishing Speed"] * speed_mult
	var luck_mult = randf_range(max(1,fire_range[rarity] - 0.5),fire_range[rarity])
	rod["Fishing Luck"] = base_rod["Fishing Luck"] * luck_mult
	rods[rod_id] = rod
	rod_id += 1

func calculateRarity():
	var chance = Player.battle_stats["Drop Chance"]
	var rand = randf()
	if rand <= chance:
		return "legendary"
	if rand <= chance * 3:
		return "epic"
	if rand <= chance * 6:
		return "rare"
	if rand <= chance * 10:
		return "uncommon"
	return "common"
