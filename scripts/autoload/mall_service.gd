extends Node
const MallGrid = preload("res://scripts/mall/mall_grid.gd")
## MallService: pendaftaran bangunan (grid + dunia) dan validasi placement.

var grid: MallGrid = MallGrid.new()
var buildings: Dictionary = {}  # id -> {origin, size, type}

func try_place(id: String, type: String, origin: Vector2i, size: Vector2i) -> bool:
    var ok := grid.place(id, origin, size)
    EventBus.placement_validated.emit(origin, ok)
    if ok:
        buildings[id] = {"origin": origin, "size": size, "type": type}
    return ok

func remove(id: String) -> bool:
    if grid.unplace(id):
        buildings.erase(id)
        return true
    return false

func world_pos(id: String) -> Vector3:
    if not buildings.has(id):
        return Vector3.ZERO
    return grid.grid_to_world(buildings[id]["origin"])
