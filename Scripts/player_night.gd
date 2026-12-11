extends CharacterBody2D

# Player movement speed and the area the player can walk in.
@export var SPEED = 300.0
const MIN_POS = Vector2(54, 95)
const MAX_POS = Vector2(1460, 860)
const FOOTSTEP_INTERVAL: float = 0.35
var footstep_timer: float = 0.0

var max_health: float:
	get:
		return float(Player.battle_stats["Max Health"])

var health: float:
	get:
		return Player.current_health

@export var bullet_scene: PackedScene = preload("res://scenes/bullet.tscn")
@export var fire_rate: float = 1.0

var fire_cooldown: float = 0.0
var heal_cooldown: float = 0.0
var heal_rate = 2.0

var status_effects: StatusEffects

func _ready() -> void:
	status_effects = StatusEffects.new()
	add_child(status_effects)
	
	add_to_group("player")
	if Player.has_saved_position:
		global_position = Player.saved_position
		
		SPEED = Player.battle_stats["Speed"]
		

func _physics_process(delta: float) -> void:
	# Godot's arrow-key input actions.
	var direction = Vector2.ZERO
	
	# Also allow the WASD keys.
	var wasd = Vector2.ZERO
	if Input.is_action_pressed("left"):
		wasd.x -= 1
	if Input.is_action_pressed("right"):
		wasd.x += 1
	if Input.is_action_pressed("forward"):
		wasd.y -= 1
	if Input.is_action_pressed("backwards"):
		wasd.y += 1
	if wasd != Vector2.ZERO:
		direction = wasd.normalized()

	velocity = direction * SPEED * status_effects.speed_mult

	var previous_position := global_position
	
	move_and_slide()
	global_position = global_position.clamp(MIN_POS, MAX_POS)

	update_footsteps(delta, previous_position)
	
	if fire_cooldown > 0:
		fire_cooldown -= delta
		
	if heal_cooldown > 0:
		heal_cooldown -= delta

	if Input.is_action_pressed("shoot") and fire_cooldown <= 0:
		shoot()
	if Input.is_action_pressed("heal") and heal_cooldown <= 0:
		Inventory.heal()
		heal_cooldown = heal_rate 
		
func shoot() -> void:
	if bullet_scene == null:
		return
	
	if Inventory.selected_ammo != "None":
		if not Inventory.useAmmo(Inventory.selected_ammo, 1):
			return
			
	var gun = Player.getWeapon()
	fire_rate = gun["fire rate"]
	fire_cooldown = fire_rate * status_effects.atk_speed_mult

	AudioManager.play_sfx(
		"res://Audio/SFX/Combat/shoot_%d.ogg" % randi_range(0, 2),
		-28.0,
		randf_range(0.95, 1.05)
	)
	for i in range(gun["multishot"]):
		var bullet = bullet_scene.instantiate()
		_apply_ability_modifier(bullet)
		if gun["type"] == "sniper":
			bullet.piercing = true
		bullet.damage += gun["damage"]
		bullet.speed = gun["range"]
		get_tree().current_scene.add_child(bullet)
		var target_dir = (get_global_mouse_position() - global_position).normalized()

		var max_spread = deg_to_rad(45.0) * (1.0 - gun["precision"])
		var random_spread = randf_range(-max_spread, max_spread)

		target_dir = target_dir.rotated(random_spread)

		bullet.global_position = global_position
		bullet.direction = target_dir
		bullet.rotation = target_dir.angle()
			
func _apply_ability_modifier(bullet: Node2D) -> void:
	bullet.element_type = "none"
	bullet.knockback = false
	bullet.piercing = false
	bullet.aoe = false
	bullet.splits = false
	bullet.stun_chance = 0.0
	
	match Inventory.selected_ammo:
		"pumpkin":
			bullet.element_type = "none"
			bullet.damage = 25.0
			if "knockback" in bullet:
				bullet.knockback = true
		"carrot":
			bullet.element_type = "none"
			bullet.damage = 12.5
			if "piercing" in bullet:
				bullet.piercing = true
		"cucumber":
			bullet.element_type = "water"
			bullet.damage = 35.0
		"radish":
			bullet.element_type = "poison"
			bullet.damage = 35.0
		"tomato":
			bullet.element_type = "none"
			bullet.damage = 10.0
			if "aoe" in bullet:
				bullet.aoe = true
		"corn":
			bullet.element_type = "none"
			bullet.damage = 12.5
			if "splits" in bullet:
				bullet.splits = true
		"chilli":
			bullet.element_type = "fire"
			bullet.damage = 35.0
		"onion":
			bullet.element_type = "none"
			bullet.damage = 17.5
			if "stun_chance" in bullet:
				bullet.stun_chance = 0.5
		"potato":
			bullet.element_type = "earth"
			bullet.damage = 35.0
		"None", _:
			bullet.element_type = "none"
			bullet.damage = 17.5

func takeDamage(amount: float, element: String) -> void:
	Player.takeDamage(amount)
<<<<<<< HEAD
	
	if element != "none" and status_effects:
		status_effects.apply_effect(element)
		
=======

	if health > 0:
		AudioManager.play_sfx(
			"res://Audio/SFX/Combat/player_hurt.ogg",
			-12.0,
			randf_range(0.95, 1.05)
		)

	var message = "OUCH! -%d HP  |  HP: %d/%d" % [
		int(amount),
		int(health),
		int(max_health)
	]

>>>>>>> c0a147eafa3c641ac8f94c9ba5aeedf726580639
	modulate = Color.RED
	await get_tree().create_timer(0.15).timeout

	if not is_inside_tree():
		return

	modulate = Color.WHITE

	if health <= 0:
		die()

func die() -> void:
	AudioManager.play_sfx(
		"res://Audio/SFX/Combat/player_death.ogg",
		-10.0
	)

	set_physics_process(false)
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")

func _exit_tree() -> void:
	Player.saved_position = global_position
	Player.has_saved_position = true

func update_footsteps(delta: float, previous_position: Vector2) -> void:
	if global_position.distance_to(previous_position) > 0.1:
		footstep_timer -= delta

		if footstep_timer <= 0.0:
			AudioManager.play_footstep()
			footstep_timer = FOOTSTEP_INTERVAL
	else:
		footstep_timer = 0.0
