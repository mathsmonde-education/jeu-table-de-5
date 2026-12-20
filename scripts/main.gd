extends Node
## Point d'entree : menu principal course nocturne et lancement du jeu.

const LOGO := preload("res://assets/logo.png")

var menu: Control
var _sfx_pop: AudioStreamPlayer
var _logo_holder: Control
var _logo: TextureRect


func _ready() -> void:
	_sfx_pop = AudioStreamPlayer.new()
	_sfx_pop.stream = load("res://assets/sounds/pop.wav")
	_sfx_pop.volume_db = -12.0
	add_child(_sfx_pop)
	_show_menu()


func _show_menu() -> void:
	if is_instance_valid(menu):
		menu.queue_free()
	menu = Control.new()
	menu.size = Vector2(ThemeMM.VIEW_W, ThemeMM.VIEW_H)
	add_child(menu)

	var bg := RoadBackground.new()
	bg.speed = 120.0
	menu.add_child(bg)

	var fx := ParallaxFX.new()
	menu.add_child(fx)

	var veil := ColorRect.new()
	veil.color = Color(0.03, 0.0, 0.08, 0.45)
	veil.size = menu.size
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu.add_child(veil)

	_logo_holder = Control.new()
	_logo_holder.position = Vector2((ThemeMM.VIEW_W - 260.0) / 2.0, 50)
	_logo_holder.size = Vector2(260, 260)
	_logo_holder.pivot_offset = Vector2(130, 130)
	_logo_holder.mouse_filter = Control.MOUSE_FILTER_STOP
	_logo_holder.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_logo_holder.gui_input.connect(_on_logo_input)
	menu.add_child(_logo_holder)

	var shadow := _make_logo_layer(Vector2(9, 11), Color(0.0, 0.0, 0.0, 0.4))
	shadow.show_behind_parent = true
	var shine := _make_logo_layer(Vector2(-4, -4), Color(1.0, 1.0, 1.0, 0.35))
	shine.show_behind_parent = true
	_logo = _make_logo_layer(Vector2.ZERO, Color.WHITE)

	var tw_pop := _logo_holder.create_tween()
	_logo_holder.scale = Vector2(0.0, 0.0)
	tw_pop.tween_callback(_sfx_pop.play)
	tw_pop.tween_property(_logo_holder, "scale", Vector2.ONE, 0.7) \
			.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	var tw_float := _logo_holder.create_tween()
	tw_float.set_loops()
	tw_float.tween_interval(0.8)
	tw_float.tween_property(_logo_holder, "position:y", 62.0, 1.4).set_trans(Tween.TRANS_SINE)
	tw_float.tween_property(_logo_holder, "position:y", 50.0, 1.4).set_trans(Tween.TRANS_SINE)

	var title := Label.new()
	title.text = "LA TABLE DE 5"
	title.position = Vector2(0, 350)
	title.size = Vector2(ThemeMM.VIEW_W, 80)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", ThemeMM.FONT_TITRE)
	title.add_theme_font_size_override("font_size", 60)
	title.add_theme_color_override("font_color", ThemeMM.BLANC)
	title.add_theme_color_override("font_outline_color", ThemeMM.ROSE)
	title.add_theme_constant_override("outline_size", 12)
	title.pivot_offset = Vector2(ThemeMM.VIEW_W / 2.0, 40)
	menu.add_child(title)
	var tw_title := title.create_tween()
	tw_title.set_loops()
	tw_title.tween_property(title, "scale", Vector2(1.05, 1.05), 1.1).set_trans(Tween.TRANS_SINE)
	tw_title.tween_property(title, "scale", Vector2.ONE, 1.1).set_trans(Tween.TRANS_SINE)

	var subtitle := Label.new()
	subtitle.text = "Course nocturne - Maths Monde"
	subtitle.position = Vector2(0, 430)
	subtitle.size = Vector2(ThemeMM.VIEW_W, 44)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_override("font", ThemeMM.FONT_UI_BOLD)
	subtitle.add_theme_font_size_override("font_size", 30)
	subtitle.add_theme_color_override("font_color", ThemeMM.CYAN)
	menu.add_child(subtitle)

	var rules := Label.new()
	rules.text = "4 voitures-reponses descendent la route avec les resultats !\n" \
			+ "Touche une voie pour y placer ta voiture : evite les mauvaises\n" \
			+ "reponses et rentre dans la bonne !\n" \
			+ "Touche le logo pour visiter la chaine YouTube !"
	rules.position = Vector2(0, 510)
	rules.size = Vector2(ThemeMM.VIEW_W, 160)
	rules.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rules.add_theme_font_override("font", ThemeMM.FONT_UI)
	rules.add_theme_font_size_override("font_size", 25)
	rules.add_theme_color_override("font_color", ThemeMM.BLANC)
	menu.add_child(rules)

	var choix := Label.new()
	choix.text = "CHOISIS TA COURSE"
	choix.position = Vector2(0, 706)
	choix.size = Vector2(ThemeMM.VIEW_W, 40)
	choix.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	choix.add_theme_font_override("font", ThemeMM.FONT_TITRE)
	choix.add_theme_font_size_override("font_size", 26)
	choix.add_theme_color_override("font_color", ThemeMM.CYAN)
	menu.add_child(choix)

	var defs := [
		["facile", Vector2(110, 756), Vector2(500, 96)],
		["normal", Vector2(110, 866), Vector2(500, 96)],
		["difficile", Vector2(110, 976), Vector2(500, 96)],
	]
	for d in defs:
		var cfg: Dictionary = ThemeMM.DIFFICULTES[d[0]]
		var b := FancyButton.create(cfg["libelle"], cfg["couleur"], d[1], d[2], 44)
		var diff: String = d[0]
		b.pressed.connect(func() -> void: _start_game(diff))
		b.pulse_glow()
		menu.add_child(b)

	_add_top_scores(menu)


func _add_top_scores(menu: Control) -> void:
	var scores := ScoreManager.best_scores()
	var board := Label.new()
	board.text = "CLASSEMENT DES PILOTES"
	board.position = Vector2(0, 1092)
	board.size = Vector2(ThemeMM.VIEW_W, 36)
	board.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	board.add_theme_font_override("font", ThemeMM.FONT_TITRE)
	board.add_theme_font_size_override("font_size", 24)
	board.add_theme_color_override("font_color", ThemeMM.CYAN)
	board.add_theme_color_override("font_outline_color", ThemeMM.FOND)
	board.add_theme_constant_override("outline_size", 8)
	menu.add_child(board)

	var lines := ""
	if scores.is_empty():
		lines = "Aucun score pour l'instant...\nLance une course et inscris ton nom !"
	else:
		for i in range(mini(5, scores.size())):
			var s: Dictionary = scores[i]
			lines += "%d. %s - %d pts (%s)\n" % [i + 1, s.get("pseudo", "?"), s.get("score", 0), s.get("diff", "?")]
	var list := Label.new()
	list.text = lines.strip_edges()
	list.position = Vector2(0, 1132)
	list.size = Vector2(ThemeMM.VIEW_W, 132)
	list.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	list.add_theme_font_override("font", ThemeMM.FONT_UI_BOLD)
	list.add_theme_font_size_override("font_size", 21)
	list.add_theme_color_override("font_color", ThemeMM.BLANC)
	list.add_theme_color_override("font_outline_color", ThemeMM.FOND)
	list.add_theme_constant_override("outline_size", 6)
	menu.add_child(list)


func _make_logo_layer(offset: Vector2, tint: Color) -> TextureRect:
	var layer := TextureRect.new()
	layer.texture = LOGO
	layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	layer.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	layer.position = offset
	layer.size = Vector2(260, 260)
	layer.modulate = tint
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_logo_holder.add_child(layer)
	return layer


func _on_logo_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_sfx_pop.play()
		var tw := create_tween()
		tw.tween_property(_logo_holder, "scale", Vector2(1.15, 1.15), 0.1)
		tw.tween_property(_logo_holder, "scale", Vector2.ONE, 0.2) \
				.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		OS.shell_open(ThemeMM.YT_URL)


func _start_game(difficulty: String) -> void:
	call_deferred("_do_start_game", difficulty)


func _do_start_game(difficulty: String) -> void:
	if is_instance_valid(menu):
		menu.queue_free()
	menu = null
	var game := Game.new()
	game.difficulty = difficulty
	game.exit_to_menu.connect(_show_menu)
	game.replay_requested.connect(_do_start_game)
	add_child(game)
