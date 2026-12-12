extends Node3D
## Procedural placeholder character (modest modern outfit, long brown hair, brown eyes).
## Replace by a GLB later: keep the public API (set_expression, react_slap, kiss_anim...).

const Gfx = preload("res://scripts/gfx.gd")

const BASE_Z := -0.8
const SKIN := Color("#f1b392")
const HAIR := Color("#5a3220")
const HAIR_DARK := Color("#3f2216")
const SWEATER := Color("#d94a73")
const CREAM := Color("#fff1e0")
const GOLD := Color("#f5c242")
const JEANS := Color("#4a5d8f")
const EYE_X := 0.05
const EYE_Y := 0.16
const BROW_Y := 0.215

const EXPR := {
    "neutral": {"brow": 0.05, "brow_y": 0.0, "lid": 0.0, "lip": Vector3(0.05, 0.014, 0.03), "inner": Vector3(0.001, 0.001, 0.001), "blush": 0.25, "lipc": Color("#d9647a"), "tilt": 0.0, "tears": 0.0},
    "happy": {"brow": -0.08, "brow_y": 0.006, "lid": 0.25, "lip": Vector3(0.075, 0.03, 0.03), "inner": Vector3(0.06, 0.022, 0.026), "blush": 0.6, "lipc": Color("#e0566f"), "tilt": 0.06, "tears": 0.0},
    "surprised": {"brow": -0.1, "brow_y": 0.025, "lid": 0.0, "lip": Vector3(0.034, 0.04, 0.03), "inner": Vector3(0.022, 0.03, 0.026), "blush": 0.3, "lipc": Color("#d9647a"), "tilt": 0.0, "tears": 0.0},
    "angry": {"brow": 0.5, "brow_y": -0.012, "lid": 0.3, "lip": Vector3(0.048, 0.012, 0.03), "inner": Vector3(0.001, 0.001, 0.001), "blush": 0.45, "lipc": Color("#b84a60"), "tilt": -0.04, "tears": 0.0},
    "sad": {"brow": -0.45, "brow_y": 0.0, "lid": 0.35, "lip": Vector3(0.04, 0.014, 0.03), "inner": Vector3(0.001, 0.001, 0.001), "blush": 0.35, "lipc": Color("#c9586e"), "tilt": 0.1, "tears": 0.0},
    "crying": {"brow": -0.5, "brow_y": 0.0, "lid": 0.7, "lip": Vector3(0.06, 0.03, 0.03), "inner": Vector3(0.05, 0.024, 0.026), "blush": 0.7, "lipc": Color("#c9586e"), "tilt": 0.12, "tears": 1.0},
    "kissing": {"brow": -0.05, "brow_y": 0.004, "lid": 1.0, "lip": Vector3(0.03, 0.028, 0.045), "inner": Vector3(0.001, 0.001, 0.001), "blush": 0.8, "lipc": Color("#e2314f"), "tilt": 0.08, "tears": 0.0},
}

var body: Node3D
var head: Node3D
var brow_l: MeshInstance3D
var brow_r: MeshInstance3D
var lid_l: MeshInstance3D
var lid_r: MeshInstance3D
var lip: MeshInstance3D
var inner: MeshInstance3D
var lip_mat: StandardMaterial3D
var blush_mat: StandardMaterial3D
var tear_l: MeshInstance3D
var tear_r: MeshInstance3D
var stars: Node3D

var cur := {}
var tgt := {}
var expr_name := "neutral"
var t := 0.0
var blink := 0.0
var blinking := false
var blink_timer := 2.5
var hit_yaw := 0.0
var kick_tween: Tween
var kiss_tween: Tween
var seq_token := 0

func _ready() -> void:
    position = Vector3(0, 0, BASE_Z)
    cur = EXPR["neutral"].duplicate()
    tgt = EXPR["neutral"].duplicate()
    _build()

func _build() -> void:
    body = Node3D.new()
    add_child(body)
    # Modest outfit: high-neck sweater, long sleeves, jeans.
    Gfx.ball(body, Vector3(0.40, 0.62, 0.24), Vector3(0, 1.18, 0), SWEATER)
    Gfx.cyl(body, 0.06, 0.08, Vector3(0, 1.45, 0), CREAM)
    Gfx.ball(self, Vector3(0.36, 0.5, 0.22), Vector3(0, 0.75, 0), JEANS)
    Gfx.ball(body, Vector3(0.34, 0.62, 0.14), Vector3(0, 1.25, -0.11), HAIR)
    for sx in [-1.0, 1.0]:
        Gfx.ball(body, Vector3(0.12, 0.5, 0.12), Vector3(sx * 0.235, 1.12, 0.0), SWEATER)
        Gfx.ball(body, Vector3(0.075, 0.09, 0.075), Vector3(sx * 0.24, 0.85, 0.02), SKIN)

    head = Node3D.new()
    head.position = Vector3(0, 1.5, 0)
    add_child(head)
    Gfx.ball(head, Vector3(0.26, 0.31, 0.27), Vector3(0, 0.13, 0), SKIN, 0.6)
    Gfx.ball(head, Vector3(0.29, 0.34, 0.29), Vector3(0, 0.15, -0.045), HAIR)
    for sx in [-1.0, 1.0]:
        Gfx.ball(head, Vector3(0.07, 0.38, 0.1), Vector3(sx * 0.14, -0.02, -0.02), HAIR)
        var bang := Gfx.ball(head, Vector3(0.12, 0.06, 0.08), Vector3(sx * 0.055, 0.255, 0.07), HAIR)
        bang.rotation.z = -sx * 0.5
        Gfx.torus(head, 0.026, 0.033, Vector3(sx * 0.135, 0.04, 0.03), GOLD)
    # Red hair bow
    Gfx.ball(head, Vector3(0.05, 0.04, 0.03), Vector3(0.115, 0.255, 0.05), Color("#e11d48"))
    Gfx.ball(head, Vector3(0.05, 0.04, 0.03), Vector3(0.16, 0.235, 0.05), Color("#e11d48"))
    # Eyes
    for sx in [-1.0, 1.0]:
        var x: float = sx * EYE_X
        Gfx.ball(head, Vector3(0.055, 0.06, 0.035), Vector3(x, EYE_Y, 0.115), Color.WHITE, 0.3)
        Gfx.ball(head, Vector3(0.036, 0.04, 0.02), Vector3(x, EYE_Y, 0.126), Color("#6b3a1f"), 0.3)
        Gfx.ball(head, Vector3(0.018, 0.02, 0.012), Vector3(x, EYE_Y, 0.13), Color("#1b0e08"), 0.2)
        Gfx.ball(head, Vector3(0.008, 0.008, 0.006), Vector3(x + 0.008, EYE_Y + 0.01, 0.138), Color.WHITE, 0.1)
        var lid := Gfx.ball(head, Vector3(0.062, 0.001, 0.045), Vector3(x, EYE_Y + 0.034, 0.122), SKIN, 0.6)
        var brow := Gfx.box(head, Vector3(0.062, 0.014, 0.012), Vector3(x, BROW_Y, 0.108), HAIR_DARK)
        if sx < 0.0:
            lid_l = lid
            brow_l = brow
        else:
            lid_r = lid
            brow_r = brow
    Gfx.ball(head, Vector3(0.028, 0.03, 0.035), Vector3(0, 0.1, 0.13), SKIN.darkened(0.05), 0.6)
    # Mouth
    lip = Gfx.ball(head, Vector3(0.05, 0.014, 0.03), Vector3(0, 0.045, 0.106), Color("#d9647a"), 0.4)
    lip_mat = StandardMaterial3D.new()
    lip_mat.roughness = 0.4
    lip.material_override = lip_mat
    inner = Gfx.ball(head, Vector3(0.001, 0.001, 0.001), Vector3(0, 0.045, 0.11), Color("#5a0f1f"), 0.5)
    # Blush
    blush_mat = StandardMaterial3D.new()
    blush_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    blush_mat.albedo_color = Color(1, 0.42, 0.52, 0.25)
    for sx in [-1.0, 1.0]:
        var b := Gfx.ball(head, Vector3(0.045, 0.028, 0.012), Vector3(sx * 0.075, 0.07, 0.1), Color.WHITE)
        b.material_override = blush_mat
    # Cartoon tears (shown when crying)
    tear_l = Gfx.ball(head, Vector3(0.016, 0.03, 0.012), Vector3(-0.06, 0.12, 0.118), Color("#8fd3ff"), 0.1)
    tear_r = Gfx.ball(head, Vector3(0.016, 0.03, 0.012), Vector3(0.06, 0.12, 0.118), Color("#8fd3ff"), 0.1)
    tear_l.visible = false
    tear_r.visible = false
    # Dizzy stars
    stars = Node3D.new()
    stars.position = Vector3(0, 0.38, 0)
    stars.visible = false
    head.add_child(stars)
    var st := Gfx.star_tex(Color("#ffe14d"), Color("#c2410c"))
    for i in 3:
        var a := TAU * float(i) / 3.0
        Gfx.sprite(stars, st, 0.07, Vector3(cos(a) * 0.12, 0.0, sin(a) * 0.12))

func _process(d: float) -> void:
    t += d
    var w := 1.0 - exp(-d * 12.0)
    for k in tgt.keys():
        cur[k] = lerp(cur[k], tgt[k], w)
    if not blinking:
        blink_timer -= d
        if blink_timer <= 0.0:
            blink_timer = randf_range(2.0, 5.0)
            _blink()
    var lid_amt := maxf(float(cur["lid"]), blink)
    for lid: MeshInstance3D in [lid_l, lid_r]:
        lid.position.y = EYE_Y + 0.034 * (1.0 - lid_amt)
        lid.scale.y = lerpf(0.001, 0.072, lid_amt)
    brow_l.rotation.z = -float(cur["brow"])
    brow_r.rotation.z = float(cur["brow"])
    var by := BROW_Y + float(cur["brow_y"])
    brow_l.position.y = by
    brow_r.position.y = by
    var ls: Vector3 = cur["lip"]
    lip.scale = ls
    lip.position = Vector3(0, 0.045, 0.106 + (ls.z - 0.03) * 0.5)
    var ins: Vector3 = cur["inner"]
    inner.scale = ins
    var front := lip.position.z + ls.z * 0.5
    inner.position = Vector3(0, 0.045, front + 0.002 - ins.z * 0.5)
    lip_mat.albedo_color = cur["lipc"]
    blush_mat.albedo_color = Color(1.0, 0.42, 0.52, float(cur["blush"]))
    var tears := float(cur["tears"])
    tear_l.visible = tears > 0.5
    tear_r.visible = tears > 0.5
    if tears > 0.5:
        var ty := 0.13 - fmod(t * 0.12, 0.08)
        tear_l.position.y = ty
        tear_r.position.y = ty
    var br := sin(t * 1.9)
    head.position.y = 1.5 + br * 0.004
    head.rotation = Vector3(sin(t * 0.9) * 0.02, sin(t * 0.55) * 0.07 + hit_yaw, sin(t * 0.7) * 0.025 + float(cur["tilt"]))
    body.scale = Vector3(1.0, 1.0 + br * 0.008, 1.0 + br * 0.012)
    if stars.visible:
        stars.rotation.y += d * 6.0

func _blink() -> void:
    blinking = true
    var tw := create_tween()
    tw.tween_property(self, "blink", 1.0, 0.06)
    tw.tween_property(self, "blink", 0.0, 0.10)
    tw.tween_callback(func(): blinking = false)

func set_expression(n: String) -> void:
    expr_name = n
    tgt = EXPR[n].duplicate()

func play_expr_sequence(seq: Array) -> void:
    seq_token += 1
    var token := seq_token
    for step in seq:
        if seq_token != token:
            return
        set_expression(step[0])
        await get_tree().create_timer(float(step[1]), false).timeout
    if seq_token == token:
        set_expression("neutral")

func react_slap(kind: String, power: float, dir: float) -> void:
    burst(power)
    match kind:
        "light":
            _yaw_kick(0.3 * dir, false)
            popup("PAF!", Color("#ffe14d"))
            play_expr_sequence([["surprised", 0.3], ["happy", 1.3]])
        "medium":
            _yaw_kick(0.7 * dir, false)
            popup("SMACK!", Color("#ff9f43"))
            play_expr_sequence([["surprised", 0.35], ["angry", 1.4]])
        _:
            _yaw_kick(TAU * dir, true)
            popup("BONK!!", Color("#ff5d5d"))
            show_stars(2.0)
            play_expr_sequence([["surprised", 0.3], ["crying", 2.2]])

func _yaw_kick(amount: float, spin: bool) -> void:
    if kick_tween:
        kick_tween.kill()
    kick_tween = create_tween()
    if spin:
        kick_tween.tween_property(self, "hit_yaw", amount, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
        kick_tween.tween_callback(func(): hit_yaw = 0.0)
    else:
        kick_tween.tween_property(self, "hit_yaw", amount, 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
        kick_tween.tween_property(self, "hit_yaw", 0.0, 0.8).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

func show_stars(sec: float) -> void:
    stars.visible = true
    var tw := create_tween()
    tw.tween_interval(sec)
    tw.tween_callback(func(): stars.visible = false)

func burst(power: float) -> void:
    var tex := Gfx.star_tex(Color("#ffe14d"), Color("#c2410c"), 9)
    var s := Gfx.sprite(self, tex, 0.12 + 0.2 * power, Vector3(0.0, 1.62, 0.22))
    s.scale = Vector3.ONE * 0.4
    var tw := create_tween()
    tw.tween_property(s, "scale", Vector3.ONE * 1.2, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
    tw.tween_property(s, "modulate:a", 0.0, 0.25)
    tw.tween_callback(s.queue_free)

func popup(text: String, col := Color("#ffe14d"), pos := Vector3(0.12, 1.72, 0.12)) -> void:
    var l := Label3D.new()
    l.text = text
    l.font_size = 96
    l.pixel_size = 0.0012
    l.modulate = col
    l.outline_size = 24
    l.outline_modulate = Color("#7a0f2e")
    l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    l.no_depth_test = true
    add_child(l)
    l.position = pos
    l.scale = Vector3.ONE * 0.2
    var tw := create_tween()
    tw.tween_property(l, "scale", Vector3.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
    tw.parallel().tween_property(l, "position:y", pos.y + 0.08, 1.0)
    tw.tween_property(l, "modulate:a", 0.0, 0.35)
    tw.tween_callback(l.queue_free)

func spawn_hearts(n: int) -> void:
    var tex := Gfx.heart_tex(Color("#ff3d7f"), Color("#8e1038"))
    for i in n:
        var s := Gfx.sprite(self, tex, randf_range(0.06, 0.1), Vector3(randf_range(-0.15, 0.15), 1.5, 0.22))
        var tw := create_tween()
        tw.set_parallel(true)
        tw.tween_property(s, "position:y", 1.85, randf_range(0.9, 1.4)).set_delay(float(i) * 0.08)
        tw.tween_property(s, "modulate:a", 0.0, 0.4).set_delay(0.7 + float(i) * 0.08)
        tw.chain().tween_callback(s.queue_free)

func kiss_anim(good: bool) -> Tween:
    if kiss_tween:
        kiss_tween.kill()
    set_expression("kissing")
    kiss_tween = create_tween()
    kiss_tween.tween_property(self, "position:z", BASE_Z + 0.2, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    kiss_tween.tween_callback(func():
        if good:
            spawn_hearts(7)
            popup("MWAH!", Color("#ff6fa5"))
        else:
            popup("HMPH!", Color("#ff9f43")))
    kiss_tween.tween_interval(0.5)
    kiss_tween.tween_callback(func():
        play_expr_sequence([["happy" if good else "angry", 1.5]]))
    kiss_tween.tween_property(self, "position:z", BASE_Z, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    return kiss_tween

func reset_pose() -> void:
    if kick_tween:
        kick_tween.kill()
    if kiss_tween:
        kiss_tween.kill()
    seq_token += 1
    hit_yaw = 0.0
    position = Vector3(0, 0, BASE_Z)
    stars.visible = false
    set_expression("neutral")
