extends Node2D
class_name LevelManager

@export var levels: Array[PackedScene] = []
var current_level_index: int = 0
var current_level: Node2D

signal level_completed
signal level_changed(new_level: int)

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
	
	level_changed.emit(index)
	print("Loaded level: ", index + 1)

func next_level():
	if current_level_index < levels.size() - 1:
		load_level(current_level_index + 1)
		level_completed.emit()
	else:
		# Game completed
		print("Game completed!")
		get_tree().change_scene_to_file("res://scenes/VictoryScreen.tscn")

func restart_level():
	load_level(current_level_index)

func get_current_level() -> Node2D:
	return current_level