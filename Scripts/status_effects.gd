class_name StatusEffects
extends Node

const status_textures := {"fire": preload("res://Art/Status/status effect (11).png"), "poison": preload("res://Art/Status/status effect (21).png"), "water": preload("res://Art/Status/status effect (23).png"), "earth": preload("res://Art/Status/status effect (17).png")}

var icon_offset_y: float = -24.0
var icon_spacing: float = 14.0
var icons: Dictionary = {}

var fire_time: float = 0.0 
var poison_time: float = 0.0 
var water_time: float = 0.0 
var earth_time: float = 0.0

var fire_tick_timer: float = 0.0
var poison_tick_timer: float = 0.0 

var speed_mult: float = 1.0
var atk_speed_mult: float = 1.0

func _ready() -> void:
	var target = get_parent()
	
	for status in status_textures:
		var sprite = Sprite2D.new()
		sprite.texture = status_textures[status]
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.z_index = 10
		sprite.visible = false
		target.add_child(sprite)
		icons[status] = sprite
		
func apply_effect(element) -> void:
	match element:
		"fire":
			fire_time = 4.0
		"poison":
			poison_time = 10.0
		"water":
			water_time = 4.0
			speed_mult = 0.5
		"earth":
			earth_time = 2.5
			atk_speed_mult = 1.75
	
	_update_icons()
		

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var target = get_parent()
	
	if fire_time > 0.0:
		fire_time -= delta
		fire_tick_timer += delta
		if fire_tick_timer > 1.0:
			fire_tick_timer = 0
			if target.has_method("takeDamage"):
				target.takeDamage(1.0, "none")
					
	if poison_time > 0.0:
		poison_time -= delta
		poison_tick_timer += delta
		if poison_tick_timer > 0.5:
			poison_tick_timer = 0
			if target.has_method("takeDamage"):
				target.takeDamage(1.0, "none")
	
	if water_time > 0.0:
		water_time -= delta
		if water_time <= 0.0:
			speed_mult = 1.0
			
	if earth_time > 0.0:
		earth_time -= delta
		if earth_time <= 0.0:
			atk_speed_mult = 1.0
	
	_update_icons()

func _update_icons() -> void:
	if not Inventory.status_effects:
		for icon in icons:
			if is_instance_valid(icons[icon]):
				icons[icon].visible = false
		return
		
	var active_statuses = {"fire": fire_time > 0, "poison": poison_time > 0, "water": water_time > 0, "earth": earth_time > 0,}
	
	var visible_sprites: Array[Sprite2D] = []
	for icon in icons:
		var sprite: Sprite2D = icons[icon]
		if not is_instance_valid(sprite):
			continue
		sprite.visible = active_statuses[icon]
		if sprite.visible:
			visible_sprites.append(sprite)
	
	var count = visible_sprites.size()
	if count == 0:
		return
		
	var total_width = (count - 1) * icon_spacing
	var start_x = -total_width / 2.0
	for i in range(count):
		visible_sprites[i].position = Vector2(start_x + i * icon_spacing, icon_offset_y)
	
