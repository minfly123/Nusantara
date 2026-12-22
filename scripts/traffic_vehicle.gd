extends Node3D

@export var speed := 7.0
@export var lane_x := 3.0
@export var direction_sign := 1.0
var road_limit := 86.0

func _mat(color: Color) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = 0.58
    return m

func _box(size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
    var part := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    part.mesh = mesh
    part.position = pos
    part.material_override = _mat(color)
    add_child(part)
    return part

func _ready() -> void:
    var paint := Color.from_hsv(randf(), 0.62, 0.82)
    var dark := Color(0.07, 0.08, 0.09)
    var glass := Color(0.11, 0.2, 0.25)
    _box(Vector3(1.9, 0.48, 3.8), Vector3(0, 0.68, 0), paint)
    _box(Vector3(1.62, 0.58, 1.95), Vector3(0, 1.18, -0.12), paint)
    _box(Vector3(1.48, 0.42, 1.68), Vector3(0, 1.22, -0.12), glass)
    _box(Vector3(1.96, 0.16, 0.16), Vector3(0, 0.52, -1.92), dark)
    _box(Vector3(1.96, 0.16, 0.16), Vector3(0, 0.52, 1.92), dark)
    for side in [-1.0, 1.0]:
        for axle in [-1.18, 1.18]:
            var wheel := MeshInstance3D.new()
            var wheel_mesh := CylinderMesh.new()
            wheel_mesh.top_radius = 0.34
            wheel_mesh.bottom_radius = 0.34
            wheel_mesh.height = 0.22
            wheel.mesh = wheel_mesh
            wheel.rotation_degrees.z = 90
            wheel.position = Vector3(side * 0.96, 0.39, axle)
            wheel.material_override = _mat(dark)
            add_child(wheel)
        _box(Vector3(0.22, 0.18, 0.12), Vector3(side * 0.68, 0.72, -1.94), Color(1.0, 0.83, 0.55))
        _box(Vector3(0.22, 0.18, 0.12), Vector3(side * 0.68, 0.72, 1.94), Color(0.72, 0.08, 0.06))
    _box(Vector3(1.15, 0.1, 0.28), Vector3(0, 0.95, -1.97), Color(0.82, 0.84, 0.82))

func _process(delta: float) -> void:
    position.z += speed * direction_sign * delta
    if position.z > road_limit:
        position.z = -road_limit
    elif position.z < -road_limit:
        position.z = road_limit
