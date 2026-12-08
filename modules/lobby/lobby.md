# Module: Lobby (`modules/lobby/`)

Modul area Lobby netral yang berfungsi sebagai Safe Zone dan hub interaktif sebelum masuk ke arena, TDM, atau duel.

## Daftar File
- `lobby.pwn` — Pengaturan Safe Zone, proteksi tembakan/damage, pickup & 3D Text interaktif (`KEY_YES`), serta command `/lobby` dan `/skin`.

## Fitur Utama
- `Lobby_Enter(playerid)` — Memindahkan pemain ke `LOBBY_WORLD_ID` (`0`), mengaktifkan `LOBBY_TEAM_ID`, membersihkan senjata, dan mereset status ke `SESSION_STATE_LOBBY`.
- **Interactive Lobby Hub:**
  - 4 stasiun `CreateDynamicPickup` + `CreateDynamic3DTextLabel` di sekitar spawn Pershing Square untuk akses cepat dengan menekan tombol **`Y`** (`KEY_YES`):
    1. **Arena Deathmatch** (`/arena`)
    2. **Team Deathmatch** (`/tdm`)
    3. **Toko Kosmetik** (`/shop`)
    4. **Leaderboard Top 10** (`/top`)
- **Safe Zone Protection:**
  - `hook OnPlayerWeaponShot` memblokir tembakan pemain yang sedang di Lobby.
  - `hook OnPlayerGiveDamage` membatalkan damage yang melibatkan pemain di Lobby.

## Command (YCMD)
- `/lobby` — Mengembalikan pemain ke Lobby Safe Zone.
- `/skin <id 0-311>` — Mengganti skin karakter (selain ID `74`) dan menyimpannya ke `pSkinId`.
