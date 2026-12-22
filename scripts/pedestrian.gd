extends CharacterBody3D

@export var walk_speed := 1.6
@export var roam_radius := 10.0
var home_position := Vector3.ZERO
var target_position := Vector3.ZERO
var wait_time := 0.0
var rng := RandomNumberGenerator.new()

func _ready() -> void:
    home_position = global_position
    rng.randomize()
    _choose_target()
    var body := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = 0.28
    mesh.height = 1.45
    body.mesh = mesh
    body.position.y = 0.78
    var material := StandardMaterial3D.new()
    material.albedo_color = Color.from_hsv(rng.randf(), 0.48, 0.78)
    body.material_override = material
    add_child(body)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.28
    shape.height = 1.5
    collision.shape = shape
    collision.position.y = 0.78
    add_child(collision)

func _choose_target() -> void:
    target_position = home_position + Vector3(rng.randf_range(-roam_radius, roam_radius), 0, rng.randf_range(-roam_radius, roam_radius))
    target_position.y = home_position.y

func _physics_process(delta: float) -> void:
    if wait_time > 0.0:
        wait_time -= delta
        return
    var offset := target_position - global_position
    offset.y = 0.0
    if offset.length() < 0.7:
        wait_time = rng.randf_range(0.8, 2.5)
        _choose_target()
        return
    var direction := offset.normalized()
    velocity.x = direction.x * walk_speed
    velocity.z = direction.z * walk_speed
    if not is_on_floor():
        velocity.y -= 18.0 * delta
    else:
        velocity.y = 0.0
    move_and_slide()
    rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 5.0)
