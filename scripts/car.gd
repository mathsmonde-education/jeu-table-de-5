class_name Car
extends Node2D
## Voiture du joueur : vue du dessus, halo neonn, phares,
## animation de derapage et trainees de lumiere lors des changements de voie.

var lane := 1
var target_lane := 1

var _drift := 0.0
var _t := 0.0
var _tw: Tween
var _font: Font = ThemeMM.FONT_TITRE


func _ready() -> void:
	position = Vector2(ThemeMM.lane_center_x(lane), ThemeMM.CAR_Y)


func _new_tween() -> Tween:
	if _tw != null and _tw.is_valid():
		_tw.kill()
	_tw = create_tween()
	return _tw


func move_to(p_lane: int) -> void:
	p_lane = clampi(p_lane, 0, 3)
	if p_lane == target_lane:
		return
	target_lane = p_lane
	var direction := signf(p_lane - lane)
	lane = p_lane
	_drift = 1.0
	var tw := _new_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "position:x", ThemeMM.lane_center_x(lane), 0.22) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(self, "rotation", direction * 0.16, 0.11) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.chain().tween_property(self, "rotation", 0.0, 0.18) \
			.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func cheer() -> void:
	var tw := _new_tween()
	tw.set_loops(3)
	tw.tween_property(self, "rotation", 0.35, 0.16).set_trans(Tween.TRANS_SINE)
	tw.tween_property(self, "rotation", -0.35, 0.32).set_trans(Tween.TRANS_SINE)
	tw.tween_property(self, "rotation", 0.0, 0.16).set_trans(Tween.TRANS_SINE)


func crash() -> void:
	var tw := _new_tween()
	tw.tween_property(self, "rotation", 0.5, 0.12)
	tw.tween_property(self, "rotation", -0.35, 0.18)
	tw.tween_property(self, "rotation", 0.0, 0.25).set_trans(Tween.TRANS_ELASTIC)


func drive_away() -> void:
	var tw := _new_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "position:y", -320.0, 1.6) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(self, "rotation", TAU * 2.0, 1.6)


func fall_down() -> void:
	var tw := _new_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "position:y", ThemeMM.VIEW_H + 320.0, 1.4) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(self, "rotation", 0.9, 1.4)


func _process(delta: float) -> void:
	_t += delta
	_drift = maxf(0.0, _drift - delta * 1.6)
	queue_redraw()


func _draw() -> void:
	# Halo neonn sous la voiture
	var glow: Color = ThemeMM.LANE_COLORS[lane]
	draw_set_transform(Vector2(0, 14), 0.0, Vector2(1.5, 0.62))
	draw_circle(Vector2.ZERO, 52.0, Color(glow.r, glow.g, glow.b, 0.20))
	draw_circle(Vector2.ZERO, 36.0, Color(glow.r, glow.g, glow.b, 0.25))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Trainees de lumiere pendant le derapage
	if _drift > 0.01:
		for sx in [-1.0, 1.0]:
			var trail := PackedVector2Array([
				Vector2(sx * 38.0, 60.0),
				Vector2(sx * 44.0, 60.0),
				Vector2(sx * 30.0, 60.0 + 120.0 * _drift),
				Vector2(sx * 22.0, 60.0 + 120.0 * _drift),
			])
			draw_colored_polygon(trail, Color(glow.r, glow.g, glow.b, 0.35 * _drift))

	CarShape.body(self, ThemeMM.ROSE)
	CarShape.lights(self)

	# Bande de course et decal "5" sur le capot
	draw_rect(Rect2(-5, -70, 10, 48), Color(1, 1, 1, 0.85))
	draw_string(_font, Vector2(-34, -34), "5", HORIZONTAL_ALIGNMENT_CENTER,
			68, 40, Color(0, 0, 0, 0.4))
	draw_string(_font, Vector2(-36, -36), "5", HORIZONTAL_ALIGNMENT_CENTER,
			68, 40, Color(1, 1, 1, 0.95))

	# Fumee de pneu pendant le derapage
	if _drift > 0.01:
		for sx in [-1.0, 1.0]:
			for i in range(3):
				var r := 8.0 + i * 5.0 + (1.0 - _drift) * 10.0
				var pos := Vector2(sx * 42.0 + sin(_t * 20.0 + i) * 4.0,
						58.0 + i * 12.0 * _drift)
				draw_circle(pos, r, Color(0.85, 0.85, 0.9, 0.20 * _drift))
