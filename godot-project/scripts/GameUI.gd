extends CanvasLayer

@onready var score_label: Label = $HUD/ScoreLabel
@onready var level_label: Label = $HUD/LevelLabel
@onready var level_name_label: Label = $HUD/LevelNameLabel
@onready var stamina_bar: ProgressBar = $HUD/StaminaBar
@onready var health_bar: ProgressBar = $HUD/HealthBar
@onready var wind_indicator: Control = $HUD/WindIndicator
@onready var upgrade_panel: Control = $HUD/UpgradePanel
@onready var upgrade_points_label: Label = $HUD/UpgradePanel/UpgradePointsLabel

@onready var wind_arrow: Sprite2D = $HUD/WindIndicator/WindArrow
@onready var wind_strength_label: Label = $HUD/WindIndicator/WindStrengthLabel

@onready var speed_button: Button = $HUD/UpgradePanel/SpeedButton
@onready var fire_button: Button = $HUD/UpgradePanel/FireButton
@onready var stamina_button: Button = $HUD/UpgradePanel/StaminaButton
@onready var health_button: Button = $HUD/UpgradePanel/HealthButton

@onready var level_complete_panel: Control = $LevelCompletePanel
@onready var next_level_button: Button = $LevelCompletePanel/NextLevelButton
@onready var game_complete_panel: Control = $GameCompletePanel
@onready var restart_button: Button = $GameCompletePanel/RestartButton

var dragon: Dragon
var level_manager: LevelManager

func _ready():
	# Connect upgrade buttons
	speed_button.pressed.connect(_on_speed_upgrade)
	fire_button.pressed.connect(_on_fire_upgrade)
	stamina_button.pressed.connect(_on_stamina_upgrade)
	health_button.pressed.connect(_on_health_upgrade)
	next_level_button.pressed.connect(_on_next_level)
	restart_button.pressed.connect(_on_restart_game)

func setup_dragon(dragon_ref: Dragon):
	dragon = dragon_ref
	dragon.health_changed.connect(_on_health_changed)

func setup_level_manager(manager: LevelManager):
	level_manager = manager
	level_manager.level_loaded.connect(_on_level_loaded)
	level_manager.level_completed.connect(_on_level_completed)
	level_manager.all_levels_completed.connect(_on_all_levels_completed)

func _process(delta):
	if dragon:
		# Update stamina bar
		stamina_bar.value = dragon.stamina / dragon.max_stamina * 100
		
		# Update health bar
		health_bar.value = dragon.health / dragon.max_health * 100

func update_score(score: int):
	score_label.text = "Score: " + str(score)

func update_level_info(level_num: int, level_name: String):
	level_label.text = "Level " + str(level_num)
	level_name_label.text = level_name

func update_upgrade_points(points: int):
	upgrade_points_label.text = "Upgrade Points: " + str(points)

func update_wind_indicator(direction: Vector2, strength: float):
	wind_arrow.rotation = direction.angle()
	wind_strength_label.text = "Wind: " + str(int(strength))
	
	# Color based on strength
	if strength < 40:
		wind_arrow.modulate = Color.GREEN
	elif strength < 70:
		wind_arrow.modulate = Color.YELLOW
	else:
		wind_arrow.modulate = Color.RED

func show_level_up_message(level: int):
	var message = $HUD/LevelUpMessage
	message.text = "LEVEL " + str(level) + "!"
	message.modulate = Color.GOLD
	message.visible = true
	var tween = create_tween()
	tween.tween_property(message, "modulate:a", 1.0, 0.5)
	tween.tween_property(message, "modulate:a", 0.0, 2.0)
	tween.tween_callback(func(): message.visible = false)

func _on_health_changed(new_health: float):
	# Flash health bar when damaged
	if new_health < dragon.max_health:
		health_bar.modulate = Color.RED
		await get_tree().create_timer(0.2).timeout
		health_bar.modulate = Color.WHITE

func _on_level_loaded(level_index: int):
	update_level_info(level_index + 1, level_manager.get_level_name())

func _on_level_completed(level_index: int):
	level_complete_panel.visible = true

func _on_all_levels_completed():
	game_complete_panel.visible = true

func _on_next_level():
	level_complete_panel.visible = false
	level_manager.next_level()

func _on_restart_game():
	game_complete_panel.visible = false
	level_manager.load_level(0)

func _on_speed_upgrade():
	if dragon and dragon.upgrade_points > 0:
		dragon.upgrade_speed()
		update_upgrade_points(dragon.upgrade_points)

func _on_fire_upgrade():
	if dragon and dragon.upgrade_points > 0:
		dragon.upgrade_fire()
		update_upgrade_points(dragon.upgrade_points)

func _on_stamina_upgrade():
	if dragon and dragon.upgrade_points > 0:
		dragon.upgrade_stamina()
		update_upgrade_points(dragon.upgrade_points)

func _on_health_upgrade():
	if dragon and dragon.upgrade_points > 0:
		dragon.upgrade_health()
		update_upgrade_points(dragon.upgrade_points)