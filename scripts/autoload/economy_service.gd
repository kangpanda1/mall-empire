extends Node
## EconomyService: SATU-SATUNYA gerbang uang. Service lain dilarang mengubah balance langsung.
## Semua nilai uang integer (rupiah penuh).

const ECONOMY_CONFIG_PATH := "res://data/economy/economy_config.json"

var balance: int = 0
var config: Dictionary = {}

func setup() -> void:
    config = DataRegistry.all("economy_config")[0] if DataRegistry.has("economy_config") else {}

func get_balance() -> int:
    return balance

func can_afford(amount: int) -> bool:
    return amount >= 0 and balance >= amount

func add_money(amount: int) -> int:
    assert(amount > 0, "add_money hanya menerima angka positif")
    balance += amount
    EventBus.money_changed.emit(balance, amount)
    return balance

func spend_money(amount: int) -> bool:
    assert(amount > 0, "spend_money hanya menerima angka positif")
    if not can_afford(amount):
        return false
    balance -= amount
    EventBus.money_changed.emit(balance, -amount)
    return true

## Komisi penjualan: Visitors x Conversion x AvgSpend x CommissionRate (semua dari config/tenant, hasil dibulatkan ke bawah)
func calculate_tenant_income(tenant: Dictionary, visitors: int) -> int:
    var conv: float = float(config.get("visitor_conversion_rate", 0.25))
    var avg_spend: int = int(tenant.get("avg_spend_per_visitor", 0))
    var comm: float = float(config.get("sales_commission_rate", 0.05))
    var sales: int = int(float(visitors) * conv * float(avg_spend))
    var commission: int = int(float(sales) * comm)
    var rent: int = int(tenant.get("rent_per_day", 0))
    return commission + rent

## Pengeluaran operasional per hari (gaji + utilitas + cleaning + maintenance + marketing)
func daily_operating_expenses() -> int:
    var staff: Array = DataRegistry.all("staff")
    var salaries := 0
    for s in staff:
        salaries += int(s.get("salary_per_day", 0))
    var op: Dictionary = config.get("operating_expenses_per_day", {})
    var total := salaries
    for k in op.keys():
        total += int(op[k])
    return total

func apply_daily_tick(visitors_by_tenant: Dictionary) -> int:
    ## Net profit hari itu; boleh negatif, tapi balance tidak boleh minus.
    var net := 0
    for tenant_id in visitors_by_tenant.keys():
        var t := TenantService.get_tenant(tenant_id)
        if t.is_empty():
            continue
        var inc := calculate_tenant_income(t, int(visitors_by_tenant[tenant_id]))
        net += inc
        EventBus.tenant_income_paid.emit(tenant_id, inc)
    net -= daily_operating_expenses()
    if net >= 0:
        add_money(net)
    else:
        var loss := -net
        if can_afford(loss):
            spend_money(loss)
        else:
            balance = 0
            EventBus.money_changed.emit(0, -loss)
    return net
