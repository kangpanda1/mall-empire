extends Node
## SimulationService: simulasi kunjungan (ekonomi) terpisah dari visual NPC.
## Visual NPC (Agent berikutnya) cukup konsumsi hasil di sini.

func visitors_for_tenant(tenant: Dictionary) -> int:
    var profiles := DataRegistry.all("visitors")
    if profiles.is_empty():
        return 0
    var daily_traffic: int = int(EconomyService.config.get("daily_visitors", 500))
    var share: float = float(tenant.get("traffic_share", 0.2))
    var attractiveness: float = float(tenant.get("attractiveness", 1.0))
    var base := int(float(daily_traffic) * share * attractiveness)
    return clamp(base, 0, daily_traffic)
