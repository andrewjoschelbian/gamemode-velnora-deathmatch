# Module: Account (`modules/account/`)

Modul autentikasi pemain (Register & Login) berbasis dialog dan query async MySQL.

## Daftar File
- `account.pwn` — Pengecekan akun saat connect, kamera lobby saat login, validasi password, dan penyimpanan akun baru.

## Alur Kerja
1. Saat pemain masuk (`OnPlayerConnect`), kamera diarahkan ke Pershing Square (`Account_SetupLobbyCamera` + `Account_ApplyCamera`), status diset ke `SESSION_STATE_AUTH`, lalu query `OnAccountLookup` mengecek `username` di tabel `players`.
2. Jika akun ditemukan → tampilkan `DIALOG_LOGIN` (maksimal `MAX_LOGIN_ATTEMPTS = 3` kali salah sebelum di-kick).
3. Jika akun belum ada → tampilkan `DIALOG_REGISTER`, buat salt acak + hash SHA-256, lalu `INSERT` ke `players` (`OnAccountCreated`).
4. Jika melewati `AUTH_TIMEOUT_SECONDS` (`60` detik) belum login → di-kick otomatis.
5. Setelah login/daftar berhasil (`Account_FinishLogin`), state berubah ke `SESSION_STATE_LOBBY` dan pemain langsung di-spawn.
