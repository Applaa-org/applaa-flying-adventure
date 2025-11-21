extends GameLevel

func _ready():
	super._ready()
	level_number = 2
	level_name = "Storm Peaks"
	packages_required = 4
	enemy_count = 3
	wind_strength_multiplier = 1.2
	background_color = Color(0.3, 0.5, 0.8)
	
	setup_level()

func setup_level():
	# Create islands for level 2
	var island_positions = [
		Vector2(250, 350),
		Vector2(500, 250),
		Vector2(750, 400),
		Vector2(1000, 300)
	]
	
	for i in range(island_positions.size()):
		var island = preload("res://scenes/FloatingIsland.tscn").instantiate()
		island.position = island_positions[i]
		add_child(island)
	
	# Create enemies for level 2
	var enemy_positions = [
		Vector2(350, 150),
		Vector2(600, 200),
		Vector2(850, 250)
	]
	
	for i in range(enemy_positions.size()):
		var enemy = preload("res://scenes/SkyBeast.tscn").instantiate()
		enemy.position = enemy_positions[i]
		enemy.beast_type = SkyBeast.BeastType.GRYPHON if i == 0 else SkyBeast.BeastType.SHARK
		enemy.behavior = SkyBeast.Behavior.CHASE if i == 0 else SkyBeast.Behavior.TERRITORIAL
		add_child(enemy)