extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
var player: CharacterBody3D

func _ready() -> void:
    _build_environment()
    _build_city()
    _spawn_player()
    _build_mobile_ui()

func _mat(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.9
    return material

func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
    var mesh := MeshInstance3D.new()
    var shape := BoxMesh.new()
    shape.size = size
    mesh.mesh = shape
    mesh.position = pos
    mesh.material_override = _mat(color)
    parent.add_child(mesh)
    return mesh

func _build_environment() -> void:
    var world_env := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_mat := ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = Color(0.18, 0.42, 0.68)
    sky_mat.sky_horizon_color = Color(0.72, 0.82, 0.88)
    sky_mat.ground_bottom_color = Color(0.18, 0.2, 0.19)
    sky_mat.ground_horizon_color = Color(0.58, 0.62, 0.58)
    sky.sky_material = sky_mat
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.72, 0.76, 0.82)
    env.ambient_light_energy = 0.65
    world_env.environment = env
    add_child(world_env)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 1.25
    sun.shadow_enabled = true
    add_child(sun)

func _build_city() -> void:
    # Compact Jakarta-inspired neighborhood blockout.
    _box(self, Vector3(180, 0.2, 180), Vector3(0, -0.12, 0), Color(0.27, 0.34, 0.27))
    var ground_body := StaticBody3D.new()
    var ground_collision := CollisionShape3D.new()
    var ground_shape := BoxShape3D.new()
    ground_shape.size = Vector3(180, 0.2, 180)
    ground_collision.shape = ground_shape
    ground_collision.position.y = -0.12
    ground_body.add_child(ground_collision)
    add_child(ground_body)
    _box(self, Vector3(15, 0.08, 180), Vector3(0, 0.0, 0), Color(0.12, 0.13, 0.14))
    _box(self, Vector3(180, 0.08, 15), Vector3(0, 0.01, 0), Color(0.12, 0.13, 0.14))
    for side in [-1, 1]:
        _box(self, Vector3(2.3, 0.12, 180), Vector3(side * 8.8, 0.08, 0), Color(0.52, 0.51, 0.46))
        _box(self, Vector3(180, 0.12, 2.3), Vector3(0, 0.08, side * 8.8), Color(0.52, 0.51, 0.46))

    var rng := RandomNumberGenerator.new()
    rng.seed = 48048
    var palette := [Color(0.72, 0.65, 0.53), Color(0.69, 0.72, 0.72), Color(0.76, 0.72, 0.63), Color(0.56, 0.61, 0.58)]
    for x in range(-3, 4):
        for z in range(-3, 4):
            if abs(x) <= 1 and abs(z) <= 1:
                continue
            var bx := float(x) * 25.0 + rng.randf_range(-2.0, 2.0)
            var bz := float(z) * 25.0 + rng.randf_range(-2.0, 2.0)
            var width := rng.randf_range(8.0, 13.0)
            var depth := rng.randf_range(8.0, 13.0)
            var height := rng.randf_range(5.0, 19.0)
            _box(self, Vector3(width, height, depth), Vector3(bx, height / 2.0, bz), palette[rng.randi_range(0, palette.size() - 1)])
            _box(self, Vector3(width + 0.3, 0.35, depth + 0.3), Vector3(bx, height + 0.15, bz), Color(0.34, 0.37, 0.37))

    for i in range(18):
        var tx := rng.randf_range(-75, 75)
        var tz := rng.randf_range(-75, 75)
        if abs(tx) < 12 or abs(tz) < 12:
            continue
        var trunk := MeshInstance3D.new()
        var cylinder := CylinderMesh.new()
        cylinder.top_radius = 0.18
        cylinder.bottom_radius = 0.25
        cylinder.height = 2.4
        trunk.mesh = cylinder
        trunk.position = Vector3(tx, 1.2, tz)
        trunk.material_override = _mat(Color(0.28, 0.18, 0.11))
        add_child(trunk)
        var crown := MeshInstance3D.new()
        var sphere := SphereMesh.new()
        sphere.radius = 1.5
        sphere.height = 3.2
        crown.mesh = sphere
        crown.position = Vector3(tx, 3.0, tz)
        crown.material_override = _mat(Color(0.16, 0.34, 0.18))
        add_child(crown)

func _spawn_player() -> void:
    player = CharacterBody3D.new()
    player.set_script(PlayerScript)
    player.position = Vector3(0, 1.2, 20)
    add_child(player)

func _build_mobile_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var title := Label.new()
    title.text = "NUSANTARA  |  JAKARTA PROTOTYPE"
    title.position = Vector2(22, 18)
    title.add_theme_font_size_override("font_size", 20)
    title.add_theme_color_override("font_color", Color.WHITE)
    layer.add_child(title)

    var hint := Label.new()
    hint.text = "Prototype awal • Area eksplorasi terbatas"
    hint.position = Vector2(22, 48)
    hint.add_theme_font_size_override("font_size", 13)
    hint.add_theme_color_override("font_color", Color(0.88, 0.92, 0.94))
    layer.add_child(hint)

    var directions := [
        ["MAJU", Vector2(104, -142), "move_forward"],
        ["KIRI", Vector2(24, -82), "move_left"],
        ["KANAN", Vector2(184, -82), "move_right"],
        ["MUNDUR", Vector2(104, -22), "move_back"]
    ]
    for item in directions:
        var button := Button.new()
        button.text = item[0]
        button.custom_minimum_size = Vector2(76, 54)
        button.anchor_top = 1.0
        button.anchor_bottom = 1.0
        button.position = item[1]
        button.button_down.connect(_set_action.bind(item[2], true))
        button.button_up.connect(_set_action.bind(item[2], false))
        layer.add_child(button)

func _set_action(action_name: String, active: bool) -> void:
    match action_name:
        "move_forward":
            player.move_input.y = -1.0 if active else 0.0
        "move_back":
            player.move_input.y = 1.0 if active else 0.0
        "move_left":
            player.move_input.x = -1.0 if active else 0.0
        "move_right":
            player.move_input.x = 1.0 if active else 0.0

func _spawn_pedestrians() -> void:
    var npc_script = preload("res://scripts/pedestrian.gd")
    var positions := [
        Vector3(-10.5, 0.0, -22), Vector3(10.5, 0.0, 24),
        Vector3(-10.5, 0.0, 43), Vector3(10.5, 0.0, -48),
        Vector3(-22, 0.0, 10.5), Vector3(38, 0.0, -10.5),
        Vector3(-48, 0.0, -10.5), Vector3(52, 0.0, 10.5)
    ]
    for spawn_position in positions:
        var npc := CharacterBody3D.new()
        npc.set_script(npc_script)
        npc.position = spawn_position
        add_child(npc)

func _spawn_traffic() -> void:
    var vehicle_script = preload("res://scripts/traffic_vehicle.gd")
    for i in range(4):
        var vehicle := Node3D.new()
        vehicle.set_script(vehicle_script)
        vehicle.lane_x = -3.2 if i % 2 == 0 else 3.2
        vehicle.direction_sign = 1.0 if i % 2 == 0 else -1.0
        vehicle.speed = 5.5 + float(i) * 0.8
        vehicle.position = Vector3(vehicle.lane_x, 0.0, -65.0 + float(i) * 36.0)
        add_child(vehicle)
