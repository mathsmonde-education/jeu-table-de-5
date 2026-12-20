class_name CarShape
## Voiture vue du dessus, texture SVG (assets/cars/) avec ombre portee,
## phares a extremite arrondie et feux arrieres.
## Partagee par la voiture du joueur et les voitures-reponses.
## La voiture est orientee vers le haut (sens de circulation).

const CAR_W := 118.0
const CAR_H := 176.0

static var TEX_ROSE: Texture2D = preload("res://assets/cars/voiture_rose.svg")
static var TEX_VIOLET: Texture2D = preload("res://assets/cars/voiture_violet.svg")
static var TEX_BLEU: Texture2D = preload("res://assets/cars/voiture_bleu.svg")
static var TEX_CYAN: Texture2D = preload("res://assets/cars/voiture_cyan.svg")


static func texture_for(color: Color) -> Texture2D:
	if color.is_equal_approx(ThemeMM.VIOLET):
		return TEX_VIOLET
	if color.is_equal_approx(ThemeMM.BLEU):
		return TEX_BLEU
	if color.is_equal_approx(ThemeMM.CYAN):
		return TEX_CYAN
	return TEX_ROSE


static func body(ci: CanvasItem, color: Color) -> void:
	var tex := texture_for(color)
	var rect := Rect2(-CAR_W / 2.0, -CAR_H / 2.0, CAR_W, CAR_H)
	# Ombre portee (silhouette de la texture teintee en noir)
	ci.draw_texture_rect(tex, Rect2(rect.position + Vector2(7, 10), rect.size),
			false, Color(0, 0, 0, 0.35))
	ci.draw_texture_rect(tex, rect, false)


static func lights(ci: CanvasItem, on := true) -> void:
	if not on:
		return
	# Phares + cônes de lumiere a extremite arrondie
	for sx in [-1.0, 1.0]:
		var lamp := Vector2(sx * 26.0, -80.0)
		var cone := PackedVector2Array([
			lamp - Vector2(sx * 7.0, 0), lamp + Vector2(sx * 7.0, 0),
		])
		var cap_center := Vector2(sx * 36.0, -196.0)
		var start_angle := 0.0 if sx > 0.0 else PI
		var end_angle := -PI if sx > 0.0 else TAU
		for i in range(13):
			var a := lerpf(start_angle, end_angle, float(i) / 12.0)
			cone.append(cap_center + Vector2(cos(a), sin(a)) * 20.0)
		# Halo large supplementaire autour du phare
		ci.draw_circle(lamp, 18.0, Color(1.0, 0.95, 0.7, 0.08))
		ci.draw_colored_polygon(cone, Color(1.0, 0.95, 0.7, 0.10))
		ci.draw_circle(lamp, 6.0, Color(1.0, 0.95, 0.77, 0.75))
		ci.draw_circle(lamp, 3.0, Color(1, 1, 1, 0.8))
		# Feux arrieres avec halo large supplementaire
		var tail := Vector2(sx * 28.0, 82.0)
		ci.draw_circle(tail + Vector2(0, 4), 16.0, Color(1, 0.2, 0.3, 0.10))
		ci.draw_circle(tail + Vector2(0, 4), 9.0, Color(1, 0.2, 0.3, 0.22))
		ci.draw_circle(tail, 5.0, Color("#ff4d6d"))
