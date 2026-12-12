extends Control
## Vertical pleasure meter: pink/red fill, gold frame, smooth motion, colour shifts with level.

const GOLD := Color("#f5c242")

var shown := 50.0
var target := 50.0
var pulse := 0.0

func set_value(v: float) -> void:
    if absf(v - target) > 0.5:
        pulse = 1.0
    target = v

func _process(d: float) -> void:
    shown = lerpf(shown, target, clampf(d * 6.0, 0.0, 1.0))
    pulse = maxf(pulse - d * 3.0, 0.0)
    queue_redraw()

func _draw() -> void:
    var w := size.x
    var h := size.y
    var frame := StyleBoxFlat.new()
    frame.bg_color = Color("#5a0a24")
    frame.border_color = GOLD.lightened(pulse * 0.4)
    frame.set_border_width_all(6)
    frame.set_corner_radius_all(int(w * 0.5))
    draw_style_box(frame, Rect2(0, 0, w, h))
    var pad := 14.0
    var ih := (h - pad * 2.0) * clampf(shown / 100.0, 0.0, 1.0)
    if ih > 1.0:
        var col := Color("#ff4d8d")
        if shown < 25.0:
            col = Color("#ff2a3d")
        elif shown > 80.0:
            col = Color("#ffb347")
        var fill := StyleBoxFlat.new()
        fill.bg_color = col.lightened(pulse * 0.35)
        fill.set_corner_radius_all(int((w - pad * 2.0) * 0.5))
        draw_style_box(fill, Rect2(pad, h - pad - ih, w - pad * 2.0, ih))
        draw_rect(Rect2(pad + 8.0, h - pad - ih + 10.0, 8.0, maxf(ih - 20.0, 0.0)), Color(1, 1, 1, 0.35))
    for i in range(1, 4):
        var y := h * float(i) / 4.0
        draw_line(Vector2(pad, y), Vector2(pad + 10.0, y), GOLD, 2.0)
