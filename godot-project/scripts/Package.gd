extends Area2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var glow: Sprite2D = $Glow
@onready var pickup_area: Area2D = $PickupArea

var is_picked_up: bool = false
var target_island: Node2D

signal collected

func _ready():
	pickup_area.body_entered.connect(_on_dragon_entered)
	# Animate glow
	var tween = create_tween()
	tween.set_looped()
	tween.tween_property(glow, "modulate:a", 0.3, 1.0)
	tween.tween_property(glow, "modulate:a", 0.8, 1.0)

func _on_dragon_entered(body):
	if body is Dragon and not is_picked_up:
		is_picked_up = true
		collected.emit()
		# Visual feedback
		sprite.modulate = Color.GREEN
		await get_tree().create_timer(0.5).timeout
		queue_free()

func set_target_island(island: Node2D):
	target_island = island