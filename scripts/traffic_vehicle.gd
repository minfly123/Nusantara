extends Node3D

@export var speed := 7.0
@export var lane_x := 3.0
@export var direction_sign := 1.0
var road_limit := 86.0

func _ready() -> void:
    var paint := StandardMaterial3D.new()
    paint.albedo_color = Color.from_hsv(randf(), 0.68, 0.82)
    var chassis := MeshInstance3D.new()
    var chassis_mesh := BoxMesh.new()
    chassis_mesh.size = Vector3(1.8, 0.65, 3.6)
    chassis.mesh = chassis_mesh
    chassis.position.y = 0.72
    chassis.material_override = paint
    add_child(chassis)
    var cabin := MeshInstance3D.new()
    var cabin_mesh := BoxMesh.new()
    cabin_mesh.size = Vector3(1.45, 0.62, 1.7)
    cabin.mesh = cabin_mesh
    cabin.position = Vector3(0, 1.32, -0.15)
    var glass := StandardMaterial3D.new()
    glass.albedo_color = Color(0.13, 0.2, 0.24)
    cabin.material_override = glass
    add_child(cabin)
    for side in [-1.0, 1.0]:
        for axle in [-1.1, 1.1]:
            var wheel := MeshInstance3D.new()
            var wheel_mesh := CylinderMesh.new()
            wheel_mesh.top_radius = 0.34
            wheel_mesh.bottom_radius = 0.34
            wheel_mesh.height = 0.2
            wheel.mesh = wheel_mesh
            wheel.rotation_degrees.z = 90
            wheel.position = Vector3(side * 0.91, 0.42, axle)
            wheel.material_override = glass
            add_child(wheel)

func _process(delta: float) -> void:
    position.z += speed * direction_sign * delta
    if position.z > road_limit:
        position.z = -road_limit
    elif position.z < -road_limit:
        position.z = road_limit
