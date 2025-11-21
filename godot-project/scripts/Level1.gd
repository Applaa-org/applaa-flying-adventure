extends Level

func _ready():
	super._ready()
	level_name = "Sky Meadows"
	packages_required = 2
	enemy_count = 2
	wind_strength_multiplier = 0.5

func setup_level():
	# Create gentle floating islands
	create_island(Vector2(300, 400), Vector2(200, 40), true)
	create_island(Vector2(600, 350), Vector2(200, 40), true)
	create_island(Vector2(900, 450), Vector2(200, 40), false)
	
	# Create weak enemies
	create_enemy(Vector2(400, 200), "serpent", 30)
	create_enemy(Vector2(700, 250), "serpent", 30)

func create_island(pos: Vector2, size: Vector2, has_package: bool):
	var island = preload("res://scenes/FloatingIsland.tscn").instantiate()
	island.position = pos
	island.has_package = has_package
	add_child(island)

func create_enemy(pos: Vector2, type: String, health: int):
	var enemy = preload("res://scenes/SkyBeast.tscn").instantiate()
	enemy.position = pos
	enemy.health = health
	enemy.max_health = health
	add_child(enemy)