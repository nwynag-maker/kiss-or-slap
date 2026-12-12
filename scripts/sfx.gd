extends Node
## Procedurally generated placeholder sounds. No audio files needed.
## Drop real files into audio/ later and replace the streams in _ready().

const RATE := 22050

var players := {}

func _ready() -> void:
    var streams := {
        "pop": _synth(0.08, func(k): return 700.0 + 300.0 * k, func(k): return 0.5 * (1.0 - k)),
        "swish": _synth(0.2, func(k): return 300.0, func(k): return 0.4 * sin(PI * k), 1.0),
        "smack": _synth(0.25, func(k): return 160.0 - 80.0 * k, func(k): return 0.9 * exp(-k * 9.0), 0.55),
        "thud": _synth(0.25, func(k): return 90.0 - 40.0 * k, func(k): return 0.9 * exp(-k * 8.0)),
        "kiss": _synth(0.4, func(k): return 600.0 + 800.0 * sin(PI * k), func(k): return 0.6 * sin(PI * k), 0.06),
        "boing": _synth(0.6, func(k): return 250.0 + 300.0 * k + 60.0 * sin(k * 60.0), func(k): return 0.5 * (1.0 - k)),
        "cry": _synth(0.9, func(k): return 700.0 - 300.0 * k + 40.0 * sin(k * 50.0), func(k): return 0.45 * sin(PI * k)),
        "win": _notes([523.25, 659.25, 783.99, 1046.5], 0.15),
        "lose": _notes([392.0, 349.2, 311.1, 261.6], 0.22),
    }
    for k in streams.keys():
        var p := AudioStreamPlayer.new()
        p.stream = streams[k]
        add_child(p)
        players[k] = p

func play(sound: String, vol_db := 0.0, pitch := 1.0) -> void:
    if not players.has(sound):
        return
    var p: AudioStreamPlayer = players[sound]
    p.volume_db = vol_db
    p.pitch_scale = pitch
    p.play()

func _synth(dur: float, freq: Callable, amp: Callable, noise := 0.0) -> AudioStreamWAV:
    var n := int(RATE * dur)
    var a := PackedFloat32Array()
    a.resize(n)
    var ph := 0.0
    for i in n:
        var k := float(i) / float(n)
        ph += TAU * float(freq.call(k)) / RATE
        var env := float(amp.call(k))
        a[i] = (sin(ph) * (1.0 - noise) + randf_range(-1.0, 1.0) * noise) * env
    return _wav(a)

func _notes(freqs: Array, each: float, vol := 0.5) -> AudioStreamWAV:
    var all := PackedFloat32Array()
    for f in freqs:
        var n := int(RATE * each)
        var ph := 0.0
        for i in n:
            var k := float(i) / float(n)
            ph += TAU * float(f) / RATE
            all.append((sin(ph) + 0.4 * sin(2.0 * ph)) * vol * (1.0 - k) * minf(float(i) / 200.0, 1.0))
    return _wav(all)

func _wav(samples: PackedFloat32Array) -> AudioStreamWAV:
    var s := AudioStreamWAV.new()
    s.format = AudioStreamWAV.FORMAT_16_BITS
    s.mix_rate = RATE
    s.stereo = false
    var bytes := PackedByteArray()
    bytes.resize(samples.size() * 2)
    for i in samples.size():
        bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
    s.data = bytes
    return s
