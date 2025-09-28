# HealthBarUI.gd
extends Control

@onready var progress_bar = $ProgressBar
@onready var label = $Label

var max_health = 100
var current_health = 100

func _ready():
	setup_health_bar()

func setup_health_bar():
	progress_bar.max_value = max_health
	progress_bar.value = current_health
	progress_bar.show_percentage = false
	
	# Style ayarları (opsiyonel)
	progress_bar.custom_minimum_size = Vector2(200, 20)

func update_health(new_health):
	current_health = new_health
	progress_bar.value = current_health
	
	# Renk değişimi (opsiyonel)
	if current_health < 30:
		progress_bar.modulate = Color.RED
	elif current_health < 60:
		progress_bar.modulate = Color.YELLOW
	else:
		progress_bar.modulate = Color.GREEN

func take_damage(damage):
	current_health -= damage
	current_health = max(0, current_health)
	update_health(current_health)
	
	if current_health <= 0:
		label.text = label.text + " - DEAD"
		progress_bar.modulate = Color.DARK_RED
