extends Area2D

# Références vers les nœuds enfants de la pomme
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D      # Animation
@onready var collected_sound: AudioStreamPlayer2D = $CollectedSound        # Son de ramassage
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D      # Zone de collision

# Signal émis quand la pomme est ramassée (le script du jeu ajoute alors 1 point)
signal collected


# Appelée quand un corps entre dans la zone de la pomme
func _on_body_entered(body: Node2D) -> void:
	# Lance l'animation de ramassage
	animated_sprite_2d.animation = "collected"
	# Joue le son
	collected_sound.play()
	collected.emit()
	# On ne peut pas modifier la collision pendant le traitement de la physique, donc on la désactive en différé
	call_deferred("_disable_collision")


# Désactive la collision pour ne pas ramasser la pomme deux fois
func _disable_collision() -> void:
	collision_shape_2d.disabled = true


# Appelée à chaque fois que l'animation recommence une boucle
func _on_animated_sprite_2d_animation_looped() -> void:
	# Quand l'animation de ramassage a été jouée une fois, on supprime la pomme
	if animated_sprite_2d.animation == "collected":
		queue_free()
