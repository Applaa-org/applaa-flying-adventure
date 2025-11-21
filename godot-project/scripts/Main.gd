extends Node2D

@onready var dragon: Dragon = $Dragon
@onready var wind_system: WindSystem = $WindSystem
@onready var ui: CanvasLayer = $UI
@onready var camera: Camera2D = $Camera2D
@onready var level_manager: LevelManager = $LevelManager

var current_level: int = 1
var game_score: int = 0

func _ready():
	# Setup level manager with levels
	level_manager.levels = [
		preload("res://scenes/Level1.tscn"),
		preload("res://scenes/Level2.tscn"),
		preload("res://scenes/Level3.tscn")
	]
	
	# Connect signals
	dragon.package_delivered.connect(_on_package_delivered)
	dragon.enemy_defeated.connect(_on_enemy_defeated)
	dragon.level_up.connect(_on_level_up)
	dragon.died.connect(_on_dragon_died)
	wind_system.wind_changed.connect(_on_wind_changed)
	
	# Setup UI
	ui.setup_dragon(dragon)
	ui.setup_level_manager(level_manager)
	
	# Setup camera
	camera.position = dragon.position

func _process(delta):
	# Follow dragon with camera
	camera.position = camera.position.lerp(dragon.position, delta * 5)

func _on_package_delivered():
	game_score += 100
	ui.update_score(game_score)
	
	# Notify current level
	var current_level_node = level_manager.get_current_level()
	if current_level_node and current_level_node.has_method("on_package_delivered"):
		current_level_node.on_package_delivered()

func _on_enemy_defeated():
	game_score += 50
	ui.update_score(game_score)
	
	# Notify current level
	var current_level_node = level_manager.get_current_level()
	if current_level_node and current_level_node.has_method("on_enemy_defeated"):
		current_level_node.on_enemy_defeated()

func _on_level_up():
	ui.show_level_up_message(dragon.level)
	ui.update_upgrade_points(dragon.upgrade_points)

func _on_wind_changed(direction: Vector2, strength: float):
	dragon.wind_force = direction * strength
	ui.update_wind_indicator(direction, strength)

func _on_dragon_died():
	# Game over - restart current level
	await get_tree().create_timer(2.0).timeout
	level_manager.restart_level()

func _on_upgrade_speed():
	if dragon.upgrade_points > 0:
		dragon.upgrade_speed()
		ui.update_upgrade_points(dragon.upgrade_points)

func _on_upgrade_fire():
	if dragon.upgrade_points > 0:
		dragon.upgrade_fire()
		ui.update_upgrade_points(dragon.upgrade_points)

func _on_upgrade_stamina():
	if dragon.upgrade_points > 0:
		dragon.upgrade_stamina()
		ui.update_upgrade_points(dragon.upgrade_points)

func _on_upgrade_health():
	if dragon.upgrade_points > 0:
		dragon.upgrade_health()
		ui.update_upgrade_points(dragon.upgrade_points)