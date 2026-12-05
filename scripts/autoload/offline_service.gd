extends Node
## OfflineService: hitung reward offline dari timestamp Unix sistem. Cap 8 jam (config).
## Catatan desain: jam klien bisa dimanipulasi; production harus validasi via server.

var _claimed_until_unix: int = 0  # anti-klaim ganda

func offline_reward(last_unix: int, now_unix: int, income_per_hour: int) -> Dictionary:
    if last_unix <= 0 or now_unix <= last_unix:
        return {"seconds": 0, "reward": 0}
    var cap_hours: float = float(EconomyService.config.get("offline_cap_hours", 8.0))
    var seconds: int = now_unix - last_unix
    var capped: int = min(seconds, int(cap_hours * 3600.0))
    var reward := int(float(int(capped / 3600)) * float(income_per_hour))  # floor ke jam penuh
    return {"seconds": capped, "reward": reward}

func apply_offline(last_unix: int, now_unix: int, income_per_hour: int) -> Dictionary:
    if last_unix <= _claimed_until_unix:
        return {"seconds": 0, "reward": 0}
    var res := offline_reward(last_unix, now_unix, income_per_hour)
    if res["reward"] > 0:
        EconomyService.add_money(int(res["reward"]))
        _claimed_until_unix = now_unix
        EventBus.offline_rewards_applied.emit(int(res["seconds"]), int(res["reward"]))
    return res
