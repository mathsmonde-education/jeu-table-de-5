class_name RoadBackground
extends Node2D
## Route infinie de nuit vue du dessus : asphalte tachete, marquages uses,
## trottoirs, lampadaires, immeubles avec fenetres, enseignes neons, taches
## et ombres portees. Passage pieton occasionnel. Tout defile a la meme
## vitesse (route, immeubles et lampadaires synchronises).

var speed := 260.0

var _scroll := 0.0

const DASH := 46.0
const GAP := 46.0
const LAMP_PERIOD := 320.0
const BLOCK_PERIOD := 240.0
const FAR_PERIOD := 300.0
const SPECK_PERIOD := 128.0
const CROSS_PERIOD := 2600.0


func _process(delta: float) -> void:
	_scroll += speed * delta
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(0, 0, ThemeMM.VIEW_W, ThemeMM.VIEW_H), ThemeMM.FOND)
	_draw_far_buildings()
	_draw_road()
	_draw_road_speckles()
	_draw_crossing()
	_draw_sidewalks()
	_draw_near_buildings()
	_draw_lamps()


func _draw_road() -> void:
	draw_rect(Rect2(ThemeMM.ROAD_X, 0, ThemeMM.ROAD_W, ThemeMM.VIEW_H), ThemeMM.ASPHALTE)
	# Legere variation d'asphalte
	draw_rect(Rect2(ThemeMM.ROAD_X + ThemeMM.ROAD_W * 0.25, 0, ThemeMM.ROAD_W * 0.5, ThemeMM.VIEW_H),
			ThemeMM.ASPHALTE_CLAIR)
	# Lignes continues des bords
	draw_rect(Rect2(ThemeMM.ROAD_X + 6, 0, 4, ThemeMM.VIEW_H), Color(1, 1, 1, 0.35))
	draw_rect(Rect2(ThemeMM.ROAD_X + ThemeMM.ROAD_W - 10, 0, 4, ThemeMM.VIEW_H), Color(1, 1, 1, 0.35))
	# Lignes discontinues entre les voies, avec usure (taches sombres)
	var period := DASH + GAP
	var offset := fmod(_scroll, period)
	var base := int(_scroll / period)
	for lane in range(1, 4):
		var x := ThemeMM.ROAD_X + ThemeMM.LANE_W * lane - 3.0
		for k in range(-1, int(ThemeMM.VIEW_H / period) + 2):
			var g := k - base
			var y := k * period + offset - period
			draw_rect(Rect2(x, y, 6, DASH), Color(1, 1, 1, 0.5))
			var rng := RandomNumberGenerator.new()
			rng.seed = (g + 100000) * 37 + lane
			for d in range(3):
				var dx := x + rng.randf_range(0.0, 6.0)
				var dy := y + rng.randf_range(0.0, DASH)
				draw_rect(Rect2(dx, dy, 2.0, 2.0), Color(0.1, 0.1, 0.14, 0.55))


func _draw_road_speckles() -> void:
	# Petites taches d'1-2 px sur l'asphalte, ancrees dans le defilement.
	var offset := fmod(_scroll, SPECK_PERIOD)
	var base := int(_scroll / SPECK_PERIOD)
	for i in range(-1, int(ThemeMM.VIEW_H / SPECK_PERIOD) + 2):
		var g := i - base
		var rng := RandomNumberGenerator.new()
		rng.seed = (g + 100000) * 73 + 5
		var y0 := i * SPECK_PERIOD + offset - SPECK_PERIOD
		for d in range(9):
			var x := rng.randf_range(ThemeMM.ROAD_X + 8.0, ThemeMM.ROAD_X + ThemeMM.ROAD_W - 8.0)
			var y := y0 + rng.randf_range(0.0, SPECK_PERIOD)
			var col := Color(0, 0, 0, 0.26) if rng.randf() < 0.7 else Color(1, 1, 1, 0.10)
			var s := rng.randf_range(2.5, 4.5)
			draw_rect(Rect2(x, y, s, s), col)


func _draw_crossing() -> void:
	# Passage pieton occasionnel : bandes VERTICALES de tailles régulières,
	# discret, qui traversent les 4 voies en descendant avec la route.
	var offset := fmod(_scroll, CROSS_PERIOD)
	var y0 := offset - 220.0
	if y0 > ThemeMM.VIEW_H or y0 + 150.0 < 0.0:
		return
	var stripe_w := 16.0
	var gap := 12.0
	var band_h := 100.0
	var x := ThemeMM.ROAD_X + 14.0
	while x + stripe_w <= ThemeMM.ROAD_X + ThemeMM.ROAD_W - 14.0:
		draw_rect(Rect2(x, y0, stripe_w, band_h), Color(0.82, 0.82, 0.76, 0.22))
		x += stripe_w + gap


func _draw_sidewalks() -> void:
	for side in [0, 1]:
		var x: float = 0.0 if side == 0 else ThemeMM.ROAD_X + ThemeMM.ROAD_W
		draw_rect(Rect2(x, 0, ThemeMM.SIDE_W, ThemeMM.VIEW_H), ThemeMM.TROTTOIR)
		# Bordure du trottoir
		var curb_x: float = ThemeMM.ROAD_X - 8.0 if side == 0 else ThemeMM.ROAD_X + ThemeMM.ROAD_W
		draw_rect(Rect2(curb_x, 0, 8, ThemeMM.VIEW_H), Color(0.55, 0.55, 0.62, 0.5))
		# Pavés qui defilent
		var offset := fmod(_scroll, 64.0)
		var y := -64.0 + offset
		while y < ThemeMM.VIEW_H:
			draw_line(Vector2(x, y), Vector2(x + ThemeMM.SIDE_W, y), Color(0, 0, 0, 0.25), 2.0)
			y += 64.0


func _draw_far_buildings() -> void:
	# Silhouettes sombres avec legere ombre portee vers le bas a droite.
	var offset := fmod(_scroll, FAR_PERIOD)
	var base := int(_scroll / FAR_PERIOD)
	for side in [0, 1]:
		for i in range(-1, int(ThemeMM.VIEW_H / FAR_PERIOD) + 2):
			var g := i - base
			var rng := RandomNumberGenerator.new()
			rng.seed = (g + 100000) * 31 + side * 997
			var h := FAR_PERIOD - 30.0 + rng.randf() * 40.0
			var y := i * FAR_PERIOD + offset - FAR_PERIOD
			var w := rng.randf_range(28.0, 46.0)
			# Les immeubles restent en retrait : le trottoir reste visible pres du bord de route
			var x: float = (ThemeMM.ROAD_X - 30.0 - w) if side == 0 else ThemeMM.ROAD_X + ThemeMM.ROAD_W + 30.0
			draw_rect(Rect2(x + 4, y + 5, w, h), Color(0, 0, 0, 0.25))
			draw_rect(Rect2(x, y, w, h), ThemeMM.BATIMENT)
			# Antenne avec feu rouge clignotant
			if rng.randf() < 0.4:
				var ax := x + w * 0.5
				draw_line(Vector2(ax, y), Vector2(ax, y - 26), ThemeMM.BATIMENT, 3.0)
				var blink := 0.5 + 0.5 * sin(_scroll * 0.05 + g)
				draw_circle(Vector2(ax, y - 26), 3.0, Color(1, 0.2, 0.3, 0.4 + 0.6 * blink))


func _draw_near_buildings() -> void:
	# Immeubles au bord de la route : fenetres allumees, enseignes neons,
	# taches legères et ombre portee vers le bas a droite.
	var offset := fmod(_scroll, BLOCK_PERIOD)
	var base := int(_scroll / BLOCK_PERIOD)
	for side in [0, 1]:
		for i in range(-1, int(ThemeMM.VIEW_H / BLOCK_PERIOD) + 2):
			var g := i - base
			var rng := RandomNumberGenerator.new()
			rng.seed = (g + 100000) * 17 + side * 131
			var y := i * BLOCK_PERIOD + offset - BLOCK_PERIOD
			# Chaque immeuble est different : largeur, hauteur et grille de fenetres variees.
			# Largeur limitee pour ne pas depasser sur le trottoir pres du bord de route.
			var w := rng.randf_range(30.0, 48.0)
			var x: float = 6.0 if side == 0 else ThemeMM.VIEW_W - 6.0 - w
			var h := rng.randf_range(BLOCK_PERIOD * 0.62, BLOCK_PERIOD - 10.0)
			draw_rect(Rect2(x + 5, y + 6, w, h), Color(0, 0, 0, 0.3))
			draw_rect(Rect2(x, y, w, h), ThemeMM.BATIMENT_CLAIR)
			draw_rect(Rect2(x, y, w, h), Color(0, 0, 0, 0.25), false, 2.0)
			# Grille de fenetres aux dimensions propres a cet immeuble
			var cols := rng.randi_range(2, 4)
			var rows := rng.randi_range(3, 6)
			var pad_x := rng.randf_range(6.0, 12.0)
			var pad_y := rng.randf_range(8.0, 14.0)
			var ww := (w - 2.0 * pad_x) / cols
			var wh := (h - 2.0 * pad_y) / rows
			for cx in range(cols):
				for cy in range(rows):
					var lit := rng.randf() < 0.45
					var win_w := ww * 0.45
					var win_h := wh * 0.62
					var wx := x + pad_x + cx * ww + (ww - win_w) * 0.5
					var wy := y + pad_y + cy * wh + (wh - win_h) * 0.5
					if lit:
						# Halo large supplementaire autour de la fenetre allumee
						draw_rect(Rect2(wx - 4, wy - 4, win_w + 8, win_h + 8),
								Color(1.0, 0.82, 0.4, 0.10))
						draw_rect(Rect2(wx, wy, win_w, win_h), ThemeMM.FENETRE)
						draw_rect(Rect2(wx, wy, win_w, 3), Color(1, 1, 1, 0.35))
					else:
						draw_rect(Rect2(wx, wy, win_w, win_h), Color("#0a0a14"))
			# Enseigne neon sur certains immeubles
			if rng.randf() < 0.55:
				var neon: Color = ThemeMM.LANE_COLORS[rng.randi() % 4]
				var nx := x + w * 0.5
				var ny := y + h * 0.5
				draw_circle(Vector2(nx, ny), 26.0, Color(neon.r, neon.g, neon.b, 0.12))
				draw_rect(Rect2(nx - 20, ny - 8, 40, 16), Color(neon.r, neon.g, neon.b, 0.85))
				draw_rect(Rect2(nx - 20, ny - 8, 40, 16), Color(1, 1, 1, 0.5), false, 1.5)
			# Taches et traces pour un aspect moins parfait
			for d in range(8):
				var sx := x + rng.randf_range(2.0, w - 4.0)
				var sy := y + rng.randf_range(2.0, h - 4.0)
				var ss := rng.randf_range(1.5, 4.0)
				draw_rect(Rect2(sx, sy, ss, ss), Color(0, 0, 0, 0.14))


func _draw_lamps() -> void:
	# Lampadaires au bord de la route avec cône de lumiere a extremite arrondie.
	# meme vitesse que la route et les immeubles.
	var offset := fmod(_scroll, LAMP_PERIOD)
	var y := -LAMP_PERIOD + offset
	while y < ThemeMM.VIEW_H + LAMP_PERIOD:
		for side in [0, 1]:
			var x: float = ThemeMM.ROAD_X - 22.0 if side == 0 else ThemeMM.ROAD_X + ThemeMM.ROAD_W + 22.0
			# Cone de lumiere sur la route, depuis le rond en haut du poteau,
			# extremite arrondie
			var s := 1.0 if side == 0 else -1.0
			var apex := Vector2(x, y - 36.0)
			var cone := PackedVector2Array([apex])
			var cap_center := Vector2(x + s * 87.0, y - 36.0 + 150.0)
			var start_angle := PI if s > 0.0 else 0.0
			var end_angle := 0.0 if s > 0.0 else PI
			for i in range(13):
				var a := lerpf(start_angle, end_angle, float(i) / 12.0)
				cone.append(cap_center + Vector2(cos(a), sin(a)) * 41.0)
			draw_colored_polygon(cone, Color(1.0, 0.9, 0.6, 0.07))
			# Mât et lanterne avec halos
			draw_line(Vector2(x, y), Vector2(x, y - 34), Color("#3a3a48"), 5.0)
			draw_circle(Vector2(x, y - 36), 26.0, Color(1.0, 0.9, 0.6, 0.08))
			draw_circle(Vector2(x, y - 36), 14.0, Color(1.0, 0.9, 0.6, 0.15))
			draw_circle(Vector2(x, y - 36), 7.0, Color("#ffe9a8"))
		y += LAMP_PERIOD
