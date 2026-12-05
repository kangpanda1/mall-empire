extends Node
## TenantService: daftar tenant aktif + lookup dari DataRegistry.

var active_tenants: Dictionary = {}  # tenant_id -> {cell, level}

func get_tenant(tenant_id: String) -> Dictionary:
    var t := DataRegistry.get_by_id("tenants", tenant_id)
    if not t.is_empty() and active_tenants.has(tenant_id):
        var inst: Dictionary = t.duplicate()
        inst["level"] = int(active_tenants[tenant_id].get("level", 1))
        return inst
    return t

func open_tenant(tenant_id: String, cell: Vector2i) -> bool:
    if not DataRegistry.has("tenants") or DataRegistry.get_by_id("tenants", tenant_id).is_empty():
        return false
    active_tenants[tenant_id] = {"cell": cell, "level": 1}
    return true

func upgrade_tenant(tenant_id: String) -> bool:
    if not active_tenants.has(tenant_id):
        return false
    active_tenants[tenant_id]["level"] = int(active_tenants[tenant_id].get("level", 1)) + 1
    return true
