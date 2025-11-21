extends CharacterBody2D
class_name SkyBeast

enum BeastType { SERPENT, GRYPHON, SHARK }
enum Behavior { PATROL, CHASE, TERRITORIAL }

@export var beast_type: BeastType = BeastType.SERPENT
@export var behavior: Behavior = Behavior.PATROL
@export var health: int = 50
@export var max_health: int = 50
@export var speed: float = 100.0
@export var damage: int = 15

var player: Dragon
var patrol_start: Vector2
var patrol_distance: float = 150.0
var direction: int = 1
var is_aggroed: bool = false

@onready var sprite: Sprite2D = $Sprite2D
@onready var health_bar: ProgressBar = $HealthBar
@onready var detection_area: Area2D = $DetectionArea

signal defeated

func _ready():
	patrol_start = global_position
	setup_beast_type()
	
	# Connect detection
	detection_area.body_entered.connect(_on_player_detected)
	detection_area.body_exited.connect(_on_player_lost)

func setup_beast_type():
	match beast_type:
		BeastType.SERPENT:
			sprite.modulate = Color.CYAN
			health = 50
			speed = 80
			damage = 15
		BeastType.GRYPHON:
			sprite.modulate = Color.ORANGE
			health = 80
			speed = 120
			damage = 20
		BeastType.SHARK:
			sprite.modulate = Color.RED
			health = 200
			speed = 60
			damage = 30
	
	max_health = health
	health_bar.max_value = max_health
	health_bar.value = health

func _physics_process(delta):
	if not player:
		return
	
	match behavior:
		Behavior.PATROL:
			patrol(delta)
		Behavior.CHASE:
			if is_aggroed:
				chase(delta)
			else:
				patrol(delta)
		Behavior.TERRITORIAL:
			if is_aggroed:
				territorial(delta)
			else:
				patrol(delta)
	
	move_and_slide()

func patrol(delta):
	velocity.x = speed * direction
	
	# Check patrol boundaries
	if abs(global_position.x - patrol_start.x) > patrol_distance:
		direction *= -1
		sprite.flip_h = direction < 0

func chase(delta):
	var direction_to_player = (player.global_position - global_position).normalized()
	velocity = direction_to_player * speed
	
	# Face player
	if direction_to_player.x > 0:
		sprite.flip_h = false
	else:
		sprite.flip_h = true

func territorial(delta):
	# Aggressive behavior when player is in territory
	var direction_to_player = (player.global_position - global_position).normalized()
	velocity = direction_to_player * speed * 1.2
	
	# Face player
	if direction_to_player.x > 0:
		sprite.flip_h = false
	else:
		sprite.flip_h = true

func take_damage(damage_amount: int):
	health -= damage_amount
	health_bar.value = health
	
	if health <= 0:
		defeated.emit()
		queue_free()

func _on_player_detected(body):
	if body is Dragon:
		player = body
		is_aggroed = true

func _on_player_lost(body):
	if body is Dragon:
		is_aggroed = false