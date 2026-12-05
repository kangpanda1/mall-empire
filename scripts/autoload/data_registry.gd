extends Node
## DataRegistry: loader + validator semua JSON di res://data/. Data-driven, schema versioned.

const ROOT := "res://data"
const SCHEMA_VERSIONS := {
    "tenants": 1, "staff": 1, "floors": 1, "economy_config": 1,
    "visitors": 1, "quests": 1, "upgrades": 1,
}
var _data: Dictionary = {}

func has(collection: String) -> bool:
    return _data.has(collection) and not _data[collection].is_empty()

func all(collection: String) -> Array:
    return _data.get(collection, [])

func get_by_id(collection: String, id: String) -> Dictionary:
    for item in all(collection):
        if String(item.get("id", "")) == id:
            return item
    return {}

func load_all() -> Array:
    var errors: Array = []
    var files := {
        "tenants": "tenants/tenants.json",
        "staff": "staff/staff.json",
        "floors": "floors/floors.json",
        "economy_config": "economy/economy_config.json",
        "visitors": "visitors/visitors.json",
        "quests": "quests/quests.json",
        "upgrades": "upgrades/upgrades.json",
    }
    for coll in files.keys():
        var parsed := _load_json(ROOT + "/" + files[coll])
        if parsed.is_empty():
            errors.append("%s: file kosong/rusak" % coll)
            continue
        var arr: Array = parsed.get("items", [])
        if int(parsed.get("schema_version", -1)) != int(SCHEMA_VERSIONS.get(coll, 1)):
            errors.append("%s: schema_version mismatch" % coll)
        var ids := {}
        for item in arr:
            var id := String(item.get("id", ""))
            if id == "":
                errors.append("%s: item tanpa id" % coll)
            elif ids.has(id):
                errors.append("%s: id duplikat '%s'" % [coll, id])
            ids[id] = true
        _data[coll] = arr
    return errors

func _load_json(path: String) -> Dictionary:
    if not FileAccess.file_exists(path):
        return {}
    var f := FileAccess.open(path, FileAccess.READ)
    if f == null:
        return {}
    var txt := f.get_as_text()
    var parsed = JSON.parse_string(txt)
    return parsed if parsed is Dictionary else {}
