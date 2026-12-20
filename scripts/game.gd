class_name Game
extends Node2D
## Ecran de jeu : route infinie de nuit, 4 voies, voiture du joueur.
## Pour chaque calcul 5 x n, 4 voitures-reponses descendent la route :
## il faut eviter les mauvais resultats et rentrer dans le bon.

signal exit_to_menu
signal replay_requested(difficulty: String)

enum Phase { INTRO, PREPARE, DRIVE, GAP, OVER }

const INTRO_DURATION := 2.6

var difficulty := "normal"
var config: Dictionary = ThemeMM.DIFFICULTES["normal"]

var quiz: Array = []
var q_index := -1
var current_q: Dictionary = {}
var active_cars: Array = []

var phase := Phase.INTRO
var phase_t := 0.0
var drive_timeout := 10.0
var playing := true

var score := 0
var combo := 0
var best_combo := 0
var good_count := 0
var miss_count := 0
var lives := 3

var world: Node2D
var player: Car
var bg: RoadBackground
var fx: ParallaxFX
var score_label: Label
var combo_label: Label
var banner_label: Label
var hearts: HeartsHud
var flash_rect: ColorRect
var overlay: Control

var music: AudioStreamPlayer
var engine: AudioStreamPlayer
var sfx_whoosh: AudioStreamPlayer
var sfx_perfect: AudioStreamPlayer
var sfx_crash: AudioStreamPlayer


func _ready() -> void:
	config = ThemeMM.DIFFICULTES[difficulty]
	lives = config["lives"]
	randomize()
	quiz = TableCinqQuiz.build()

	# Conteneur monde : route, voitures et decor bougent ensemble
	# lors du zoom de l'intro (effet camera), le HUD restant fixe.
	world = Node2D.new()
	add_child(world)

	bg = RoadBackground.new()
	bg.speed = config["scroll"]
	world.add_child(bg)

	player = Car.new()
	player.lane = 1
	player.target_lane = 1
	world.add_child(player)

	fx = ParallaxFX.new()
	world.add_child(fx)

	_build_hud()
	_build_audio()
	_play_intro()


func _play_intro() -> void:
	# Zoom sur la voiture seule au centre de l'ecran, puis dezoom pour la
	# replacer sur sa voie et demarrer la partie.
	player.scale = Vector2(2.6, 2.6)
	player.position = Vector2(ThemeMM.VIEW_W * 0.5, ThemeMM.VIEW_H * 0.42)
	player.rotation = -0.08
	var tw := create_tween()
	tw.tween_interval(1.1)
	tw.tween_property(player, "scale", Vector2.ONE, 1.3) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tw.parallel().tween_property(player, "position",
			Vector2(ThemeMM.lane_center_x(player.lane), ThemeMM.CAR_Y), 1.3) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tw.parallel().tween_property(player, "rotation", 0.0, 1.3) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)


func _build_hud() -> void:
	# Teinte de voie sous les voitures
	for lane in range(4):
		var strip := ColorRect.new()
		var c: Color = ThemeMM.LANE_COLORS[lane]
		strip.color = Color(c.r, c.g, c.b, 0.05)
		strip.position = Vector2(ThemeMM.ROAD_X + ThemeMM.LANE_W * lane, 0)
		strip.size = Vector2(ThemeMM.LANE_W, ThemeMM.VIEW_H)
		strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		world.add_child(strip)
		world.move_child(strip, 1)

	score_label = Label.new()
	score_label.z_index = 40
	score_label.text = "0"
	score_label.position = Vector2(24, 22)
	score_label.add_theme_font_override("font", ThemeMM.FONT_TITRE)
	score_label.add_theme_font_size_override("font_size", 42)
	score_label.add_theme_color_override("font_color", ThemeMM.BLANC)
	score_label.add_theme_color_override("font_outline_color", ThemeMM.FOND)
	score_label.add_theme_constant_override("outline_size", 8)
	add_child(score_label)

	hearts = HeartsHud.new()
	hearts.z_index = 40
	hearts.max_lives = lives
	hearts.lives = lives
	hearts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hearts)

	banner_label = Label.new()
	banner_label.z_index = 40
	banner_label.position = Vector2(0, 84)
	banner_label.size = Vector2(ThemeMM.VIEW_W, 90)
	banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_label.add_theme_font_override("font", ThemeMM.FONT_TITRE)
	banner_label.add_theme_font_size_override("font_size", 68)
	banner_label.add_theme_color_override("font_color", ThemeMM.BLANC)
	banner_label.add_theme_color_override("font_outline_color", ThemeMM.FOND)
	banner_label.add_theme_constant_override("outline_size", 14)
	banner_label.pivot_offset = Vector2(ThemeMM.VIEW_W / 2.0, 45)
	banner_label.text = ""
	add_child(banner_label)

	combo_label = Label.new()
	combo_label.z_index = 40
	combo_label.position = Vector2(0, 182)
	combo_label.size = Vector2(ThemeMM.VIEW_W, 44)
	combo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	combo_label.add_theme_font_override("font", ThemeMM.FONT_UI_BOLD)
	combo_label.add_theme_font_size_override("font_size", 34)
	combo_label.add_theme_color_override("font_color", ThemeMM.CYAN)
	combo_label.add_theme_color_override("font_outline_color", ThemeMM.FOND)
	combo_label.add_theme_constant_override("outline_size", 8)
	combo_label.text = ""
	add_child(combo_label)

	flash_rect = ColorRect.new()
	flash_rect.z_index = 45
	flash_rect.color = Color(1, 0.2, 0.3, 0.0)
	flash_rect.size = Vector2(ThemeMM.VIEW_W, ThemeMM.VIEW_H)
	flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(flash_rect)


func _build_audio() -> void:
	music = AudioStreamPlayer.new()
	var music_stream := load("res://assets/sounds/electro_de_cinq.mp3") as AudioStreamMP3
	if music_stream != null:
		music_stream.loop = true
	music.stream = music_stream
	music.volume_db = -8.0
	add_child(music)
	music.play()

	engine = AudioStreamPlayer.new()
	var engine_stream := load("res://assets/sounds/engine.wav") as AudioStreamWAV
	if engine_stream != null:
		engine_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		engine_stream.loop_begin = 0
		engine_stream.loop_end = int(engine_stream.get_length() * engine_stream.mix_rate)
	engine.stream = engine_stream
	engine.volume_db = -18.0
	add_child(engine)
	engine.play()

	sfx_whoosh = AudioStreamPlayer.new()
	sfx_whoosh.stream = load("res://assets/sounds/whoosh.wav")
	sfx_whoosh.volume_db = -8.0
	add_child(sfx_whoosh)

	sfx_perfect = AudioStreamPlayer.new()
	sfx_perfect.stream = load("res://assets/sounds/perfect.wav")
	sfx_perfect.volume_db = -6.0
	add_child(sfx_perfect)

	sfx_crash = AudioStreamPlayer.new()
	sfx_crash.stream = load("res://assets/sounds/crash.wav")
	sfx_crash.volume_db = -4.0
	add_child(sfx_crash)


func _process(delta: float) -> void:
	if not playing:
		return
	phase_t += delta
	for car in active_cars.duplicate():
		if not is_instance_valid(car):
			active_cars.erase(car)
			continue
		car.advance(delta)

	match phase:
		Phase.INTRO:
			if phase_t >= INTRO_DURATION:
				_start_next_question()
		Phase.PREPARE:
			if phase_t >= config["prepare"]:
				_launch_cars()
		Phase.DRIVE:
			_update_drive()
		Phase.GAP:
			if phase_t >= config["gap"]:
				if q_index + 1 >= quiz.size():
					_finish(true)
				else:
					_start_next_question()


func _start_next_question() -> void:
	q_index += 1
	current_q = quiz[q_index]
	var n: int = current_q["n"]
	banner_label.text = "5 x %d = ?" % n
	banner_label.add_theme_color_override("font_color", ThemeMM.BLANC)
	_pop_banner()
	phase = Phase.PREPARE
	phase_t = 0.0


func _launch_cars() -> void:
	var fall: float = config["fall"]
	var speed := (ThemeMM.CAR_Y - ThemeMM.SPAWN_Y) / fall
	# Les voitures sont decalees en hauteur de facon aleatoire :
	# elles n'arrivent plus toutes au meme moment.
	active_cars.clear()
	for lane in range(4):
		var info: Dictionary = current_q["lanes"][lane]
		var car := AnswerCar.new()
		car.setup(lane, info["label"], info["correct"], speed)
		car.position.y -= randf() * ThemeMM.STAGGER_MAX
		world.add_child(car)
		active_cars.append(car)
	drive_timeout = fall * (ThemeMM.CAR_Y - ThemeMM.SPAWN_Y + ThemeMM.STAGGER_MAX) \
			/ (ThemeMM.CAR_Y - ThemeMM.SPAWN_Y) + 2.0
	phase = Phase.DRIVE
	phase_t = 0.0


func _update_drive() -> void:
	for car in active_cars.duplicate():
		if not is_instance_valid(car):
			active_cars.erase(car)
			continue
		if car.position.y > ThemeMM.VIEW_H + 240.0:
			car.queue_free()
			active_cars.erase(car)
			continue
		if not car.passed and car.position.y >= ThemeMM.CAR_Y:
			car.passed = true
			if car.is_correct:
				# La bonne reponse arrive : on est dans la bonne voie ou on rate.
				if player.lane == car.lane:
					_resolve_with(car)
				else:
					_resolve_with(null, "Rate !")
				return
			if player.lane == car.lane:
				# Une mauvaise reponse arrive dans la voie du joueur : crash.
				_resolve_with(car)
				return
	if phase == Phase.DRIVE and phase_t >= drive_timeout:
		_resolve_with(null)


func _resolve_with(hit_car: AnswerCar, judge_text := "") -> void:
	if phase != Phase.DRIVE:
		return
	var n: int = current_q["n"]
	var good: int = current_q["correct"]
	var success: bool = hit_car != null and hit_car.is_correct and player.lane == hit_car.lane

	if success:
		score += 100
		combo += 1
		best_combo = maxi(best_combo, combo)
		good_count += 1
		score_label.text = str(score)
		combo_label.text = ("Combo %d" % combo) if combo >= 2 else ""
		banner_label.text = "5 x %d = %d" % [n, good]
		banner_label.add_theme_color_override("font_color", ThemeMM.VERT)
		_pop_banner()
		_spawn_judge(player.lane, "Bonne voie !", ThemeMM.VERT)
		sfx_perfect.play()
		player.cheer()
		var impact := HitFX.new()
		impact.position = player.position
		impact.setup(ThemeMM.VERT)
		world.add_child(impact)
	else:
		miss_count += 1
		combo = 0
		combo_label.text = ""
		lives -= 1
		hearts.lives = lives
		banner_label.text = "5 x %d = %d" % [n, good]
		banner_label.add_theme_color_override("font_color", ThemeMM.ORANGE)
		_pop_banner()
		if judge_text == "":
			judge_text = "Mauvaise voie !" if hit_car != null else "Trop tard !"
		_spawn_judge(player.lane, judge_text, ThemeMM.ROUGE_VIE)
		sfx_crash.play()
		player.crash()
		_shake()
		flash_rect.color.a = 0.28
		var tw := create_tween()
		tw.tween_property(flash_rect, "color:a", 0.0, 0.35)

	for car in active_cars.duplicate():
		if not is_instance_valid(car):
			continue
		if car == hit_car and not success:
			car.explode()
		elif car.is_correct:
			car.collect()
		else:
			car.fade_away()
	active_cars.clear()
	phase = Phase.GAP
	phase_t = 0.0
	if lives <= 0:
		_finish(false)


func _pop_banner() -> void:
	banner_label.scale = Vector2(1.3, 1.3)
	var tw := create_tween()
	tw.tween_property(banner_label, "scale", Vector2.ONE, 0.35) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _spawn_judge(lane: int, text: String, color: Color) -> void:
	var judge := Label.new()
	judge.text = text
	judge.size = Vector2(ThemeMM.LANE_W, 46)
	judge.position = Vector2(ThemeMM.ROAD_X + ThemeMM.LANE_W * lane, ThemeMM.CAR_Y - 220.0)
	judge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	judge.add_theme_font_override("font", ThemeMM.FONT_UI_BOLD)
	judge.add_theme_font_size_override("font_size", 32)
	judge.add_theme_color_override("font_color", color)
	judge.add_theme_color_override("font_outline_color", ThemeMM.FOND)
	judge.add_theme_constant_override("outline_size", 8)
	judge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	judge.z_index = 40
	add_child(judge)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(judge, "position:y", judge.position.y - 70.0, 0.5)
	tw.tween_property(judge, "modulate:a", 0.0, 0.5).set_delay(0.15)
	tw.chain().tween_callback(judge.queue_free)


func _shake() -> void:
	var tw := create_tween()
	for i in range(4):
		tw.tween_property(self, "position",
				Vector2(randf_range(-9.0, 9.0), randf_range(-9.0, 9.0)), 0.05)
	tw.tween_property(self, "position", Vector2.ZERO, 0.08)


func _unhandled_input(event: InputEvent) -> void:
	if not playing or phase == Phase.OVER or phase == Phase.INTRO:
		return
	var pressed := false
	var pos := Vector2.ZERO
	if event is InputEventScreenTouch and event.pressed:
		pressed = true
		pos = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		pressed = true
		pos = event.position
	if not pressed:
		return
	if pos.x < ThemeMM.ROAD_X or pos.x > ThemeMM.ROAD_X + ThemeMM.ROAD_W:
		return
	var lane := clampi(int((pos.x - ThemeMM.ROAD_X) / ThemeMM.LANE_W), 0, 3)
	if lane != player.target_lane:
		player.move_to(lane)
		sfx_whoosh.play()


func _finish(win: bool) -> void:
	playing = false
	phase = Phase.OVER
	music.stop()
	engine.stop()
	banner_label.text = ""
	combo_label.text = ""
	for car in active_cars:
		if is_instance_valid(car):
			car.fade_away()
	active_cars.clear()
	if win:
		player.cheer()
		_show_overlay(true)
		var tw := create_tween()
		tw.tween_interval(1.2)
		tw.tween_callback(player.drive_away)
	else:
		_show_overlay(false)
		var tw := create_tween()
		tw.tween_interval(0.6)
		tw.tween_callback(player.fall_down)


func _show_overlay(win: bool) -> void:
	overlay = Control.new()
	overlay.z_index = 70
	overlay.size = Vector2(ThemeMM.VIEW_W, ThemeMM.VIEW_H)
	add_child(overlay)

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.0, 0.05, 0.66)
	dim.size = overlay.size
	overlay.add_child(dim)

	var title := Label.new()
	if win:
		title.text = "BRAVO Pilote !\nTable de 5 maitrisee !"
	else:
		title.text = "Oups... Crash !\nLa table de 5 t'attend."
	title.position = Vector2(0, 220)
	title.size = Vector2(ThemeMM.VIEW_W, 200)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", ThemeMM.FONT_TITRE)
	title.add_theme_font_size_override("font_size", 54)
	title.add_theme_color_override("font_color", ThemeMM.VERT if win else ThemeMM.ROUGE_VIE)
	title.add_theme_color_override("font_outline_color", ThemeMM.FOND)
	title.add_theme_constant_override("outline_size", 12)
	title.pivot_offset = Vector2(ThemeMM.VIEW_W / 2.0, 100)
	title.scale = Vector2(0.2, 0.2)
	overlay.add_child(title)
	var tw_title := create_tween()
	tw_title.tween_property(title, "scale", Vector2.ONE, 0.5) \
			.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

	var stats := Label.new()
	stats.text = "Score : %d\nCombo max : %d\nBonnes reponses : %d   Erreurs : %d" % [
		score, best_combo, good_count, miss_count,
	]
	stats.position = Vector2(0, 470)
	stats.size = Vector2(ThemeMM.VIEW_W, 150)
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stats.add_theme_font_override("font", ThemeMM.FONT_UI_BOLD)
	stats.add_theme_font_size_override("font_size", 30)
	stats.add_theme_color_override("font_color", ThemeMM.CYAN)
	stats.add_theme_color_override("font_outline_color", ThemeMM.FOND)
	stats.add_theme_constant_override("outline_size", 8)
	overlay.add_child(stats)

	var recap := Label.new()
	recap.text = "Table de 5 :\n5, 10, 15, 20, 25, 30, 35, 40, 45, 50" if win else ""
	recap.position = Vector2(0, 610)
	recap.size = Vector2(ThemeMM.VIEW_W, 100)
	recap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	recap.add_theme_font_override("font", ThemeMM.FONT_UI_BOLD)
	recap.add_theme_font_size_override("font_size", 26)
	recap.add_theme_color_override("font_color", ThemeMM.ORANGE_CLAIR)
	recap.add_theme_color_override("font_outline_color", ThemeMM.FOND)
	recap.add_theme_constant_override("outline_size", 6)
	overlay.add_child(recap)

	if score > 0:
		_add_score_entry(overlay)

	var replay := FancyButton.create("Rejouer", ThemeMM.ROSE,
			Vector2(110, 940), Vector2(500, 92))
	replay.pressed.connect(func() -> void:
		replay_requested.emit(difficulty)
		queue_free()
	)
	overlay.add_child(replay)

	var menu := FancyButton.create("Menu", ThemeMM.VIOLET,
			Vector2(110, 1054), Vector2(500, 92))
	menu.pressed.connect(func() -> void:
		exit_to_menu.emit()
		queue_free()
	)
	overlay.add_child(menu)


func _add_score_entry(overlay: Control) -> void:
	var saved := {"done": false}
	var row_label := Label.new()
	row_label.text = "Ton nom pour le classement :"
	row_label.position = Vector2(0, 700)
	row_label.size = Vector2(ThemeMM.VIEW_W, 40)
	row_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row_label.add_theme_font_override("font", ThemeMM.FONT_UI_BOLD)
	row_label.add_theme_font_size_override("font_size", 26)
	row_label.add_theme_color_override("font_color", ThemeMM.BLANC)
	row_label.add_theme_color_override("font_outline_color", ThemeMM.FOND)
	row_label.add_theme_constant_override("outline_size", 6)
	overlay.add_child(row_label)

	var name_edit := LineEdit.new()
	name_edit.text = ScoreManager.last_pseudo()
	name_edit.placeholder_text = "Pseudo"
	name_edit.max_length = 12
	name_edit.position = Vector2(110, 744)
	name_edit.size = Vector2(330, 80)
	name_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_edit.add_theme_font_override("font", ThemeMM.FONT_UI_BOLD)
	name_edit.add_theme_font_size_override("font_size", 34)
	name_edit.add_theme_color_override("font_color", ThemeMM.BLANC)
	name_edit.add_theme_color_override("font_placeholder_color", Color(1, 1, 1, 0.35))
	overlay.add_child(name_edit)

	var ok := FancyButton.create("OK", ThemeMM.CYAN,
			Vector2(460, 744), Vector2(150, 80))

	var confirm := func() -> void:
		if saved["done"]:
			return
		saved["done"] = true
		ScoreManager.save_score(name_edit.text, score, difficulty)
		ok.text = "Enregistre !"
		ok.disabled = true
		ok.modulate = Color(0.6, 0.6, 0.6)
		name_edit.editable = false
		name_edit.release_focus()
	ok.connect("pressed", confirm)
	overlay.add_child(ok)
