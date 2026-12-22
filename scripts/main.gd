extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
const JoystickScript = preload("res://scripts/mobile_joystick.gd")
var player: CharacterBody3D
var interaction_button: Button
var interaction_hint: Label
var dialogue_panel: PanelContainer
var dialogue_label: Label
var nearest_npc: CharacterBody3D

func _process(_delta: float) -> void:
    _update_npc_interaction()

func _update_npc_interaction() -> void:
    nearest_npc = null
    var best_distance := 3.8
    if player == null:
        return
    for node in get_children():
        if node is CharacterBody3D and node != player and node.has_method("interact"):
            var distance := player.global_position.distance_to(node.global_position)
            if distance < best_distance:
                best_distance = distance
                nearest_npc = node
    if interaction_button:
        interaction_button.visible = nearest_npc != null
    if interaction_hint:
        interaction_hint.visible = nearest_npc != null

func _interact_with_npc() -> void:
    if nearest_npc == null or not is_instance_valid(nearest_npc):
        return
    dialogue_label.text = nearest_npc.interact()
    dialogue_panel.visible = true
    get_tree().create_timer(3.8).timeout.connect(func(): dialogue_panel.visible = false)

func _ready() -> void:
    _build_environment()
    _build_city()
    _spawn_player()
    _spawn_pedestrians()
    _spawn_traffic()
    _build_mobile_ui()

func _mat(color: Color, roughness := 0.88) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = roughness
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

func _cylinder(parent: Node3D, radius: float, height: float, pos: Vector3, color: Color) -> MeshInstance3D:
    var mesh := MeshInstance3D.new()
    var shape := CylinderMesh.new()
    shape.top_radius = radius * 0.86
    shape.bottom_radius = radius
    shape.height = height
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
    sky_mat.sky_top_color = Color(0.13, 0.31, 0.52)
    sky_mat.sky_horizon_color = Color(0.76, 0.82, 0.84)
    sky_mat.ground_bottom_color = Color(0.17, 0.2, 0.19)
    sky_mat.ground_horizon_color = Color(0.54, 0.58, 0.55)
    sky.sky_material = sky_mat
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.72, 0.76, 0.82)
    env.ambient_light_energy = 0.72
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.adjustment_enabled = true
    env.adjustment_contrast = 1.08
    env.adjustment_saturation = 1.04
    world_env.environment = env
    add_child(world_env)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 1.15
    sun.shadow_enabled = true
    sun.directional_shadow_max_distance = 65.0
    add_child(sun)

func _build_city() -> void:
    _box(self, Vector3(190, 0.25, 190), Vector3(0, -0.18, 0), Color(0.30, 0.36, 0.31))
    var ground_body := StaticBody3D.new()
    var ground_collision := CollisionShape3D.new()
    var ground_shape := BoxShape3D.new()
    ground_shape.size = Vector3(190, 0.25, 190)
    ground_collision.shape = ground_shape
    ground_collision.position.y = -0.18
    ground_body.add_child(ground_collision)
    add_child(ground_body)
    var asphalt := Color(0.105, 0.12, 0.14)
    var sidewalk := Color(0.63, 0.62, 0.56)
    _box(self, Vector3(15, 0.1, 190), Vector3(0, 0.0, 0), asphalt)
    _box(self, Vector3(190, 0.1, 15), Vector3(0, 0.01, 0), asphalt)
    for side in [-1, 1]:
        _box(self, Vector3(2.5, 0.18, 190), Vector3(side * 8.8, 0.08, 0), sidewalk)
        _box(self, Vector3(190, 0.18, 2.5), Vector3(0, 0.08, side * 8.8), sidewalk)
        _box(self, Vector3(0.12, 0.16, 190), Vector3(side * 7.35, 0.13, 0), Color(0.82, 0.79, 0.69))
        _box(self, Vector3(190, 0.16, 0.12), Vector3(0, 0.13, side * 7.35), Color(0.82, 0.79, 0.69))
    for z in range(-86, 90, 9):
        _box(self, Vector3(0.16, 0.025, 4.2), Vector3(0, 0.065, z), Color(0.9, 0.88, 0.72))
    for i in range(7):
        _box(self, Vector3(1.45, 0.03, 0.42), Vector3(-4.6 + i * 1.53, 0.07, 12), Color(0.9, 0.9, 0.83))
        _box(self, Vector3(1.45, 0.03, 0.42), Vector3(-4.6 + i * 1.53, 0.07, -12), Color(0.9, 0.9, 0.83))
    var rng := RandomNumberGenerator.new()
    rng.seed = 48048
    var palette := [Color(0.77, 0.69, 0.56), Color(0.69, 0.75, 0.75), Color(0.82, 0.77, 0.66), Color(0.58, 0.66, 0.62), Color(0.75, 0.72, 0.68)]
    for x in range(-3, 4):
        for z in range(-3, 4):
            if abs(x) <= 1 and abs(z) <= 1:
                continue
            var bx := float(x) * 25.0 + rng.randf_range(-2.0, 2.0)
            var bz := float(z) * 25.0 + rng.randf_range(-2.0, 2.0)
            var width := rng.randf_range(9.0, 13.5)
            var depth := rng.randf_range(9.0, 13.5)
            var height := rng.randf_range(6.0, 20.0)
            _make_building(Vector3(bx, 0, bz), Vector3(width, height, depth), palette[rng.randi_range(0, palette.size() - 1)], rng)
    for i in range(20):
        var side := -1.0 if i % 2 == 0 else 1.0
        var z := -78.0 + float(i) * 8.2
        _make_tree(Vector3(side * rng.randf_range(11.0, 15.0), 0, z), rng)
    for i in range(12):
        var side := -1.0 if i % 2 == 0 else 1.0
        _make_lamp(Vector3(side * 10.0, 0, -68.0 + float(i) * 12.0))
    _make_stall(Vector3(14.5, 0, 18), Color(0.75, 0.28, 0.12), "WARUNG")
    _make_stall(Vector3(-14.5, 0, -18), Color(0.12, 0.38, 0.62), "KIOS")
    _make_bus_stop(Vector3(11.2, 0, 5.0))
    _make_traffic_light(Vector3(-8.2, 0, 11.0))
    _make_traffic_light(Vector3(8.2, 0, -11.0))
    _make_utility_poles()

func _make_building(pos: Vector3, dims: Vector3, facade: Color, rng: RandomNumberGenerator) -> void:
    var root := Node3D.new()
    root.position = pos
    add_child(root)
    _box(root, dims, Vector3(0, dims.y * 0.5, 0), facade)
    _box(root, Vector3(dims.x + 0.55, 0.32, dims.z + 0.55), Vector3(0, dims.y + 0.16, 0), Color(0.22, 0.25, 0.27))
    var collision_body := StaticBody3D.new()
    var collision := CollisionShape3D.new()
    var collision_shape := BoxShape3D.new()
    collision_shape.size = dims
    collision.shape = collision_shape
    collision.position.y = dims.y * 0.5
    collision_body.add_child(collision)
    root.add_child(collision_body)
    var floors := int(max(1.0, floor(dims.y / 3.2)))
    var columns := int(max(2.0, floor(dims.x / 2.5)))
    var glass_colors := [Color(0.10, 0.19, 0.23), Color(0.16, 0.25, 0.28), Color(0.22, 0.29, 0.3)]
    for floor_index in range(floors):
        for col in range(columns):
            var wx := -dims.x * 0.5 + (float(col) + 0.5) * dims.x / float(columns)
            var wy := 1.25 + float(floor_index) * 3.0
            if wy > dims.y - 0.55:
                continue
            var glass: Color = glass_colors[rng.randi_range(0, glass_colors.size() - 1)]
            _box(root, Vector3(1.05, 1.28, 0.07), Vector3(wx, wy, -dims.z * 0.5 - 0.045), glass)
            _box(root, Vector3(1.17, 0.12, 0.16), Vector3(wx, wy - 0.72, -dims.z * 0.5 - 0.09), Color(0.86, 0.79, 0.66))
            _box(root, Vector3(1.17, 0.10, 0.16), Vector3(wx, wy + 0.72, -dims.z * 0.5 - 0.09), Color(0.86, 0.79, 0.66))
        var side_columns: int = maxi(2, int(floor(dims.z / 3.0)))
        for col in range(side_columns):
            var wz := -dims.z * 0.5 + (float(col) + 0.5) * dims.z / float(side_columns)
            var wy_side := 1.25 + float(floor_index) * 3.0
            if wy_side <= dims.y - 0.55:
                _box(root, Vector3(0.07, 1.18, 1.0), Vector3(dims.x * 0.5 + 0.045, wy_side, wz), glass_colors[1])
                _box(root, Vector3(0.15, 0.1, 1.12), Vector3(dims.x * 0.5 + 0.09, wy_side - 0.66, wz), Color(0.86, 0.79, 0.66))
    if dims.y < 9.0:
        _box(root, Vector3(dims.x * 0.9, 0.22, 1.25), Vector3(0, 3.1, -dims.z * 0.5 - 0.62), Color(0.36, 0.18, 0.12))
        _box(root, Vector3(dims.x * 0.92, 0.16, 0.18), Vector3(0, 3.0, -dims.z * 0.5 - 1.25), Color(0.86, 0.75, 0.55))
    else:
        for col in range(columns):
            var balcony_x := -dims.x * 0.5 + (float(col) + 0.5) * dims.x / float(columns)
            _box(root, Vector3(1.35, 0.08, 0.55), Vector3(balcony_x, 2.05, -dims.z * 0.5 - 0.32), Color(0.42, 0.45, 0.43))
            _box(root, Vector3(1.35, 0.42, 0.06), Vector3(balcony_x, 2.28, -dims.z * 0.5 - 0.58), Color(0.32, 0.36, 0.36))

func _make_bus_stop(pos: Vector3) -> void:
    var root := Node3D.new()
    root.position = pos
    add_child(root)
    _cylinder(root, 0.09, 2.8, Vector3(-1.25, 1.4, 0), Color(0.18, 0.2, 0.21))
    _cylinder(root, 0.09, 2.8, Vector3(1.25, 1.4, 0), Color(0.18, 0.2, 0.21))
    _box(root, Vector3(3.0, 0.16, 1.9), Vector3(0, 2.82, 0), Color(0.12, 0.3, 0.42))
    _box(root, Vector3(2.8, 0.1, 0.12), Vector3(0, 1.5, -0.82), Color(0.2, 0.22, 0.23))
    _box(root, Vector3(2.5, 0.42, 0.55), Vector3(0, 0.65, 0.1), Color(0.34, 0.29, 0.22))
    _box(root, Vector3(0.08, 2.2, 0.08), Vector3(1.55, 1.1, 0.95), Color(0.16, 0.18, 0.19))
    _box(root, Vector3(0.9, 0.8, 0.08), Vector3(1.55, 2.25, 0.95), Color(0.08, 0.32, 0.42))

func _make_traffic_light(pos: Vector3) -> void:
    var root := Node3D.new()
    root.position = pos
    add_child(root)
    _cylinder(root, 0.08, 4.0, Vector3(0, 2.0, 0), Color(0.16, 0.18, 0.19))
    _box(root, Vector3(0.62, 1.55, 0.38), Vector3(0, 3.2, -0.18), Color(0.07, 0.08, 0.09))
    for i in range(3):
        var lamp := MeshInstance3D.new()
        var sphere := SphereMesh.new()
        sphere.radius = 0.19
        sphere.height = 0.38
        lamp.mesh = sphere
        lamp.position = Vector3(0, 3.72 - float(i) * 0.5, -0.4)
        var colors := [Color(0.85, 0.12, 0.08), Color(0.92, 0.62, 0.08), Color(0.12, 0.72, 0.25)]
        lamp.material_override = _mat(colors[i])
        root.add_child(lamp)

func _make_utility_poles() -> void:
    for i in range(7):
        var z := -62.0 + float(i) * 20.0
        var x := -12.0 if i % 2 == 0 else 12.0
        _cylinder(self, 0.12, 6.8, Vector3(x, 3.4, z), Color(0.28, 0.23, 0.17))
        _box(self, Vector3(1.65, 0.12, 0.12), Vector3(x, 6.25, z), Color(0.22, 0.2, 0.17))
        _cylinder(self, 0.035, 1.0, Vector3(x - 0.48, 5.75, z), Color(0.12, 0.12, 0.12))
        _cylinder(self, 0.035, 1.0, Vector3(x + 0.48, 5.75, z), Color(0.12, 0.12, 0.12))

func _make_tree(pos: Vector3, rng: RandomNumberGenerator) -> void:
    _cylinder(self, 0.2, 2.1, pos + Vector3(0, 1.05, 0), Color(0.28, 0.17, 0.1))
    var crown := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = rng.randf_range(1.15, 1.65)
    sphere.height = sphere.radius * 2.0
    crown.mesh = sphere
    crown.position = pos + Vector3(0, 2.65, 0)
    crown.material_override = _mat(Color(0.12, rng.randf_range(0.28, 0.4), 0.18))
    add_child(crown)

func _make_lamp(pos: Vector3) -> void:
    _cylinder(self, 0.07, 4.4, pos + Vector3(0, 2.2, 0), Color(0.16, 0.18, 0.19))
    _box(self, Vector3(0.9, 0.08, 0.08), pos + Vector3(0.35, 4.35, 0), Color(0.16, 0.18, 0.19))
    _box(self, Vector3(0.48, 0.14, 0.3), pos + Vector3(0.72, 4.28, 0), Color(0.91, 0.83, 0.62))

func _make_stall(pos: Vector3, color: Color, sign_text: String) -> void:
    var root := Node3D.new()
    root.position = pos
    add_child(root)
    _box(root, Vector3(3.2, 2.5, 2.4), Vector3(0, 1.25, 0), Color(0.72, 0.61, 0.45))
    _box(root, Vector3(3.5, 0.16, 2.7), Vector3(0, 2.55, 0), color)
    _box(root, Vector3(3.0, 0.8, 0.08), Vector3(0, 1.9, -1.24), color)
    _box(root, Vector3(3.3, 0.12, 0.8), Vector3(0, 1.25, 1.28), Color(0.34, 0.22, 0.13))

func _spawn_player() -> void:
    player = CharacterBody3D.new()
    player.set_script(PlayerScript)
    player.position = Vector3(0, 0.2, 23)
    add_child(player)

func _build_mobile_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var title := Label.new()
    title.text = "NUSANTARA"
    title.position = Vector2(24, 18)
    title.add_theme_font_size_override("font_size", 22)
    title.add_theme_color_override("font_color", Color.WHITE)
    title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.65))
    title.add_theme_constant_override("shadow_offset_x", 2)
    title.add_theme_constant_override("shadow_offset_y", 2)
    layer.add_child(title)
    var subtitle := Label.new()
    subtitle.text = "JAKARTA  •  KAWASAN KOTA"
    subtitle.position = Vector2(25, 47)
    subtitle.add_theme_font_size_override("font_size", 12)
    subtitle.add_theme_color_override("font_color", Color(0.88, 0.92, 0.94))
    layer.add_child(subtitle)
    var hint := Label.new()
    hint.text = "GESER SISI KANAN UNTUK MENGATUR KAMERA"
    hint.anchor_left = 0.5
    hint.anchor_right = 0.5
    hint.anchor_top = 1.0
    hint.anchor_bottom = 1.0
    hint.position = Vector2(-145, -28)
    hint.size = Vector2(290, 20)
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hint.add_theme_font_size_override("font_size", 10)
    hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.58))
    layer.add_child(hint)
    var joystick := Control.new()
    joystick.set_script(JoystickScript)
    joystick.anchor_left = 0.0
    joystick.anchor_top = 1.0
    joystick.anchor_right = 0.0
    joystick.anchor_bottom = 1.0
    joystick.position = Vector2(24, -188)
    joystick.size = Vector2(164, 164)
    joystick.vector_changed.connect(_on_joystick_changed)
    layer.add_child(joystick)
    dialogue_panel = PanelContainer.new()
    dialogue_panel.anchor_left = 0.5
    dialogue_panel.anchor_right = 0.5
    dialogue_panel.anchor_top = 1.0
    dialogue_panel.anchor_bottom = 1.0
    dialogue_panel.position = Vector2(-190, -108)
    dialogue_panel.custom_minimum_size = Vector2(380, 62)
    dialogue_panel.visible = false
    var dialogue_style := StyleBoxFlat.new()
    dialogue_style.bg_color = Color(0.055, 0.075, 0.09, 0.94)
    dialogue_style.border_color = Color(0.25, 0.62, 0.72, 0.9)
    dialogue_style.set_border_width_all(1)
    dialogue_style.set_corner_radius_all(12)
    dialogue_panel.add_theme_stylebox_override("panel", dialogue_style)
    dialogue_label = Label.new()
    dialogue_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    dialogue_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    dialogue_label.add_theme_font_size_override("font_size", 14)
    dialogue_label.add_theme_color_override("font_color", Color(0.94, 0.97, 0.98))
    dialogue_panel.add_child(dialogue_label)
    layer.add_child(dialogue_panel)
    interaction_hint = Label.new()
    interaction_hint.text = "WARGA DI DEKATMU"
    interaction_hint.anchor_left = 1.0
    interaction_hint.anchor_right = 1.0
    interaction_hint.anchor_top = 1.0
    interaction_hint.anchor_bottom = 1.0
    interaction_hint.position = Vector2(-175, -188)
    interaction_hint.size = Vector2(150, 22)
    interaction_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    interaction_hint.add_theme_font_size_override("font_size", 11)
    interaction_hint.add_theme_color_override("font_color", Color(0.88, 0.95, 0.98))
    interaction_hint.visible = false
    layer.add_child(interaction_hint)
    interaction_button = Button.new()
    interaction_button.text = "SAPA"
    interaction_button.anchor_left = 1.0
    interaction_button.anchor_right = 1.0
    interaction_button.anchor_top = 1.0
    interaction_button.anchor_bottom = 1.0
    interaction_button.position = Vector2(-124, -164)
    interaction_button.custom_minimum_size = Vector2(92, 48)
    interaction_button.add_theme_font_size_override("font_size", 15)
    interaction_button.visible = false
    interaction_button.pressed.connect(_interact_with_npc)
    layer.add_child(interaction_button)
    var sprint := Button.new()
    sprint.text = "LARI"
    sprint.anchor_left = 1.0
    sprint.anchor_right = 1.0
    sprint.anchor_top = 1.0
    sprint.anchor_bottom = 1.0
    sprint.position = Vector2(-124, -112)
    sprint.custom_minimum_size = Vector2(92, 62)
    sprint.add_theme_font_size_override("font_size", 16)
    sprint.button_down.connect(func(): player.sprinting = true)
    sprint.button_up.connect(func(): player.sprinting = false)
    layer.add_child(sprint)

func _on_joystick_changed(value: Vector2) -> void:
    player.move_input = value

func _spawn_pedestrians() -> void:
    var npc_script = preload("res://scripts/pedestrian.gd")
    var positions := [Vector3(-10.5, 0, -22), Vector3(10.5, 0, 24), Vector3(-10.5, 0, 43), Vector3(10.5, 0, -48), Vector3(-22, 0, 10.5), Vector3(38, 0, -10.5), Vector3(-48, 0, -10.5), Vector3(52, 0, 10.5), Vector3(-11.0, 0, -58), Vector3(11.0, 0, 61), Vector3(-12.0, 0, 72), Vector3(12.0, 0, -73), Vector3(-36, 0, 11.0), Vector3(61, 0, -11.0)]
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
        vehicle.position = Vector3(vehicle.lane_x, 0, -65.0 + float(i) * 36.0)
        add_child(vehicle)
