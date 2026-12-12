extends Node3D
## Main game flow: world, camera, hands input, KISS / SLAP logic, rounds, game over.

const Rules = preload("res://scripts/game_rules.gd")
const Gfx = preload("res://scripts/gfx.gd")
const CharacterScript = preload("res://scripts/character.gd")
const HandScript = preload("res://scripts/hand.gd")
const UIScript = preload("res://scripts/game_ui.gd")
const SfxScript = preload("res://scripts/sfx.gd")
const SAVE_PATH := "user://kiss_or_slap.cfg"

var rules := Rules.new()
var cam: Camera3D
var sun: DirectionalLight3D
var girl
var hands: Array = []
var ui
var sfx

var meter := Rules.START_METER
var score := 0
var best := 0
var round_no := 1
var combo := 0
var mood := "romantic"
var mood_t := Rules.MOOD_TIME
var quality := 1

var locked := false
var over := false
var transitioning := false
var slap_armed := false
var slap_t := 0.0
var touch_hand := {}
var last_touch_ms := {}

func _ready() -> void:
    randomize()
    _load()
    _build_world()
    girl = CharacterScript.new()
    add_child(girl)
    for left in [true, false]:
        var h = HandScript.new()
        cam.add_child(h)
        h.setup(left)
        hands.append(h)
    sfx = SfxScript.new()
    add_child(sfx)
    ui = UIScript.new()
    add_child(ui)
    ui.kiss_pressed.connect(_on_kiss)
    ui.slap_pressed.connect(_on_slap_button)
    ui.pause_pressed.connect(_on_pause)
    ui.resume_pressed.connect(_on_resume)
    ui.restart_pressed.connect(_on_restart)
    ui.quality_pressed.connect(_on_quality)
    _apply_quality()
    _set_mood("romantic")
    _refresh_ui()

# ---------- world ----------
func _build_world() -> void:
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color("#f2c2d6")
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color("#ffe6ef")
    env.ambient_light_energy = 0.75
    var we := WorldEnvironment.new()
    we.environment = env
    add_child(we)
    sun = DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-35, 15, 0)
    sun.light_energy = 0.9
    sun.light_color = Color("#fff0e6")
    add_child(sun)
    var lamp := OmniLight3D.new()
    lamp.position = Vector3(0.55, 1.3, -1.4)
    lamp.light_color = Color("#ffd9a0")
    lamp.light_energy = 0.8
    lamp.omni_range = 4.0
    add_child(lamp)
    Gfx.box(self, Vector3(8, 0.1, 8), Vector3(0, -0.05, -2.0), Color("#b07a52"))
    Gfx.box(self, Vector3(8, 4, 0.1), Vector3(0, 2.0, -2.4), Color("#f0b9cf"))
    Gfx.box(self, Vector3(2.0, 0.45, 1.5), Vector3(-1.0, 0.22, -1.6), Color("#ee8fb8"))
    Gfx.box(self, Vector3(2.0, 0.9, 0.1), Vector3(-1.0, 0.7, -2.3), Color("#8a5a3a"))
    Gfx.box(self, Vector3(0.6, 0.14, 0.35), Vector3(-0.6, 0.52, -2.0), Color("#ffc4dc"))
    Gfx.box(self, Vector3(0.95, 2.1, 0.06), Vector3(0.95, 1.05, -2.33), Color("#9a6a48"))
    Gfx.box(self, Vector3(0.55, 0.45, 0.04), Vector3(-0.35, 1.75, -2.32), Color("#8a5a3a"))
    Gfx.box(self, Vector3(0.45, 0.35, 0.04), Vector3(-0.35, 1.75, -2.30), Color("#fbd9e6"))
    Gfx.sprite(self, Gfx.heart_tex(Color("#ff5c8a"), Color("#a3123f")), 0.2, Vector3(-0.35, 1.75, -2.27), false)
    Gfx.box(self, Vector3(0.4, 0.5, 0.35), Vector3(0.45, 0.25, -2.1), Color("#8a5a3a"))
    Gfx.cyl(self, 0.03, 0.25, Vector3(0.45, 0.62, -2.1), Color("#f5c242"))
    var shade := Gfx.cyl(self, 0.13, 0.2, Vector3(0.45, 0.85, -2.1), Color("#ffe9b8"))
    var sm := StandardMaterial3D.new()
    sm.albedo_color = Color("#ffe9b8")
    sm.emission_enabled = true
    sm.emission = Color("#ffd98a")
    sm.emission_energy_multiplier = 1.2
    shade.material_override = sm
    cam = Camera3D.new()
    cam.fov = 60.0
    cam.near = 0.03
    cam.position = Vector3(0, 1.5, 0)
    add_child(cam)
    cam.make_current()

# ---------- input ----------
func _input(event: InputEvent) -> void:
    if over:
        return
    if event is InputEventScreenTouch:
        var e := event as InputEventScreenTouch
        if e.pressed:
            if ui.is_over_ui(e.position):
                return
            var half := get_viewport().get_visible_rect().size.x * 0.5
            touch_hand[e.index] = 0 if e.position.x < half else 1
            last_touch_ms[e.index] = Time.get_ticks_msec()
        elif touch_hand.has(e.index):
            hands[touch_hand[e.index]].release()
            touch_hand.erase(e.index)
    elif event is InputEventScreenDrag:
        var e := event as InputEventScreenDrag
        if locked or not touch_hand.has(e.index):
            return
        var now := Time.get_ticks_msec()
        var prev: int = last_touch_ms.get(e.index, now - 16)
        var dt := maxf(float(now - prev) / 1000.0, 0.004)
        last_touch_ms[e.index] = now
        hands[touch_hand[e.index]].drag(e.relative, -e.relative.y / dt)

func _process(d: float) -> void:
    var peak := maxf(hands[0].recent_peak(), hands[1].recent_peak())
    ui.set_power(clampf(peak / Rules.MAX_SLAP_SPEED, 0.0, 1.0))
    if over or transitioning or get_tree().paused:
        return
    meter = maxf(meter - rules.decay(round_no) * d, 0.0)
    ui.set_meter(meter)
    if meter <= 0.0:
        _game_over()
        return
    mood_t -= d
    if mood_t <= 0.0:
        _set_mood(rules.random_mood(mood))
    if slap_armed:
        slap_t -= d
        if slap_t <= 0.0:
            _arm_slap(false)
        elif not locked:
            for i in 2:
                var h = hands[i]
                if h.can_slap() and h.position.z <= Rules.HIT_Z and h.recent_peak() >= Rules.MIN_SLAP_SPEED:
                    _do_slap(i, h.recent_peak())
                    break

# ---------- actions ----------
func _can_act() -> bool:
    return not locked and not over and not transitioning and not get_tree().paused

func _on_kiss() -> void:
    if not _can_act():
        return
    locked = true
    _arm_slap(false)
    sfx.play("pop")
    for h in hands:
        h.pose_cheek()
    var delta := rules.kiss_delta(mood)
    var tw: Tween = girl.kiss_anim(delta > 0.0)
    await get_tree().create_timer(0.55, false).timeout
    sfx.play("kiss")
    ui.say(rules.line("kiss_good" if delta > 0.0 else "kiss_bad"))
    _apply_delta(delta)
    await tw.finished
    for h in hands:
        h.release()
    locked = false

func _on_slap_button() -> void:
    if not _can_act():
        return
    sfx.play("pop")
    _arm_slap(not slap_armed)

func _arm_slap(on: bool) -> void:
    slap_armed = on
    slap_t = Rules.ARM_TIME
    ui.set_slap_armed(on)

func _do_slap(idx: int, speed: float) -> void:
    locked = true
    _arm_slap(false)
    var power := clampf((speed - Rules.MIN_SLAP_SPEED) / (Rules.MAX_SLAP_SPEED - Rules.MIN_SLAP_SPEED), 0.0, 1.0)
    var kind := rules.slap_class(power)
    var delta := rules.slap_delta(mood, kind)
    var sx := -1.0 if idx == 0 else 1.0
    hands[idx].play_slap(Vector3(sx * 0.05, 0.1, -0.62))
    sfx.play("swish")
    await get_tree().create_timer(0.08, false).timeout
    sfx.play("smack", lerpf(-8.0, 2.0, power), lerpf(1.2, 0.8, power))
    _shake(0.4 + power)
    girl.react_slap(kind, power, -sx)
    if kind == "light":
        sfx.play("boing")
    elif kind == "hard":
        sfx.play("cry")
    ui.say(rules.line("slap_" + kind))
    _apply_delta(delta)
    if kind == "medium" and delta < 0.0:
        await get_tree().create_timer(0.35, false).timeout
        _pillow()
    await get_tree().create_timer(1.0, false).timeout
    locked = false

func _pillow() -> void:
    var p := Gfx.box(self, Vector3(0.22, 0.16, 0.07), Vector3(0.0, 1.55, -0.7), Color("#ffd1e3"))
    var tw := create_tween()
    tw.tween_property(p, "position", Vector3(0, 1.48, -0.2), 0.28)
    tw.parallel().tween_property(p, "rotation_degrees:z", 360.0, 0.28)
    tw.parallel().tween_property(p, "scale", Vector3.ONE * 3.0, 0.28)
    tw.tween_callback(func():
        _shake(1.2)
        sfx.play("thud")
        girl.popup("FWUMP!", Color("#ffc4dc")))
    tw.tween_interval(0.15)
    tw.tween_callback(p.queue_free)

func _shake(p: float) -> void:
    var tw := create_tween()
    for i in 5:
        var a := 0.02 * p * (1.0 - float(i) / 5.0)
        tw.tween_property(cam, "h_offset", randf_range(-a, a), 0.03)
        tw.parallel().tween_property(cam, "v_offset", randf_range(-a, a), 0.03)
    tw.tween_property(cam, "h_offset", 0.0, 0.03)
    tw.parallel().tween_property(cam, "v_offset", 0.0, 0.03)

# ---------- rules / flow ----------
func _apply_delta(delta: float) -> void:
    if delta > 0.0:
        combo = mini(combo + 1, 5)
        score += int(delta) * 10 * combo
    else:
        combo = 0
    meter = clampf(meter + delta, 0.0, Rules.WIN_METER)
    ui.set_meter(meter)
    _refresh_ui()
    if meter >= Rules.WIN_METER:
        _round_win()
    elif meter <= 0.0:
        _game_over()

func _set_mood(m: String) -> void:
    mood = m
    mood_t = Rules.MOOD_TIME
    ui.set_mood_text(rules.mood_text(mood, round_no))
    ui.say(rules.line("mood_" + mood))

func _refresh_ui() -> void:
    ui.set_meter(meter)
    ui.set_status(round_no, score, combo)
    ui.set_mood_text(rules.mood_text(mood, round_no))

func _round_win() -> void:
    transitioning = true
    _arm_slap(false)
    var bonus := 500 + 100 * round_no
    score += bonus
    sfx.play("win")
    girl.set_expression("happy")
    girl.spawn_hearts(10)
    girl.popup("YAY!", Color("#ff6fa5"))
    ui.banner("ROUND %d CLEAR!\n+%d" % [round_no, bonus])
    _refresh_ui()
    await get_tree().create_timer(2.2, false).timeout
    if over:
        return
    round_no += 1
    meter = Rules.ROUND_START_METER
    combo = 0
    girl.set_expression("neutral")
    _set_mood(rules.random_mood(mood))
    _refresh_ui()
    transitioning = false

func _game_over() -> void:
    if over:
        return
    over = true
    _arm_slap(false)
    for h in hands:
        h.release()
    touch_hand.clear()
    best = maxi(best, score)
    _save()
    girl.seq_token += 1
    girl.set_expression("crying")
    sfx.play("lose")
    ui.say("Boo-hoo... try again?")
    await get_tree().create_timer(1.2, false).timeout
    ui.show_game_over(score, best)

func _on_restart() -> void:
    get_tree().paused = false
    ui.show_pause(false)
    ui.hide_game_over()
    meter = Rules.START_METER
    score = 0
    round_no = 1
    combo = 0
    over = false
    locked = false
    transitioning = false
    touch_hand.clear()
    for h in hands:
        h.release()
    girl.reset_pose()
    _set_mood("romantic")
    _refresh_ui()

func _on_pause() -> void:
    if over:
        return
    get_tree().paused = true
    ui.show_pause(true)

func _on_resume() -> void:
    get_tree().paused = false
    ui.show_pause(false)

func _on_quality() -> void:
    quality = (quality + 1) % 3
    _apply_quality()
    _save()

func _apply_quality() -> void:
    var vp := get_viewport()
    match quality:
        0:
            vp.msaa_3d = Viewport.MSAA_DISABLED
            vp.scaling_3d_scale = 0.75
            sun.shadow_enabled = false
        1:
            vp.msaa_3d = Viewport.MSAA_2X
            vp.scaling_3d_scale = 1.0
            sun.shadow_enabled = false
        _:
            vp.msaa_3d = Viewport.MSAA_4X
            vp.scaling_3d_scale = 1.0
            sun.shadow_enabled = true
    ui.set_quality_text(["Low", "Medium", "High"][quality])

func _load() -> void:
    var c := ConfigFile.new()
    if c.load(SAVE_PATH) == OK:
        best = int(c.get_value("game", "best", 0))
        quality = int(c.get_value("game", "quality", 1))

func _save() -> void:
    var c := ConfigFile.new()
    c.set_value("game", "best", best)
    c.set_value("game", "quality", quality)
    c.save(SAVE_PATH)
