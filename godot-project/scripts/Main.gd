extends Node2D

@onready var dragon: Dragon = $Dragon
@onready var wind_system: WindSystem = $WindSystem
@onready var ui: CanvasLayer = $UI
@onready var camera: Camera2D = $Camera2D

var current_level: int = 1
var game_score: int = 0
var upgrade_points: int = 0

func _ready():
	# Connect signals
	dragon.package_delivered.connect(_on_package_delivered)
	dragon.enemy_defeated.connect(_on_enemy_defeated)
	dragon.level_up.connect(_on_level_up)
	wind_system.wind_changed.connect(_on_wind_changed)
	
	# Setup camera
	camera.position = dragon.position

func _process(delta):
	# Follow dragon with camera
	camera.position = camera.position.lerp(dragon.position, delta * 5)

func _on_package_delivered():
	game_score += 100
	upgrade_points += 1
	ui.update_score(game_score)
	ui.update_upgrade_points(upgrade_points)

func _on_enemy_defeated():
	game_score += 50
	ui.update_score(game_score)

func _on_level_up():
	ui.show_level_up_message(dragon.level)

func _on_wind_changed(direction: Vector2, strength: float):
	dragon.wind_force = direction * strength
	ui.update_wind_indicator(direction, strength)

func _on_upgrade_speed():
	if upgrade_points > 0:
		upgrade_points -= 1
		dragon.upgrade_speed()
		ui.update_upgrade_points(upgrade_points)

func _on_upgrade_fire():
	if upgrade_points > 0:
		upgrade_points -= 1
		dragon.upgrade_fire()
		ui.update_upgrade_points(upgrade_points)

func _on_upgrade_stamina():
	if upgrade_points > 0:
		upgrade_points -= 1
		dragon.upgrade_stamina()
		ui.update_upgrade_points(upgrade_points)