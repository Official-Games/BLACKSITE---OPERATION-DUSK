extends CharacterBody3D

const SPEED := 6.2
const SPRINT_SPEED := 9.0
const JUMP_VELOCITY := 4.5
const MOUSE_SENSITIVITY := 0.0022
const MAG_SIZE := 30

var health := 100
var ammo := MAG_SIZE
var reserve_ammo := 120
var fire_cooldown := 0.0
var reload_time := 0.0
var pitch := 0.0
var camera: Camera3D
var weapon_ray: RayCast3D

func _ready() -> void:
    _make_collision()
    camera = Camera3D.new()
    camera.position = Vector3(0, 0.55, 0)
    camera.current = true
    add_child(camera)
    weapon_ray = RayCast3D.new()
    weapon_ray.target_position = Vector3(0, 0, -100)
    weapon_ray.collide_with_areas = true
    weapon_ray.collide_with_bodies = true
    camera.add_child(weapon_ray)
    _make_weapon_viewmodel()

func _make_collision() -> void:
    var shape_node := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.42
    shape.height = 1.8
    shape_node.shape = shape
    add_child(shape_node)

func _make_weapon_viewmodel() -> void:
    var weapon := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = Vector3(0.16, 0.16, 0.72)
    weapon.mesh = mesh
    weapon.position = Vector3(0.32, -0.28, -0.55)
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.075, 0.09, 0.085)
    mat.metallic = 0.65
    mat.roughness = 0.35
    weapon.material_override = mat
    camera.add_child(weapon)
    var sight := MeshInstance3D.new()
    var sight_mesh := BoxMesh.new()
    sight_mesh.size = Vector3(0.12, 0.08, 0.13)
    sight.mesh = sight_mesh
    sight.position = Vector3(0.32, -0.16, -0.53)
    sight.material_override = mat
    camera.add_child(sight)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
        pitch = clamp(pitch - event.relative.y * MOUSE_SENSITIVITY, deg_to_rad(-85), deg_to_rad(85))
        camera.rotation.x = pitch
    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
            Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
    fire_cooldown = maxf(0.0, fire_cooldown - delta)
    if reload_time > 0.0:
        reload_time -= delta
        if reload_time <= 0.0:
            var needed := MAG_SIZE - ammo
            var loaded := min(needed, reserve_ammo)
            ammo += loaded
            reserve_ammo -= loaded

    if not is_on_floor():
        velocity += get_gravity() * delta
    elif Input.is_action_just_pressed("jump"):
        velocity.y = JUMP_VELOCITY

    var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
    var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
    var target_speed := SPRINT_SPEED if Input.is_key_pressed(KEY_SHIFT) else SPEED
    if direction:
        velocity.x = direction.x * target_speed
        velocity.z = direction.z * target_speed
    else:
        velocity.x = move_toward(velocity.x, 0.0, SPEED * 8.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, SPEED * 8.0 * delta)
    move_and_slide()

    if Input.is_action_just_pressed("reload"):
        _reload()
    if Input.is_action_pressed("fire") and fire_cooldown <= 0.0 and reload_time <= 0.0:
        _fire()

func _fire() -> void:
    if ammo <= 0:
        _reload()
        return
    ammo -= 1
    fire_cooldown = 0.105
    weapon_ray.force_raycast_update()
    if weapon_ray.is_colliding():
        var hit := weapon_ray.get_collider()
        if hit and hit.has_method("take_damage"):
            hit.take_damage(34)

func _reload() -> void:
    if reload_time <= 0.0 and ammo < MAG_SIZE and reserve_ammo > 0:
        reload_time = 1.45

func take_damage(amount: int) -> void:
    health = max(0, health - amount)
    if health == 0:
        health = 100
        ammo = MAG_SIZE
        reserve_ammo = 120
        global_position = Vector3(0, 1.5, 27)
