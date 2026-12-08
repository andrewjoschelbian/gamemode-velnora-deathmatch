# Module: Database (`modules/database/`)

Modul pengelola koneksi MySQL/MariaDB menggunakan plugin **BlueG MySQL R41-4**.

## Daftar File
- `database.pwn` — Pembaca konfigurasi kredensial dari `scriptfiles/mysql.ini`, inisialisasi opsi `AUTO_RECONNECT` & `SERVER_PORT`, koneksi startup, penutupan koneksi, dan error logger query.

## Konfigurasi Kredensial (`scriptfiles/mysql.ini`)
Salin `scriptfiles/mysql.ini.example` menjadi `scriptfiles/mysql.ini` (atau jalankan server sekali untuk membuat template otomatis) lalu sesuaikan tanpa perlu compile ulang:
```ini
hostname = 127.0.0.1
username = velnora_user
password = PASSWORD_ANDA
database = velnora_dm
port = 3306
```
`scriptfiles/mysql.ini` diabaikan oleh `.gitignore` agar kredensial tidak ikut ter-commit ke repositori.

## Fungsi Utama
- `MySQL:DB_GetHandle()` — Mengembalikan handle koneksi aktif (`g_DatabaseHandle`).
- `bool:DB_IsConnected()` — Mengecek apakah handle valid dan `mysql_errno == 0`.
- `OnQueryError(...)` — Mencatat detail error SQL dan query yang gagal ke console/log server.

## Catatan
- Skema tabel berada di `database/schema.sql`.
- Log plugin tercatat di `logs/plugins/mysql.log`.
