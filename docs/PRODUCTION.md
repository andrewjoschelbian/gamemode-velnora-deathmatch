# Velnora Deathmatch — Production Hardening & Multi-Player QA

Panduan pengecekan akhir sebelum membuka server **Velnora Deathmatch** ke jaringan publik atau melakukan pengujian multi-player.

## 1. Keamanan Server & Database

- **User MySQL Terbatas (`velnora_user`):**
  - Jangan gunakan `root` tanpa password di lingkungan publik.
  - Server menggunakan akun khusus `velnora_user` yang hanya memiliki hak `SELECT, INSERT, UPDATE, DELETE` pada database `velnora_dm.*` (dikonfigurasi di `scriptfiles/mysql.ini`).
  - Perubahan kredensial di `scriptfiles/mysql.ini` cukup diikuti restart `samp-server.exe` tanpa perlu compile ulang `gamemodes/velnora.amx`.
- **Password RCON (`server.cfg`):**
  - `rcon_password` sudah diganti dari placeholder awal ke token acak. Ubah sesuai kebutuhan melalui `server.cfg`.
  - Untuk keperluan rilis publik yang tidak memakai RCON jarak jauh, Anda dapat menambahkan `rcon 0` di `server.cfg`.
- **Jaringan & Firewall (Windows):**
  - Buka port **UDP `7777`** (Inbound) di Windows Defender Firewall dan router/VPS agar pemain eksternal dapat terhubung.
  - Jangan pernah membuka port **TCP `3306`** (MySQL/MariaDB) ke internet publik; pastikan tetap hanya mendengarkan di `127.0.0.1` / jaringan lokal.
  - Ubah `announce 0` menjadi `announce 1` di `server.cfg` hanya jika server sudah siap tampil di daftar server publik.

## 2. Checklist Pengujian Multi-Player (2+ Client)

Jalankan 2 instance SA-MP client (atau dengan 1 teman di jaringan lokal) untuk memverifikasi alur penuh:

1. **Autentikasi & Lobby:**
   - Register akun baru → reconnect → Login dengan password benar & salah (`3x` salah = kick).
   - Verifikasi tidak bisa spawn/chat/command sebelum login, dan tembakan di Lobby Safe Zone tidak melukai pemain lain.
2. **Arena Deathmatch (`/arena`, `/loadout`, `/lobby`):**
   - Masuk ke 4 arena berbeda, cek objek cover `Streamer`, spawn protection (`2.5s`), hitmarker + suara (`17802`), Death Recap, reward HP/Armour/Cash, dan pengumuman streak.
3. **Duel 1v1 & Elo (`/duel`, `/accept`, `/leaveduel`):**
   - Tantang pemain lain di Lobby → terima (`/accept`) → selesaikan match BO3 → verifikasi perubahan Elo, XP, Cash, serta blokir `/arena` / `/tdm` / `/lobby` saat masih di tengah duel.
4. **Team Deathmatch & Clan (`/tdm`, `/clan`, `/c`):**
   - Masuk `/tdm` dengan 2 pemain → pastikan masuk tim berlawanan (Merah vs Biru) dan poin tim bertambah saat kill.
   - Buat clan lewat menu dialog `/clan`, undang pemain ke-2, terima undangan, dan tes chat `/c`.
5. **Progression & Admin (`/shop`, `/top`, `/spec`, `/ban`, `/unban`):**
   - Beli dan pasang kosmetik di `/shop`, lalu cek peringkat di `/top`.
   - Login RCON (`/rcon login <password>`) → `/setadmin <id> 3` → uji `/spec`, `/mute`, `/kick`, `/ban`, dan `/unban`.

## 3. Monitoring & Backup

- Pantau `server_log.txt`, `logs/errors.log`, dan `logs/plugins/mysql.log` secara berkala.
- Lakukan backup rutin database `velnora_dm`:
  ```powershell
  C:\xampp\mysql\bin\mysqldump.exe -h 127.0.0.1 -u root velnora_dm > backup_velnora_dm.sql
  ```
