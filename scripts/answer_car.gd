class_name AnswerCar
extends Node2D
## Voiture-reponse qui descend la route avec un numero sur le toit.
## Une seule porte la bonne reponse ; les autres sont a eviter.

var lane := 0
var label_text := ""
var is_correct := false
var speed := 300.0
var resolved := false
var passed := false

var _font: Font = ThemeMM.FONT_UI_BOLD
var _t := 0.0


func setup(p_lane: int, p_label: String, p_correct: bool, p_speed: float) -> void:
	lane = p_lane
	label_text = p_label
	is_correct = p_correct
	speed = p_speed
	position = Vector2(ThemeMM.lane_center_x(lane), ThemeMM.SPAWN_Y)


func advance(delta: float) -> void:
	position.y += speed * delta
	_t += delta
	queue_redraw()


func collect() -> void:
	resolved = true
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "scale", Vector2(1.5, 1.5), 0.25)
	tw.tween_property(self, "modulate", Color(1.6, 1.6, 1.6, 0.0), 0.35)
	tw.chain().tween_callback(queue_free)


func explode() -> void:
	resolved = true
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "rotation", randf_range(-1.2, 1.2), 0.5)
	tw.tween_property(self, "modulate:a", 0.0, 0.6)
	tw.chain().tween_callback(queue_free)


func fade_away() -> void:
	resolved = true
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.3)
	tw.chain().tween_callback(queue_free)


func _draw() -> void:
	var color: Color = ThemeMM.LANE_COLORS[lane]
	CarShape.body(self, color)
	CarShape.lights(self)

	# Numero bien visible sur le toit (ombre puis texte)
	var font_size := 52 if label_text.length() <= 2 else 42
	draw_string(_font, Vector2(-ThemeMM.LANE_W / 2.0 + 2.0, 40.0), label_text,
			HORIZONTAL_ALIGNMENT_CENTER, ThemeMM.LANE_W, font_size, Color(0, 0, 0, 0.5))
	draw_string(_font, Vector2(-ThemeMM.LANE_W / 2.0, 38.0), label_text,
			HORIZONTAL_ALIGNMENT_CENTER, ThemeMM.LANE_W, font_size, Color(1, 1, 1, 1))

	# Petite lumiere clignotante sur le capot, identique pour toutes les voitures.
	if not resolved:
		var blink := 0.5 + 0.5 * sin(_t * 6.0)
		draw_circle(Vector2(0, -60), 4.0, Color(1, 0.9, 0.5, 0.4 + 0.4 * blink))
