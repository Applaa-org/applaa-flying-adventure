extends Node2D
class_name Level

@export var level_name: String = "Unknown Level"
@export var packages_required: int = 3
@export var enemy_count: int = 3
@export var wind_strength_multiplier: float = 1.0

var packages_delivered: int = 0
var enemies_defeated: int = 0

signal level_complete
signal package_delivered
signal enemy_defeated

func _ready():
	setup_level()

func setup_level():
	# Override in child classes
	pass

func get_level_name() -> String:
	return level_name

func on_package_delivered():
	packages_delivered += 1
	package_delivered.emit()
	check_completion()

func on_enemy_defeated():
	enemies_defeated += 1
	enemy_defeated.emit()
	check_completion()

func check_completion():
	if packages_delivered >= packages_required:
		level_complete.emit()