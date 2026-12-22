extends CharacterBody3D

@export var walk_speed := 5.0
@export var sprint_speed := 7.6
@export var acceleration := 22.0
@export var gravity := 22.0
@export var look_sensitivity := 0.005
@export var camera_pitch_min := -0.72
@export var camera_pitch_max := 0.28

var move_input := Vector2.ZERO
var sprinting := false
var visual_root: Node3D
var camera: Camera3D
var camera_pivot: Node3D
var left_arm: Node3D
var right_arm: Node3D
var left_leg: Node3D
var right_leg: Node3D
var walk_clock := 0.0
var look_finger := -1
var last_look_position := Vector2.ZERO

func _ready() -> void:
    _build_character()
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.34
    shape.height = 1.72
    collision.shape = shape
    collision.position.y = 0.86
    add_child(collision)
    camera_pivot = Node3D.new()
    camera_pivot.position = Vector3(0, 1.48, 0)
    add_child(camera_pivot)
    camera = Camera3D.new()
    camera.position = Vector3(0, 1.05, 5.1)
    camera.rotation_degrees.x = -10.0
    camera.fov = 70.0
    camera.current = true
    camera_pivot.add_child(camera)

func _part(parent: Node3D, shape: PrimitiveMesh, pos: Vector3, color: Color) -> MeshInstance3D:
    var part := MeshInstance3D.new()
    part.mesh = shape
    part.position = pos
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.82
    part.material_override = material
    parent.add_child(part)
    return part

func _build_character() -> void:
    visual_root = Node3D.new()
    add_child(visual_root)
    var skin := Color(0.68, 0.43, 0.29)
    var shirt := Color(0.12, 0.29, 0.48)
    var pants := Color(0.12, 0.15, 0.2)
    _part(visual_root, CapsuleMesh.new(), Vector3(0, 1.02, 0), shirt).scale = Vector3(0.78, 0.72, 0.52)
    _part(visual_root, SphereMesh.new(), Vector3(0, 1.78, 0), skin).scale = Vector3(0.48, 0.54, 0.46)
    var hair := _part(visual_root, SphereMesh.new(), Vector3(0, 1.99, 0.015), Color(0.08, 0.07, 0.06))
    hair.scale = Vector3(0.49, 0.3, 0.47)
    left_arm = Node3D.new()
    left_arm.position = Vector3(-0.36, 1.42, 0)
    visual_root.add_child(left_arm)
    _part(left_arm, CapsuleMesh.new(), Vector3(0, -0.39, 0), shirt).scale = Vector3(0.28, 0.72, 0.3)
    right_arm = Node3D.new()
    right_arm.position = Vector3(0.36, 1.42, 0)
    visual_root.add_child(right_arm)
    _part(right_arm, CapsuleMesh.new(), Vector3(0, -0.39, 0), shirt).scale = Vector3(0.28, 0.72, 0.3)
    left_leg = Node3D.new()
    left_leg.position = Vector3(-0.14, 0.7, 0)
    visual_root.add_child(left_leg)
    _part(left_leg, CapsuleMesh.new(), Vector3(0, -0.31, 0), pants).scale = Vector3(0.32, 0.68, 0.34)
    _part(left_leg, BoxMesh.new(), Vector3(0, -0.61, -0.07), Color(0.055, 0.06, 0.07)).scale = Vector3(0.34, 0.2, 0.55)
    right_leg = Node3D.new()
    right_leg.position = Vector3(0.14, 0.7, 0)
    visual_root.add_child(right_leg)
    _part(right_leg, CapsuleMesh.new(), Vector3(0, -0.31, 0), pants).scale = Vector3(0.32, 0.68, 0.34)
    _part(right_leg, BoxMesh.new(), Vector3(0, -0.61, -0.07), Color(0.055, 0.06, 0.07)).scale = Vector3(0.34, 0.2, 0.55)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and event.position.x > get_viewport().get_visible_rect().size.x * 0.42 and look_finger == -1:
            look_finger = event.index
            last_look_position = event.position
        elif not event.pressed and event.index == look_finger:
            look_finger = -1
    elif event is InputEventScreenDrag and event.index == look_finger:
        _rotate_camera(event.position - last_look_position)
        last_look_position = event.position
    elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
        _rotate_camera(event.relative)

func _rotate_camera(delta: Vector2) -> void:
    camera_pivot.rotation.y -= delta.x * look_sensitivity
    camera_pivot.rotation.x = clampf(camera_pivot.rotation.x - delta.y * look_sensitivity, camera_pitch_min, camera_pitch_max)

func _physics_process(delta: float) -> void:
    var input_vector := move_input
    if input_vector.length() < 0.05:
        input_vector = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    input_vector = input_vector.limit_length(1.0)
    var basis := camera_pivot.global_transform.basis
    var forward := -basis.z
    var right := basis.x
    forward.y = 0.0
    right.y = 0.0
    forward = forward.normalized()
    right = right.normalized()
    var direction := (right * input_vector.x + forward * -input_vector.y).normalized()
    var speed := sprint_speed if sprinting else walk_speed
    var target := direction * speed * input_vector.length()
    velocity.x = move_toward(velocity.x, target.x, acceleration * delta)
    velocity.z = move_toward(velocity.z, target.z, acceleration * delta)
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0
    move_and_slide()
    if direction.length() > 0.08:
        rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 10.0)
        walk_clock += delta * (13.0 if sprinting else 9.0) * input_vector.length()
        var swing := sin(walk_clock) * 0.62
        left_leg.rotation.x = swing
        right_leg.rotation.x = -swing
        left_arm.rotation.x = -swing * 0.72
        right_arm.rotation.x = swing * 0.72
        visual_root.position.y = abs(sin(walk_clock * 2.0)) * 0.035
    else:
        left_leg.rotation.x = move_toward(left_leg.rotation.x, 0.0, delta * 5.0)
        right_leg.rotation.x = move_toward(right_leg.rotation.x, 0.0, delta * 5.0)
        left_arm.rotation.x = move_toward(left_arm.rotation.x, 0.0, delta * 5.0)
        right_arm.rotation.x = move_toward(right_arm.rotation.x, 0.0, delta * 5.0)
        visual_root.position.y = move_toward(visual_root.position.y, 0.0, delta * 0.2)
