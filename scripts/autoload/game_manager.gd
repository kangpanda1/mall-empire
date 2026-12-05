extends Node
## GameManager: state global + entry point siklus hari.

enum GameState { BOOT, LOADING, RUNNING, PAUSED }
var state: int = GameState.BOOT
var day: int = 1
var clock_hours: float = 8.0

func start_new_game() -> void:
    EconomyService.setup()
    EconomyService.balance = int(EconomyService.config.get("starting_balance", 500000))
    EventBus.money_changed.emit(EconomyService.balance, EconomyService.balance)
    state = GameState.RUNNING

func advance_day(visitors_by_tenant: Dictionary) -> int:
    var net := EconomyService.apply_daily_tick(visitors_by_tenant)
    day += 1
    return net
