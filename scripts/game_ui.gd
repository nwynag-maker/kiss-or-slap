extends CanvasLayer
## Mobile portrait UI built in code: meter, buttons, power bar, pause and game over.

const Gfx = preload("res://scripts/gfx.gd")
const MeterBar = preload("res://scripts/meter_bar.gd")

signal kiss_pressed
signal slap_pressed
signal pause_pressed
signal resume_pressed
signal restart_pressed
signal quality_pressed

const PINK := Color("#ff2f78")
const DEEP := Color("#6b0f2a")
const GOLD := Color("#f5c242")
const RED := Color("#d4143c")

var root: Control
var meter: Control
var pct_label: Label
var score_label: Label
var mood_label: Label
var bubble: Label
var power_bar: ProgressBar
var kiss_btn: Button
var slap_btn: Button
var pause_btn: Button
var banner_label: Label
var over_panel: Control
var over_score: Label
var over_best: Label
var pause_panel: Control
var quality_btn: Button
var protected: Array = []

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    layer = 10
    root = Control.new()
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(root)
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _build_meter()
    _build_top()
    _build_bottom()
    _build_overlays()

# ---------- helpers ----------
func _place(c: Control, a: Vector4, o: Vector4) -> void:
    c.anchor_left = a.x
    c.anchor_top = a.y
    c.anchor_right = a.z
    c.anchor_bottom = a.w
    c.offset_left = o.x
    c.offset_top = o.y
    c.offset_right = o.z
    c.offset_bottom = o.w

func _sb(bg: Color, radius := 60, bw := 5) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = bg
    s.border_color = GOLD
    s.set_border_width_all(bw)
    s.set_corner_radius_all(radius)
    s.shadow_color = Color(0, 0, 0, 0.35)
    s.shadow_size = 6
    s.shadow_offset = Vector2(0, 4)
    return s

func _style_button(b: Button, bg: Color, fs := 44, radius := 60) -> void:
    b.add_theme_stylebox_override("normal", _sb(bg, radius))
    b.add_theme_stylebox_override("hover", _sb(bg.lightened(0.1), radius))
    b.add_theme_stylebox_override("pressed", _sb(bg.darkened(0.2), radius))
    b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
    b.add_theme_font_size_override("font_size", fs)
    for n in ["font_color", "font_hover_color", "font_pressed_color"]:
        b.add_theme_color_override(n, Color.WHITE)
    b.add_theme_color_override("font_outline_color", DEEP)
    b.add_theme_constant_override("outline_size", 8)

func _lbl(text: String, fs: int, col := Color.WHITE) -> Label:
    var l := Label.new()
    l.text = text
    l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    l.add_theme_font_size_override("font_size", fs)
    l.add_theme_color_override("font_color", col)
    l.add_theme_color_override("font_outline_color", DEEP)
    l.add_theme_constant_override("outline_size", 8)
    l.mouse_filter = Control.MOUSE_FILTER_IGNORE
    return l

func _btn(text: String, bg: Color, w: float, h: float, fs := 44) -> Button:
    var b := Button.new()
    b.text = text
    b.custom_minimum_size = Vector2(w, h)
    b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    _style_button(b, bg, fs)
    return b

# ---------- build ----------
func _build_meter() -> void:
    meter = MeterBar.new()
    meter.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _place(meter, Vector4(0, 0.2, 0, 0.6), Vector4(26, 0, 96, 0))
    root.add_child(meter)
    var heart := TextureRect.new()
    heart.texture = Gfx.heart_tex(Color("#ff3d86"), GOLD)
    heart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    heart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    heart.mouse_filter = Control.MOUSE_FILTER_IGNORE
    heart.position = Vector2(-14, -84)
    heart.size = Vector2(98, 92)
    meter.add_child(heart)
    pct_label = _lbl("50%", 28)
    var sb := _sb(DEEP, 24, 4)
    pct_label.add_theme_stylebox_override("normal", sb)
    _place(pct_label, Vector4(0, 1, 1, 1), Vector4(-14, 8, 14, 56))
    meter.add_child(pct_label)

func _build_top() -> void:
    score_label = _lbl("ROUND 1   SCORE 0", 32, GOLD)
    _place(score_label, Vector4(0.15, 0, 0.85, 0), Vector4(0, 22, 0, 70))
    root.add_child(score_label)
    mood_label = _lbl("", 26, Color("#ffe9f1"))
    _place(mood_label, Vector4(0.04, 0, 0.96, 0), Vector4(0, 72, 0, 112))
    root.add_child(mood_label)
    bubble = _lbl("KISS OR SLAP?", 32, DEEP)
    var bsb := _sb(Color("#fff3f8"), 28, 4)
    bsb.set_content_margin_all(10)
    bubble.add_theme_stylebox_override("normal", bsb)
    bubble.add_theme_color_override("font_outline_color", Color.WHITE)
    bubble.add_theme_constant_override("outline_size", 0)
    bubble.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    _place(bubble, Vector4(0.15, 0, 0.85, 0), Vector4(0, 122, 0, 190))
    root.add_child(bubble)
    pause_btn = _btn("II", RED, 84, 84, 40)
    _style_button(pause_btn, RED, 40, 42)
    _place(pause_btn, Vector4(1, 0, 1, 0), Vector4(-108, 24, -24, 108))
    pause_btn.pressed.connect(func(): pause_pressed.emit())
    root.add_child(pause_btn)
    protected.append(pause_btn)
    banner_label = _lbl("", 56, GOLD)
    banner_label.visible = false
    banner_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    _place(banner_label, Vector4(0.05, 0.4, 0.95, 0.4), Vector4(0, -80, 0, 80))
    root.add_child(banner_label)

func _build_bottom() -> void:
    var pl := _lbl("POWER", 24)
    _place(pl, Vector4(0.18, 1, 0.82, 1), Vector4(0, -296, 0, -262))
    root.add_child(pl)
    power_bar = ProgressBar.new()
    power_bar.min_value = 0.0
    power_bar.max_value = 1.0
    power_bar.show_percentage = false
    power_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
    power_bar.add_theme_stylebox_override("background", _sb(DEEP, 20, 3))
    var fill := StyleBoxFlat.new()
    fill.bg_color = PINK
    fill.set_corner_radius_all(20)
    power_bar.add_theme_stylebox_override("fill", fill)
    _place(power_bar, Vector4(0.18, 1, 0.82, 1), Vector4(0, -260, 0, -230))
    root.add_child(power_bar)
    kiss_btn = _btn("KISS", PINK, 200, 100, 46)
    kiss_btn.icon = Gfx.heart_tex(Color("#ff9ec4"), Color.WHITE)
    kiss_btn.expand_icon = true
    kiss_btn.add_theme_constant_override("icon_max_width", 56)
    _place(kiss_btn, Vector4(0.05, 1, 0.48, 1), Vector4(0, -206, 0, -96))
    kiss_btn.pressed.connect(func(): kiss_pressed.emit())
    root.add_child(kiss_btn)
    slap_btn = _btn("SLAP", PINK, 200, 100, 46)
    slap_btn.icon = Gfx.star_tex(Color("#ffe14d"), Color("#c2410c"), 9)
    slap_btn.expand_icon = true
    slap_btn.add_theme_constant_override("icon_max_width", 56)
    _place(slap_btn, Vector4(0.52, 1, 0.95, 1), Vector4(0, -206, 0, -96))
    slap_btn.pressed.connect(func(): slap_pressed.emit())
    root.add_child(slap_btn)
    protected.append(kiss_btn)
    protected.append(slap_btn)

func _make_overlay(title: String, title_col: Color) -> Array:
    var panel := Control.new()
    panel.mouse_filter = Control.MOUSE_FILTER_STOP
    panel.visible = false
    root.add_child(panel)
    panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var dim := ColorRect.new()
    dim.color = Color(0.2, 0.0, 0.08, 0.72)
    dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
    panel.add_child(dim)
    dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var box := VBoxContainer.new()
    box.alignment = BoxContainer.ALIGNMENT_CENTER
    box.add_theme_constant_override("separation", 22)
    _place(box, Vector4(0.1, 0.25, 0.9, 0.75), Vector4.ZERO)
    panel.add_child(box)
    box.add_child(_lbl(title, 84, title_col))
    return [panel, box]

func _build_overlays() -> void:
    var o := _make_overlay("GAME OVER", Color("#ff4d6d"))
    over_panel = o[0]
    var box: VBoxContainer = o[1]
    over_score = _lbl("Score 0", 44, GOLD)
    over_best = _lbl("Best 0", 34)
    box.add_child(over_score)
    box.add_child(over_best)
    var retry := _btn("RETRY", PINK, 360, 110, 52)
    retry.pressed.connect(func(): restart_pressed.emit())
    box.add_child(retry)

    var p := _make_overlay("PAUSED", GOLD)
    pause_panel = p[0]
    var pbox: VBoxContainer = p[1]
    var resume := _btn("RESUME", PINK, 360, 100, 46)
    resume.pressed.connect(func(): resume_pressed.emit())
    pbox.add_child(resume)
    var restart := _btn("RESTART", RED, 360, 100, 46)
    restart.pressed.connect(func(): restart_pressed.emit())
    pbox.add_child(restart)
    quality_btn = _btn("Quality: Medium", Color("#9d2a57"), 360, 90, 34)
    quality_btn.pressed.connect(func(): quality_pressed.emit())
    pbox.add_child(quality_btn)

# ---------- public API ----------
func is_over_ui(pos: Vector2) -> bool:
    if over_panel.visible or pause_panel.visible:
        return true
    for c: Control in protected:
        if c.is_visible_in_tree() and c.get_global_rect().has_point(pos):
            return true
    return false

func set_meter(v: float) -> void:
    meter.set_value(v)
    pct_label.text = "%d%%" % int(round(v))

func set_status(round_no: int, score: int, combo: int) -> void:
    var s := "ROUND %d   SCORE %d" % [round_no, score]
    if combo > 1:
        s += "   x%d" % combo
    score_label.text = s

func set_mood_text(t: String) -> void:
    mood_label.text = t

func say(t: String) -> void:
    bubble.text = t
    bubble.modulate.a = 0.0
    create_tween().tween_property(bubble, "modulate:a", 1.0, 0.15)

func set_power(v: float) -> void:
    power_bar.value = v

func set_slap_armed(on: bool) -> void:
    var bg := Color("#ff9d00") if on else PINK
    slap_btn.text = "SWIPE!" if on else "SLAP"
    _style_button(slap_btn, bg, 46)

func banner(text: String) -> void:
    banner_label.text = text
    banner_label.visible = true
    banner_label.modulate.a = 1.0
    banner_label.scale = Vector2(0.6, 0.6)
    banner_label.pivot_offset = banner_label.size * 0.5
    var tw := create_tween()
    tw.tween_property(banner_label, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
    tw.tween_interval(1.6)
    tw.tween_property(banner_label, "modulate:a", 0.0, 0.3)
    tw.tween_callback(func(): banner_label.visible = false)

func show_game_over(score: int, best: int) -> void:
    over_score.text = "Score %d" % score
    over_best.text = "Best %d" % best
    over_panel.visible = true

func hide_game_over() -> void:
    over_panel.visible = false

func show_pause(on: bool) -> void:
    pause_panel.visible = on

func set_quality_text(t: String) -> void:
    quality_btn.text = "Quality: " + t
