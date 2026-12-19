extends Node3D

const PlayerScript = preload("res://player.gd")
const EnemyScript = preload("res://enemy.gd")

var player: CharacterBody3D
var status_label: Label
var enemies_left := 0

func _ready() -> void:
    _build_environment()
    _spawn_player()
    _spawn_enemies()
    _build_hud()
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _build_environment() -> void:
    var world_env := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    var sky_mat := ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = Color(0.012, 0.025, 0.05)
    sky_mat.sky_horizon_color = Color(0.12, 0.16, 0.19)
    sky_mat.ground_bottom_color = Color(0.025, 0.03, 0.035)
    sky_mat.ground_horizon_color = Color(0.12, 0.13, 0.12)
    env.sky.sky_material = sky_mat
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.22, 0.26, 0.31)
    env.ambient_light_energy = 0.55
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    world_env.environment = env
    add_child(world_env)

    var moon := DirectionalLight3D.new()
    moon.rotation_degrees = Vector3(-48, -32, 0)
    moon.light_color = Color(0.48, 0.58, 0.72)
    moon.light_energy = 0.65
    moon.shadow_enabled = true
    add_child(moon)

    _box("Ground", Vector3(0, -0.6, 0), Vector3(90, 1, 90), Color(0.19, 0.20, 0.18), true)
    # Perimeter barriers and scattered cover.
    for x in [-42.0, 42.0]:
        _box("Perimeter wall", Vector3(x, 1.4, 0), Vector3(1.2, 4, 84), Color(0.22, 0.25, 0.24), true)
    for z in [-42.0, 42.0]:
        _box("Perimeter wall", Vector3(0, 1.4, z), Vector3(84, 4, 1.2), Color(0.22, 0.25, 0.24), true)

    _box("Command building", Vector3(-13, 3.0, -16), Vector3(17, 7, 12), Color(0.25, 0.28, 0.27), true)
    _box("Barracks", Vector3(17, 2.3, -20), Vector3(14, 5.5, 11), Color(0.29, 0.30, 0.27), true)
    _box("Storage hangar", Vector3(19, 3.5, 17), Vector3(19, 7, 15), Color(0.20, 0.23, 0.23), true)
    _box("Watch tower base", Vector3(-25, 2.0, 18), Vector3(5, 4, 5), Color(0.24, 0.27, 0.26), true)
    _box("Watch tower deck", Vector3(-25, 7.0, 18), Vector3(7, 0.5, 7), Color(0.28, 0.30, 0.29), true)
    for x in [-28.0, -22.0]:
        for z in [15.0, 21.0]:
            _box("Tower support", Vector3(x, 4.5, z), Vector3(0.35, 5, 0.35), Color(0.17, 0.19, 0.19), true)

    var cover_positions = [
        Vector3(-4, 0.7, -7), Vector3(5, 0.7, -11), Vector3(9, 0.7, 4),
        Vector3(-11, 0.7, 8), Vector3(2, 0.7, 16), Vector3(-19, 0.7, -2),
        Vector3(27, 0.7, -5), Vector3(-30, 0.7, -12)
    ]
    for pos in cover_positions:
        _box("Concrete cover", pos, Vector3(3.2, 1.4, 1.5), Color(0.32, 0.33, 0.30), true)

    # Warm security lamps make the compound readable without external textures.
    for pos in [Vector3(-12, 8, -9), Vector3(17, 7, -12), Vector3(20, 8, 12), Vector3(-25, 9, 18)]:
        var lamp := OmniLight3D.new()
        lamp.position = pos
        lamp.light_color = Color(1.0, 0.67, 0.36)
        lamp.light_energy = 2.0
        lamp.omni_range = 15.0
        lamp.shadow_enabled = true
        add_child(lamp)

func _box(label: String, pos: Vector3, size: Vector3, color: Color, collision: bool) -> void:
    var body := StaticBody3D.new() if collision else Node3D.new()
    body.name = label
    body.position = pos
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh.mesh = box
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.92
    mesh.material_override = mat
    body.add_child(mesh)
    if collision:
        var shape_node := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = size
        shape_node.shape = shape
        body.add_child(shape_node)
    add_child(body)

func _spawn_player() -> void:
    player = CharacterBody3D.new()
    player.set_script(PlayerScript)
    player.name = "Player"
    player.position = Vector3(0, 1.5, 27)
    add_child(player)

func _spawn_enemies() -> void:
    var spots = [
        Vector3(-8, 1.0, -4), Vector3(8, 1.0, -17), Vector3(23, 1.0, 2),
        Vector3(-22, 1.0, -20), Vector3(1, 1.0, -28), Vector3(29, 1.0, 24)
    ]
    for i in spots.size():
        var enemy := CharacterBody3D.new()
        enemy.set_script(EnemyScript)
        enemy.position = spots[i]
        enemy.name = "Hostile_%02d" % (i + 1)
        enemy.set_meta("spawn_index", i)
        enemy.died.connect(_on_enemy_died)
        add_child(enemy)
        enemies_left += 1

func _build_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    status_label = Label.new()
    status_label.position = Vector2(26, 22)
    status_label.add_theme_font_size_override("font_size", 20)
    status_label.add_theme_color_override("font_color", Color(0.78, 0.9, 0.82))
    layer.add_child(status_label)
    var help := Label.new()
    help.anchor_left = 0.5
    help.anchor_top = 1.0
    help.anchor_right = 0.5
    help.anchor_bottom = 1.0
    help.offset_left = -320
    help.offset_top = -48
    help.offset_right = 320
    help.offset_bottom = -16
    help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    help.text = "WASD MOVE  •  MOUSE AIM  •  CLICK FIRE  •  R RELOAD  •  ESC RELEASE"
    help.add_theme_font_size_override("font_size", 14)
    help.add_theme_color_override("font_color", Color(0.72, 0.78, 0.76))
    layer.add_child(help)
    _refresh_hud()

func _process(_delta: float) -> void:
    _refresh_hud()

func _refresh_hud() -> void:
    if status_label and is_instance_valid(player):
        status_label.text = "BLACKSITE  //  OPERATION DUSK\nHP %d     AMMO %d / %d     HOSTILES %d" % [
            player.health, player.ammo, player.reserve_ammo, enemies_left
        ]

func _on_enemy_died() -> void:
    enemies_left = max(0, enemies_left - 1)
    if enemies_left == 0:
        status_label.text += "\nAREA SECURE  //  OBJECTIVE COMPLETE"
