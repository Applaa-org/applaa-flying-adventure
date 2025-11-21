extends GameLevel

func _ready():
	super._ready()
	level_number = 1
	level_name = "Sky Islands"
	packages_required = 3
	enemy_count = 2
	wind_strength_multiplier = 0.8
	background_color = Color(0.5, 0.7, 1.0)
	
	setup_level()

func setup_level():
	# Create islands for level 1
	var island_positions = [
		Vector2(300, 400),
		Vector2(600, 300),
		Vector2(900, 450)
	]
	
	for i in range(island_positions.size()):
		var island = preload("res://scenes/FloatingIsland.tscn").instantiate()
		island.position = island_positions[i]
		add_child(island)
	
	# Create enemies for level 1
	var enemy_positions = [
		Vector2(400, 200),
		Vector2(700, 250)
	]
	
	for i in range(enemy_positions.size()):
		var enemy = preload("res://scenes/SkyBeast.tscn").instantiate()
		enemy.position = enemy_positions[i]
		enemy.beast_type = SkyBeast.BeastType.SERPENT if i == 0 else SkyBeast.BeastType.GRYPHON
		enemy.behavior = SkyBeast.Behavior.PATROL if i == 0 else SkyBeast.Behavior.CHASE
		add_child(enemy)