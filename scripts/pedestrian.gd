extends CharacterBody3D

@export var walk_speed := 1.25
@export var roam_radius := 5.5
var home_position := Vector3.ZERO
var target_position := Vector3.ZERO
var wait_time := 0.0
var rng := RandomNumberGenerator.new()
var visual: Node3D
var left_arm: Node3D
var right_arm: Node3D
var left_leg: Node3D
var right_leg: Node3D
var walk_clock := 0.0
var npc_name := "Warga"
var dialogue_index := 0
var dialogue_lines: Array[String] = []


func _ready() -> void:
    home_position = global_position
    rng.randomize()
    var names := ["Asep", "Dewi", "Rizal", "Siti", "Budi", "Nadia", "Fajar", "Putri", "Agus", "Rani", "Dimas", "Lina"]
    npc_name = names[rng.randi_range(0, names.size() - 1)]
    dialogue_lines = [
        "Halo! Lagi jalan-jalan di sekitar sini?",
        "Daerah sini lumayan ramai kalau sore.",
        "Kalau cari makan, coba cek warung dekat persimpangan."
    ]
    dialogue_index = rng.randi_range(0, dialogue_lines.size() - 1)
    _build_humanoid()
    _choose_target()
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.27
    shape.height = 1.62
    collision.shape = shape
    collision.position.y = 0.81
    add_child(collision)

func _material(color: Color) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = 0.86
    return m

func _piece(parent: Node3D, mesh: PrimitiveMesh, pos: Vector3, scale_value: Vector3, color: Color) -> MeshInstance3D:
    var part := MeshInstance3D.new()
    part.mesh = mesh
    part.position = pos
    part.scale = scale_value
    part.material_override = _material(color)
    parent.add_child(part)
    return part

func _build_humanoid() -> void:
    visual = Node3D.new()
    add_child(visual)
    var skin_tones := [Color(0.55, 0.34, 0.23), Color(0.68, 0.44, 0.31), Color(0.77, 0.55, 0.39), Color(0.46, 0.28, 0.2)]
    var shirts := [Color(0.12, 0.32, 0.48), Color(0.58, 0.2, 0.16), Color(0.2, 0.39, 0.27), Color(0.72, 0.58, 0.34), Color(0.3, 0.28, 0.43), Color(0.72, 0.72, 0.68)]
    var pants_colors := [Color(0.12, 0.15, 0.2), Color(0.25, 0.22, 0.18), Color(0.18, 0.24, 0.27)]
    var skin: Color = skin_tones[rng.randi_range(0, skin_tones.size() - 1)]
    var shirt: Color = shirts[rng.randi_range(0, shirts.size() - 1)]
    var pants: Color = pants_colors[rng.randi_range(0, pants_colors.size() - 1)]
    var dark := Color(0.055, 0.06, 0.07)
    _piece(visual, CapsuleMesh.new(), Vector3(0, 1.04, 0), Vector3(0.62, 0.65, 0.42), shirt)
    _piece(visual, SphereMesh.new(), Vector3(0, 1.79, 0), Vector3(0.39, 0.45, 0.37), skin)
    _piece(visual, SphereMesh.new(), Vector3(0, 2.02, 0.015), Vector3(0.4, 0.22, 0.39), dark)
    _piece(visual, SphereMesh.new(), Vector3(-0.13, 1.82, -0.31), Vector3(0.035, 0.035, 0.025), Color(0.035, 0.035, 0.03))
    _piece(visual, SphereMesh.new(), Vector3(0.13, 1.82, -0.31), Vector3(0.035, 0.035, 0.025), Color(0.035, 0.035, 0.03))
    _piece(visual, SphereMesh.new(), Vector3(0, 1.73, -0.35), Vector3(0.045, 0.07, 0.045), skin)
    for side in [-1.0, 1.0]:
        var ear := _piece(visual, SphereMesh.new(), Vector3(side * 0.37, 1.78, 0), Vector3(0.1, 0.13, 0.09), skin)
    left_arm = Node3D.new()
    left_arm.position = Vector3(-0.34, 1.39, 0)
    visual.add_child(left_arm)
    _piece(left_arm, CapsuleMesh.new(), Vector3(0, -0.34, 0), Vector3(0.23, 0.57, 0.24), shirt)
    _piece(left_arm, SphereMesh.new(), Vector3(0, -0.69, -0.01), Vector3(0.12, 0.14, 0.12), skin)
    right_arm = Node3D.new()
    right_arm.position = Vector3(0.34, 1.39, 0)
    visual.add_child(right_arm)
    _piece(right_arm, CapsuleMesh.new(), Vector3(0, -0.34, 0), Vector3(0.23, 0.57, 0.24), shirt)
    _piece(right_arm, SphereMesh.new(), Vector3(0, -0.69, -0.01), Vector3(0.12, 0.14, 0.12), skin)
    left_leg = Node3D.new()
    left_leg.position = Vector3(-0.14, 0.72, 0)
    visual.add_child(left_leg)
    _piece(left_leg, CapsuleMesh.new(), Vector3(0, -0.32, 0), Vector3(0.25, 0.58, 0.27), pants)
    _piece(left_leg, BoxMesh.new(), Vector3(0, -0.62, -0.09), Vector3(0.28, 0.17, 0.46), dark)
    right_leg = Node3D.new()
    right_leg.position = Vector3(0.14, 0.72, 0)
    visual.add_child(right_leg)
    _piece(right_leg, CapsuleMesh.new(), Vector3(0, -0.32, 0), Vector3(0.25, 0.58, 0.27), pants)
    _piece(right_leg, BoxMesh.new(), Vector3(0, -0.62, -0.09), Vector3(0.28, 0.17, 0.46), dark)

func _choose_target() -> void:
    target_position = home_position + Vector3(rng.randf_range(-roam_radius, roam_radius), 0, rng.randf_range(-roam_radius, roam_radius))
    target_position.y = home_position.y

func _physics_process(delta: float) -> void:
    if wait_time > 0.0:
        wait_time -= delta
        _relax_pose(delta)
        return
    var offset := target_position - global_position
    offset.y = 0.0
    if offset.length() < 0.65:
        wait_time = rng.randf_range(1.0, 3.2)
        _choose_target()
        return
    var direction := offset.normalized()
    velocity.x = direction.x * walk_speed
    velocity.z = direction.z * walk_speed
    if not is_on_floor():
        velocity.y -= 20.0 * delta
    else:
        velocity.y = 0.0
    move_and_slide()
    rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 5.5)
    walk_clock += delta * 7.5
    var swing := sin(walk_clock) * 0.48
    left_leg.rotation.x = swing
    right_leg.rotation.x = -swing
    left_arm.rotation.x = -swing * 0.7
    right_arm.rotation.x = swing * 0.7
    visual.position.y = abs(sin(walk_clock * 2.0)) * 0.025

func _relax_pose(delta: float) -> void:
    left_leg.rotation.x = move_toward(left_leg.rotation.x, 0.0, delta * 3.0)
    right_leg.rotation.x = move_toward(right_leg.rotation.x, 0.0, delta * 3.0)
    left_arm.rotation.x = move_toward(left_arm.rotation.x, 0.0, delta * 3.0)
    right_arm.rotation.x = move_toward(right_arm.rotation.x, 0.0, delta * 3.0)
    visual.position.y = move_toward(visual.position.y, 0.0, delta * 0.1)

func interact() -> String:
    var line := dialogue_lines[dialogue_index]
    dialogue_index = (dialogue_index + 1) % dialogue_lines.size()
    wait_time = maxf(wait_time, 2.0)
    return npc_name + ": " + line
