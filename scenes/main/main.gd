extends Node3D
const MallGrid = preload("res://scripts/mall/mall_grid.gd")
## Prototype: ground floor 20x16, entrance, 3 placeholder shops, kamera iso, lighting, UI minimal.

func _ready() -> void:
    var errors := DataRegistry.load_all()
    for e in errors:
        push_warning("DataRegistry: " + e)
    GameManager.start_new_game()
    _build_ground()
    _build_shops()
    var ui := CanvasLayer.new()
    var label := Label.new()
    label.name = "BalanceLabel"
    label.position = Vector2(24, 16)
    label.text = "Saldo: Rp %d | Hari %d" % [EconomyService.get_balance(), GameManager.day]
    ui.add_child(label)
    add_child(ui)
    EventBus.money_changed.connect(func(_b, _d): label.text = "Saldo: Rp %d | Hari %d" % [EconomyService.get_balance(), GameManager.day])

func _build_ground() -> void:
    var ground := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(MallGrid.WIDTH * MallGrid.CELL_SIZE, MallGrid.HEIGHT * MallGrid.CELL_SIZE)
    ground.mesh = plane
    ground.position = Vector3(MallGrid.WIDTH * MallGrid.CELL_SIZE * 0.5, 0, MallGrid.HEIGHT * MallGrid.CELL_SIZE * 0.5)
    add_child(ground)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-55, -30, 0)
    add_child(sun)
    var env := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_COLOR
    e.background_color = Color(0.12, 0.12, 0.16)
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color(0.7, 0.7, 0.8)
    e.ambient_light_energy = 0.6
    env.environment = e
    add_child(env)

func _build_shops() -> void:
    var shops := [
        {"id": "shop_cafe", "origin": Vector2i(2, 2), "size": Vector2i(2, 2)},
        {"id": "shop_fashion", "origin": Vector2i(6, 2), "size": Vector2i(2, 3)},
        {"id": "shop_electronics", "origin": Vector2i(10, 2), "size": Vector2i(3, 2)},
    ]
    for s in shops:
        MallService.try_place(s["id"], "shop", s["origin"], s["size"])
        TenantService.open_tenant(_tenant_for(s["id"]), s["origin"])
        var box := MeshInstance3D.new()
        var bm := BoxMesh.new()
        bm.size = Vector3(s["size"].x * MallGrid.CELL_SIZE * 0.9, 3.0, s["size"].y * MallGrid.CELL_SIZE * 0.9)
        box.mesh = bm
        box.position = MallService.world_pos(s["id"]) + Vector3(s["size"].x * MallGrid.CELL_SIZE * 0.5, 1.5, s["size"].y * MallGrid.CELL_SIZE * 0.5)
        add_child(box)
    # Entrance (jalur datang pengunjung), ditempatkan via validasi grid yang sama
    MallService.try_place("entrance", "entrance", Vector2i(9, 15), Vector2i(2, 1))

func _tenant_for(shop_id: String) -> String:
    match shop_id:
        "shop_cafe": return "tenant_cafe"
        "shop_fashion": return "tenant_fashion"
        _: return "tenant_electronics"
