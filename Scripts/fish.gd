extends EnemyBase
# Called when the node enters the scene tree for the first time.


func _ready() -> void: 
	damage = 10
	speed = 0
	attack_range = 1000
	attack_cooldown = 3.5
	element = "water"
	projectile_scene = preload("res://Scenes/fish_projectile.tscn")
	super()  
	
func behave() -> void:
	velocity = Vector2.ZERO
	if not target:
		pass
	elif global_position.distance_to(target.global_position) <= attack_range:
		attack()
