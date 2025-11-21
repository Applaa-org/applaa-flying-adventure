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

# Visual effects
var wing_flap_timer: float = 0.0
var fire_breath_particles: bool = false

@onready var body_sprite: Sprite2D = $DragonBody
@onready var left_wing: Sprite2D = $LeftWing
@onready var right_wing: Sprite2D = $RightWing
@onready var head: Sprite2D = $Head
@onready var fire_particles: CPUParticles2D = $FireParticles
@onready var fire_cooldown: Timer = $FireCooldown
@onready var stamina_regen: Timer = $StaminaRegen
@onready var health_regen: Timer = $HealthRegen

signal package_delivered
signal enemy_defeated
signal level_up
signal health_changed(new_health: float)
signal died

func _ready():
	fire_cooldown.wait_time = 0.5 - (fire_level * 0.1)
	stamina_regen.wait_time = 1.0
	health_regen.wait_time = 2.0
	health_regen.start()

func _physics_process(delta):
	# Apply gravity
	if not is_on_floor():
		velocity.y += gravity * delta * 0.3  # Reduced gravity for flying
	
	# Apply wind force
	velocity += wind_force * delta
	
	# Handle flying movement
	var direction = Vector2.ZERO
	var is_moving = false
	
	if Input.is_action_pressed("ui_right"):
		direction.x += 1
		is_moving = true
	if Input.is_action_pressed("ui_left"):
		direction.x -= 1
		is_moving = true
	if Input.is_action_pressed("ui_up") and stamina > 10:
		direction.y -= 1
		stamina -= 15 * delta
		is_moving = true
	elif Input.is_action_pressed("ui_down"):
		direction.y += 1
		is_moving = true
	
	# Apply movement with upgrades
	var current_speed = speed * (1 + speed_level * 0.2)
	if direction:
		velocity.x = direction.x * current_speed
		velocity.y = direction.y * current_speed * 0.8
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed * delta)
		velocity.y = move_toward(velocity.y, 0, current_speed * delta)
	
	# Animate wings based on movement
	animate_wings(delta, is_moving)
	
	# Rotate dragon based on movement
	if direction.x > 0:
		head.rotation = lerp_angle(head.rotation, deg_to_rad(15), delta * 5)
	elif direction.x < 0:
		head.rotation = lerp_angle(head.rotation, deg_to_rad(-15), delta * 5)
	else:
		head.rotation = lerp_angle(head.rotation, 0, delta * 5)
	
	move_and_slide()
	
	# Regenerate stamina
	if stamina < max_stamina and not Input.is_action_pressed("ui_up"):
		stamina += 10 * delta
		stamina = min(stamina, max_stamina)

func animate_wings(delta: float, is_moving: bool):
	wing_flap_timer += delta * (is_moving ? 8.0 : 3.0)
	var flap_angle = sin(wing_flap_timer) * 0.3
	
	left_wing.rotation = flap_angle
	right_wing.rotation = -flap_angle
	
	# Scale wings for flapping effect
	var wing_scale = 1.0 + sin(wing_flap_timer * 2) * 0.1
	left_wing.scale.y = wing_scale
	right_wing.scale.y = wing_scale

func shoot_fire():
	if fire_cooldown.time_left == 0 and stamina > 5:
		var fireball = preload("res://scenes/Fireball.tscn").instantiate()
		fireball.damage = fire_damage * fire_level
		fireball.position = global_position + Vector2(40, 0)
		get_parent().add_child(fireball)
		
		# Visual effects
		fire_particles.emitting = true
		await get_tree().create_timer(0.3).timeout
		fire_particles.emitting = false
		
		stamina -= 5
		fire_cooldown.start()

func take_damage(damage_amount: int):
	health -= damage_amount
	health = max(0, health)
	health_changed.emit(health)
	
	# Flash red effect
	body_sprite.modulate = Color.RED
	await get_tree().create_timer(0.1).timeout
	body_sprite.modulate = Color.WHITE
	
	if health <= 0:
		died.emit()

func heal(amount: int):
	health += amount
	health = min(health, max_health)
	health_changed.emit(health)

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
		upgrade_points += 3

var upgrade_points: int = 0

func upgrade_speed():
	if upgrade_points > 0:
		upgrade_points -= 1
		speed_level += 1
		speed = 200.0 * (1 + speed_level * 0.2)

func upgrade_fire():
	if upgrade_points > 0:
		upgrade_points -= 1
		fire_level += 1
		fire_damage = 25 * fire_level
		fire_cooldown.wait_time = max(0.2, 0.5 - (fire_level * 0.1))

func upgrade_stamina():
	if upgrade_points > 0:
		upgrade_points -= 1
		stamina_level += 1
		max_stamina = 100.0 + (stamina_level * 20)
		stamina = max_stamina

func upgrade_health():
	if upgrade_points > 0:
		upgrade_points -= 1
		health_level += 1
		max_health = 100.0 + (health_level * 25)
		health = max_health

func get_health() -> float:
	return health

func get_max_health() -> float:
	return max_health

func _on_health_regen_timeout():
	if health < max_health:
		health += 5
		health = min(health, max_health)
		health_changed.emit(health)