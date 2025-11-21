extends Node2D
class_name GameLevel

@export var level_number: int = 1
@export var level_name: String = "Level 1"
@export var packages_required: int = 3
@export var enemy_count: int = 3
@export var wind_strength_multiplier: float = 1.0
@export var background_color: Color = Color.SKY_BLUE

var packages_collected: int = 0
var enemies_defeated: int = 0

signal package_collected
signal enemy_defeated
signal level_complete

func _ready():
	setup_level()

func setup_level():
	# Override in individual level scenes
	pass

func collect_package():
	packages_collected += 1
	package_collected.emit()
	check_level_completion()

func defeat_enemy():
	enemies_defeated += 1
	enemy_defeated.emit()

func check_level_completion():
	if packages_collected >= packages_required:
		level_complete.emit()