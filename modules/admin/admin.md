# Module: Admin (`modules/admin/`)

Modul administrasi server, moderasi pemain, ban persisten MySQL, anti-cheat server-side dasar, dan command QoL.

## Daftar File
- `admin.pwn` — Pengecekan ban saat connect, level admin (`0-3` + RCON), command moderasi, anti-cheat task, dan command QoL.

## Level Admin
- `ADMIN_NONE` (`0`) — Pemain biasa.
- `ADMIN_MODERATOR` (`1`) — `/a`, `/kick`, `/mute`, `/warn`, `/freeze`, `/unfreeze`, `/slap`, `/goto`, `/gethere`, `/spec`.
- `ADMIN_SENIOR` (`2`) — Ditambah `/ban`, `/unban`.
- `ADMIN_LEAD` (`3`) / RCON Admin — Ditambah `/setadmin`.

## Anti-Cheat Dasar (`task Admin_AntiCheatTick[2000]`)
- Membersihkan senjata jika pemain membawa senjata di Lobby Safe Zone.
- Menormalkan HP/Armour jika melebihi `100.5` dan mengirim peringatan ke Admin Chat.
- Peringatan dan auto-kick jika ping melebihi `MAX_PING_LIMIT` (`450 ms`) selama `3` kali berturut-turut.

## Command QoL (Semua Pemain)
- `/help` — Menampilkan ringkasan seluruh command yang tersedia.
- `/pm <id/nama> <pesan>` — Mengirim pesan pribadi antar pemain.
- `/report <id/nama> <alasan>` — Mengirim laporan pelanggaran ke admin online & log server.
