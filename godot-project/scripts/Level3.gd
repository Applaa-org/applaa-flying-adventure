extends GameLevel

func _ready():
	super._ready()
	level_number = 3
	level_name = "Dragon's Lair"
	packages_required = 5
	enemy_count = 4
	wind_strength_multiplier = 1.5
	background_color = Color(0.2, 0.3, 0.6)
	
	setup_level()

func setup_level():
	# Create islands for level 3
	var island_positions = [
		Vector2(200, 400),
		Vector2(400, 300),
		Vector2(600, 450),
		Vector2(800, 350),
		Vector2(1000, 400)
	]
	
	for i in range(island_positions.size()):
		var island = preload("res://scenes/FloatingIsland.tscn").instantiate()
		island.position = island_positions[i]
		add_child(island)
	
	# Create enemies for level 3 (boss level)
	var enemy_positions = [
		Vector2(300, 200),
		Vector2(500, 150),
		Vector2(700, 200),
		Vector2(900, 250)
	]
	
	for i in range(enemy_positions.size()):
		var enemy = preload("res://scenes/SkyBeast.tscn").instantiate()
		enemy.position = enemy_positions[i]
		enemy.beast_type = SkyBeast.BeastType.SHARK
		enemy.behavior = SkyBeast.Behavior.TERRITORIAL
		enemy.health = 150 if i < 3 else 300  # Boss enemy
		enemy.max_health = enemy.health
		add_child(enemy)