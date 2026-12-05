# Handoff Agent 1-4
Agent 1 (assets): output ke assets/models|textures|materials; konsumsi tenants.color utk placeholder mapping.
Agent 2 (world/camera): kamera sudah di scenes/main/main.tscn + scripts/main/isometric_camera.gd; JANGAN ubah locked rotation.
Agent 3 (tenant): API TenantService.get_tenant/open_tenant/upgrade_tenant + DataRegistry.
Agent 4 (economy): HANYA via EconomyService public methods; dilarang set balance.
Semua perubahan shared architecture butuh approval owner.
