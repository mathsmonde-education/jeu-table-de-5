class_name CarShape
## Forme de voiture vue du dessus, dessinee en vectoriel.
## Partagee par la voiture du joueur et les voitures-reponses.
## La voiture est orientee vers le haut (sens de circulation).

static var BODY := PackedVector2Array([
	Vector2(-30, -76), Vector2(30, -76), Vector2(42, -56), Vector2(42, 46),
	Vector2(33, 72), Vector2(-33, 72), Vector2(-42, 46), Vector2(-42, -56),
])

static var HOOD := PackedVector2Array([
	Vector2(-26, -70), Vector2(26, -70), Vector2(35, -54), Vector2(35, -22),
	Vector2(-35, -22), Vector2(-35, -54),
])

static var WINDSHIELD := PackedVector2Array([
	Vector2(-30, -20), Vector2(30, -20), Vector2(25, 6), Vector2(-25, 6),
])

static var ROOF := PackedVector2Array([
	Vector2(-25, 8), Vector2(25, 8), Vector2(25, 42), Vector2(-25, 42),
])

static var REAR_WINDOW := PackedVector2Array([
	Vector2(-24, 44), Vector2(24, 44), Vector2(19, 60), Vector2(-19, 60),
])

static var GLOSS := PackedVector2Array([
	Vector2(-20, 12), Vector2(-6, 12), Vector2(-10, 38), Vector2(-20, 38),
])

static var SHADE := PackedVector2Array([
	Vector2(0, -76), Vector2(30, -76), Vector2(42, -56), Vector2(42, 46),
	Vector2(33, 72), Vector2(0, 72),
])

static var WINDSHIELD_GLOSS := PackedVector2Array([
	Vector2(-24, -16), Vector2(-12, -16), Vector2(6, 2), Vector2(-6, 2),
])

static var REAR_GLOSS := PackedVector2Array([
	Vector2(-16, 48), Vector2(-8, 48), Vector2(0, 56), Vector2(-8, 56),
])


static func silhouette(ci: CanvasItem, color: Color, offset := Vector2.ZERO) -> void:
	var points := PackedVector2Array()
	for p in BODY:
		points.append(p + offset)
	ci.draw_colored_polygon(points, color)


static func wheels(ci: CanvasItem) -> void:
	var tire := Color("#0c0c12")
	for sx in [-1.0, 1.0]:
		var x: float = -49.0 if sx < 0.0 else 35.0
		for y in [-52.0, 30.0]:
			ci.draw_rect(Rect2(x, y, 14.0, 26.0), tire)


static func body(ci: CanvasItem, color: Color) -> void:
	# Ombre portee
	silhouette(ci, Color(0, 0, 0, 0.35), Vector2(7, 10))
	wheels(ci)
	# Carrosserie + ombre laterale (volume)
	silhouette(ci, color)
	ci.draw_colored_polygon(SHADE, Color(0, 0, 0, 0.14))
	# Capot, vitres, toit
	ci.draw_colored_polygon(HOOD, color.lightened(0.12))
	ci.draw_colored_polygon(WINDSHIELD, Color("#12182b"))
	ci.draw_colored_polygon(REAR_WINDOW, Color("#12182b"))
	# Reflets sur les vitres
	ci.draw_colored_polygon(WINDSHIELD_GLOSS, Color(1, 1, 1, 0.20))
	ci.draw_colored_polygon(REAR_GLOSS, Color(1, 1, 1, 0.16))
	ci.draw_circle(Vector2(-19, -13), 3.0, Color(1, 1, 1, 0.30))
	ci.draw_colored_polygon(ROOF, color.darkened(0.08))
	# Reflet sur le toit
	ci.draw_colored_polygon(GLOSS, Color(1, 1, 1, 0.22))
	# Liseré lumineux
	var outline := PackedVector2Array()
	for p in BODY:
		outline.append(p)
	outline.append(BODY[0])
	ci.draw_polyline(outline, Color(1, 1, 1, 0.28), 2.0)


static func lights(ci: CanvasItem, on := true) -> void:
	if not on:
		return
	# Phares + cônes de lumiere a extremite arrondie
	for sx in [-1.0, 1.0]:
		var lamp := Vector2(sx * 22.0, -72.0)
		var cone := PackedVector2Array([
			lamp - Vector2(sx * 7.0, 0), lamp + Vector2(sx * 7.0, 0),
		])
		var cap_center := Vector2(sx * 33.0, -188.0)
		var start_angle := 0.0 if sx > 0.0 else PI
		var end_angle := -PI if sx > 0.0 else TAU
		for i in range(13):
			var a := lerpf(start_angle, end_angle, float(i) / 12.0)
			cone.append(cap_center + Vector2(cos(a), sin(a)) * 19.0)
		ci.draw_colored_polygon(cone, Color(1.0, 0.95, 0.7, 0.10))
		ci.draw_circle(lamp, 6.0, Color("#fff3c4"))
		ci.draw_circle(lamp, 3.0, Color(1, 1, 1, 0.9))
		# Feux arrieres
		var tail := Vector2(sx * 24.0, 70.0)
		ci.draw_circle(tail + Vector2(0, 4), 9.0, Color(1, 0.2, 0.3, 0.22))
		ci.draw_circle(tail, 5.0, Color("#ff4d6d"))
