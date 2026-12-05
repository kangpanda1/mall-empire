# MALL EMPIRE - Architecture (Agent 0)

## Locked decisions
Godot 4.3 / GDScript typed - isometrik 3D ortografik - mobile-first landscape - modular - event-driven - data-driven JSON - save JSON versioned - hybrid economy - NPC visual terpisah dari simulasi ekonomi - offline progression.

## Autoloads (urutan)
EventBus -> GameManager -> DataRegistry -> EconomyService -> MallService -> TenantService -> SimulationService -> SaveService -> OfflineService -> ProgressionService -> AudioService.

## Aturan uang
Semua mutasi uang HANYA lewat EconomyService (add_money/spend_money/apply_daily_tick). Integer currency.

## Grid
MallGrid (class_name, RefCounted) 20x16, CELL_SIZE 4.0 world unit. MallService membungkus placement + daftar bangunan.

## Data
res://data/**, schema_version per collection, dimuat DataRegistry.load_all() (validasi id unik, versi, field).
