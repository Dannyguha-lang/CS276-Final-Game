extends VBoxContainer
@onready var effects = $Effect/Volume
@onready var music = $Music/Volume
@onready var bullet = $Bullet/Toggle
@onready var status = $Status/Toggle

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	effects.value =  remap(Inventory.effect_volume, 1.0, 0.0, 100, 0)
	effects.value_changed.connect(changeEffectVolume)
	music.value =  remap(Inventory.music_volume, 1.0, 0.0, 100, 0)
	music.value_changed.connect(changeMusicVolume)
	bullet.toggled.connect(changeBulletEffects)
	bullet.button_pressed = Inventory.bullet_effects
	status.toggled.connect(changeStatusEffects)
	status.button_pressed = Inventory.status_effects
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func changeBulletEffects(value):
	Inventory.bullet_effects = value
	
func changeStatusEffects(value):
	Inventory.status_effects = value
	
func changeEffectVolume(value: float) -> void:
	Inventory.effect_volume = remap(value, 100, 0, 1.0, 0.0)

func changeMusicVolume(value: float) -> void:
	Inventory.music_volume = remap(value, 100, 0, 1.0, 0.0)
	print(Inventory.music_volume)
