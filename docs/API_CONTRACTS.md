# API Contracts

## EconomyService
- get_balance() -> int
- can_afford(amount:int) -> bool
- add_money(amount:int) -> int (amount>0, emit money_changed)
- spend_money(amount:int) -> bool (tolak jika saldo kurang)
- calculate_tenant_income(tenant:Dictionary, visitors:int) -> int
- daily_operating_expenses() -> int
- apply_daily_tick(visitors_by_tenant:Dictionary) -> int (net profit hari itu)

## MallService / MallGrid
- try_place(id:String, type:String, origin:Vector2i, size:Vector2i) -> bool
- remove(id:String) -> bool
- world_pos(id:String) -> Vector3
- grid_to_world / world_to_grid / can_place / place / unplace / is_occupied / occupant_at / floor_of

## DataRegistry
- load_all() -> Array[error]  -  has(collection) -  all(collection) -> Array  -  get_by_id(collection,id) -> Dictionary

## SaveService
- save_game() -> bool (atomic, backup .bak)
- load_game() -> bool (versi beda = gagal, butuh migration)
- last_saved_unix() -> int

## OfflineService
- offline_reward(last_unix, now_unix, income_per_hour) -> {seconds, reward} (cap 8 jam dari config)
- apply_offline(...) -> sama, anti-klaim ganda + add_money via EconomyService
