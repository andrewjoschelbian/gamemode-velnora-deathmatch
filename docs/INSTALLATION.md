# Velnora Deathmatch — Installation Report & Manual Steps

Dokumen ini mencatat seluruh proses instalasi otomatis yang telah dijalankan pada workspace, penyesuaian kompatibilitas, serta langkah manual yang masih perlu Anda selesaikan.

## 1. Proses Instalasi yang Telah Dilakukan

1. **Struktur Project**
   - Seluruh direktori standar dibuat langsung pada root workspace: `gamemodes/`, `modules/` (`core`, `account`, `database`, `player`, `lobby`, `gameplay`, `competitive`, `progression`, `admin`, `utilities`), `pawno/include/`, `plugins/`, `scriptfiles/`, `database/`, `logs/`, dan `docs/`.
   - Direktori runtime YSI dibuat di `scriptfiles/YSI/fixes/` dan `scriptfiles/YSI/temp/`.

2. **Server & Plugin Windows (x86 / 32-bit)**
   - Mengekstrak binary server SA-MP `0.3.7-R2-2-1` (`samp-server.exe`, `announce.exe`, `samp-npc.exe`) dan Pawno (`pawno/`).
   - Memasang plugin Windows (`.dll` saja, tanpa mencampur `.so` Linux) ke `plugins/`: `crashdetect.dll`, `mysql.dll`, `streamer.dll`, dan `sscanf.dll`.
   - Memasang DLL pendukung MySQL (`libmariadb.dll` dan `log-core.dll`) pada root folder server sejajar dengan `samp-server.exe`.
   - Memverifikasi seluruh binary berarsitektur PE `0x014C` (Windows x86 32-bit).

3. **Includes & Compiler Compatibility**
   - Memasang include `a_samp.inc` (+ standard includes), `a_mysql.inc`, `streamer.inc`, `sscanf2.inc`, `crashdetect.inc`, serta seluruh paket `YSI-Includes v5.10.0006` beserta sub-library `amx`, `code-parse`, `indirection`, dan `md-sort` ke `pawno/include/`.
   - Compiler bawaan SA-MP 0.3.7 (`Pawn compiler 3.2.3664`) gagal mengompilasi `sscanf2.inc` (memerlukan fitur community compiler) dan `YSI-Includes 5.10.0006` (`__const` pada `y_samp_natives.inc` dan `y_rconfix.inc`).
   - Compiler Pawno diperbarui ke `pawn-lang/compiler` `v3.10.10` (`pawno/pawncc.exe` dan `pawno/pawnc.dll`) dan `pawno/settings.ini` dikonfigurasi dengan `Params=-;+ -r -w 203 -d3` agar mendukung semicolon (`-;+`) dan debug symbol CrashDetect (`-d3`).

4. **Konfigurasi Server & Database**
   - Membuat `server.cfg` development dengan urutan plugin `plugins crashdetect mysql streamer sscanf`.
   - Membuat `modules/database/database.pwn` sebagai modul konfigurasi dan koneksi MySQL serta `database/schema.sql`.
   - Membuat `gamemodes/velnora.pwn` minimal untuk menguji seluruh include, YCMD, koneksi MySQL, Streamer, dan CrashDetect, lalu dikompilasi menjadi `gamemodes/velnora.amx` dengan **0 error dan 0 warning**.

## 2. Catatan & Perbedaan Dependency

- **sscanf `2.15.1`:** Tidak tersedia rilis binary resmi `2.15.1` di `Y-Less/sscanf` Releases; rilis binary Windows resmi terbaru yang terpasang adalah **`v2.13.8`** agar `sscanf.dll` dan `sscanf2.inc` cocok.
- **CrashDetect `Zeex/samp-plugin-crashdetect`:** Repository asli Zeex mengembalikan `404`. Digunakan fork resmi komunitas **`AmyrAhmady/samp-plugin-crashdetect` (`v4.22`)**.
- **MySQL / MariaDB Lokal:** Terdeteksi XAMPP MariaDB `10.11.19-MariaDB` berjalan pada port `127.0.0.1:3306` (`C:\xampp\mysql\bin\mysql.exe`). Koneksi dari GameMode saat uji startup masih ditolak dengan error `#1045` karena user `velnora_user` dan database `velnora_dm` belum dibuat serta password masih berupa placeholder.

## 3. Langkah Manual yang Masih Diperlukan

1. **Siapkan Database & User MySQL Lokal**
   Jalankan perintah berikut melalui `C:\xampp\mysql\bin\mysql.exe` (atau phpMyAdmin XAMPP) dan ganti `PASSWORD_ANDA` dengan password lokal pilihan Anda:

   ```sql
   CREATE DATABASE IF NOT EXISTS `velnora_dm`
       CHARACTER SET utf8mb4
       COLLATE utf8mb4_unicode_ci;

   CREATE USER IF NOT EXISTS 'velnora_user'@'localhost' IDENTIFIED BY 'PASSWORD_ANDA';
   CREATE USER IF NOT EXISTS 'velnora_user'@'127.0.0.1' IDENTIFIED BY 'PASSWORD_ANDA';

   GRANT ALL PRIVILEGES ON `velnora_dm`.* TO 'velnora_user'@'localhost';
   GRANT ALL PRIVILEGES ON `velnora_dm`.* TO 'velnora_user'@'127.0.0.1';
   FLUSH PRIVILEGES;
   ```

   Lalu impor schema awal dari root workspace:

   ```powershell
   C:\xampp\mysql\bin\mysql.exe -h 127.0.0.1 -P 3306 -u root < database\schema.sql
   ```

2. **Konfigurasi Koneksi di `modules/database/database.pwn`**
   Buka `modules/database/database.pwn` di Pawno atau editor dan sesuaikan `DB_HOST`, `DB_USER`, `DB_PASS`, dan `DB_NAME`:
   ```pawn
   #define DB_HOST "127.0.0.1"
   #define DB_USER "root"
   #define DB_PASS ""
   #define DB_NAME "velnora_dm"
   ```
   Setelah mengubah `modules/database/database.pwn`, **compile ulang** `gamemodes/velnora.pwn` menggunakan Pawno agar nilai terbaru masuk ke `gamemodes/velnora.amx`.

3. **Ubah Password RCON di `server.cfg`**
   Ganti `rcon_password CHANGE_THIS_PASSWORD` di `server.cfg` sebelum server dibuka ke jaringan lain.
