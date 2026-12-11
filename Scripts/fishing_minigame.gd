extends PanelContainer

enum State { IDLE, WATCH, HIDDEN, GUESS, REVEAL }
var cycles_visible := 2.0
var hidden_time := 1.5;


var state := State.IDLE
var t := 0.0
var target := Vector2.ZERO
var centre := Vector2.ZERO
const weapon_chance = 0.5
@export var period := 2.5
@export var radius := Vector2(140, 90)
@export var freq := Vector2(1, 2)
@onready var shadow: Sprite2D = $Background/Shadow
@onready var bobber: Sprite2D = $Background/Bobber
@onready var water: TextureRect = $Background
@onready var prompt = $"../../../FarmingController"

var current_pattern;
var offset;
var patterns = ["circle","ellipse","line","lissa"]
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hide()
	pass # Replace with function body.
func _input(event) -> void:
	if state == State.GUESS and event.is_action_pressed("cast"):
		guess()
func start() -> void:
	AudioManager.play_minigame_music("res://Audio/BGM/fishing.mp3")

	show()
	await get_tree().process_frame
	centre = water.size / 2.0
	t = 0.0
	cycles_visible = randf_range(1.5,2.5)
	hidden_time = 1.5 / Player.skill_stats["Fishing Speed"]
	target = Vector2.ZERO
	state = State.WATCH
	shadow.show()
	bobber.hide()
	var rng = randi_range(0,len(patterns) - 1)
	rng = patterns[rng]
	match rng:
		"circle":
			current_pattern = FishPatterns.Circle.new()
		"ellipse":
			current_pattern = FishPatterns.Ellipse.new()
		"line":
			current_pattern = FishPatterns.Line.new()
		"lissa":
			current_pattern = FishPatterns.Lissajous.new()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	match state:
		State.WATCH:
			prompt.show_status("Follow the pattern of the fish until it disappears")
			t += delta
			shadow.show()
			#shadow.position = centre + pattern(t)
			shadow.position = centre + current_pattern.get_position(t)
			if t >= period * cycles_visible:
				state = State.HIDDEN
		State.HIDDEN:
			prompt.show_status("When the Bobber appears, use %s to guess where the fish is" % [InputMap.action_get_events("cast")[0].as_text_physical_keycode()])
			t += delta
			shadow.hide()
			if t >= period * cycles_visible + hidden_time:
				state = State.GUESS
				bobber.show()
				AudioManager.play_sfx("res://Audio/SFX/Fishing/fishing_ready.wav", -16.0)
		State.GUESS:
			prompt.show_status("Use %s to guess where the fish is" % [InputMap.action_get_events("cast")[0].as_text_physical_keycode()])
			t+=delta
			bobber.position = get_local_mouse_position()


func calculateRarity(dist):
	var chance = 0.03 * Player.skill_stats["Fishing Luck"]
	if dist <= 50:
		chance += 0.03
	elif dist <= 100:
		chance += 0.02
	elif dist <= 150:
		chance += 0.01
	elif dist <= 200:
		chance -= 0.00
	elif dist <= 250:
		chance -= 0.01
	elif dist <= 300:
		chance -= 0.02
	else:
		chance -= 0.03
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
	

func calculateCatch():
	var rand = randf()
	if rand < weapon_chance:
		var pool = ["pistol","shotgun","sniper","automatic","machine gun"]
		var rng = randi_range(0,len(pool)-1)
		return pool[rng]
		
	return "fish"
	

func guess() -> void:
	state = State.REVEAL

	# Play water splash sound.
	AudioManager.play_sfx("res://Audio/SFX/Fishing/water_splash.wav", -12.0, randf_range(0.95, 1.05))

	target = centre + pattern(t)
	bobber.position = get_local_mouse_position()
	var dist := bobber.position.distance_to(target)
	shadow.position = target
	shadow.show()

	var catch = calculateCatch()
	var rarity = calculateRarity(dist)

	await get_tree().create_timer(1).timeout
	shadow.hide()
	Inventory.addFish(catch, rarity)

	# Play reward sound based on rarity.
	match rarity:
		"legendary":
			AudioManager.play_sfx("res://Audio/SFX/Fishing/fishing_rare.wav", -8.0)
		"epic":
			AudioManager.play_sfx("res://Audio/SFX/Fishing/fishing_rare.wav", -10.0)
		"rare":
			AudioManager.play_sfx("res://Audio/SFX/Fishing/fishing_rare.wav", -12.0)
		_:
			AudioManager.play_sfx("res://Audio/SFX/Fishing/fishing_success.wav", -15.0)

	prompt.show_status("catch: %s \n rarity: %s" % [catch, rarity])

	await get_tree().create_timer(2).timeout
	start()
	

func end() -> void:
	AudioManager.stop_minigame_music("res://Audio/BGM/fishing.mp3")
	
	state = State.IDLE
	hide()		


func pattern(time:float):
	var a := time * TAU / period	
	return Vector2(sin(a * freq.x) * radius.x, sin(a * freq.y + 1.0) * radius.y)
