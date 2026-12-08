# Module: Utilities (`modules/utilities/`)

Modul helper bersama yang dipakai oleh seluruh modul lain untuk format pesan, hashing password, validasi input, dan dialog.

## Daftar File
- `helpers.pwn` — Kumpulan fungsi `stock` utilitas umum.

## Fungsi Utama
- `Util_SendInfo`, `Util_SendSuccess`, `Util_SendError`, `Util_SendWarning`, `Util_SendUsage` — Mengirim pesan chat terformat dengan prefix berwarna (`[Velnora]`, `[Sukses]`, `[Error]`, `[Peringatan]`, `[Pemakaian]`).
- `Util_GetName(playerid, dest[], len)` — Mengambil nama pemain secara aman.
- `Util_GenerateSalt(dest[], len)` — Membuat salt acak alfanumerik untuk keamanan password.
- `Util_HashPassword(const password[], const salt[], dest[], len)` — Menghitung hash SHA-256 melalui native `SHA256_PassHash`.
- `Util_IsValidPassword(const password[])` — Memvalidasi panjang password (`6-64` karakter) dan menolak input spasi kosong.
- `Util_FormatDuration(seconds, dest[], len)` — Mengubah detik menjadi format `Xj Ym Zd`.
- `Util_ShowDialog(...)` — Wrapper `ShowPlayerDialog` agar aman dari warning `const` pada Pawn Compiler 3.10.10.
