# Module: Player (`modules/player/`)

Modul penyimpan data pemain di memori, pelacakan statistik pertempuran, hitmarker, sinkronisasi cash & weapon skill, serta auto-save ke MySQL.

## Daftar File
- `player.pwn` — Struktur `g_PlayerData`, hitmarker `PlayerTextDraw`, tracking kill/death/headshot/streak, Elo rank tier, weapon skill, dan sync MySQL.

## Data Utama (`E_PLAYER_DATA`)
- Identitas & sesi: `pAccountId`, `pLoggedIn`, `pSessionState`.
- Progres & statistik: `pSkinId`, `pCash`, `pScore`, `pKills`, `pDeaths`, `pHeadshots`, `pCurrentStreak`, `pBestStreak`, `pPlaytimeSeconds`, `pLevel`, `pXP`, `pElo`, `pDuelWins`, `pDuelLosses`, `pEquippedCosmetic`, `pUnlockedCosmetics`.
- Clan & moderasi: `pAdminLevel`, `pMuteUntil`, `pClanId`, `pClanRank`, `pClanTag`, `pClanName`.
- Preferensi: `pHitmarkerEnabled`.

## Fungsi & Sistem Utama
- `Player_SaveData(playerid, bool:updateLastLogin)` — Menyimpan seluruh data akun secara async (`mysql_tquery`).
- `Player_SyncCash(playerid)` — Menyelaraskan uang client (`GivePlayerMoney`) dengan `pCash` agar tidak desync.
- `Player_ApplyWeaponSkills(playerid)` — Menyamakan skill senjata tempur (`SetPlayerSkillLevel` ke `999`) saat spawn.
- `Player_GetEloRank(elo, ...)` — Mengonversi nilai Elo menjadi tier (*Bronze* hingga *Velnora Master*).
- `task Player_AutoSaveTask[AUTO_SAVE_INTERVAL_MS]()` — Auto-save dan sync cash seluruh pemain tiap 5 menit.
- `OnPlayerGiveDamage` — Memutar suara hitmarker (`17802`) dan menampilkan indikator damage/headshot sementara (kecuali di Lobby).
- `OnPlayerDeath` — Mengupdate `pKills`, `pDeaths`, `pHeadshots`, `pScore`, `pCurrentStreak`, dan `pBestStreak` (dilengkapi Anti-Farming).

## Command (YCMD)
- `/stats [id/nama]` — Menampilkan statistik lengkap (Clan, Level/XP, Elo + Rank Tier, K/D, Headshot %, Streak, Duel Winrate, Waktu Bermain) melalui `DIALOG_STATS`.
- `/hitmarker` — Mengaktifkan/menonaktifkan suara dan indikator hitmarker.
