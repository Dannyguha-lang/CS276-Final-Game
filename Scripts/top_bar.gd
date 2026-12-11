
extends PanelContainer

@onready var money_label: Label = $"Bar List/Money Label"
@onready var time_label: Label = $"Bar List/Time Label"
@onready var timer: Timer = $"../../Timer"
@onready var phase_label: Label = $"Bar List/Phase Label"
@onready var health_label: Label = $"Bar List/Health Bar"

var last_countdown_second: int = -1

func _ready() -> void:
	update_money()

func _process(_delta: float) -> void:
	update_money()
	update_time()
	update_phase()
	update_health()

func update_money() -> void:
	money_label.text = "Coins: " + str(Inventory.getCoins())

func update_time() -> void:
	var remaining: int = ceili(timer.time_left)
	var minutes: int = floori(remaining / 60.0)
	var seconds: int = remaining % 60
	time_label.text = "Time: %02d:%02d" % [minutes, seconds]

	# Play a countdown sound during the final 5 seconds.
	if remaining >= 1 and remaining <= 5:
		if remaining != last_countdown_second:
			AudioManager.play_sfx(
				"res://Audio/SFX/UI/countdown.wav",
				-16.0
			)
			last_countdown_second = remaining
	else:
		last_countdown_second = -1

	if remaining >= 1 and remaining <= 5:
		time_label.modulate = Color("#FF5555")
	else:
		time_label.modulate = Color.WHITE

func update_phase() -> void:
	var day_number: int = Inventory.current_cycle + 1
	var phase: String = Inventory.time.capitalize()
	phase_label.text = "Day %d - %s" % [day_number, phase]

func update_health() -> void:
	var max_health: float = Player.battle_stats["Max Health"]
	var current_health: float = Player.current_health
	health_label.text = "HP: %d/%d" % [int(current_health), int(max_health)]
