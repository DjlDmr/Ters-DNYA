extends Control

@onready var progress_bar = $ProgressBar
@onready var label = $Label

var max_health: int = 100
var current_health: int = 100

func _ready():
	# Label ayarlarını düzelt
	setup_label()
	# Varsayılan değerleri ayarla
	setup_health(100)

func setup_label():
	if label:
		# Label'ı görünür yap
		label.visible = true
		
		# Label pozisyon ve boyutunu ayarla
		label.position = Vector2(0, -25)  # ProgressBar'ın üstüne
		label.size = Vector2(100, 20)
		
		# Anchor'ları ayarla
		label.anchor_left = 0
		label.anchor_top = 0
		label.anchor_right = 0
		label.anchor_bottom = 0
		
		# Text align ayarları
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		
		# Font boyutu (eğer ayarlanabilirse)
		if label.has_theme_font_size_override("font_size"):
			label.add_theme_font_size_override("font_size", 12)
		
		# Text rengini ayarla
		if label.has_theme_color_override("font_color"):
			label.add_theme_color_override("font_color", Color.WHITE)
		
		print("Label ayarlandı: ", label.name, " - Visible: ", label.visible, " - Position: ", label.position)

func setup_health(max_health_value: int):
	max_health = max_health_value
	current_health = max_health_value
	
	if progress_bar:
		progress_bar.max_value = max_health
		progress_bar.value = current_health
		# ProgressBar pozisyonunu da kontrol et
		progress_bar.position = Vector2(0, 0)
		progress_bar.size = Vector2(100, 20)
	
	update_display()

func update_health(new_health: int):
	current_health = clamp(new_health, 0, max_health)
	
	if progress_bar:
		progress_bar.value = current_health
	
	update_display()

func take_damage(damage: int):
	current_health -= damage
	current_health = max(0, current_health)
	
	if progress_bar:
		progress_bar.value = current_health
	
	update_display()

func heal(heal_amount: int):
	current_health += heal_amount
	current_health = min(max_health, current_health)
	
	if progress_bar:
		progress_bar.value = current_health
	
	update_display()

func update_display():
	if label:
		label.text = str(current_health) + " / " + str(max_health)
		# Label'ın hala görünür olduğundan emin ol
		label.visible = true
		print("Label text güncellendi: ", label.text, " - Visible: ", label.visible)

func get_health_percentage() -> float:
	if max_health <= 0:
		return 0.0
	return float(current_health) / float(max_health)
