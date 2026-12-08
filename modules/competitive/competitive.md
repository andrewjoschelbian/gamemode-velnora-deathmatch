# Module: Competitive (`modules/competitive/`)

Modul mode kompetitif dan sosial: 1v1 Duel (Elo Rating), Team Deathmatch (TDM), dan Clan System.

## Daftar File
- `duel.pwn` — Undangan duel 1v1, manajemen ronde (BO1/BO3/BO5), Virtual World terisolasi, perhitungan Elo, dan forfeit.
- `tdm.pwn` — Mode Team Deathmatch 2 tim (Merah vs Biru) di `TDM_WORLD_ID` (`200`) dengan batas skor `25` atau durasi `300` detik.
- `clan.pwn` — Sistem Clan persisten MySQL (`clans` table) dengan tag, chat internal `/c`, dan tracking total kill clan.

## Command (YCMD)
- **Duel:** `/duel <id/nama> [mode 1-3] [rounds 1/3/5]`, `/accept`, `/decline`, `/leaveduel`
- **TDM:** `/tdm` (gabung/cek skor tim; gunakan `/lobby` untuk keluar)
- **Clan:** `/clan` (membuka menu dialog interaktif: Buat Clan, Terima Undangan, Info & Anggota, Undang/Kick, Keluar/Bubarkan; tetap mendukung subcommand opsional), `/c <pesan>`
