class_name FancyButton
extends Button
## Bouton avec epaisseur (reflet, lumiere, ombre), son et animation de clic.

var base_color: Color = ThemeMM.ROSE
var font_size := 40
var glow := false

var _sfx: AudioStreamPlayer
var _gloss: TextureRect
var _t := 0.0


static func create(text: String, color: Color, pos: Vector2, size: Vector2, p_font_size := 40) -> FancyButton:
	var b := FancyButton.new()
	b.text = text
	b.base_color = color
	b.font_size = p_font_size
	b.position = pos
	b.size = size
	return b


func _ready() -> void:
	focus_mode = Control.FOCUS_NONE
	add_theme_font_override("font", ThemeMM.FONT_UI_BOLD)
	add_theme_font_size_override("font_size", font_size)
	add_theme_color_override("font_color", ThemeMM.BLANC)
	add_theme_color_override("font_hover_color", ThemeMM.BLANC)
	add_theme_color_override("font_pressed_color", ThemeMM.BLANC)
	pivot_offset = size / 2.0

	var normal := _make_style(0.0)
	add_theme_stylebox_override("normal", normal)
	add_theme_stylebox_override("hover", _make_style(0.12))
	add_theme_stylebox_override("focus", _make_style(0.12))
	var pressed := _make_style(-0.12)
	pressed.shadow_offset = Vector2(0, 1)
	pressed.content_margin_top += 4
	add_theme_stylebox_override("pressed", pressed)

	_gloss = TextureRect.new()
	var grad := Gradient.new()
	grad.set_color(0, Color(1, 1, 1, 0.34))
	grad.set_color(1, Color(1, 1, 1, 0.0))
	var gtex := GradientTexture2D.new()
	gtex.gradient = grad
	gtex.fill_from = Vector2(0, 0)
	gtex.fill_to = Vector2(1, 1)
	_gloss.texture = gtex
	_gloss.position = Vector2(8, 6)
	_gloss.size = Vector2(size.x - 16, size.y * 0.44)
	_gloss.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_gloss)

	_sfx = AudioStreamPlayer.new()
	_sfx.stream = load("res://assets/sounds/click.wav")
	_sfx.volume_db = -12.0
	add_child(_sfx)

	connect("pressed", _on_pressed)


func _make_style(lighten: float) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	var c := base_color.lightened(maxf(0.0, lighten)) if lighten > 0.0 else base_color.darkened(-lighten)
	style.bg_color = c
	style.set_corner_radius_all(int(size.y / 2.6))
	style.set_border_width_all(3)
	style.border_color = Color(1, 1, 1, 0.35)
	style.shadow_color = Color(0, 0, 0, 0.45)
	style.shadow_size = 10
	style.shadow_offset = Vector2(4, 6)
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	return style


func _on_pressed() -> void:
	_sfx.play()
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector2(0.93, 0.93), 0.06)
	tw.tween_property(self, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _process(delta: float) -> void:
	if glow and is_inside_tree():
		_t += delta
		var k := 0.5 + 0.5 * sin(_t * 3.4)
		modulate = Color(1.0 + 0.18 * k, 1.0 + 0.18 * k, 1.0 + 0.18 * k)


func pulse_glow() -> void:
	glow = true
