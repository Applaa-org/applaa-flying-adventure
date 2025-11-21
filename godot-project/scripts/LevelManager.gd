extends Node2D
class_name LevelManager

@export var levels: Array[PackedScene] = []
var current_level_index: int = 0
var current_level: Node2D

signal level_completed(level_index: int)
signal all_levels_completed
signal level_loaded(level_index: int)

func _ready():
	load_level(0)

func load_level(index: int):
	if index < 0 or index >= levels.size():
		return
	
	# Clear current level
	if current_level:
		current_level.queue_free()
	
	# Load new level
	current_level = levels[index].instantiate()
	add_child(current_level)
	current_level_index = index
	
	level_loaded.emit(index)
	
	# Connect level signals
	if current_level.has_signal("level_complete"):
		current_level.level_complete.connect(_on_level_complete)

func next_level():
	if current_level_index < levels.size() - 1:
		load_level(current_level_index + 1)
	else:
		all_levels_completed.emit()

func restart_level():
	load_level(current_level_index)

func _on_level_complete():
	level_completed.emit(current_level_index)
	await get_tree().create_timer(2.0).timeout
	next_level()

func get_current_level() -> Node2D:
	return current_level

func get_level_name() -> String:
	if current_level and current_level.has_method("get_level_name"):
		return current_level.get_level_name()
	return "Level " + str(current_level_index + 1)