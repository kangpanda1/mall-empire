extends Node
## Test suite Agent 0, dijalankan dalam project (autoload aktif).
## godot --headless --path . res://tests/test_runner.tscn

var passed := 0
var failed := 0

func _ready() -> void:
	var errors: Array = DataRegistry.load_all()
	_check("registry load tanpa error", errors.is_empty(), str(errors))
	_check("tenants = 5", DataRegistry.all("tenants").size() == 5, str(DataRegistry.all("tenants").size()))
	_check("staff = 2", DataRegistry.all("staff").size() == 2)
	_check("quests = 3", DataRegistry.all("quests").size() == 3)
	_check("get_by_id cocok", DataRegistry.get_by_id("tenants", "tenant_cafe").get("name", "") == "Kopi Kita")
	_check("get_by_id unknown kosong", DataRegistry.get_by_id("tenants", "nope").is_empty())

	EconomyService.setup()
	EconomyService.balance = 1000000
	_check("get_balance", EconomyService.get_balance() == 1000000)
	EconomyService.add_money(250000)
	_check("add_money", EconomyService.get_balance() == 1250000)
	_check("can_afford true", EconomyService.can_afford(1000000))
	_check("can_afford false", not EconomyService.can_afford(2000000))
	_check("spend ok", EconomyService.spend_money(1000000))
	_check("spend after", EconomyService.get_balance() == 250000)
	_check("spend ditolak jika kurang", not EconomyService.spend_money(999999))
	var cafe: Dictionary = DataRegistry.get_by_id("tenants", "tenant_cafe")
	var income: int = EconomyService.calculate_tenant_income(cafe, 100)
	_check("calculate_tenant_income", income == 43750 + 150000, str(income))
	_check("daily_operating_expenses", EconomyService.daily_operating_expenses() == 405000, str(EconomyService.daily_operating_expenses()))

	var ok_place: bool = MallService.try_place("t1", "shop", Vector2i(0, 0), Vector2i(2, 2))
	_check("try_place valid", ok_place)
	_check("overlap ditolak", not MallService.try_place("t2", "shop", Vector2i(1, 1), Vector2i(2, 2)))
	_check("out of bounds ditolak", not MallService.try_place("t3", "shop", Vector2i(19, 19), Vector2i(2, 2)))
	_check("world_pos", MallService.world_pos("t1") == Vector3(0, 0, 0))
	_check("grid_to_world", MallService.grid.grid_to_world(Vector2i(2, 3)) == Vector3(8, 0, 12))
	_check("world_to_grid", MallService.grid.world_to_grid(Vector3(8, 0, 12)) == Vector2i(2, 3))
	_check("remove", MallService.remove("t1") and not MallService.grid.is_occupied(Vector2i(0, 0)))

	_check("open_tenant", TenantService.open_tenant("tenant_cafe", Vector2i(2, 2)))
	_check("upgrade_tenant", TenantService.upgrade_tenant("tenant_cafe"))
	_check("tenant level 2", int(TenantService.active_tenants["tenant_cafe"]["level"]) == 2)

	var sv: Dictionary = SaveService.snapshot()
	sv["balance"] = 7777
	_check("snapshot punya version", int(sv["version"]) == SaveService.SAVE_VERSION)

	var off_res: Dictionary = OfflineService.offline_reward(1700000000, 1700000000 + 3600 * 12, 1000)
	_check("offline cap 8 jam", int(off_res["seconds"]) == 28800 and int(off_res["reward"]) == 8000, str(off_res))
	var off2: Dictionary = OfflineService.offline_reward(1700000000, 1700000000 + 1800, 1000)
	_check("offline 30 menit = 0", int(off2["reward"]) == 0)
	var off3: Dictionary = OfflineService.offline_reward(1700000000, 1700000000 - 100, 1000)
	_check("offline clock mundur = 0", int(off3["reward"]) == 0)

	var prog: Node = load("res://scripts/autoload/progression_service.gd").new()
	prog.add_xp(999999)
	_check("level up progression", prog.level > 1, str(prog.level))

	var sim: int = SimulationService.visitors_for_tenant(cafe)
	_check("simulasi pengunjung > 0", sim > 0, str(sim))

	print("RESULT: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)

func _check(name: String, ok: bool, detail: String = "") -> void:
	if ok:
		passed += 1
		print("PASS  %s" % name)
	else:
		failed += 1
		print("FAIL  %s  %s" % [name, detail])
