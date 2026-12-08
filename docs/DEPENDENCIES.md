# Velnora Deathmatch — Dependencies

Daftar lengkap seluruh dependency server, compiler, plugin, dan include yang terpasang pada lingkungan development Windows SA-MP 0.3.7.

## 1. Server, Compiler & Runtime

| Komponen | Versi | Sumber Resmi | Lokasi Instalasi | Status | Kompatibilitas |
| --- | --- | --- | --- | --- | --- |
| SA-MP Dedicated Server (Windows x86) | `0.3.7-R2-2-1` | [sa-mp.mp/create-server](https://www.sa-mp.mp/create-server) (`samp037_svr_R2-2-1_win32.zip`) | `samp-server.exe`, `announce.exe`, `samp-npc.exe` | Terpasang | Windows 32-bit (`0x014C`), SA-MP 0.3.7 |
| Pawno IDE | Bawaan `0.3.7-R2-2-1` | [sa-mp.mp/create-server](https://www.sa-mp.mp/create-server) | `pawno/pawno.exe`, `pawno/settings.ini` | Terpasang | Windows 32-bit (`0x014C`) |
| Pawn Compiler (`pawncc.exe` & `pawnc.dll`) | `3.10.10` (Community Compiler) | [pawn-lang/compiler](https://github.com/pawn-lang/compiler/releases/tag/v3.10.10) | `pawno/pawncc.exe`, `pawno/pawnc.dll` | Terpasang | Drop-in replacement untuk Pawno; dibutuhkan oleh YSI 5.x & sscanf2 |
| MariaDB Connector & MySQL Log Runtime | R41-4 Companion DLLs | [pBlueG/SA-MP-MySQL](https://github.com/pBlueG/SA-MP-MySQL/releases/tag/R41-4) | `libmariadb.dll`, `log-core.dll` (root) | Terpasang | Windows 32-bit (`0x014C`), wajib untuk `plugins/mysql.dll` |

## 2. Plugins (`plugins/`)

| Plugin | Versi | Repository Sumber | Lokasi Instalasi | Status | Kompatibilitas |
| --- | --- | --- | --- | --- | --- |
| CrashDetect | Package `v4.22` (banner runtime: `4.21`) | [AmyrAhmady/samp-plugin-crashdetect](https://github.com/AmyrAhmady/samp-plugin-crashdetect/releases/tag/v4.22) *(fork aktif pengganti `Zeex/samp-plugin-crashdetect` yang sudah 404)* | `plugins/crashdetect.dll` | Terpasang & Teruji | SA-MP 0.3.7 Windows x86 (`0x014C`) |
| BlueG MySQL Plugin | `R41-4` | [pBlueG/SA-MP-MySQL](https://github.com/pBlueG/SA-MP-MySQL/releases/tag/R41-4) | `plugins/mysql.dll` | Terpasang & Teruji | SA-MP 0.3.7 Windows x86 (`0x014C`) |
| Streamer Plugin | `v2.9.6` | [samp-incognito/samp-streamer-plugin](https://github.com/samp-incognito/samp-streamer-plugin/releases/tag/v2.9.6) | `plugins/streamer.dll` | Terpasang & Teruji | SA-MP 0.3.7 Windows x86 (`0x014C`) |
| sscanf Plugin | `v2.13.8` *(catatan: lihat bagian bawah)* | [Y-Less/sscanf](https://github.com/Y-Less/sscanf/releases/tag/v2.13.8) | `plugins/sscanf.dll` | Terpasang & Teruji | SA-MP 0.3.7 Windows x86 (`0x014C`) |
| samp-bcrypt | `v0.4.2` | [Sreyas-Sreelal/samp-bcrypt](https://github.com/Sreyas-Sreelal/samp-bcrypt/releases/tag/0.4.2) | `plugins/samp_bcrypt.dll` | Terpasang & Teruji | SA-MP 0.3.7 Windows x86 (`0x014C`) |

> **Catatan Versi sscanf:**
> Repository `Y-Less/sscanf` pada branch `master` menaikkan nomor versi source ke `2.15.1`, namun belum merilis arsip binary resmi untuk `2.15.1`. Rilis binary Windows resmi terbaru pada GitHub Releases adalah `v2.13.8` (`sscanf-2.13.8-win32.zip`), sehingga binary dan include `v2.13.8` digunakan agar sinkron tanpa mismatch versi.

> **Catatan Repository CrashDetect:**
> URL `https://github.com/Zeex/samp-plugin-crashdetect` mengembalikan `404 Not Found`. Binary Windows diambil dari fork resmi komunitas yang aktif dikelola (`AmyrAhmady/samp-plugin-crashdetect` rilis `v4.22`).

## 3. Includes (`pawno/include/`)

| Include / Library | Versi | Repository Sumber | Lokasi Instalasi | Status | Kompatibilitas |
| --- | --- | --- | --- | --- | --- |
| SA-MP 0.3.7 Standard Includes (`a_samp.inc`, `a_players.inc`, dll.) | `0.3.7-R2-2-1` | [sa-mp.mp/create-server](https://www.sa-mp.mp/create-server) | `pawno/include/*.inc` | Terpasang | SA-MP 0.3.7 |
| `a_mysql.inc` | `R41-4` | [pBlueG/SA-MP-MySQL](https://github.com/pBlueG/SA-MP-MySQL/releases/tag/R41-4) | `pawno/include/a_mysql.inc` | Terpasang | BlueG MySQL R41-4 |
| `streamer.inc` | `v2.9.6` | [samp-incognito/samp-streamer-plugin](https://github.com/samp-incognito/samp-streamer-plugin/releases/tag/v2.9.6) | `pawno/include/streamer.inc` | Terpasang | Streamer v2.9.6 |
| `sscanf2.inc` | `v2.13.8` | [Y-Less/sscanf](https://github.com/Y-Less/sscanf/releases/tag/v2.13.8) | `pawno/include/sscanf2.inc` | Terpasang | sscanf v2.13.8 + Pawn Compiler 3.10.10 |
| `crashdetect.inc` | `v4.22` | [AmyrAhmady/samp-plugin-crashdetect](https://github.com/AmyrAhmady/samp-plugin-crashdetect/releases/tag/v4.22) | `pawno/include/crashdetect.inc` | Terpasang | CrashDetect v4.22 |
| `samp_bcrypt.inc` | `v0.4.2` | [Sreyas-Sreelal/samp-bcrypt](https://github.com/Sreyas-Sreelal/samp-bcrypt/releases/tag/0.4.2) | `pawno/include/samp_bcrypt.inc` | Terpasang | samp-bcrypt v0.4.2 |
| YSI-Includes (termasuk `YSI_Visual\y_commands` / YCMD & `YSI_Coding\y_hooks`) | `v5.10.0006` | [pawn-lang/YSI-Includes](https://github.com/pawn-lang/YSI-Includes/releases/tag/v5.10.0006) | `pawno/include/YSI*` | Terpasang | SA-MP 0.3.7 + Pawn Compiler 3.10.10 |
| Dependensi YSI (`amx`, `code-parse`, `indirection`, `md-sort`) | Bundled di `v5.10.0006` | [pawn-lang/YSI-Includes](https://github.com/pawn-lang/YSI-Includes/releases/tag/v5.10.0006) | `pawno/include/amx/`, `code-parse/`, `indirection/`, `md-sort/` | Terpasang | Dibutuhkan internal oleh YSI 5.x |
