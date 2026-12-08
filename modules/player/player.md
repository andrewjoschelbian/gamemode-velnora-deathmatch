# Module: Player (`modules/player/`)

Modul penyimpan data pemain di memori, pelacakan statistik pertempuran, hitmarker, dan auto-save ke MySQL.

## Daftar File
- `player.pwn` — Struktur `g_PlayerData`, hitmarker `PlayerTextDraw`, tracking kill/death/headshot/streak, dan sync MySQL.

## Data Utama (`E_PLAYER_DATA`)
- Identitas & sesi: `pAccountId`, `pLoggedIn`, `pSessionState`.
- Progres & statistik: `pSkinId`, `pCash`, `pScore`, `pKills`, `pDeaths`, `pHeadshots`, `pCurrentStreak`, `pBestStreak`, `pPlaytimeSeconds`, `pLevel`, `pXP`, `pElo`, `pDuelWins`, `pDuelLosses`, `pEquippedCosmetic`, `pUnlockedCosmetics`.
- Preferensi: `pHitmarkerEnabled`.

## Fungsi & Sistem Utama
- `Player_SaveData(playerid, bool:updateLastLogin)` — Menyimpan seluruh data akun secara async (`mysql_tquery`).
- `task Player_AutoSaveTask[AUTO_SAVE_INTERVAL_MS]()` — Auto-save seluruh pemain yang login tiap 5 menit.
- `OnPlayerGiveDamage` — Memutar suara hitmarker (`17802`) dan menampilkan indikator damage/headshot sementara (kecuali di Lobby).
- `OnPlayerDeath` — Mengupdate `pKills`, `pDeaths`, `pHeadshots`, `pScore`, `pCurrentStreak`, dan `pBestStreak`.

## Command (YCMD)
- `/stats [id/nama]` — Menampilkan statistik lengkap akun melalui `DIALOG_STATS`.
- `/hitmarker` — Mengaktifkan/menonaktifkan suara dan indikator hitmarker.
