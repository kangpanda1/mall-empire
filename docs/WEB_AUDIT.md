# WEB AUDIT & REPAIR — 6 Des 2026

Audit penuh build web (index.html) + ekonomi, lalu perbaikan & fitur baru.

## P0 (bug kritis, diperbaiki)
1. **Pengunjung dobel-hitung**: HUD "pengunjung/hari" menjumlahkan SEMUA tenant di katalog
   (termasuk yang belum dibangun) — 503 ditampilkan padahal baru 3 toko. Sekarang hanya
   toko yang dibangun dihitung.
2. **Income dobel-hitung**: profit dicair per detik (netPerSec*dt) DAN seluruh laba harian
   ditambahkan lagi di tick hari → penghasilan efektif 2x. Tick hari kini hanya bookkeeping
   (hari++, XP, misi, capaian); uang hanya dari aliran per detik.
3. **Rugi tidak pernah diterapkan**: loop lama hanya menambah uang saat profit positif.
   Sekarang arus bersih diterapkan dua arah (clamp 0).
4. **XP loop level-up**: kondisi ganda aneh → dibersihkan, multi-level-up benar.
5. **Save rapuh**: versi asing = progress hilang. Kini save v2 dengan migrasi v1→v2
   (uang, toko, level toko dipertahankan) + validasi shape; JSON korup → mulai baru, tidak crash.
6. **Refund roboh dari biaya "sekarang"** (skala harga) → kini 50% dari harga yang BENAR-BENAR
   dibayar (paid tersimpan per toko).

## P1 (gameplay inti, baru)
- **7 kategori tenant** (+ MegaMart/supermarket 3x3, LuxeLoka/luxury 2x2) dengan unlock per level mall.
- **Simulasi kepuasan (crowd pressure)**: kapasitas toko = luas × 2 pengunjung (+25%/lvl Kebersihan);
  ramai melebihi kapasitas → kepuasan turun → pendapatan turun (floor 60%). Emoji 😊/😐/😠 di toko.
  Naik level/promo memperbanyak pengunjung → mendorong bangun toko baru: loop strategis.
- **Staff**: Kasir (+4% pendapatan/lvl), Kebersihan (kapasitas +25%/lvl), Marketing (+8% pengunjung/lvl);
  gaji harian masuk biaya, panel rekrut.
- **Panel Keuangan**: rincian pendapatan per toko, biaya operasional, gaji, laba bersih, total terkumpul.
- **Misi harian** (3 rotasi deterministic per hari mall) + **5 capaian** dengan reward otomatis.
- **Rating mall 1-5 bintang** (kepuasan rata-rata + perkembangan) di HUD.
- **Ekonomi terpusat**: game.js (data + fungsi murni) dipakai web & node tests — tidak ada angka tersebar.

## P2 (UX/visual)
- Chip rating + tombol mute; panel level (XP bar, statistik); bar build menampilkan lock 🔒 Level N.
- Emoji kepuasan mengambang di toko; pengunjung kini mampir (dwell) lalu pulang, pilih toko
  berbobot traffic; cap 90 titik (performa).
- Mobile: safe-area bottom bar, chip wrap, target sentuh ≥40px, panel scrollable, DPR capped 2.
- **Audio WebAudio** (tanpa aset): bangun/upgrade/klaim/level-up/error/tick hari + pad ambience lembut; mute tersimpan.

## Pengujian
- `node tests/web_economy.test.js` — 23 checks (ekonomi, sat, staff, migrasi save, fmt).
- `node tests/web_smoke.test.js` — boot + 400 frame loop + autosave, DOM stub headless.
- Live: dibuka di browser setelah deploy, HUD & interaksi dicek.

## Batasan
- Render tetap canvas 2D isometrik stylized (bukan 3D penuh); arah Godot 4.3 (scenes/, scripts/) dipertahankan
  sebagai basis game utama — build web ini proto playable.
- Belum: lantai visual kedua, iklan/monetisasi, save cloud.
