extends CanvasLayer

@onready var score_label: Label = $HUD/ScoreLabel
@onready var level_label: Label = $HUD/LevelLabel
@onready var health_bar: ProgressBar = $HUD/HealthBar
@onready var stamina_bar: ProgressBar = $HUD/StaminaBar
@onready var wind_indicator: Control = $HUD/WindIndicator
@onready var upgrade_panel: Control = $HUD/UpgradePanel
@onready var upgrade_points_label: Label = $HUD/UpgradePointsLabel
@onready var level_progress: ProgressBar = $HUD/LevelProgress

@onready var wind_arrow: Sprite2D = $HUD/WindIndicator/WindArrow
@onready var wind_strength_label: Label = $HUD/WindIndicator/WindStrengthLabel

@onready var speed_button: Button = $HUD/UpgradePanel/SpeedButton
@onready var fire_button: Button = $HUD/UpgradePanel/FireButton
@onready var stamina_button: Button = $HUD/UpgradePanel/StaminaButton
@onready var health_button: Button = $HUD/UpgradePanel/HealthButton

@onready var level_complete_panel: Control = $LevelCompletePanel
@onready var next_level_button: Button = $LevelCompletePanel/NextLevelButton
@onready var restart_level_button: Button = $LevelCompletePanel/RestartLevelButton

var dragon: Dragon
var level_manager: LevelManager

func _ready():
	# Connect upgrade buttons
	speed_button.pressed.connect(_on_speed_upgrade)
	fire_button.pressed.connect(_on_fire_upgrade)
	stamina_button.pressed.connect(_on_stamina_upgrade)
	health_button.pressed.connect(_on_health_upgrade)
	
	# Connect level buttons
	next_level_button.pressed.connect(_on_next_level)
	restart_level_button.pressed.connect(_on_restart_level)
	
	# Style buttons with gradients
	style_buttons()

func style_buttons():
	var buttons = [speed_button, fire_button, stamina_button, health_button, next_level_button, restart_level_button]
	for button in buttons:
		button.add_theme_color_override("font_color", Color.WHITE)
		button.add_theme_color_override("font_hover_color", Color.GOLD)

func setup_dragon(dragon_ref: Dragon):
	dragon = dragon_ref

func setup_level_manager(manager: LevelManager):
	level_manager = manager

func _process(delta):
	if dragon:
		# Update health bar
		var health_percent = dragon.get_health() / dragon.get_max_health()
		health_bar.value = health_percent * 100
		
		# Update stamina bar
		var stamina_percent = dragon.stamina / dragon.max_stamina
		stamina_bar.value = stamina_percent * 100
		
		# Update level progress
		var exp_percent = (dragon.experience % (dragon.level * 200)) / (dragon.level * 200.0)
		level_progress.value = exp_percent * 100

func update_score(score: int):
	score_label.text = "Score: " + str(score)

func update_level(level: int):
	level_label.text = "Level " + str(level)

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

func show_level_complete():
	level_complete_panel.visible = true
	# Animate panel appearance
	var tween = create_tween()
	tween.tween_property(level_complete_panel, "modulate:a", 1.0, 0.5)

func hide_level_complete():
	level_complete_panel.visible = false

func _on_speed_upgrade():
	get_parent()._on_upgrade_speed()

func _on_fire_upgrade():
	get_parent()._on_upgrade_fire()

func _on_stamina_upgrade():
	get_parent()._on_upgrade_stamina()

func _on_health_upgrade():
	get_parent()._on_upgrade_health()

func _on_next_level():
	if level_manager:
		level_manager.next_level()
	hide_level_complete()

func _on_restart_level():
	if level_manager:
		level_manager.restart_level()
	hide_level_complete()