# Data Schema (schema_version 1)

- tenants: id, name, category, size{x,y}, rent_per_day, avg_spend_per_visitor, attractiveness, traffic_share, upgrade_cost_base
- staff: id, name, role, salary_per_day, effect
- floors: id, name, grid_width, grid_height, unlock_cost, tenant_slots
- economy_config: starting_balance, daily_visitors, visitor_conversion_rate, sales_commission_rate, offline_cap_hours, operating_expenses_per_day{utilities, cleaning, maintenance, marketing}
- visitors: id, name, share, avg_spend_multiplier, attract_bonus{category:mult}
- quests: id, name, type, target, goal_count, reward_xp, reward_money
- upgrades: id, name, category, cost, unlock_level
