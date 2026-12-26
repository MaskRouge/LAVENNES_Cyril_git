extends Node2D

# Références vers les nœuds de l'interface (HUD)
# Texte du score
@onready var score_label: Label = $HUD/ScorePanel/ScoreLabel
# Rectangle pour le fondu
@onready var fade: ColorRect = $HUD/Fade

# Arriver à ce niveau termine le jeu
const END_LEVEL: int = 4
const END_MESSAGE: String = "FIN !\nMerci d'avoir joué\nSCORE: %s"

# Numéro du niveau actuel
var level: int = 1
# Score actuel
var score: int = 0
# Score au début du niveau (point de sauvegarde)
var level_start_score: int = 0
# Évite de lancer deux chargements en même temps
var is_loading: bool = false
# Nœud racine du niveau chargé
var current_level_root: Node = null


# Appelée quand le nœud entre dans l'arbre de la scène
func _ready() -> void:
	# On démarre avec l'écran noir
	fade.modulate.a = 1.0
	current_level_root = get_node("LevelRoot")
	await _load_level(level, true, false)


# Charge un niveau
# first_load : true au lancement du jeu (pas de fondu vers le noir)
# player_died : true si on recharge le niveau après une mort
func _load_level(level_number: int, first_load: bool, player_died: bool) -> void:
	is_loading = true

	# Fondu vers le noir
	if not first_load:
		await _fade(1.0)

	if player_died:
		# Mort : on revient au score qu'on avait en commençant ce niveau.
		# Au niveau 1 c'est 0, au niveau 2 c'est le score du niveau 1, etc.
		score = level_start_score
	else:
		# Nouveau niveau : on enregistre le score actuel
		level_start_score = score
	_update_score_label()

	# Suppression de l'ancien niveau
	if current_level_root:
		current_level_root.queue_free()

	# Chargement et ajout du nouveau niveau
	var level_path = "res://LAVENNES_Cyril_git/scenes/Level/level%s.tscn" % level_number
	current_level_root = load(level_path).instantiate()
	add_child(current_level_root)
	current_level_root.name = "LevelRoot"
	_setup_level(current_level_root)

	# Le niveau est prêt : les signaux peuvent de nouveau être traités
	is_loading = false

	# Fondu pour faire apparaître le niveau
	await _fade(0.0)


# Connecte les signaux des éléments du niveau
func _setup_level(level_root: Node) -> void:
	# Sortie du niveau
	var exit = level_root.get_node_or_null("Exit")
	if exit:
		exit.body_entered.connect(_on_exit_body_entered)

	# Pommes à ramasser
	var apples = level_root.get_node_or_null("Apples")
	if apples:
		for apple in apples.get_children():
			apple.collected.connect(increase_score)

	# Ennemis
	var enemies = level_root.get_node_or_null("Enemies")
	if enemies:
		for enemy in enemies.get_children():
			enemy.player_died.connect(_on_player_died)


# Le joueur atteint la sortie : on passe au niveau suivant
func _on_exit_body_entered(body: Node2D) -> void:
	if body.name == "Player" and not is_loading:
		level += 1
		# Bloque le joueur pendant la transition
		body.can_move = false
		if level >= END_LEVEL:
			await _show_end()
		else:
			await _load_level(level, false, false)


# Fin du jeu : l'écran reste noir et le message s'affiche
func _show_end() -> void:
	# Reste à true : plus aucune mort ni sortie n'est traitée
	is_loading = true
	# Fondu vers le noir, sans fondu de retour
	await _fade(1.0)
	current_level_root.queue_free()

	# Le Label est ajouté après le Fade, il s'affiche donc par-dessus
	var end_label := Label.new()
	end_label.text = END_MESSAGE % score
	end_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	end_label.add_theme_font_size_override("font_size", 48)
	$HUD.add_child(end_label)
	# Plein écran
	end_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


# Le joueur meurt : on recharge le niveau actuel
func _on_player_died(body) -> void:
	if is_loading:
		return
	is_loading = true
	body.die()
	await _load_level(level, false, true)


# Une pomme est ramassée : +1 point
func increase_score() -> void:
	score += 1
	_update_score_label()


# Met à jour le texte du score à l'écran
func _update_score_label() -> void:
	score_label.text = "SCORE: %s" % score


# Fondu : 1.0 = écran noir, 0.0 = transparent
func _fade(to_alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(fade, "modulate:a", to_alpha, 1.5)
	await tween.finished
