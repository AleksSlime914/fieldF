extends Node3D

@export var field_size: float = 220.0
@export var grass_count: int = 26000
@export var grass_density_radius: float = 105.0

@onready var player: CharacterBody3D = $Player

var _grass_multimesh: MultiMeshInstance3D
var _touch_line: Line2D

func _ready() -> void:
    _setup_environment()
    _create_ground()
    _create_grass()
    _setup_touch_visual()
    player.movement_stick_changed.connect(_on_movement_stick_changed)

func _process(_delta: float) -> void:
    if _grass_multimesh:
        _grass_multimesh.global_position.x = player.global_position.x
        _grass_multimesh.global_position.z = player.global_position.z

func _setup_environment() -> void:
    var world := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.56, 0.59, 0.61)
    environment.ambient_light_energy = 0.75
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    environment.fog_enabled = true
    environment.fog_light_color = Color(0.58, 0.61, 0.63)
    environment.fog_density = 0.0045

    var sky := Sky.new()
    var sky_material := ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color(0.25, 0.29, 0.33)
    sky_material.sky_horizon_color = Color(0.67, 0.69, 0.69)
    sky_material.ground_bottom_color = Color(0.23, 0.25, 0.24)
    sky_material.ground_horizon_color = Color(0.55, 0.57, 0.56)
    sky_material.sun_angle_max = 8.0
    sky_material.use_debanding = true
    sky.sky_material = sky_material
    environment.sky = sky
    world.environment = environment
    add_child(world)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
    sun.light_color = Color(0.78, 0.81, 0.83)
    sun.light_energy = 0.38
    sun.shadow_enabled = true
    add_child(sun)

func _create_ground() -> void:
    var ground := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(field_size * 3.0, field_size * 3.0)
    plane.subdivide_width = 64
    plane.subdivide_depth = 64
    ground.mesh = plane

    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.19, 0.25, 0.13)
    material.roughness = 1.0
    ground.material_override = material
    ground.position.y = -0.08
    add_child(ground)

    var body := StaticBody3D.new()
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(field_size * 3.0, 0.2, field_size * 3.0)
    collision.shape = shape
    collision.position.y = -0.1
    body.add_child(collision)
    add_child(body)

func _create_grass() -> void:
    var blade := _make_grass_blade()
    var multi := MultiMesh.new()
    multi.transform_format = MultiMesh.TRANSFORM_3D
    multi.mesh = blade
    multi.instance_count = grass_count

    var rng := RandomNumberGenerator.new()
    rng.randomize()
    for i in range(grass_count):
        var x := rng.randf_range(-grass_density_radius, grass_density_radius)
        var z := rng.randf_range(-grass_density_radius, grass_density_radius)
        var height := rng.randf_range(0.48, 1.05)
        var width := rng.randf_range(0.75, 1.35)
        var rotation := rng.randf_range(0.0, TAU)
        var transform := Transform3D(Basis(Vector3.UP, rotation).scaled(Vector3(width, height, width)), Vector3(x, 0.0, z))
        multi.set_instance_transform(i, transform)

    _grass_multimesh = MultiMeshInstance3D.new()
    _grass_multimesh.multimesh = multi
    _grass_multimesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(_grass_multimesh)

func _make_grass_blade() -> ArrayMesh:
    var vertices := PackedVector3Array([
        Vector3(-0.055, 0.0, 0.0), Vector3(0.055, 0.0, 0.0), Vector3(0.0, 0.95, 0.0),
        Vector3(0.0, 0.0, -0.055), Vector3(0.0, 0.0, 0.055), Vector3(0.0, 0.95, 0.0)
    ])
    var normals := PackedVector3Array()
    for i in range(6):
        normals.append(Vector3.UP)
    var colors := PackedColorArray([
        Color(0.17, 0.25, 0.09), Color(0.22, 0.32, 0.11), Color(0.42, 0.49, 0.22),
        Color(0.16, 0.24, 0.09), Color(0.25, 0.34, 0.12), Color(0.45, 0.51, 0.24)
    ])
    var indices := PackedInt32Array([0, 2, 1, 3, 5, 4])
    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX] = vertices
    arrays[Mesh.ARRAY_NORMAL] = normals
    arrays[Mesh.ARRAY_COLOR] = colors
    arrays[Mesh.ARRAY_INDEX] = indices

    var mesh := ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
    var material := StandardMaterial3D.new()
    material.vertex_color_use_as_albedo = true
    material.roughness = 1.0
    material.cull_mode = BaseMaterial3D.CULL_DISABLED
    mesh.surface_set_material(0, material)
    return mesh

func _setup_touch_visual() -> void:
    var canvas := CanvasLayer.new()
    add_child(canvas)
    _touch_line = Line2D.new()
    _touch_line.width = 2.0
    _touch_line.default_color = Color(0.83, 0.88, 0.89, 0.85)
    _touch_line.begin_cap_mode = Line2D.LINE_CAP_ROUND
    _touch_line.end_cap_mode = Line2D.LINE_CAP_ROUND
    _touch_line.antialiased = true
    _touch_line.visible = false
    canvas.add_child(_touch_line)

func _on_movement_stick_changed(origin: Vector2, current: Vector2, visible: bool) -> void:
    _touch_line.visible = visible
    if visible:
        _touch_line.clear_points()
        _touch_line.add_point(origin)
        _touch_line.add_point(current)
