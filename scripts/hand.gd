extends Node3D
## First-person 3D hand (procedural). Child of the camera, controlled by touch drags.

const Gfx = preload("res://scripts/gfx.gd")
const SKIN := Color("#f4bf9f")
const SLEEVE := Color("#3a2f4a")

var is_left := true
var sx := -1.0
var rest_pos := Vector3.ZERO
var target := Vector3.ZERO
var held := false
var anim_lock := false
var cool := 0.0
var peak_speed := 0.0
var peak_time := -10.0
var fingers: Array = []
var curl := 0.3
var t := 0.0

func setup(left: bool) -> void:
    is_left = left
    sx = -1.0 if left else 1.0
    rest_pos = Vector3(sx * 0.17, -0.24, -0.36)
    position = rest_pos
    target = rest_pos
    rotation_degrees = Vector3(55.0, 0.0, sx * 10.0)
    Gfx.box(self, Vector3(0.088, 0.024, 0.098), Vector3.ZERO, SKIN, 0.55)
    Gfx.box(self, Vector3(0.062, 0.058, 0.42), Vector3(0, 0, 0.24), SKIN)
    Gfx.box(self, Vector3(0.075, 0.07, 0.2), Vector3(0, 0, 0.40), SLEEVE)
    var xs := [-0.03, -0.01, 0.01, 0.03]
    var lens := [0.05, 0.062, 0.058, 0.044]
    for i in 4:
        var p := Node3D.new()
        p.position = Vector3(xs[i], 0, -0.049)
        add_child(p)
        Gfx.box(p, Vector3(0.019, 0.02, lens[i]), Vector3(0, 0, -lens[i] * 0.5), SKIN)
        fingers.append(p)
    var th := Node3D.new()
    th.position = Vector3(-sx * 0.044, 0, -0.01)
    th.rotation_degrees.y = sx * 40.0
    add_child(th)
    Gfx.box(th, Vector3(0.022, 0.02, 0.05), Vector3(0, 0, -0.025), SKIN)

func _process(d: float) -> void:
    t += d
    cool = maxf(cool - d, 0.0)
    if anim_lock:
        return
    var idle := Vector3.ZERO
    if not held:
        idle.y = sin(t * 1.6 + (0.0 if is_left else 1.7)) * 0.004
    position = position.lerp(target + idle, 1.0 - exp(-d * 16.0))
    var fwd := clampf((rest_pos.z - position.z) / 0.3, 0.0, 1.0)
    rotation_degrees = Vector3(lerpf(55.0, 88.0, fwd), 0.0, sx * 10.0 * (1.0 - fwd))
    curl = lerpf(curl, 0.35 * (1.0 - fwd), 1.0 - exp(-d * 12.0))
    for f: Node3D in fingers:
        f.rotation.x = -curl

func drag(rel: Vector2, fwd_speed_px: float) -> void:
    if anim_lock:
        return
    held = true
    var lo := -0.36 if is_left else -0.10
    var hi := 0.10 if is_left else 0.36
    target.x = clampf(target.x + rel.x * 0.0007, lo, hi)
    target.z = clampf(target.z + rel.y * 0.0016, -0.58, -0.22)
    var fwd01 := clampf((rest_pos.z - target.z) / 0.28, 0.0, 1.2)
    target.y = rest_pos.y + fwd01 * 0.2
    var now := Time.get_ticks_msec() / 1000.0
    if fwd_speed_px > peak_speed or now - peak_time > 0.3:
        peak_speed = fwd_speed_px
        peak_time = now

func release() -> void:
    held = false
    target = rest_pos

func recent_peak() -> float:
    if Time.get_ticks_msec() / 1000.0 - peak_time > 0.3:
        return 0.0
    return maxf(peak_speed, 0.0)

func can_slap() -> bool:
    return not anim_lock and cool <= 0.0

func play_slap(face_local: Vector3) -> void:
    anim_lock = true
    cool = 1.0
    peak_speed = 0.0
    var tw := create_tween()
    tw.tween_property(self, "position", face_local, 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
    tw.parallel().tween_property(self, "rotation_degrees:x", 92.0, 0.07)
    tw.tween_interval(0.06)
    tw.tween_property(self, "position", rest_pos, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
    tw.parallel().tween_property(self, "rotation_degrees:x", 55.0, 0.3)
    tw.tween_callback(func():
        anim_lock = false
        held = false
        target = rest_pos)

func pose_cheek() -> void:
    held = true
    target = Vector3(sx * 0.12, 0.0, -0.46)
