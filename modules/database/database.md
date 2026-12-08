# Module: Database (`modules/database/`)

Modul pengelola koneksi MySQL/MariaDB menggunakan plugin **BlueG MySQL R41-4**.

## Daftar File
- `database.pwn` — Konfigurasi kredensial lokal (`DB_HOST`, `DB_USER`, `DB_PASS`, `DB_NAME`), koneksi startup, penutupan koneksi, dan error logger query.

## Konfigurasi Kredensial
Edit 4 baris `#define` di bagian atas `database.pwn`, lalu **compile ulang** `gamemodes/velnora.pwn` (**F5** di Pawno):
```pawn
#define DB_HOST "127.0.0.1"
#define DB_USER "root"
#define DB_PASS ""
#define DB_NAME "velnora_dm"
```

## Fungsi Utama
- `MySQL:DB_GetHandle()` — Mengembalikan handle koneksi aktif (`g_DatabaseHandle`).
- `bool:DB_IsConnected()` — Mengecek apakah handle valid dan `mysql_errno == 0`.
- `OnQueryError(...)` — Mencatat detail error SQL dan query yang gagal ke console/log server.

## Catatan
- Skema tabel berada di `database/schema.sql`.
- Log plugin tercatat di `logs/plugins/mysql.log`.
