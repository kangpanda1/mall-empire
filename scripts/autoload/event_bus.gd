extends Node
## EventBus: semua komunikasi antar-service lewat sini (event-driven, no direct coupling).

signal money_changed(new_balance: int, delta: int)
signal tenant_income_paid(tenant_id: String, amount: int)
signal placement_validated(cell: Vector2i, valid: bool)
signal game_saved()
signal game_loaded()
signal offline_rewards_applied(seconds: int, reward: int)
signal level_up(new_level: int)
signal xp_gained(amount: int)
