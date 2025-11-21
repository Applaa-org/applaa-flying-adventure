extends Level

func _ready():
	super._ready()
	level_name = "Storm Territory"
	packages_required = 4
	enemy_count = 6
	wind_strength_multiplier = 2.0

func setup_level():
	# Create difficult floating islands
	create_island(Vector2(200, 250), Vector2(140, 40), true)
	create_island(Vector2(400, 400), Vector2(160, 40), true)
	create_island(Vector2(600, 150), Vector2(150, 40), true)
	create_island(Vector2(800, 350), Vector2(180, 40), true)
	create_island(Vector2(1000, 200), Vector2(140, 40), true)
	create_island(Vector2(1150, 450), Vector2(200, 40), false)
	
	# Create boss and strong enemies
	create_enemy(Vector2(300, 100), "shark", 100)
	create_enemy(Vector2(500, 250), "gryphon", 70)
	create_enemy(Vector2(700, 50), "serpent", 50)
	create_enemy(Vector2(900, 250), "gryphon", 80)
	create_enemy(Vector2(1100, 100), "serpent", 60)
	create_enemy(Vector2(600, 500), "shark", 120)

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