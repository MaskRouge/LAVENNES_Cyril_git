extends CharacterBody2D

# Références vers les nœuds enfants du joueur
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D  # Animations
@onready var jump_sound: AudioStreamPlayer2D = $JumpSound              # Son du saut
@onready var death_sound: AudioStreamPlayer2D = $DeathSound            # Son de la mort

# Vitesse horizontale
const SPEED = 300
# Force du saut
const JUMP_VELOCITY = -850
# false quand le joueur est mort
var alive = true
# false pendant le changement de niveau
var can_move = true


# Appelée à chaque image de physique
func _physics_process(delta: float) -> void:
	# Un joueur mort ne bouge plus
	if !alive:
		return

	# Animation de course ou d'attente selon la vitesse horizontale
	if velocity.x > 1 or velocity.x < -1:
		animated_sprite_2d.animation = "running"
	else:
		animated_sprite_2d.animation = "idle"

	# En l'air : on applique la gravité et l'animation de saut
	if not is_on_floor():
		velocity += get_gravity() * delta
		animated_sprite_2d.animation = "jumping"

	if can_move:
		# Saut, uniquement si le joueur touche le sol
		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = JUMP_VELOCITY
			jump_sound.play()

		# Direction : -1 (gauche), 0 (aucune) ou 1 (droite), valeurs intermédiaires au joystick
		var direction := Input.get_axis("left", "right")
		if direction:
			velocity.x = direction * SPEED
		else:
			# Aucune touche : on arrête le joueur
			velocity.x = move_toward(velocity.x, 0, SPEED)

		# Déplace le personnage en gérant les collisions
		move_and_slide()

		# Retourne le sprite selon la direction
		if direction == 1.0:
			animated_sprite_2d.flip_h = false
		elif direction == -1.0:
			animated_sprite_2d.flip_h = true


# Appelée par le script du jeu quand le joueur touche un ennemi
func die() -> void:
	death_sound.play()
	animated_sprite_2d.animation = "dying"
	alive = false
