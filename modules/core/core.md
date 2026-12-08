# Module: Core (`modules/core/`)

Modul inti yang menyimpan konstanta global, state sesi pemain, serta pengaman lifecycle dasar sebelum pemain login.

## Daftar File
- `constants.pwn` — Konstanta warna, batas autentikasi, setting arena/duel/progression, enum `E_PLAYER_SESSION_STATE`, dan ID dialog terpusat.
- `core.pwn` — Pengaturan awal gamemode, spawn guard sebelum login, pemblokiran chat/command sebelum login, dan command `/ping`.

## State Sesi (`E_PLAYER_SESSION_STATE`)
- `SESSION_STATE_NONE` — Belum terinisialisasi.
- `SESSION_STATE_AUTH` — Sedang di layar Register/Login.
- `SESSION_STATE_LOBBY` — Berada di Lobby Safe Zone.
- `SESSION_STATE_ARENA` — Sedang bertempur di Arena DM.
- `SESSION_STATE_DUEL` — Sedang bertanding di Duel 1v1.
- `SESSION_STATE_SPECTATE` — Mode spectate.

## Hook & Callback Penting
- `hook OnGameModeInit()` — Mengatur nama mode (`VELNORA_GAMEMODE_TEXT`), animasi ped, dan class fallback.
- `hook OnPlayerRequestClass`, `OnPlayerRequestSpawn`, `OnPlayerSpawn` — Menahan spawn jika `!Player_IsLoggedIn(playerid)`, serta mengarahkan spawn Lobby ke `DEFAULT_SPAWN_X/Y/Z`.
- `hook OnPlayerText` & `OnPlayerCommandReceived` — Memblokir chat dan command sebelum login.

## Command (YCMD)
- `/ping` — Menampilkan ping pemain dan versi gamemode (`VELNORA_VERSION`).
