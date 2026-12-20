class_name HitFX
extends Node2D
## Effet de impact sur la bonne reponse : anneau d'energie expansif
## et etincelles qui partent en etoile.

var color := Color.WHITE
var _t := 0.0
var _duration := 0.75
var _sparks: Array = []


func setup(p_color: Color) -> void:
	color = p_color
	for i in range(12):
		var angle := randf() * TAU
		_sparks.append({
			"dir": Vector2(cos(angle), sin(angle)),
			"speed": randf_range(120.0, 260.0),
			"size": randf_range(2.0, 4.5),
		})


func _process(delta: float) -> void:
	_t += delta
	if _t >= _duration:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var k := _t / _duration
	var fade := 1.0 - k
	# Anneaux d'energie expansifs (3 cercles, dont un plus large)
	var radius := 24.0 + 150.0 * k
	draw_arc(Vector2.ZERO, radius * 1.35, 0.0, TAU, 56,
			Color(color.r, color.g, color.b, 0.35 * fade), 4.0 * fade + 1.0)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48,
			Color(color.r, color.g, color.b, 0.8 * fade), 7.0 * fade + 1.0)
	draw_arc(Vector2.ZERO, radius * 0.72, 0.0, TAU, 40,
			Color(1, 1, 1, 0.5 * fade), 3.0 * fade + 1.0)
	# Disque central qui s'estompe
	draw_circle(Vector2.ZERO, 30.0 * (1.0 - k), Color(color.r, color.g, color.b, 0.35 * fade))
	# Etincelles en etoile
	for s in _sparks:
		var pos: Vector2 = s["dir"] * (20.0 + s["speed"] * _t)
		var spark_color := Color(1.0, 0.95, 0.6, fade) if s["size"] > 3.0 \
				else Color(color.r, color.g, color.b, fade)
		draw_line(pos, pos - s["dir"] * 10.0 * fade, spark_color, s["size"] * fade + 0.5)
		draw_circle(pos, s["size"] * 0.6 * fade, spark_color)
