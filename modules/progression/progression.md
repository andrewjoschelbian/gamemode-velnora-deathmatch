# Module: Progression (`modules/progression/`)

Modul sistem perkembangan akun: Level & XP, Toko Kosmetik Multi-Slot (`SetPlayerAttachedObject`), dan Leaderboard Top 10 dari MySQL.

## Daftar File
- `progression.pwn` — Perhitungan XP/Level, daftar item kosmetik multi-slot `/shop`, serta query leaderboard `/top`.

## Fitur Utama
- **Level & XP:**
  - Kebutuhan XP tiap level: `level * 100` (`Player_GetRequiredXP` / `Progression_GetRequiredXP`).
  - Sumber XP: Arena kill (`+25 XP`), bonus headshot (`+15 XP`), menang TDM (`+50 XP`), dan menang duel (`+75 XP`).
  - Naik level memberikan bonus `+$500` dan efek suara (`1057`).
- **Cosmetic Shop Multi-Slot (`g_ShopItems`):**
  - Mendukung **4 slot attachment simultan** (`Topi`, `Masker`, `Kacamata`, `Punggung`) dengan total 8 item:
    - `[Masker]`: *Bandana Merah* (`$500`), *Bandana Hitam* (`$900`)
    - `[Topi]`: *Topi Hitam* (`$1000`), *Helm Taktikal* (`$2200`)
    - `[Kacamata]`: *Kacamata Aviator* (`$1500`), *Kacamata Hitam* (`$1600`)
    - `[Punggung]`: *Tas Taktikal* (`$2500`), *Rompi Taktikal* (`$3000`)
  - Kepemilikan disimpan dalam bitmask `pUnlockedCosmetics`, sedangkan item aktif per slot dikemas ke `pEquippedCosmetic` (kompatibel mundur dengan data lama `equipped_hat`).
  - Tersedia opsi *Lepas Semua Kosmetik* di bagian bawah dialog `/shop`.
- **Leaderboard:** Query async `ORDER BY <metric> DESC LIMIT 10` untuk *Kills*, *Elo Rating*, *Level*, dan *Duel Wins*.

## Command (YCMD)
- `/shop` — Membuka dialog pembelian dan pemasangan kosmetik multi-slot.
- `/top` — Membuka dialog pilihan papan peringkat Top 10.
