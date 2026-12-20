class_name ParallaxFX
extends Node2D
## Oiseaux et drones qui traversent au premier plan pour l'effet de parallaxe.
## Silhouettes sombres et grandes, elles passent devant toute la scène.

var _entities: Array = []
var _timer := 2.0
var _t := 0.0


func _ready() -> void:
	z_index = 60


func _process(delta: float) -> void:
	_t += delta
	_timer -= delta
	if _timer <= 0.0:
		_spawn()
		_timer = randf_range(2.4, 5.0)
	for e in _entities.duplicate():
		e["pos"] += e["vel"] * delta
		e["phase"] += delta
		if e["pos"].x < -160.0 or e["pos"].x > ThemeMM.VIEW_W + 160.0:
			_entities.erase(e)
	queue_redraw()


func _spawn() -> void:
	var from_left := randf() < 0.5
	var x: float = -120.0 if from_left else ThemeMM.VIEW_W + 120.0
	var dir: float = 1.0 if from_left else -1.0
	if randf() < 0.55:
		# Petit groupe d'oiseaux en formation
		var n := randi() % 2 + 2
		for i in range(n):
			_entities.append({
				"kind": "bird",
				"pos": Vector2(x - dir * i * 46.0, randf_range(140.0, 620.0) + i * 26.0),
				"vel": Vector2(dir * randf_range(320.0, 430.0), 0.0),
				"phase": randf() * TAU,
				"scale": randf_range(0.8, 1.2),
			})
	else:
		_entities.append({
			"kind": "drone",
			"pos": Vector2(x, randf_range(120.0, 700.0)),
			"vel": Vector2(dir * randf_range(210.0, 300.0), 0.0),
			"phase": randf() * TAU,
			"scale": randf_range(0.9, 1.3),
		})


func _draw() -> void:
	for e in _entities:
		if e["kind"] == "bird":
			_draw_bird(e)
		else:
			_draw_drone(e)


func _draw_bird(e: Dictionary) -> void:
	var pos: Vector2 = e["pos"]
	var s: float = e["scale"]
	var flap := sin(e["phase"] * 9.0) * 0.6
	var color := Color(0.03, 0.03, 0.06, 0.9)
	var dir: float = signf(e["vel"].x)
	# Corps
	draw_set_transform(pos, 0.0, Vector2(s * dir, s))
	draw_circle(Vector2.ZERO, 7.0, color)
	draw_colored_polygon(PackedVector2Array([
		Vector2(6, -2), Vector2(16, 0), Vector2(6, 3),
	]), color)
	# Ailes qui battent
	for sy in [-1.0, 1.0]:
		var wing := PackedVector2Array([
			Vector2(-2, sy * 3),
			Vector2(-14, sy * (10.0 + 12.0 * flap)),
			Vector2(4, sy * 5),
		])
		draw_colored_polygon(wing, color)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_drone(e: Dictionary) -> void:
	var pos: Vector2 = e["pos"]
	var s: float = e["scale"]
	var dark := Color(0.05, 0.05, 0.09, 0.92)
	draw_set_transform(pos, sin(e["phase"] * 2.0) * 0.08, Vector2(s, s))
	# Bras et rotors
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			var rotor := Vector2(sx * 20.0, sy * 14.0)
			draw_line(Vector2.ZERO, rotor, dark, 4.0)
			draw_circle(rotor, 11.0, Color(0.2, 0.2, 0.3, 0.35))
			draw_arc(rotor, 11.0, 0.0, TAU, 20, dark, 2.0)
	# Corps
	draw_rect(Rect2(-12, -8, 24, 16), dark)
	draw_circle(Vector2(0, 6), 4.0, Color("#1a1a26"))
	# LED clignotante
	var blink := fmod(e["phase"] * 2.0, 1.0)
	var led := Color(1, 0.25, 0.3) if blink < 0.5 else Color(0.3, 1, 0.5)
	draw_circle(Vector2(0, -10), 3.0, led)
	draw_circle(Vector2(0, -10), 7.0, Color(led.r, led.g, led.b, 0.25))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
