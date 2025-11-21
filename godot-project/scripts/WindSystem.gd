extends Node2D

var wind_direction: Vector2 = Vector2.RIGHT
var wind_strength: float = 50.0
var change_timer: float = 0.0
var change_interval: float = 5.0

@onready var particles: CPUParticles2D = $WindParticles
@onready var arrow: Sprite2D = $WindArrow

signal wind_changed(new_direction: Vector2, new_strength: float)

func _ready():
	randomize()
	change_wind()

func _process(delta):
	change_timer += delta
	if change_timer >= change_interval:
		change_wind()
		change_timer = 0

func change_wind():
	# Random wind direction
	var angle = randf() * TAU
	wind_direction = Vector2.from_angle(angle)
	
	# Random wind strength
	wind_strength = randf_range(20.0, 100.0)
	
	# Update particles
	particles.direction = wind_direction
	particles.initial_velocity_min = wind_strength * 0.5
	particles.initial_velocity_max = wind_strength * 1.5
	
	# Update arrow
	arrow.rotation = wind_direction.angle()
	arrow.scale.x = 0.5 + (wind_strength / 100.0) * 0.5
	
	wind_changed.emit(wind_direction, wind_strength)

func get_wind_force() -> Vector2:
	return wind_direction * wind_strength