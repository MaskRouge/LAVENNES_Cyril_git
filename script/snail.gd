class_name Snail
extends Area2D

enum Direction { GAUCHE = -1, DROITE = 1 }

@export var speed: float = 100.0
@export var direction: Direction = Direction.GAUCHE
# Références vers les nœuds enfants de l'ennemi
# Animation
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
# Détecte un obstacle à droite
@onready var ray_cast_right: RayCast2D = $RayCastRight
# Détecte un obstacle à gauche
@onready var ray_cast_left: RayCast2D = $RayCastLeft

# Signal émis quand l'ennemi touche le joueur (envoie le joueur en paramètre)
signal player_died

# Oriente le sprite selon la direction de départ
func _ready() -> void:
	animated_sprite_2d.flip_h = direction == Direction.DROITE
	
# Appelée à chaque image
func _process(delta: float) -> void:
	# Demi-tour si un obstacle se trouve dans le sens du déplacement
	if direction > 0 and ray_cast_right.is_colliding():
		turn_around()
	elif direction < 0 and ray_cast_left.is_colliding():
		turn_around()

	# Déplacement horizontal (delta rend la vitesse indépendante des FPS)
	position.x += direction * speed * delta

# Inverse la direction et retourne le sprite
func turn_around() -> void:
	direction = Direction.DROITE if direction == Direction.GAUCHE else Direction.GAUCHE
	animated_sprite_2d.flip_h = !animated_sprite_2d.flip_h


# Appelée quand un corps entre dans la zone de l'ennemi
func _on_body_entered(body: Node2D) -> void:
	# Seul un joueur encore vivant peut être tué
	if body.name == "Player" and body.alive:
		emit_signal("player_died", body)
