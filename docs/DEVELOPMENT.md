# Velnora Deathmatch — Development Guide

Panduan harian untuk mengompilasi GameMode, menjalankan server lokal, memeriksa log, dan menguji koneksi MySQL.

## 1. Membuka Pawno

1. Jalankan `pawno/pawno.exe`.
2. Buka file `gamemodes/velnora.pwn` melalui menu **File → Open**.
3. Pastikan konfigurasi compiler di `pawno/settings.ini` tetap memuat:
   ```ini
   [RunOpts]
   CopyDir=\
   ExeFile=pawncc.exe
   Params=-;+ -r -w 203 -d3
   ```
   - `-;+` mewajibkan semicolon (dibutuhkan oleh YSI 5.x).
   - `-d3` menyertakan informasi debug lengkap untuk CrashDetect stack trace.

## 2. Compile GameMode

### Melalui Pawno GUI
Tekan **F5** (atau klik tombol **Compile/Run** berwarna biru). Hasil output idealnya menunjukkan:
`0 Errors, 0 Warnings` dan menghasilkan `gamemodes/velnora.amx`.

### Melalui PowerShell (CLI)
Dari root workspace:

```powershell
.\pawno\pawncc.exe .\gamemodes\velnora.pwn -o.\gamemodes\velnora.amx -i.\pawno\include -;+ -r "-w 203" -d3
```

## 3. Menjalankan Server Lokal

1. Pastikan service MySQL/MariaDB XAMPP aktif (`127.0.0.1:3306`).
2. Jalankan `samp-server.exe` dari root workspace (double-click atau via terminal):
   ```powershell
   .\samp-server.exe
   ```
3. Server akan mendengarkan pada `127.0.0.1:7777` sesuai `server.cfg`.

## 4. Memeriksa Log

- **Log Utama Server & CrashDetect:** `server_log.txt` (di root workspace).
  Pastikan keempat plugin (`crashdetect`, `mysql`, `streamer`, `sscanf`) berstatus `Loaded.` dan `Loaded 4 plugins.`.
- **Log Plugin MySQL R41-4:** `logs/plugins/mysql.log` dan `logs/errors.log`.
  Jika terjadi error koneksi atau query SQL, detail error code dan query tercatat di sini.

## 5. Menguji Koneksi MySQL

1. Pastikan service MySQL/MariaDB XAMPP aktif (`127.0.0.1:3306`) dan database `velnora_dm` (`database/schema.sql`) sudah tersedia.
2. Pastikan `hostname`, `username`, `password`, `database`, dan `port` pada `scriptfiles/mysql.ini` (salin dari `scriptfiles/mysql.ini.example`) sudah sesuai.
3. Compile ulang `gamemodes/velnora.pwn` menjadi `gamemodes/velnora.amx` bila ada perubahan script.
4. Jalankan `samp-server.exe` dan periksa `server_log.txt`:
   - **Berhasil:** muncul baris `[MySQL] Connected to 127.0.0.1:3306/velnora_dm as <username>.`
   - **Gagal:** muncul baris `[MySQL] Connection failed (errno: ...)` — periksa detailnya di `logs/plugins/mysql.log`.
