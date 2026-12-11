extends CharacterBody2D

@export var SPEED = 300.0
const MIN_POS = Vector2(54, 95)
const MAX_POS = Vector2(1460, 860)
const FOOTSTEP_INTERVAL: float = 0.35
const regen_interval: float = 1.0

var regen_timer: float = 0.0
var footstep_timer: float = 0.0

func _ready() -> void:
	add_to_group("player")
	if Player.has_saved_position:
		global_position = Player.saved_position

func _physics_process(delta: float) -> void:
	var wasd = Vector2.ZERO
	if Input.is_key_pressed(KEY_A):
		wasd.x -= 1
	if Input.is_key_pressed(KEY_D):
		wasd.x += 1
	if Input.is_key_pressed(KEY_W):
		wasd.y -= 1
	if Input.is_key_pressed(KEY_S):
		wasd.y += 1

	velocity = wasd.normalized() * SPEED if wasd != Vector2.ZERO else Vector2.ZERO

	var previous_position := global_position

	move_and_slide()
	global_position = global_position.clamp(MIN_POS, MAX_POS)

	if Inventory.time == "day" and Player.battle_stats["Regen"] > 0.0 and Player.current_health < float(Player.battle_stats["Max Health"]):
		regen_timer += delta
		if regen_timer >= regen_interval:
			regen_timer -= regen_interval
			Player.heal(Player.battle_stats["Regen"] * regen_interval)
	else:
		regen_timer = 0.0
		
	update_footsteps(delta, previous_position)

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
