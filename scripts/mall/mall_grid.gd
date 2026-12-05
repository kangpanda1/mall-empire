class_name MallGrid
extends RefCounted
## Grid logis mall 20x16. Placement validation reusable, bebas dari scene tree.

const WIDTH := 20
const HEIGHT := 16
const CELL_SIZE := 4.0

var _occupancy: Dictionary = {}  # Vector2i -> String (building id)

static func in_bounds(cell: Vector2i) -> bool:
    return cell.x >= 0 and cell.x < WIDTH and cell.y >= 0 and cell.y < HEIGHT

func grid_to_world(cell: Vector2i) -> Vector3:
    return Vector3(cell.x * CELL_SIZE, 0.0, cell.y * CELL_SIZE)

func world_to_grid(pos: Vector3) -> Vector2i:
    return Vector2i(int(floor(pos.x / CELL_SIZE)), int(floor(pos.z / CELL_SIZE)))

func cells_for_footprint(origin: Vector2i, size: Vector2i) -> Array:
    var out: Array = []
    for dx in size.x:
        for dy in size.y:
            out.append(origin + Vector2i(dx, dy))
    return out

func can_place(origin: Vector2i, size: Vector2i) -> bool:
    if size.x <= 0 or size.y <= 0:
        return false
    for c in cells_for_footprint(origin, size):
        if not in_bounds(c) or _occupancy.has(c):
            return false
    return true

func place(id: String, origin: Vector2i, size: Vector2i) -> bool:
    if not can_place(origin, size):
        return false
    for c in cells_for_footprint(origin, size):
        _occupancy[c] = id
    return true

func unplace(id: String) -> bool:
    var found := false
    for c in _occupancy.keys().duplicate():
        if _occupancy[c] == id:
            _occupancy.erase(c)
            found = true
    return found

func is_occupied(cell: Vector2i) -> bool:
    return _occupancy.has(cell)

func occupant_at(cell: Vector2i) -> String:
    return String(_occupancy.get(cell, ""))

func floor_of(cell: Vector2i) -> int:
    ## Ground floor = floor index 0 (ground level); siap dikembangkan ke mall multi-lantai.
    return 0
