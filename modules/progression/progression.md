# Module: Progression (`modules/progression/`)

Modul sistem perkembangan akun: Level & XP, Toko Kosmetik (`SetPlayerAttachedObject`), dan Leaderboard Top 10 dari MySQL.

## Daftar File
- `progression.pwn` — Perhitungan XP/Level, daftar item kosmetik `/shop`, serta query leaderboard `/top`.

## Fitur Utama
- **Level & XP:**
  - Kebutuhan XP tiap level: `level * 100` (`Progression_GetRequiredXP`).
  - Sumber XP: Arena kill (`+25 XP`), bonus headshot (`+15 XP`), dan menang duel (`+75 XP`).
  - Naik level memberikan bonus `+$500` dan efek suara (`1057`).
- **Cosmetic Shop (`g_ShopItems`):**
  - Item: *Bandana Merah* (`$500`), *Topi Hitam* (`$1000`), *Kacamata Aviator* (`$1500`), dan *Tas Taktikal* (`$2500`).
  - Kepemilikan disimpan dalam bitmask `pUnlockedCosmetics`, dan item aktif di `pEquippedCosmetic` (otomatis dipasang ulang tiap `OnPlayerSpawn`).
- **Leaderboard:** Query async `ORDER BY <metric> DESC LIMIT 10` untuk *Kills*, *Elo Rating*, *Level*, dan *Duel Wins*.

## Command (YCMD)
- `/shop` — Membuka dialog pembelian dan pemasangan kosmetik.
- `/top` — Membuka dialog pilihan papan peringkat Top 10.
