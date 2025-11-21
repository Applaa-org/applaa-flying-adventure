extends StaticBody2D

@export var island_level: int = 1
@export var has_package: bool = true

@onready var sprite: Sprite2D = $Sprite2D
@onready var landing_zone: Area2D = $LandingZone
@onready var package_spawn: Marker2D = $PackageSpawn

var current_package: Package

func _ready():
	landing_zone.body_entered.connect(_on_dragon_landed)
	
	if has_package:
		spawn_package()

func spawn_package():
	var package_scene = preload("res://scenes/Package.tscn")
	current_package = package_scene.instantiate()
	current_package.position = package_spawn.global_position
	current_package.set_target_island(self)
	get_parent().add_child(current_package)
	current_package.collected.connect(_on_package_collected)

func _on_dragon_landed(body):
	if body is Dragon and current_package and current_package.is_picked_up:
		# Package delivered successfully
		body.deliver_package()
		has_package = false

func _on_package_collected():
	current_package = null