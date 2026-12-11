class_name EnemyBase
extends CharacterBody2D
signal died(enemy: EnemyBase)

@export var max_health := 75.0
@export var speed := 70.0
@export var damage := 5.0
@export var element := "none"
@export var attack_cooldown := 0.5
@export var attack_range := 25
@export var repath_cooldown := 0.5
@export var projectile_scene: PackedScene
@export var projectile_speed = 200
var health: float
var target: Node2D
var stun_time: float = 0.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var nav: NavigationAgent2D = $NavigationAgent2D
@onready var attack_timer: Timer = $AttackTimer
@onready var repath_timer: Timer = $RepathTimer

var nav_ready := false

var status_effects: StatusEffects

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	status_effects = StatusEffects.new()
	add_child(status_effects)
	
	addDifficulty(true,true,true)
	health = max_health * Difficulty.mob_health_multiplier
	add_to_group("enemies")
	choose_target()
	
	attack_timer.one_shot = true
	print(attack_cooldown)
	attack_timer.wait_time = attack_cooldown
	attack_timer.start()
	repath_timer.one_shot = true
	repath_timer.wait_time = repath_cooldown
	
	nav.path_desired_distance = 8.0
	nav.target_desired_distance = attack_range
	
	
	nav_ready = true
	
func setAttackTimer():
	attack_timer.one_shot = true
	attack_timer.wait_time = attack_cooldown
func attack():
	if target and attack_timer.is_stopped():
		if projectile_scene:
			shoot()
		else:
			target.takeDamage(damage,element)
		attack_timer.wait_time = attack_cooldown * status_effects.atk_speed_mult
		attack_timer.start()
		
func shoot():
	var projectile = projectile_scene.instantiate()
	
	get_tree().current_scene.add_child(projectile)
	
	projectile.global_position = global_position
	projectile.direction = global_position.direction_to(target.global_position)
	projectile.speed = projectile_speed
	projectile.damage = damage
	projectile.element = element

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if stun_time > 0.0:
		stun_time -= delta
		velocity = Vector2.ZERO
		if stun_time <= 0.0:
			modulate = Color.WHITE
		return
		
	if not nav_ready:
		return
		
	if not is_instance_valid(target):
		choose_target()
		if not is_instance_valid(target):
			return
			
	behave()
	update_animation()
	
func move_toward_target() -> void:
	if repath_timer.is_stopped():
		nav.target_position = target.global_position
		repath_timer.start()
 
	if nav.is_navigation_finished():
		velocity = Vector2.ZERO
		return
 
	var next_pos := nav.get_next_path_position()
	velocity = global_position.direction_to(next_pos) * speed * status_effects.speed_mult
	move_and_slide()

func behave() -> void:
	if not target:
		pass
	elif global_position.distance_to(target.global_position) <= attack_range:
		velocity = Vector2.ZERO
		attack()
	else:
		move_toward_target()
		
func takeDamage(amount: float, attack_element := "none") -> void:
	health -= amount * Elements.attackMultiplier(attack_element, element)
	if attack_element != "none" and status_effects:
		status_effects.apply_effect(attack_element)
		
	modulate = Color.RED
	await get_tree().create_timer(0.15).timeout

	if not is_inside_tree():
		return

	modulate = Color.WHITE

	if health <= 0.0:
		die()
	else:
		AudioManager.play_sfx(
			"res://Audio/SFX/Combat/enemy_hit.ogg",
			-20.0 ,
			randf_range(0.9, 1.1)
		)
		
func apply_knockback(force: Vector2) -> void:
	print("knocked back", force)
	velocity = force
	move_and_slide()
	get_tree().create_timer(0.2).timeout.connect(func(): velocity = Vector2.ZERO)
	
func apply_stun(duration: float) -> void:
	stun_time = duration
	velocity = Vector2.ZERO
	modulate = Color.YELLOW
	
func die() -> void:
	AudioManager.play_sfx(
		"res://Audio/SFX/Combat/enemy_death.ogg",
		-16.0,
		randf_range(0.9, 1.1)
	)

	died.emit(self)
	Inventory.spawnLoot()
	queue_free()

func addDifficulty(d,s,h):
	if d:
		damage *= Difficulty.mob_damage_multiplier
	if s:
		speed = speed
	if h:
		max_health *= Difficulty.mob_health_multiplier
		
func choose_target() -> void:
	if Difficulty.attack_plots and projectile_scene == null:
		var pool = get_tree().get_nodes_in_group("farm_plots")
		if not pool.is_empty() and randf() <= 0.4:
			target = pool.pick_random()
			return
		
	target = get_tree().get_first_node_in_group("player")
	
func update_animation():
	if not is_instance_valid(sprite) or sprite.sprite_frames == null:
		return
	
	if velocity.length() > 1.0:
		if sprite.animation != "walk" and sprite.sprite_frames.has_animation("walk"):
			sprite.play("walk")
		if velocity.x != 0:
			sprite.flip_h = velocity.x > 0
	else:
		if sprite.animation != "default" and sprite.sprite_frames.has_animation("default"):
			sprite.play("default")
			
		
