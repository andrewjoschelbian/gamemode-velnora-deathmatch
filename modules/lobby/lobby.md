# Module: Lobby (`modules/lobby/`)

Modul area Lobby netral yang berfungsi sebagai Safe Zone sebelum masuk ke arena atau duel.

## Daftar File
- `lobby.pwn` — Pengaturan Safe Zone, proteksi tembakan/damage, 3D Text Label informasi, serta command `/lobby` dan `/skin`.

## Fitur Utama
- `Lobby_Enter(playerid)` — Memindahkan pemain ke `LOBBY_WORLD_ID` (`0`), mengaktifkan `LOBBY_TEAM_ID`, membersihkan senjata, dan mereset status ke `SESSION_STATE_LOBBY`.
- **Safe Zone Protection:**
  - `hook OnPlayerWeaponShot` memblokir tembakan pemain yang sedang di Lobby.
  - `hook OnPlayerGiveDamage` membatalkan damage yang melibatkan pemain di Lobby.
- **Lobby Info Label:** `CreateDynamic3DTextLabel` di titik spawn Pershing Square berisi ringkasan command.

## Command (YCMD)
- `/lobby` — Mengembalikan pemain ke Lobby Safe Zone.
- `/skin <id 0-311>` — Mengganti skin karakter (selain ID `74`) dan menyimpannya ke `pSkinId`.
