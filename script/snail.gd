extends Area2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var ray_cast_right: RayCast2D = $RayCastRight
@onready var ray_cast_left: RayCast2D = $RayCastLeft

signal player_died

const SPEED = 100.0
var direction = -1.0


func _process(delta: float) -> void:
	if direction > 0 and ray_cast_right.is_colliding():
		turn_around()
	elif direction < 0 and ray_cast_left.is_colliding():
		turn_around()

	position.x += direction * SPEED * delta


func turn_around() -> void:
	direction *= -1.0
	animated_sprite_2d.flip_h = !animated_sprite_2d.flip_h


func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player" and body.alive:
		emit_signal("player_died", body)
