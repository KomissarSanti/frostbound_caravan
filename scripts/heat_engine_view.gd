extends Control

var status := "STABLE"
var ring_text := ""

var colors := {
	"bg": Color("#13202a"),
	"outer": Color("#315568"),
	"work": Color("#467486"),
	"core": Color("#d86f42"),
	"hot": Color("#ffd07a"),
	"storm": Color("#d8edf5"),
	"danger": Color("#d95c5c"),
	"text": Color("#edf4f6")
}

func set_engine_state(new_status: String, new_ring_text: String) -> void:
	status = new_status
	ring_text = new_ring_text
	queue_redraw()

func _draw() -> void:
	var size := get_rect().size
	var center := size * 0.5
	var radius := minf(size.x, size.y) * 0.42

	draw_circle(center, radius, colors["outer"])
	draw_arc(center, radius, 0.0, TAU, 96, colors["storm"], 3.0)
	draw_circle(center, radius * 0.68, colors["work"])
	draw_circle(center, radius * 0.38, colors["core"])
	draw_circle(center, radius * 0.18, colors["hot"])

	var pulse_color: Color = colors["hot"]
	if status == "WHITEOUT":
		pulse_color = colors["storm"]
	elif status == "FAILING" or status == "PANIC" or status == "DESPAIR":
		pulse_color = colors["danger"]
	elif status == "COLD":
		pulse_color = colors["work"]

	draw_arc(center, radius * 0.50, -PI * 0.2, PI * 1.35, 64, pulse_color, 8.0)
	draw_arc(center, radius * 0.25, PI * 0.65, PI * 2.05, 64, pulse_color, 6.0)

	for i in range(10):
		var angle := TAU * float(i) / 10.0
		var a := center + Vector2(cos(angle), sin(angle)) * radius * 0.76
		var b := center + Vector2(cos(angle), sin(angle)) * radius * 0.95
		draw_line(a, b, colors["storm"], 2.0)

	var font := get_theme_default_font()
	if font:
		var label := status
		var font_size := 30
		var text_size := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
		draw_string(font, center - Vector2(text_size.x * 0.5, -radius * 0.08), label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, colors["text"])
