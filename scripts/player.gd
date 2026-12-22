extends CharacterBody3D

@export var walk_speed := 5.0
@export var acceleration := 18.0
@export var gravity := 18.0

var move_input := Vector2.ZERO

func _ready() -> void:
    var body_mesh := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.38
    capsule.height = 1.65
    body_mesh.mesh = capsule
    body_mesh.position.y = 0.92
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.12, 0.27, 0.42)
    body_mesh.material_override = material
    add_child(body_mesh)

    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.38
    shape.height = 1.8
    collision.shape = shape
    collision.position.y = 0.9
    add_child(collision)

    var camera := Camera3D.new()
    camera.position = Vector3(0, 2.5, 6.0)
    camera.rotation_degrees.x = -13.0
    camera.current = true
    add_child(camera)

func _physics_process(delta: float) -> void:
    var input_vector := move_input
    if input_vector.length() < 0.01:
        input_vector = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    input_vector = input_vector.limit_length(1.0)
    var direction := Vector3(input_vector.x, 0, input_vector.y)
    var target := direction * walk_speed
    velocity.x = move_toward(velocity.x, target.x, acceleration * delta)
    velocity.z = move_toward(velocity.z, target.z, acceleration * delta)
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0
    move_and_slide()
    if direction.length() > 0.1:
        rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 10.0)
