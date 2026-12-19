extends CharacterBody3D

signal died

var health := 100
var attack_timer := 0.0
var move_timer := 0.0
var wander_direction := Vector3.ZERO
var player: Node3D
var body_mesh: MeshInstance3D

func _ready() -> void:
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.42
    capsule.height = 1.8
    var collision := CollisionShape3D.new()
    collision.shape = capsule
    add_child(collision)

    body_mesh = MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = 0.42
    mesh.height = 1.8
    body_mesh.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.20, 0.27, 0.19)
    mat.roughness = 0.95
    body_mesh.material_override = mat
    add_child(body_mesh)

    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.24
    head_mesh.height = 0.48
    head.mesh = head_mesh
    head.position.y = 1.02
    head.material_override = mat
    add_child(head)

    var eye := OmniLight3D.new()
    eye.position = Vector3(0, 1.05, -0.22)
    eye.light_color = Color(1, 0.12, 0.06)
    eye.light_energy = 0.45
    eye.omni_range = 1.4
    add_child(eye)

    player = get_tree().get_first_node_in_group("player")
    if player == null:
        player = get_tree().current_scene.get_node_or_null("Player")

func _physics_process(delta: float) -> void:
    if health <= 0:
        return
    attack_timer -= delta
    move_timer -= delta

    if not is_on_floor():
        velocity += get_gravity() * delta

    if is_instance_valid(player):
        var to_player: Vector3 = player.global_position - global_position
        to_player.y = 0
        var distance := to_player.length()
        if distance < 24.0 and distance > 2.5:
            var direction := to_player.normalized()
            velocity.x = direction.x * 2.0
            velocity.z = direction.z * 2.0
            look_at(Vector3(player.global_position.x, global_position.y, player.global_position.z), Vector3.UP)
        elif distance <= 2.5 and attack_timer <= 0.0:
            attack_timer = 1.1
            if player.has_method("take_damage"):
                player.take_damage(8)
        else:
            _wander(delta)
    else:
        _wander(delta)

    move_and_slide()

func _wander(delta: float) -> void:
    if move_timer <= 0.0:
        move_timer = randf_range(1.0, 3.0)
        wander_direction = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized()
    velocity.x = wander_direction.x * 0.8
    velocity.z = wander_direction.z * 0.8

func take_damage(amount: int) -> void:
    health -= amount
    if health <= 0:
        died.emit()
        queue_free()
