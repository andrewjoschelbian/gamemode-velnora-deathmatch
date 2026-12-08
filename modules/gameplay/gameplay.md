# Module: Gameplay (`modules/gameplay/`)

Modul inti pertempuran Deathmatch: pemilihan arena, loadout senjata, cover dinamis, spawn protection, reward kill, streak, dan HUD.

## Daftar File
- `arenas.pwn` — Registry 4 arena DM, cover objek `Streamer` per Virtual World, preset loadout, serta dialog pemilihan arena & senjata.
- `combat.pwn` — Spawn protection (`2.5` detik), reward kill (HP, Armour, Cash, refill ammo), pengumuman kill streak, Death Recap, toggle Anti-C-Bug, dan Live HUD `PlayerTextDraw`.

## Daftar Arena (`g_ArenaList`)
1. **Pershing Courtyard** (`VW 10`) — *Classic DM (Custom Loadout)*
2. **Grove Street** (`VW 11`) — *Deagle Only*
3. **LS Airport Tarmac** (`VW 12`) — *Rusher / CQC (Custom Loadout)*
4. **Verdant Meadows** (`VW 13`) — *Sniper & Rifle*

## Daftar Loadout (`g_LoadoutNames`)
- `LOADOUT_CLASSIC` — Desert Eagle + Shotgun + M4
- `LOADOUT_RUSHER` — Desert Eagle + Combat Shotgun + MP5
- `LOADOUT_SNIPER` — Desert Eagle + Country Rifle + Sniper Rifle
- `LOADOUT_DEAGLE` — Desert Eagle

## Command (YCMD)
- `/arena [1-4]` — Membuka menu tablist arena (dengan jumlah pemain aktif) atau langsung masuk ke arena tertentu.
- `/loadout` — Membuka menu pilihan preset senjata untuk arena custom loadout.
- `/cbug` — *(Admin Lv.2+)* Mengaktifkan/menonaktifkan Anti-C-Bug server.
