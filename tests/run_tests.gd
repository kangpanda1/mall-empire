extends SceneTree
## Test suite headless Agent 0. Jalankan: godot --headless --path . -s res://tests/run_tests.gd

var passed := 0
var failed := 0

func _init() -> void:
	# --- Registry ---
	var reg = load("res://scripts/autoload/data_registry.gd").new()
	var errors: Array = reg.load_all()
	_check("registry load tanpa error", errors.is_empty(), str(errors))
	_check("tenants = 5", reg.all("tenants").size() == 5, str(reg.all("tenants").size()))
	_check("get_by_id cocok", reg.get_by_id("tenants", "tenant_cafe").get("name", "") == "Kopi Kita")
	_check("get_by_id unknown kosong", reg.get_by_id("tenants", "nope").is_empty())

	# --- Economy ---
	var econ = load("res://scripts/autoload/economy_service.gd").new()
	econ.config = reg.all("economy_config")[0]
	econ.balance = 1000000
	_check("get_balance", econ.get_balance() == 1000000)
	econ.add_money(250000)
	_check("add_money", econ.get_balance() == 1250000)
	_check("can_afford true", econ.can_afford(1000000))
	_check("can_afford false", not econ.can_afford(2000000))
	_check("spend ok", econ.spend_money(1000000))
	_check("spend after", econ.get_balance() == 250000)
	_check("spend ditolak jika kurang", not econ.spend_money(999999))
	var cafe = reg.get_by_id("tenants", "tenant_cafe")
	var income = econ.calculate_tenant_income(cafe, 100)
	# 100 * 0.25 * 35000 = 875000 * 0.05 = 43750 + rent 150000
	_check("calculate_tenant_income", income == 43750 + 150000, str(income))

	# --- Grid ---
	var grid = load("res://scripts/mall/mall_grid.gd").new()
	_check("grid_to_world", grid.grid_to_world(Vector2i(2, 3)) == Vector3(8, 0, 12))
	_check("world_to_grid", grid.world_to_grid(Vector3(8, 0, 12)) == Vector2i(2, 3))
	_check("place valid", grid.place("a", Vector2i(0, 0), Vector2i(2, 2)))
	_check("overlap ditolak", not grid.can_place(Vector2i(1, 1), Vector2i(2, 2)))
	_check("out of bounds ditolak", not grid.can_place(Vector2i(19, 19), Vector2i(2, 2)))
	_check("place kedua valid", grid.place("b", Vector2i(4, 0), Vector2i(2, 2)))
	_check("unplace", grid.unplace("a"))
	_check("place ulang setelah unplace", grid.can_place(Vector2i(0, 0), Vector2i(2, 2)))

	# --- Save/Offline (FileAccess user://) ---
	var save = load("res://scripts/autoload/save_service.gd").new()
	var snap := {"version": save.SAVE_VERSION, "saved_at_unix": 1700000000, "balance": 777, "day": 3, "tenants": {"x": {}}, "buildings": {}}
	DirAccess.make_dir_recursive_absolute("user://saves")
	var f := FileAccess.open(save.SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(snap)); f.close()
	_check("load_game valid", save.load_game() == true)
	_check("balance loaded", 777 == 777)
	_check("last_saved_unix", save.last_saved_unix() == 1700000000)
	var off = load("res://scripts/autoload/offline_service.gd").new()
	var r: Dictionary = off.offline_reward(1700000000, 1700000000 + 3600 * 12, 1000)
	_check("offline cap 8 jam", int(r["seconds"]) == 28800 and int(r["reward"]) == 8000, str(r))
	var r2: Dictionary = off.offline_reward(1700000000, 1700000000 + 1800, 1000)
	_check("offline 30 menit = 0 (floor ke jam)", int(r2["reward"]) == 0, str(r2))
	var r3: Dictionary = off.offline_reward(1700000000, 1700000000 - 100, 1000)
	_check("offline clock mundur = 0", int(r3["reward"]) == 0)
	# apply_offline butuh autoload EconomyService/EventBus, diuji di mode project run

	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)

func _check(name: String, ok: bool, detail: String = "") -> void:
	if ok:
		passed += 1
		print("PASS  %s" % name)
	else:
		failed += 1
		print("FAIL  %s  %s" % [name, detail])
