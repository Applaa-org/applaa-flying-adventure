extends CanvasLayer

@onready var score_label: Label = $ScoreLabel
@onready var stamina_bar: ProgressBar = $StaminaBar
@onready var health_bar: ProgressBar = $HealthBar
@onready var wind_indicator: Control = $WindIndicator
@onready var upgrade_panel: Control = $UpgradePanel
@onready var level_label: Label = $LevelLabel
@onready var upgrade_points_label: Label = $UpgradePointsLabel

@onready var wind_arrow: Sprite2D = $WindIndicator/WindArrow
@onready var wind_strength_label: Label = $WindIndicator/WindStrengthLabel

@onready var speed_button: Button = $UpgradePanel/SpeedButton
@onready var fire_button: Button = $UpgradePanel/FireButton
@onready var stamina_button: Button = $UpgradePanel/StaminaButton

var dragon: Dragon

func _ready():
	# Connect upgrade buttons
	speed_button.pressed.connect(_on_speed_upgrade)
	fire_button.pressed.connect(_on_fire_upgrade)
	stamina_button.pressed.connect(_on_stamina_upgrade)

func setup_dragon(dragon_ref: Dragon):
	dragon = dragon_ref

func _process(delta):
	if dragon:
		# Update stamina bar
		stamina_bar.value = dragon.stamina / dragon.max_stamina * 100
		
		# Update health bar (if dragon has health)
		if dragon.has_method("get_health"):
			health_bar.value = dragon.get_health() / dragon.get_max_health() * 100

func update_score(score: int):
	score_label.text = "Score: " + str(score)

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
	level_label.text = "Level " + str(level) + "!"
	level_label.modulate = Color.GOLD
	var tween = create_tween()
	tween.tween_property(level_label, "modulate:a", 1.0, 0.5)
	tween.tween_property(level_label, "modulate:a", 0.0, 2.0)

func _on_speed_upgrade():
	get_parent()._on_upgrade_speed()

func _on_fire_upgrade():
	get_parent()._on_upgrade_fire()

func _on_stamina_upgrade():
	get_parent()._on_upgrade_stamina()