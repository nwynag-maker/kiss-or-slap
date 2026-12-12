extends RefCounted
## Procedural helpers: cached materials, primitive meshes, generated textures.

static var _mats := {}
static var _tex := {}

static func mat(c: Color, rough := 0.75) -> StandardMaterial3D:
    var key := "%s_%s" % [c.to_html(true), str(rough)]
    if _mats.has(key):
        return _mats[key]
    var m := StandardMaterial3D.new()
    m.albedo_color = c
    m.roughness = rough
    _mats[key] = m
    return m

static func ball(parent: Node, scl: Vector3, pos: Vector3, c: Color, rough := 0.75) -> MeshInstance3D:
    var mi := MeshInstance3D.new()
    var s := SphereMesh.new()
    s.radius = 0.5
    s.height = 1.0
    s.radial_segments = 20
    s.rings = 10
    mi.mesh = s
    mi.scale = scl
    mi.position = pos
    mi.material_override = mat(c, rough)
    parent.add_child(mi)
    return mi

static func box(parent: Node, size: Vector3, pos: Vector3, c: Color, rough := 0.75) -> MeshInstance3D:
    var mi := MeshInstance3D.new()
    var b := BoxMesh.new()
    b.size = size
    mi.mesh = b
    mi.position = pos
    mi.material_override = mat(c, rough)
    parent.add_child(mi)
    return mi

static func cyl(parent: Node, radius: float, height: float, pos: Vector3, c: Color) -> MeshInstance3D:
    var mi := MeshInstance3D.new()
    var m := CylinderMesh.new()
    m.top_radius = radius
    m.bottom_radius = radius
    m.height = height
    m.radial_segments = 16
    mi.mesh = m
    mi.position = pos
    mi.material_override = mat(c)
    parent.add_child(mi)
    return mi

static func torus(parent: Node, inner: float, outer: float, pos: Vector3, c: Color) -> MeshInstance3D:
    var mi := MeshInstance3D.new()
    var m := TorusMesh.new()
    m.inner_radius = inner
    m.outer_radius = outer
    m.rings = 16
    m.ring_segments = 8
    mi.mesh = m
    mi.position = pos
    mi.rotation_degrees.x = 90.0
    mi.material_override = mat(c, 0.3)
    parent.add_child(mi)
    return mi

static func sprite(parent: Node, tex: Texture2D, size_m: float, pos: Vector3, on_top := true) -> Sprite3D:
    var s := Sprite3D.new()
    s.texture = tex
    s.pixel_size = size_m / float(tex.get_width())
    s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    s.shaded = false
    s.no_depth_test = on_top
    parent.add_child(s)
    s.position = pos
    return s

static func heart_tex(fill: Color, outline: Color, n := 64) -> ImageTexture:
    var key := "heart_%s_%s" % [fill.to_html(), outline.to_html()]
    if _tex.has(key):
        return _tex[key]
    var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
    for py in n:
        for px in n:
            var x := (float(px) / n * 2.0 - 1.0) * 1.3
            var y := (1.0 - float(py) / n * 2.0) * 1.3 + 0.15
            var a := x * x + y * y - 1.0
            var f := a * a * a - x * x * y * y * y
            if f <= 0.0:
                img.set_pixel(px, py, fill.darkened(0.25 * float(py) / n))
            elif f <= 0.1:
                img.set_pixel(px, py, outline)
    var t := ImageTexture.create_from_image(img)
    _tex[key] = t
    return t

static func star_tex(fill: Color, outline: Color, pts := 5, n := 64) -> ImageTexture:
    var key := "star_%s_%s_%d" % [fill.to_html(), outline.to_html(), pts]
    if _tex.has(key):
        return _tex[key]
    var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
    for py in n:
        for px in n:
            var x := float(px) / n * 2.0 - 1.0
            var y := float(py) / n * 2.0 - 1.0
            var r := sqrt(x * x + y * y)
            var ang := atan2(y, x)
            var lim := 0.4 + 0.6 * pow(absf(cos(float(pts) * 0.5 * ang)), 2.0)
            if r <= lim * 0.88:
                img.set_pixel(px, py, fill)
            elif r <= lim * 0.88 + 0.08:
                img.set_pixel(px, py, outline)
    var t := ImageTexture.create_from_image(img)
    _tex[key] = t
    return t
