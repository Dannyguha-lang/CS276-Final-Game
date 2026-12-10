class_name StatusEffects
extends Node

var fire_time: float = 0.0 
var poison_time: float = 0.0 
var water_time: float = 0.0 
var earth_time: float = 0.0

var fire_tick_timer: float = 0.0
var poison_tick_timer: float = 0.0 

var speed_mult: float = 1.0
var atk_speed_mult: float = 1.0

func apply_effect(element) -> void:
	match element:
		"fire":
			fire_time = 4.0
		"poison":
			fire_time = 10.0
		"water":
			water_time = 4.0
			speed_mult = 0.5
		"earth":
			earth_time = 2.5
			atk_speed_mult = 100000000
		

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var target = get_parent()
	
	if fire_time > 0.0:
		fire_time -= delta
		fire_tick_timer += delta
		if fire_tick_timer > 1.0:
			fire_tick_timer = 0
			if target.has_method("takeDamage"):
				target.takeDamage(1.0, "None")
					
	if poison_time > 0.0:
		poison_time -= delta
		poison_tick_timer += delta
		if poison_tick_timer > 0.5:
			poison_tick_timer = 0
			if target.has_method("takeDamage"):
				target.takeDamage(1.0, "None")
	
	if water_time > 0.0:
		water_time -= delta
		if water_time <= 0.0:
			speed_mult = 1.0
			
	if earth_time > 0.0:
		earth_time -= delta
		if earth_time <= 0.0:
			atk_speed_mult = 1.0
