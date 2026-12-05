extends Node
## ProgressionService: XP + level mall (long-term progression).

var xp: int = 0
var level: int = 1

func xp_for_level(l: int) -> int:
    return 500 * l * l

func add_xp(amount: int) -> void:
    assert(amount > 0)
    xp += amount
    EventBus.xp_gained.emit(amount)
    while xp >= xp_for_level(level + 1):
        level += 1
        EventBus.level_up.emit(level)
