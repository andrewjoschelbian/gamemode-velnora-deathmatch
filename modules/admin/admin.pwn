/*
 * Velnora Deathmatch - Admin, Moderation, Anti-Cheat & QoL Module
 */

#if defined _VELNORA_MODULE_ADMIN
	#endinput
#endif
#define _VELNORA_MODULE_ADMIN

#include <YSI_Coding\y_hooks>

static g_PlayerWarns[MAX_PLAYERS];
static g_PingStrikes[MAX_PLAYERS];
static g_SpectatingTarget[MAX_PLAYERS] = { INVALID_PLAYER_ID, ... };
static g_BanSerial[MAX_PLAYERS];
static g_LastPmSender[MAX_PLAYERS] = { INVALID_PLAYER_ID, ... };

static Admin_ResetPlayer(playerid)
{
    g_PlayerWarns[playerid] = 0;
    g_PingStrikes[playerid] = 0;
    g_SpectatingTarget[playerid] = INVALID_PLAYER_ID;
    g_BanSerial[playerid]++;
    g_LastPmSender[playerid] = INVALID_PLAYER_ID;
    return 1;
}

static bool:Admin_RequireLevel(playerid, minLevel)
{
    if (IsPlayerAdmin(playerid) || g_PlayerData[playerid][pAdminLevel] >= minLevel)
    {
        return true;
    }

    new msg[80];
    format(msg, sizeof(msg), "Akses ditolak: membutuhkan Admin Level %d+.", minLevel);
    Util_SendError(playerid, msg);
    return false;
}

static Admin_Broadcast(minLevel, const message[])
{
    foreach (new i : Player)
    {
        if (Player_IsLoggedIn(i) && (IsPlayerAdmin(i) || g_PlayerData[i][pAdminLevel] >= minLevel))
        {
            SendClientMessage(i, COLOR_WARNING, message);
        }
    }
    return 1;
}

timer Admin_BanKickTimer[250](playerid)
{
    if (IsPlayerConnected(playerid))
    {
        Kick(playerid);
    }
}

forward OnBanLookup(playerid, serial);
public OnBanLookup(playerid, serial)
{
    if (!IsPlayerConnected(playerid) || g_BanSerial[playerid] != serial)
    {
        return 1;
    }

    if (cache_num_rows() > 0)
    {
        new adminName[MAX_PLAYER_NAME];
        new reason[128];
        new expiresAt;

        cache_get_value_name(0, "admin_name", adminName, sizeof(adminName));
        cache_get_value_name(0, "reason", reason, sizeof(reason));
        cache_get_value_name_int(0, "expires_at", expiresAt);

        new msg[144];
        if (expiresAt == 0)
        {
            format(msg, sizeof(msg), "Akun/IP Anda sedang dibanned permanen oleh %s. Alasan: %s", adminName, reason);
        }
        else
        {
            new remMin = (expiresAt - gettime()) / 60;
            if (remMin < 1) remMin = 1;
            format(msg, sizeof(msg), "Akun/IP Anda sedang dibanned oleh %s (%d menit tersisa). Alasan: %s", adminName, remMin, reason);
        }

        Util_SendError(playerid, msg);
        defer Admin_BanKickTimer(playerid);
    }
    return 1;
}

task Admin_AntiCheatTick[2000]()
{
    foreach (new i : Player)
    {
        if (!Player_IsLoggedIn(i))
        {
            continue;
        }

        new E_PLAYER_SESSION_STATE:sState = Player_GetSessionState(i);

        // 1. Strip unauthorized weapons inside Lobby Safe Zone
        if (sState == SESSION_STATE_LOBBY && GetPlayerWeapon(i) != 0)
        {
            Player_ClearWeapons(i);
            Util_SendWarning(i, "Senjata tidak diperbolehkan di Lobby Safe Zone.");
        }
        else if (sState == SESSION_STATE_ARENA || sState == SESSION_STATE_TDM || sState == SESSION_STATE_DUEL)
        {
            // 1b. Server-side Weapon Whitelist check across all 13 weapon slots
            new weap, ammo;
            for (new slot = 0; slot < MAX_WEAPON_SLOTS; slot++)
            {
                GetPlayerWeaponData(i, slot, weap, ammo);
                if (weap > 0 && ammo > 0 && !Player_IsWeaponAllowed(i, weap))
                {
                    Player_ClearWeapons(i);

                    new name[MAX_PLAYER_NAME];
                    new alert[128];
                    Util_GetName(i, name, sizeof(name));
                    format(alert, sizeof(alert), "[AntiCheat] %s (ID %d) terdeteksi senjata ilegal (Weapon ID %d)!", name, i, weap);
                    Admin_Broadcast(ADMIN_MODERATOR, alert);
                    Util_SendError(i, "Senjata ilegal terdeteksi dan telah dihapus oleh server.");
                    break;
                }
            }
        }

        // 2. Basic Health / Armour anomaly check
        new Float:hp;
        new Float:armour;
        GetPlayerHealth(i, hp);
        GetPlayerArmour(i, armour);

        if (hp > 100.5 || armour > 100.5)
        {
            if (hp > 100.5) SetPlayerHealth(i, 100.0);
            if (armour > 100.5) SetPlayerArmour(i, 100.0);

            new name[MAX_PLAYER_NAME];
            new alert[128];
            Util_GetName(i, name, sizeof(name));
            format(alert, sizeof(alert), "[AntiCheat] %s (ID %d) terdeteksi HP/Armour abnormal (%.1f / %.1f).", name, i, hp, armour);
            Admin_Broadcast(ADMIN_MODERATOR, alert);
        }

        // 3. High ping limiter
        new ping = GetPlayerPing(i);
        if (ping > MAX_PING_LIMIT)
        {
            g_PingStrikes[i]++;
            if (g_PingStrikes[i] >= MAX_PING_STRIKES)
            {
                Util_SendError(i, "Anda di-kick karena ping terlalu tinggi.");
                defer Admin_BanKickTimer(i);
            }
            else
            {
                new msg[96];
                format(msg, sizeof(msg), "Ping Anda tinggi (%d ms / batas %d ms). Peringatan %d/%d.", ping, MAX_PING_LIMIT, g_PingStrikes[i], MAX_PING_STRIKES);
                Util_SendWarning(i, msg);
            }
        }
        else if (g_PingStrikes[i] > 0)
        {
            g_PingStrikes[i]--;
        }
    }
}

hook OnPlayerConnect(playerid)
{
    Admin_ResetPlayer(playerid);

    if (!DB_IsConnected())
    {
        return 1;
    }

    new name[MAX_PLAYER_NAME];
    new ip[46];
    new query[320];

    Util_GetName(playerid, name, sizeof(name));
    GetPlayerIp(playerid, ip, sizeof(ip));

    mysql_format(
        DB_GetHandle(),
        query,
        sizeof(query),
        "SELECT `admin_name`,`reason`,`expires_at` FROM `bans` WHERE `active`=1 AND (`username`='%e' OR `ip_address`='%e') AND (`expires_at`=0 OR `expires_at`>%d) LIMIT 1",
        name,
        ip,
        gettime()
    );
    mysql_tquery(DB_GetHandle(), query, "OnBanLookup", "ii", playerid, g_BanSerial[playerid]);
    return 1;
}

hook OnPlayerDisconnect(playerid, reason)
{
    #pragma unused reason
    foreach (new i : Player)
    {
        if (g_SpectatingTarget[i] == playerid)
        {
            g_SpectatingTarget[i] = INVALID_PLAYER_ID;
            TogglePlayerSpectating(i, false);
            Lobby_Enter(i);
            Util_SendInfo(i, "Target spectate keluar dari server; Anda dikembalikan ke Lobby.");
        }
        if (g_LastPmSender[i] == playerid)
        {
            g_LastPmSender[i] = INVALID_PLAYER_ID;
        }
    }
    Admin_ResetPlayer(playerid);
    return 1;
}

// ==========================================
// ADMIN MODERATION COMMANDS
// ==========================================

YCMD:setadmin(playerid, params[], help)
{
    if (help)
    {
        Util_SendUsage(playerid, "/setadmin <id/nama> <level 0-3> - Mengatur level admin pemain.");
        return 1;
    }

    if (!Admin_RequireLevel(playerid, ADMIN_LEAD))
    {
        return 1;
    }

    new targetid;
    new level;
    if (sscanf(params, "ui", targetid, level) || level < ADMIN_NONE || level > ADMIN_LEAD)
    {
        Util_SendUsage(playerid, "/setadmin <id/nama> <level 0-3>");
        return 1;
    }

    if (targetid == INVALID_PLAYER_ID || !Player_IsLoggedIn(targetid))
    {
        Util_SendError(playerid, "Pemain tidak ditemukan atau belum login.");
        return 1;
    }

    g_PlayerData[targetid][pAdminLevel] = level;
    Player_SaveData(targetid, false);

    new targetName[MAX_PLAYER_NAME];
    new msg[128];
    Util_GetName(targetid, targetName, sizeof(targetName));
    format(msg, sizeof(msg), "Admin level %s diubah menjadi %d.", targetName, level);
    Util_SendSuccess(playerid, msg);

    format(msg, sizeof(msg), "Level Admin Anda telah diatur menjadi %d.", level);
    Util_SendInfo(targetid, msg);
    return 1;
}

YCMD:kick(playerid, params[], help)
{
    if (help)
    {
        Util_SendUsage(playerid, "/kick <id/nama> <alasan> - Mengeluarkan pemain dari server.");
        return 1;
    }

    if (!Admin_RequireLevel(playerid, ADMIN_MODERATOR))
    {
        return 1;
    }

    new targetid;
    new reason[96];
    if (sscanf(params, "us[96]", targetid, reason))
    {
        Util_SendUsage(playerid, "/kick <id/nama> <alasan>");
        return 1;
    }

    if (targetid == INVALID_PLAYER_ID || !IsPlayerConnected(targetid))
    {
        Util_SendError(playerid, "Pemain tidak ditemukan.");
        return 1;
    }

    new adminName[MAX_PLAYER_NAME];
    new targetName[MAX_PLAYER_NAME];
    new msg[144];
    Util_GetName(playerid, adminName, sizeof(adminName));
    Util_GetName(targetid, targetName, sizeof(targetName));

    format(msg, sizeof(msg), HEX_ERROR "[Admin] " HEX_WHITE "%s di-kick oleh %s. Alasan: %s", targetName, adminName, reason);
    SendClientMessageToAll(COLOR_WHITE, msg);

    defer Admin_BanKickTimer(targetid);
    return 1;
}

YCMD:ban(playerid, params[], help)
{
    if (help)
    {
        Util_SendUsage(playerid, "/ban <id/nama> <menit (0=permanen)> <alasan> - Ban akun & IP ke MySQL.");
        return 1;
    }

    if (!Admin_RequireLevel(playerid, ADMIN_SENIOR))
    {
        return 1;
    }

    new targetid;
    new minutes;
    new reason[96];
    if (sscanf(params, "uis[96]", targetid, minutes, reason) || minutes < 0)
    {
        Util_SendUsage(playerid, "/ban <id/nama> <menit (0=permanen)> <alasan>");
        return 1;
    }

    if (targetid == INVALID_PLAYER_ID || !IsPlayerConnected(targetid))
    {
        Util_SendError(playerid, "Pemain tidak ditemukan.");
        return 1;
    }

    new adminName[MAX_PLAYER_NAME];
    new targetName[MAX_PLAYER_NAME];
    new ip[46];
    new expiresAt = (minutes > 0) ? (gettime() + (minutes * 60)) : 0;
    new query[384];

    Util_GetName(playerid, adminName, sizeof(adminName));
    Util_GetName(targetid, targetName, sizeof(targetName));
    GetPlayerIp(targetid, ip, sizeof(ip));

    if (DB_IsConnected())
    {
        mysql_format(
            DB_GetHandle(),
            query,
            sizeof(query),
            "INSERT INTO `bans` (`username`, `ip_address`, `admin_name`, `reason`, `expires_at`, `active`) VALUES ('%e', '%e', '%e', '%e', %d, 1)",
            targetName,
            ip,
            adminName,
            reason,
            expiresAt
        );
        mysql_tquery(DB_GetHandle(), query);
    }

    new msg[144];
    if (minutes == 0)
    {
        format(msg, sizeof(msg), HEX_ERROR "[Ban] " HEX_WHITE "%s dibanned permanen oleh %s. Alasan: %s", targetName, adminName, reason);
    }
    else
    {
        format(msg, sizeof(msg), HEX_ERROR "[Ban] " HEX_WHITE "%s dibanned %d menit oleh %s. Alasan: %s", targetName, minutes, adminName, reason);
    }
    SendClientMessageToAll(COLOR_WHITE, msg);

    defer Admin_BanKickTimer(targetid);
    return 1;
}

YCMD:unban(playerid, params[], help)
{
    if (help)
    {
        Util_SendUsage(playerid, "/unban <username> - Menghapus ban aktif akun di database.");
        return 1;
    }

    if (!Admin_RequireLevel(playerid, ADMIN_SENIOR))
    {
        return 1;
    }

    new targetName[MAX_PLAYER_NAME];
    if (sscanf(params, "s[24]", targetName))
    {
        Util_SendUsage(playerid, "/unban <username>");
        return 1;
    }

    if (!DB_IsConnected())
    {
        Util_SendError(playerid, "Database tidak terhubung.");
        return 1;
    }

    new query[192];
    mysql_format(DB_GetHandle(), query, sizeof(query), "UPDATE `bans` SET `active`=0 WHERE `username`='%e' AND `active`=1", targetName);
    mysql_tquery(DB_GetHandle(), query);

    new msg[96];
    format(msg, sizeof(msg), "Ban aktif untuk akun %s telah dinonaktifkan.", targetName);
    Util_SendSuccess(playerid, msg);
    return 1;
}

YCMD:mute(playerid, params[], help)
{
    if (help)
    {
        Util_SendUsage(playerid, "/mute <id/nama> <detik (0=unmute)> - Membisukan chat pemain.");
        return 1;
    }

    if (!Admin_RequireLevel(playerid, ADMIN_MODERATOR))
    {
        return 1;
    }

    new targetid;
    new seconds;
    if (sscanf(params, "ui", targetid, seconds) || seconds < 0)
    {
        Util_SendUsage(playerid, "/mute <id/nama> <detik (0=unmute)>");
        return 1;
    }

    if (targetid == INVALID_PLAYER_ID || !Player_IsLoggedIn(targetid))
    {
        Util_SendError(playerid, "Pemain tidak ditemukan atau belum login.");
        return 1;
    }

    g_PlayerData[targetid][pMuteUntil] = (seconds > 0) ? (gettime() + seconds) : 0;
    Player_SaveData(targetid, false);

    new targetName[MAX_PLAYER_NAME];
    new msg[128];
    Util_GetName(targetid, targetName, sizeof(targetName));

    if (seconds == 0)
    {
        format(msg, sizeof(msg), "%s telah di-unmute.", targetName);
        Util_SendSuccess(playerid, msg);
        Util_SendInfo(targetid, "Mute Anda telah dicabut oleh Admin.");
    }
    else
    {
        format(msg, sizeof(msg), "%s di-mute selama %d detik.", targetName, seconds);
        Util_SendSuccess(playerid, msg);
        format(msg, sizeof(msg), "Anda di-mute selama %d detik oleh Admin.", seconds);
        Util_SendWarning(targetid, msg);
    }
    return 1;
}

YCMD:warn(playerid, params[], help)
{
    if (help)
    {
        Util_SendUsage(playerid, "/warn <id/nama> <alasan> - Memberi peringatan (3 warn = auto kick).");
        return 1;
    }

    if (!Admin_RequireLevel(playerid, ADMIN_MODERATOR))
    {
        return 1;
    }

    new targetid;
    new reason[96];
    if (sscanf(params, "us[96]", targetid, reason))
    {
        Util_SendUsage(playerid, "/warn <id/nama> <alasan>");
        return 1;
    }

    if (targetid == INVALID_PLAYER_ID || !IsPlayerConnected(targetid))
    {
        Util_SendError(playerid, "Pemain tidak ditemukan.");
        return 1;
    }

    g_PlayerWarns[targetid]++;
    new targetName[MAX_PLAYER_NAME];
    new msg[144];
    Util_GetName(targetid, targetName, sizeof(targetName));

    format(msg, sizeof(msg), HEX_WARNING "[Warn %d/%d] " HEX_WHITE "%s diperingatkan: %s", g_PlayerWarns[targetid], MAX_WARNS_BEFORE_KICK, targetName, reason);
    SendClientMessageToAll(COLOR_WHITE, msg);

    if (g_PlayerWarns[targetid] >= MAX_WARNS_BEFORE_KICK)
    {
        Util_SendError(targetid, "Anda mencapai batas peringatan dan dikeluarkan dari server.");
        defer Admin_BanKickTimer(targetid);
    }
    return 1;
}

YCMD:freeze(playerid, params[], help)
{
    if (help)
    {
        Util_SendUsage(playerid, "/freeze <id/nama> - Membekukan pergerakan pemain.");
        return 1;
    }

    if (!Admin_RequireLevel(playerid, ADMIN_MODERATOR))
    {
        return 1;
    }

    new targetid;
    if (sscanf(params, "u", targetid) || targetid == INVALID_PLAYER_ID || !IsPlayerConnected(targetid))
    {
        Util_SendUsage(playerid, "/freeze <id/nama>");
        return 1;
    }

    TogglePlayerControllable(targetid, false);
    Util_SendWarning(targetid, "Anda dibekukan oleh Admin.");
    Util_SendSuccess(playerid, "Pemain dibekukan.");
    return 1;
}

YCMD:unfreeze(playerid, params[], help)
{
    if (help)
    {
        Util_SendUsage(playerid, "/unfreeze <id/nama> - Melepas freeze pemain.");
        return 1;
    }

    if (!Admin_RequireLevel(playerid, ADMIN_MODERATOR))
    {
        return 1;
    }

    new targetid;
    if (sscanf(params, "u", targetid) || targetid == INVALID_PLAYER_ID || !IsPlayerConnected(targetid))
    {
        Util_SendUsage(playerid, "/unfreeze <id/nama>");
        return 1;
    }

    TogglePlayerControllable(targetid, true);
    Util_SendInfo(targetid, "Freeze Anda dilepas oleh Admin.");
    Util_SendSuccess(playerid, "Pemain di-unfreeze.");
    return 1;
}

YCMD:slap(playerid, params[], help)
{
    if (help)
    {
        Util_SendUsage(playerid, "/slap <id/nama> - Memberi slap ringan pada pemain.");
        return 1;
    }

    if (!Admin_RequireLevel(playerid, ADMIN_MODERATOR))
    {
        return 1;
    }

    new targetid;
    if (sscanf(params, "u", targetid) || targetid == INVALID_PLAYER_ID || !IsPlayerConnected(targetid))
    {
        Util_SendUsage(playerid, "/slap <id/nama>");
        return 1;
    }

    new Float:x, Float:y, Float:z, Float:hp;
    GetPlayerPos(targetid, x, y, z);
    GetPlayerHealth(targetid, hp);
    SetPlayerPos(targetid, x, y, z + 5.0);
    if (hp > 10.0) SetPlayerHealth(targetid, hp - 10.0);

    Util_SendWarning(targetid, "Anda di-slap oleh Admin.");
    Util_SendSuccess(playerid, "Pemain di-slap.");
    return 1;
}

YCMD:goto(playerid, params[], help)
{
    if (help)
    {
        Util_SendUsage(playerid, "/goto <id/nama> - Teleport ke lokasi pemain.");
        return 1;
    }

    if (!Admin_RequireLevel(playerid, ADMIN_MODERATOR))
    {
        return 1;
    }

    new targetid;
    if (sscanf(params, "u", targetid) || targetid == INVALID_PLAYER_ID || !IsPlayerConnected(targetid) || targetid == playerid)
    {
        Util_SendUsage(playerid, "/goto <id/nama>");
        return 1;
    }

    new Float:x, Float:y, Float:z;
    GetPlayerPos(targetid, x, y, z);
    SetPlayerInterior(playerid, GetPlayerInterior(targetid));
    SetPlayerVirtualWorld(playerid, GetPlayerVirtualWorld(targetid));
    SetPlayerPos(playerid, x + 1.5, y + 1.5, z);
    Util_SendSuccess(playerid, "Teleport ke target berhasil.");
    return 1;
}

YCMD:gethere(playerid, params[], help)
{
    if (help)
    {
        Util_SendUsage(playerid, "/gethere <id/nama> - Menarik pemain ke posisi Anda.");
        return 1;
    }

    if (!Admin_RequireLevel(playerid, ADMIN_MODERATOR))
    {
        return 1;
    }

    new targetid;
    if (sscanf(params, "u", targetid) || targetid == INVALID_PLAYER_ID || !IsPlayerConnected(targetid) || targetid == playerid)
    {
        Util_SendUsage(playerid, "/gethere <id/nama>");
        return 1;
    }

    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);
    SetPlayerInterior(targetid, GetPlayerInterior(playerid));
    SetPlayerVirtualWorld(targetid, GetPlayerVirtualWorld(playerid));
    SetPlayerPos(targetid, x + 1.5, y + 1.5, z);
    Util_SendInfo(targetid, "Anda ditarik ke posisi Admin.");
    Util_SendSuccess(playerid, "Pemain berhasil ditarik.");
    return 1;
}

YCMD:spec(playerid, params[], help)
{
    if (help)
    {
        Util_SendUsage(playerid, "/spec <id/nama | off> - Mengamati pemain atau keluar dari mode spectate.");
        return 1;
    }

    if (!Admin_RequireLevel(playerid, ADMIN_MODERATOR))
    {
        return 1;
    }

    if (isnull(params) || strcmp(params, "off", true) == 0)
    {
        if (Player_GetSessionState(playerid) == SESSION_STATE_SPECTATE)
        {
            g_SpectatingTarget[playerid] = INVALID_PLAYER_ID;
            TogglePlayerSpectating(playerid, false);
            Lobby_Enter(playerid);
            Util_SendInfo(playerid, "Mode spectate dihentikan.");
        }
        else
        {
            Util_SendUsage(playerid, "/spec <id/nama | off>");
        }
        return 1;
    }

    new targetid;
    if (sscanf(params, "u", targetid) || targetid == INVALID_PLAYER_ID || !IsPlayerConnected(targetid) || targetid == playerid)
    {
        Util_SendError(playerid, "Target spectate tidak valid.");
        return 1;
    }

    Player_SetSessionState(playerid, SESSION_STATE_SPECTATE);
    g_SpectatingTarget[playerid] = targetid;
    SetPlayerInterior(playerid, GetPlayerInterior(targetid));
    SetPlayerVirtualWorld(playerid, GetPlayerVirtualWorld(targetid));
    TogglePlayerSpectating(playerid, true);
    PlayerSpectatePlayer(playerid, targetid);

    new targetName[MAX_PLAYER_NAME];
    new msg[96];
    Util_GetName(targetid, targetName, sizeof(targetName));
    format(msg, sizeof(msg), "Sedang spectate %s. Ketik /spec off untuk berhenti.", targetName);
    Util_SendInfo(playerid, msg);
    return 1;
}

YCMD:a(playerid, params[], help)
{
    if (help)
    {
        Util_SendUsage(playerid, "/a <pesan> - Mengirim pesan ke Admin Chat.");
        return 1;
    }

    if (!Admin_RequireLevel(playerid, ADMIN_MODERATOR))
    {
        return 1;
    }

    if (isnull(params))
    {
        Util_SendUsage(playerid, "/a <pesan>");
        return 1;
    }

    new name[MAX_PLAYER_NAME];
    new msg[144];
    Util_GetName(playerid, name, sizeof(name));
    format(msg, sizeof(msg), "[AdminChat Lv.%d] %s: %s", g_PlayerData[playerid][pAdminLevel], name, params);
    Admin_Broadcast(ADMIN_MODERATOR, msg);
    return 1;
}

// ==========================================
// PLAYER QUALITY OF LIFE (QoL) COMMANDS
// ==========================================

YCMD:pm(playerid, params[], help)
{
    if (help)
    {
        Util_SendUsage(playerid, "/pm <id/nama> <pesan> - Mengirim pesan pribadi ke pemain lain.");
        return 1;
    }

    if (g_PlayerData[playerid][pMuteUntil] > gettime())
    {
        Util_SendError(playerid, "Anda sedang di-mute.");
        return 1;
    }

    new targetid;
    new message[96];
    if (sscanf(params, "us[96]", targetid, message))
    {
        Util_SendUsage(playerid, "/pm <id/nama> <pesan>");
        return 1;
    }

    if (targetid == INVALID_PLAYER_ID || !Player_IsLoggedIn(targetid) || targetid == playerid)
    {
        Util_SendError(playerid, "Pemain tujuan tidak valid atau belum login.");
        return 1;
    }

    new senderName[MAX_PLAYER_NAME];
    new targetName[MAX_PLAYER_NAME];
    new outMsg[144];
    Util_GetName(playerid, senderName, sizeof(senderName));
    Util_GetName(targetid, targetName, sizeof(targetName));

    g_LastPmSender[targetid] = playerid;
    g_LastPmSender[playerid] = targetid;

    format(outMsg, sizeof(outMsg), HEX_WARNING "[PM ke %s (%d)] " HEX_WHITE "%s", targetName, targetid, message);
    SendClientMessage(playerid, COLOR_WHITE, outMsg);

    format(outMsg, sizeof(outMsg), HEX_WARNING "[PM dari %s (%d)] " HEX_WHITE "%s", senderName, playerid, message);
    SendClientMessage(targetid, COLOR_WHITE, outMsg);
    return 1;
}

YCMD:r(playerid, params[], help)
{
    if (help)
    {
        Util_SendUsage(playerid, "/r <pesan> - Membalas pesan pribadi (PM) terakhir secara cepat.");
        return 1;
    }

    if (g_PlayerData[playerid][pMuteUntil] > gettime())
    {
        Util_SendError(playerid, "Anda sedang di-mute.");
        return 1;
    }

    if (isnull(params))
    {
        Util_SendUsage(playerid, "/r <pesan>");
        return 1;
    }

    new targetid = g_LastPmSender[playerid];
    if (targetid == INVALID_PLAYER_ID || !Player_IsLoggedIn(targetid) || targetid == playerid)
    {
        Util_SendError(playerid, "Belum ada pemain untuk dibalas atau pemain tersebut sudah offline.");
        return 1;
    }

    new senderName[MAX_PLAYER_NAME];
    new targetName[MAX_PLAYER_NAME];
    new outMsg[144];
    Util_GetName(playerid, senderName, sizeof(senderName));
    Util_GetName(targetid, targetName, sizeof(targetName));

    g_LastPmSender[targetid] = playerid;

    format(outMsg, sizeof(outMsg), HEX_WARNING "[PM ke %s (%d)] " HEX_WHITE "%s", targetName, targetid, params);
    SendClientMessage(playerid, COLOR_WHITE, outMsg);

    format(outMsg, sizeof(outMsg), HEX_WARNING "[PM dari %s (%d)] " HEX_WHITE "%s", senderName, playerid, params);
    SendClientMessage(targetid, COLOR_WHITE, outMsg);
    return 1;
}

YCMD:report(playerid, params[], help)
{
    if (help)
    {
        Util_SendUsage(playerid, "/report <id/nama> <alasan> - Melaporkan pelanggaran pemain ke Admin.");
        return 1;
    }

    new targetid;
    new reason[96];
    if (sscanf(params, "us[96]", targetid, reason))
    {
        Util_SendUsage(playerid, "/report <id/nama> <alasan>");
        return 1;
    }

    if (targetid == INVALID_PLAYER_ID || !IsPlayerConnected(targetid))
    {
        Util_SendError(playerid, "Pemain yang dilaporkan tidak ditemukan.");
        return 1;
    }

    new reporterName[MAX_PLAYER_NAME];
    new targetName[MAX_PLAYER_NAME];
    new msg[144];
    Util_GetName(playerid, reporterName, sizeof(reporterName));
    Util_GetName(targetid, targetName, sizeof(targetName));

    format(msg, sizeof(msg), "[Report] %s (%d) -> %s (%d): %s", reporterName, playerid, targetName, targetid, reason);
    Admin_Broadcast(ADMIN_MODERATOR, msg);
    print(msg);

    Util_SendSuccess(playerid, "Laporan Anda telah dikirim ke Admin yang bertugas.");
    return 1;
}

static Admin_ShowHelpMenu(playerid)
{
    new body[320];
    format(
        body,
        sizeof(body),
        HEX_PRIMARY "1. " HEX_WHITE "Lobby & Arena Deathmatch\n" \
        HEX_PRIMARY "2. " HEX_WHITE "Mode Kompetitif (Duel, TDM & Clan)\n" \
        HEX_PRIMARY "3. " HEX_WHITE "Progression, Shop & Leaderboard\n" \
        HEX_PRIMARY "4. " HEX_WHITE "Akun, Statistik & Utilitas"
    );

    if (IsPlayerAdmin(playerid) || g_PlayerData[playerid][pAdminLevel] > ADMIN_NONE)
    {
        strcat(body, "\n" HEX_WARNING "5. " HEX_WHITE "Perintah Admin & Moderasi");
    }

    Util_ShowDialog(playerid, DIALOG_HELP_MENU, DIALOG_STYLE_LIST, "Bantuan Command - Velnora DM", body, "Buka", "Tutup");
    return 1;
}

static Admin_ShowHelpCategory(playerid, category)
{
    new title[64];
    new body[768];

    switch (category)
    {
        case 0:
        {
            format(title, sizeof(title), "Bantuan: Lobby & Arena");
            format(
                body,
                sizeof(body),
                "Command\tFungsi\n" \
                "/arena [1-4]\tPilih atau langsung masuk ke Arena DM\n" \
                "/loadout\tPilih paket senjata untuk arena custom\n" \
                "/lobby\tKembali ke Lobby Safe Zone (tekan Y di ikon hub)\n" \
                "/skin <0-311>\tGanti skin karakter Anda"
            );
        }
        case 1:
        {
            format(title, sizeof(title), "Bantuan: Kompetitif & Clan");
            format(
                body,
                sizeof(body),
                "Command\tFungsi\n" \
                "/tdm\tGabung ke Team Deathmatch (Merah vs Biru)\n" \
                "/duel <id> [mode] [rounds]\tTantang pemain duel 1v1 (Elo)\n" \
                "/accept | /decline\tTerima atau tolak undangan duel\n" \
                "/leaveduel\tMenyerah & keluar dari duel aktif\n" \
                "/clan\tBuka menu dialog manajemen Clan\n" \
                "/c <pesan>\tKirim pesan ke chat internal Clan"
            );
        }
        case 2:
        {
            format(title, sizeof(title), "Bantuan: Progression & Shop");
            format(
                body,
                sizeof(body),
                "Command\tFungsi\n" \
                "/shop\tBeli & pasang kosmetik multi-slot karakter\n" \
                "/top\tLihat Leaderboard Top 10 (Kills/Elo/Level/Duel)"
            );
        }
        case 3:
        {
            format(title, sizeof(title), "Bantuan: Akun & Utilitas");
            format(
                body,
                sizeof(body),
                "Command\tFungsi\n" \
                "/stats [id/nama]\tLihat statistik, Clan, Rank Elo, Level & XP\n" \
                "/hitmarker\tAktifkan/nonaktifkan suara & indikator hit\n" \
                "/pm <id/nama> <pesan>\tKirim pesan pribadi ke pemain\n" \
                "/r <pesan>\tBalas pesan pribadi (PM) terakhir\n" \
                "/report <id/nama> <alasan>\tLaporkan pelanggaran ke Admin\n" \
                "/ping\tCek latency ping & versi server"
            );
        }
        default:
        {
            if (!IsPlayerAdmin(playerid) && g_PlayerData[playerid][pAdminLevel] <= ADMIN_NONE)
            {
                return Admin_ShowHelpMenu(playerid);
            }
            format(title, sizeof(title), "Bantuan: Admin & Moderasi");
            format(
                body,
                sizeof(body),
                "Command\tLevel & Fungsi\n" \
                "/a <pesan>\tLv.1+ Admin Chat internal\n" \
                "/kick /mute /warn\tLv.1+ Keluarkan, bisukan, beri warn\n" \
                "/freeze /unfreeze /slap\tLv.1+ Kontrol pergerakan pemain\n" \
                "/goto /gethere /spec\tLv.1+ Teleport & spectate pemain\n" \
                "/ban /unban /cbug\tLv.2+ Ban MySQL & toggle Anti-C-Bug\n" \
                "/setadmin <id> <0-3>\tLv.3 / RCON Atur level admin"
            );
        }
    }

    Util_ShowDialog(playerid, DIALOG_HELP_DETAIL, DIALOG_STYLE_TABLIST_HEADERS, title, body, "Kembali", "Tutup");
    return 1;
}

hook OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    #pragma unused inputtext
    if (dialogid == DIALOG_HELP_MENU)
    {
        if (response && listitem >= 0 && listitem <= 4)
        {
            Admin_ShowHelpCategory(playerid, listitem);
        }
        return ~1;
    }

    if (dialogid == DIALOG_HELP_DETAIL)
    {
        if (response)
        {
            Admin_ShowHelpMenu(playerid);
        }
        return ~1;
    }
    return 1;
}

YCMD:help(playerid, params[], help)
{
    #pragma unused params
    if (help)
    {
        Util_SendUsage(playerid, "/help - Menampilkan menu bantuan command Velnora Deathmatch.");
        return 1;
    }

    Admin_ShowHelpMenu(playerid);
    return 1;
}
