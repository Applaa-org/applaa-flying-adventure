extends Area2D

var damage: int = 25
var speed: float = 400.0
var direction: Vector2 = Vector2.RIGHT

@onready var sprite: Sprite2D = $Sprite2D
@onready var particles: CPUParticles2D = $FireParticles

func _ready():
	body_entered.connect(_on_body_entered)
	
	# Auto-destroy after lifetime
	var timer = get_tree().create_timer(2.0)
	timer.timeout.connect(queue_free)

func _physics_process(delta):
	position += direction * speed * delta

func _on_body_entered(body):
	if body is SkyBeast:
		body.take_damage(damage)
		queue_free()
	elif body is StaticBody2D:
		queue_free()

func set_direction(new_direction: Vector2):
	direction = new_direction.normalized()
	rotation = direction.angle()