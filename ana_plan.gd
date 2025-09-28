extends Node2D

@export var player1: CharacterBody2D
@export var player2: CharacterBody2D

var player1_health_bar
var player2_health_bar
var player1_health = 100
var player2_health = 100
var max_health = 100
var obstacles_group = "obstacles"

func _ready():
	# Oyun yöneticisi grubuna ekle
	add_to_group("game_manager")
	
	# Player'ları otomatik bul (eğer Inspector'da ayarlanmadıysa)
	if not player1:
		player1 = get_node_or_null("Player1")
	if not player2:
		player2 = get_node_or_null("Player2")
	
	# Health barları güvenli şekilde al
	player1_health_bar = get_node_or_null("UI/HealthBarsContainer/player1_health_bar")
	player2_health_bar = get_node_or_null("UI/HealthBarsContainer/player2_health_bar")
	
	# Player 1 health bar kontrolü
	if not player1_health_bar:
		push_warning("player1_health_bar bulunamadı! Hiyerarşi ve isimleri kontrol et.")
	else:
		player1_health_bar.visible = true
		setup_health_bar_label(player1_health_bar, "Player1")
		# Health bar'ı başlat
		if player1_health_bar.has_method("setup_health"):
			player1_health_bar.setup_health(max_health)
	
	# Player 2 health bar kontrolü
	if not player2_health_bar:
		push_warning("player2_health_bar bulunamadı! Hiyerarşi ve isimleri kontrol et.")
	else:
		player2_health_bar.visible = true
		setup_health_bar_label(player2_health_bar, "Player2")
		# Health bar'ı başlat
		if player2_health_bar.has_method("setup_health"):
			player2_health_bar.setup_health(max_health)

func _input(event):
	if event.is_action_pressed("sacrifice"):
		use_sacrifice_ability()

func setup_health_bar_label(health_bar_node, player_name: String):
	if health_bar_node.has_node("Label"):
		var label = health_bar_node.get_node("Label")
		label.visible = true
		label.text = player_name
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

# Player 1'e hasar verme fonksiyonu
func player1_take_damage(damage: int):
	player1_health -= damage
	player1_health = max(0, player1_health)
	
	if player1_health_bar:
		if player1_health_bar.has_method("update_health"):
			player1_health_bar.update_health(player1_health)
		elif player1_health_bar.has_method("take_damage"):
			player1_health_bar.take_damage(damage)
	
	print("Player 1 hasar aldı: ", damage, " - Kalan can: ", player1_health)
	
	if player1_health <= 0:
		print("Player 1 öldü!")

# Player 2'ye hasar verme fonksiyonu
func player2_take_damage(damage: int):
	player2_health -= damage
	player2_health = max(0, player2_health)
	
	if player2_health_bar:
		if player2_health_bar.has_method("update_health"):
			player2_health_bar.update_health(player2_health)
		elif player2_health_bar.has_method("take_damage"):
			player2_health_bar.take_damage(damage)
	
	print("Player 2 hasar aldı: ", damage, " - Kalan can: ", player2_health)
	
	if player2_health <= 0:
		print("Player 2 öldü!")

# Sacrifice ability fonksiyonu
func use_sacrifice_ability():
	# Player referanslarını kontrol et
	if not player1 or not player2:
		push_warning("Player referansları bulunamadı! Inspector'da player1 ve player2'yi ayarlayın.")
		return
	
	var obstacles = get_tree().get_nodes_in_group(obstacles_group)
	if obstacles.is_empty():
		return
	
	var player1_nearest_distance = INF
	var player2_nearest_distance = INF
	var player1_nearest_obstacle = null
	var player2_nearest_obstacle = null
	
	# En yakın engelleri bul
	for obstacle in obstacles:
		if not obstacle:
			continue
			
		var dist_to_player1 = player1.global_position.distance_to(obstacle.global_position)
		var dist_to_player2 = player2.global_position.distance_to(obstacle.global_position)
		
		if dist_to_player1 < player1_nearest_distance:
			player1_nearest_distance = dist_to_player1
			player1_nearest_obstacle = obstacle
			
		if dist_to_player2 < player2_nearest_distance:
			player2_nearest_distance = dist_to_player2
			player2_nearest_obstacle = obstacle
	
	# Engele daha yakın olan karakterin canı azalır, uzak olanın önündeki engel kalkar
	if player1_nearest_distance <= player2_nearest_distance:
		# Player 1 daha yakın - Player 1'in canı azalır, Player 2'nin engeli kalkar
		print("Player 1 daha yakın, Player 1'in canı azalacak")
		player1_take_damage(25)
		if player2_nearest_obstacle:
			player2_nearest_obstacle.queue_free()
			print("Player 2'nin engeli kaldırıldı")
	else:
		# Player 2 daha yakın - Player 2'nin canı azalır, Player 1'in engeli kalkar
		print("Player 2 daha yakın, Player 2'nin canı azalacak")
		player2_take_damage(25)
		if player1_nearest_obstacle:
			player1_nearest_obstacle.queue_free()
			print("Player 1'in engeli kaldırıldı")
