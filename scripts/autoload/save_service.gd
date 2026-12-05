extends Node
## SaveService: JSON versioned, atomic write (tmp lalu rename), backup otomatis.

const SAVE_PATH := "user://saves/save_1.json"
const BACKUP_PATH := "user://saves/save_1.bak.json"
const SAVE_VERSION := 1

func snapshot() -> Dictionary:
    return {
        "version": SAVE_VERSION,
        "saved_at_unix": int(Time.get_unix_time_from_system()),
        "balance": EconomyService.get_balance(),
        "day": GameManager.day,
        "tenants": TenantService.active_tenants.duplicate(true),
        "buildings": MallService.buildings.duplicate(true),
    }

func save_game() -> bool:
    var data := snapshot()
    var json := JSON.stringify(data)
    DirAccess.make_dir_recursive_absolute("user://saves")
    if FileAccess.file_exists(SAVE_PATH):
        var bak := FileAccess.open(BACKUP_PATH, FileAccess.WRITE)
        if bak:
            var old := FileAccess.open(SAVE_PATH, FileAccess.READ)
            if old:
                bak.store_string(old.get_as_text())
                bak.close()
            old.close()
    var tmp_path := SAVE_PATH + ".tmp"
    var f := FileAccess.open(tmp_path, FileAccess.WRITE)
    if f == null:
        return false
    f.store_string(json)
    f.close()
    if FileAccess.file_exists(SAVE_PATH):
        DirAccess.remove_absolute(SAVE_PATH)
    var err := DirAccess.rename_absolute(tmp_path, SAVE_PATH)
    if err == OK:
        EventBus.game_saved.emit()
        return true
    return false

func load_game() -> bool:
    if not FileAccess.file_exists(SAVE_PATH):
        return false
    var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if f == null:
        return false
    var parsed = JSON.parse_string(f.get_as_text())
    f.close()
    if not parsed is Dictionary:
        return false
    var data: Dictionary = parsed
    if int(data.get("version", -1)) != SAVE_VERSION:
        return false  # versi lain: lewat migration interface, belum ada migrasi
    EconomyService.balance = int(data.get("balance", 0))
    GameManager.day = int(data.get("day", 1))
    var t: Dictionary = data.get("tenants", {})
    TenantService.active_tenants = t
    var b: Dictionary = data.get("buildings", {})
    MallService.buildings = b
    EventBus.game_loaded.emit()
    return true

func last_saved_unix() -> int:
    if not FileAccess.file_exists(SAVE_PATH):
        return 0
    var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if f == null:
        return 0
    var parsed = JSON.parse_string(f.get_as_text())
    f.close()
    if parsed is Dictionary:
        return int(parsed.get("saved_at_unix", 0))
    return 0
