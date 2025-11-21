extends CharacterBody2D
class_name Dragon

@export var speed: float = 200.0
@export var fire_damage: int = 25
@export var stamina: float = 100.0
@export var max_stamina: float = 100.0
@export var health: float = 100.0
@export var max_health: float = 100.0

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var wind_force: Vector2 = Vector2.ZERO
var packages_delivered: int = 0
var experience: int = 0
var level: int = 1
var current_level_index: int = 0

# Upgrades
var speed_level: int = 1
var fire_level: int = 1
var stamina_level: int = 1
var health_level: int = 1

# Visual components
@onready var body_sprite: Sprite2D = $DragonBody
@onready var wing_left: Sprite2D = $WingLeft
@onready var wing_right: Sprite2D = $WingRight
@onready var head: Sprite2D = $Head
@onready var tail: Sprite2D = $Tail
@onready var fire_cooldown: Timer = $FireCooldown
@onready var stamina_regen: Timer = $StaminaRegen
@onready var wing_animation: AnimationPlayer = $WingAnimation

signal package_delivered
signal enemy_defeated
signal level_up
signal health_changed
signal died

func _ready():
	fire_cooldown.wait_time = 0.5 - (fire_level * 0.1)
	stamina_regen.wait_time = 1.0
	setup_dragon_appearance()

func setup_dragon_appearance():
	# Create dragon-like appearance with multiple sprites
	body_sprite.modulate = Color(0.2, 0.4, 0.8)  # Blue dragon body
	wing_left.modulate = Color(0.3, 0.5, 0.9, 0.8)  # Semi-transparent wings
	wing_right.modulate = Color(0.3, 0.5, 0.9, 0.8)
	head.modulate = Color(0.15, 0.35, 0.75)  # Darker head
	tail.modulate = Color(0.25, 0.45, 0.85)  # Tail color
	
	# Start wing animation
	wing_animation.play("fly")

func _physics_process(delta):
	# Apply gravity
	if not is_on_floor():
		velocity.y += gravity * delta * 0.3  # Reduced gravity for flying
	
	# Apply wind force
	velocity += wind_force * delta
	
	# Handle flying movement
	var direction = Vector2.ZERO
	if Input.is_action_pressed("ui_right"):
		direction.x += 1
		body_sprite.flip_h = false
		wing_left.position.x = -20
		wing_right.position.x = 20
	elif Input.is_action_pressed("ui_left"):
		direction.x -= 1
		body_sprite.flip_h = true
		wing_left.position.x = 20
		wing_right.position.x = -20
		
	if Input.is_action_pressed("ui_up") and stamina > 10:
		direction.y -= 1
		stamina -= 15 * delta
		rotation = deg_to_rad(-15)
	elif Input.is_action_pressed("ui_down"):
		direction.y += 1
		rotation = deg_to_rad(15)
	else:
		rotation = lerp_angle(rotation, 0, delta * 5)
	
	# Apply movement with upgrades
	var current_speed = speed * (1 + speed_level * 0.2)
	if direction:
		velocity.x = direction.x * current_speed
		velocity.y = direction.y * current_speed * 0.8
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed * delta)
		velocity.y = move_toward(velocity.y, 0, current_speed * delta)
	
	move_and_slide()
	
	# Regenerate stamina
	if stamina < max_stamina and not Input.is_action_pressed("ui_up"):
		stamina += 10 * delta
		stamina = min(stamina, max_stamina)

func shoot_fire():
	if fire_cooldown.time_left == 0:
		var fireball = preload("res://scenes/Fireball.tscn").instantiate()
		fireball.damage = fire_damage * fire_level
		fireball.position = global_position + Vector2(30, 0)
		if body_sprite.flip_h:
			fireball.position = global_position + Vector2(-30, 0)
			fireball.set_direction(Vector2.LEFT)
		get_parent().add_child(fireball)
		fire_cooldown.start()

func take_damage(damage_amount: int):
	health -= damage_amount
	health = max(0, health)
	health_changed.emit()
	
	if health <= 0:
		died.emit()

func heal(amount: int):
	health += amount
	health = min(health, max_health)
	health_changed.emit()

func deliver_package():
	packages_delivered += 1
	experience += 50
	package_delivered.emit()
	check_level_up()

func defeat_enemy():
	experience += 100
	enemy_defeated.emit()
	check_level_up()

func check_level_up():
	var exp_needed = level * 200
	if experience >= exp_needed:
		level += 1
		experience -= exp_needed
		level_up.emit()
		# Apply upgrade points
		speed_level += 1
		fire_level += 1
		stamina_level += 1
		health_level += 1
		max_stamina += 20
		max_health += 25
		stamina = max_stamina
		health = max_health
		fire_cooldown.wait_time = max(0.2, 0.5 - (fire_level * 0.1))

func upgrade_speed():
	speed_level += 1
	speed = 200.0 * (1 + speed_level * 0.2)

func upgrade_fire():
	fire_level += 1
	fire_damage = 25 * fire_level
	fire_cooldown.wait_time = max(0.2, 0.5 - (fire_level * 0.1))

func upgrade_stamina():
	stamina_level += 1
	max_stamina = 100.0 + (stamina_level * 20)
	stamina = max_stamina

func upgrade_health():
	health_level += 1
	max_health = 100.0 + (health_level * 25)
	health = max_health

func get_health() -> float:
	return health

func get_max_health() -> float:
	return max_health