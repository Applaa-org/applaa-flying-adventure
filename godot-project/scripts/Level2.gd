extends Level

func _ready():
	super._ready()
	level_name = "Windy Peaks"
	packages_required = 3
	enemy_count = 4
	wind_strength_multiplier = 1.5

func setup_level():
	# Create challenging floating islands
	create_island(Vector2(250, 300), Vector2(150, 40), true)
	create_island(Vector2(500, 200), Vector2(180, 40), true)
	create_island(Vector2(750, 350), Vector2(200, 40), true)
	create_island(Vector2(1000, 250), Vector2(160, 40), false)
	
	# Create stronger enemies
	create_enemy(Vector2(350, 150), "gryphon", 50)
	create_enemy(Vector2(600, 100), "serpent", 40)
	create_enemy(Vector2(850, 200), "gryphon", 60)
	create_enemy(Vector2(1100, 150), "serpent", 45)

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