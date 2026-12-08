/*
 * Velnora Deathmatch - Account Authentication & Persistence Module
 */

#if defined _VELNORA_MODULE_ACCOUNT
	#endinput
#endif
#define _VELNORA_MODULE_ACCOUNT

#include <YSI_Coding\y_hooks>

static g_StoredHash[MAX_PLAYERS][65];
static g_StoredSalt[MAX_PLAYERS][33];
static g_LoginAttempts[MAX_PLAYERS];
static g_AuthSerial[MAX_PLAYERS];

static Account_ResetAuthBuffers(playerid)
{
    g_StoredHash[playerid][0] = EOS;
    g_StoredSalt[playerid][0] = EOS;
    g_LoginAttempts[playerid] = 0;
    g_AuthSerial[playerid]++;
    return 1;
}

static Account_SetupLobbyCamera(playerid)
{
    TogglePlayerSpectating(playerid, true);
    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerInterior(playerid, 0);
    SetPlayerCameraPos(playerid, 1515.0, -1720.0, 48.0);
    SetPlayerCameraLookAt(playerid, DEFAULT_SPAWN_X, DEFAULT_SPAWN_Y, DEFAULT_SPAWN_Z);
    return 1;
}

timer Account_ApplyCamera[150](playerid, serial)
{
    if (!IsPlayerConnected(playerid) || g_AuthSerial[playerid] != serial || Player_IsLoggedIn(playerid))
    {
        return;
    }
    SetPlayerCameraPos(playerid, 1515.0, -1720.0, 48.0);
    SetPlayerCameraLookAt(playerid, DEFAULT_SPAWN_X, DEFAULT_SPAWN_Y, DEFAULT_SPAWN_Z);
}

static Account_FinishLogin(playerid, bool:isNewAccount)
{
    g_PlayerData[playerid][pLoggedIn] = true;
    g_PlayerData[playerid][pLoginTimestamp] = gettime();
    Player_SetSessionState(playerid, SESSION_STATE_LOBBY);

    SetPlayerScore(playerid, g_PlayerData[playerid][pScore]);
    ResetPlayerMoney(playerid);
    GivePlayerMoney(playerid, g_PlayerData[playerid][pCash]);

    TogglePlayerSpectating(playerid, false);
    SetSpawnInfo(
        playerid,
        NO_TEAM,
        g_PlayerData[playerid][pSkinId],
        DEFAULT_SPAWN_X,
        DEFAULT_SPAWN_Y,
        DEFAULT_SPAWN_Z,
        DEFAULT_SPAWN_A,
        0, 0, 0, 0, 0, 0
    );
    SpawnPlayer(playerid);

    if (isNewAccount)
    {
        Util_SendSuccess(playerid, "Akun berhasil dibuat! Selamat datang di Velnora Deathmatch.");
    }
    else
    {
        Util_SendSuccess(playerid, "Login berhasil! Gunakan /stats atau /hitmarker.");
        Player_SaveData(playerid, true);
    }
    return 1;
}

static Account_ShowRegisterDialog(playerid, const notice[] = "")
{
    new name[MAX_PLAYER_NAME];
    new body[320];

    Util_GetName(playerid, name, sizeof(name));
    if (notice[0] != EOS)
    {
        format(
            body,
            sizeof(body),
            HEX_ERROR "%s\n\n" HEX_WHITE "Selamat datang, " HEX_PRIMARY "%s" HEX_WHITE ".\n" \
            "Akun Anda belum terdaftar. Masukkan password (%d-%d karakter) untuk mendaftar:",
            notice,
            name,
            MIN_PASSWORD_LEN,
            MAX_PASSWORD_LEN
        );
    }
    else
    {
        format(
            body,
            sizeof(body),
            HEX_WHITE "Selamat datang di " HEX_PRIMARY "Velnora Deathmatch" HEX_WHITE ", " HEX_PRIMARY "%s" HEX_WHITE ".\n\n" \
            "Akun Anda belum terdaftar.\n" \
            "Masukkan password (%d-%d karakter) untuk membuat akun baru:",
            name,
            MIN_PASSWORD_LEN,
            MAX_PASSWORD_LEN
        );
    }

    Util_ShowDialog(playerid, DIALOG_REGISTER, DIALOG_STYLE_PASSWORD, "Daftar Akun - Velnora DM", body, "Daftar", "Keluar");
    return 1;
}

static Account_ShowLoginDialog(playerid, const notice[] = "")
{
    new name[MAX_PLAYER_NAME];
    new body[320];

    Util_GetName(playerid, name, sizeof(name));
    if (notice[0] != EOS)
    {
        format(
            body,
            sizeof(body),
            HEX_ERROR "%s\n\n" HEX_WHITE "Selamat datang kembali, " HEX_PRIMARY "%s" HEX_WHITE ".\n" \
            "Masukkan password Anda untuk masuk:",
            notice,
            name
        );
    }
    else
    {
        format(
            body,
            sizeof(body),
            HEX_WHITE "Selamat datang kembali di " HEX_PRIMARY "Velnora Deathmatch" HEX_WHITE ", " HEX_PRIMARY "%s" HEX_WHITE ".\n\n" \
            "Masukkan password akun Anda:",
            name
        );
    }

    Util_ShowDialog(playerid, DIALOG_LOGIN, DIALOG_STYLE_PASSWORD, "Login Akun - Velnora DM", body, "Masuk", "Keluar");
    return 1;
}

timer Account_KickTimer[150](playerid)
{
    if (IsPlayerConnected(playerid))
    {
        Kick(playerid);
    }
}

timer Account_AuthTimeout[AUTH_TIMEOUT_SECONDS * 1000](playerid, serial)
{
    if (!IsPlayerConnected(playerid) || g_AuthSerial[playerid] != serial)
    {
        return;
    }
    if (!Player_IsLoggedIn(playerid))
    {
        Util_SendError(playerid, "Waktu login/registrasi habis. Silakan sambungkan ulang.");
        defer Account_KickTimer(playerid);
    }
}

forward OnAccountLookup(playerid, serial);
public OnAccountLookup(playerid, serial)
{
    if (!IsPlayerConnected(playerid) || g_AuthSerial[playerid] != serial)
    {
        return 1;
    }

    if (cache_num_rows() > 0)
    {
        cache_get_value_name_int(0, "id", g_PlayerData[playerid][pAccountId]);
        cache_get_value_name(0, "password_hash", g_StoredHash[playerid], 65);
        cache_get_value_name(0, "password_salt", g_StoredSalt[playerid], 33);
        cache_get_value_name_int(0, "skin_id", g_PlayerData[playerid][pSkinId]);
        cache_get_value_name_int(0, "cash", g_PlayerData[playerid][pCash]);
        cache_get_value_name_int(0, "score", g_PlayerData[playerid][pScore]);
        cache_get_value_name_int(0, "kills", g_PlayerData[playerid][pKills]);
        cache_get_value_name_int(0, "deaths", g_PlayerData[playerid][pDeaths]);
        cache_get_value_name_int(0, "headshots", g_PlayerData[playerid][pHeadshots]);
        cache_get_value_name_int(0, "best_streak", g_PlayerData[playerid][pBestStreak]);
        cache_get_value_name_int(0, "playtime_seconds", g_PlayerData[playerid][pPlaytimeSeconds]);
        cache_get_value_name_int(0, "level", g_PlayerData[playerid][pLevel]);
        cache_get_value_name_int(0, "xp", g_PlayerData[playerid][pXP]);
        cache_get_value_name_int(0, "elo", g_PlayerData[playerid][pElo]);
        cache_get_value_name_int(0, "duel_wins", g_PlayerData[playerid][pDuelWins]);
        cache_get_value_name_int(0, "duel_losses", g_PlayerData[playerid][pDuelLosses]);
        cache_get_value_name_int(0, "equipped_hat", g_PlayerData[playerid][pEquippedCosmetic]);
        cache_get_value_name_int(0, "unlocked_cosmetics", g_PlayerData[playerid][pUnlockedCosmetics]);
        cache_get_value_name_int(0, "admin_level", g_PlayerData[playerid][pAdminLevel]);
        cache_get_value_name_int(0, "mute_until", g_PlayerData[playerid][pMuteUntil]);
        cache_get_value_name_int(0, "clan_id", g_PlayerData[playerid][pClanId]);
        cache_get_value_name_int(0, "clan_rank", g_PlayerData[playerid][pClanRank]);

        new hitmarkerInt;
        cache_get_value_name_int(0, "hitmarker_enabled", hitmarkerInt);
        g_PlayerData[playerid][pHitmarkerEnabled] = (hitmarkerInt != 0);

        Account_ShowLoginDialog(playerid);
    }
    else
    {
        Account_ShowRegisterDialog(playerid);
    }
    return 1;
}

forward OnAccountCreated(playerid, serial);
public OnAccountCreated(playerid, serial)
{
    if (!IsPlayerConnected(playerid) || g_AuthSerial[playerid] != serial)
    {
        return 1;
    }

    new insertId = cache_insert_id();
    if (insertId <= 0)
    {
        Util_SendError(playerid, "Gagal membuat akun di database. Silakan coba lagi nanti.");
        defer Account_KickTimer(playerid);
        return 1;
    }

    g_PlayerData[playerid][pAccountId] = insertId;
    g_PlayerData[playerid][pSkinId] = DEFAULT_SKIN_ID;
    g_PlayerData[playerid][pHitmarkerEnabled] = true;
    g_PlayerData[playerid][pLevel] = 1;
    g_PlayerData[playerid][pElo] = BASE_ELO;
    Account_FinishLogin(playerid, true);
    return 1;
}

forward OnAccountBcryptHashed(playerid, hashid);
public OnAccountBcryptHashed(playerid, hashid)
{
    #pragma unused hashid
    if (!IsPlayerConnected(playerid) || Player_GetSessionState(playerid) != SESSION_STATE_AUTH || !DB_IsConnected())
    {
        return 1;
    }

    new name[MAX_PLAYER_NAME];
    new hash[BCRYPT_HASH_LENGTH];
    new query[512];

    Util_GetName(playerid, name, sizeof(name));
    bcrypt_get_hash(hash, sizeof(hash));

    mysql_format(
        DB_GetHandle(),
        query,
        sizeof(query),
        "INSERT INTO `players` (`username`, `password_hash`, `password_salt`, `skin_id`, `last_login`) VALUES ('%e', '%e', '', %d, NOW())",
        name,
        hash,
        DEFAULT_SKIN_ID
    );
    mysql_tquery(DB_GetHandle(), query, "OnAccountCreated", "ii", playerid, g_AuthSerial[playerid]);
    return 1;
}

forward OnAccountBcryptVerified(playerid, bool:success);
public OnAccountBcryptVerified(playerid, bool:success)
{
    if (!IsPlayerConnected(playerid) || Player_GetSessionState(playerid) != SESSION_STATE_AUTH)
    {
        return 1;
    }

    if (success)
    {
        g_StoredHash[playerid][0] = EOS;
        g_StoredSalt[playerid][0] = EOS;
        Account_FinishLogin(playerid, false);
    }
    else
    {
        g_LoginAttempts[playerid]++;
        if (g_LoginAttempts[playerid] >= MAX_LOGIN_ATTEMPTS)
        {
            Util_SendError(playerid, "Terlalu banyak percobaan password salah.");
            defer Account_KickTimer(playerid);
        }
        else
        {
            new err[96];
            format(err, sizeof(err), "Password salah! Sisa percobaan: %d.", MAX_LOGIN_ATTEMPTS - g_LoginAttempts[playerid]);
            Account_ShowLoginDialog(playerid, err);
        }
    }
    return 1;
}

forward OnAccountBcryptUpgrade(playerid, hashid);
public OnAccountBcryptUpgrade(playerid, hashid)
{
    #pragma unused hashid
    if (!IsPlayerConnected(playerid) || !Player_IsLoggedIn(playerid) || g_PlayerData[playerid][pAccountId] <= 0 || !DB_IsConnected())
    {
        return 1;
    }

    new hash[BCRYPT_HASH_LENGTH];
    new query[256];
    bcrypt_get_hash(hash, sizeof(hash));

    mysql_format(
        DB_GetHandle(),
        query,
        sizeof(query),
        "UPDATE `players` SET `password_hash`='%e', `password_salt`='' WHERE `id`=%d LIMIT 1",
        hash,
        g_PlayerData[playerid][pAccountId]
    );
    mysql_tquery(DB_GetHandle(), query);
    return 1;
}

hook OnPlayerConnect(playerid)
{
    Account_ResetAuthBuffers(playerid);
    Player_SetSessionState(playerid, SESSION_STATE_AUTH);
    Account_SetupLobbyCamera(playerid);

    if (!DB_IsConnected())
    {
        Util_SendError(playerid, "Server sedang mengalami gangguan koneksi database.");
        defer Account_KickTimer(playerid);
        return 1;
    }

    new name[MAX_PLAYER_NAME];
    new query[512];
    new serial = g_AuthSerial[playerid];

    defer Account_ApplyCamera(playerid, serial);

    Util_GetName(playerid, name, sizeof(name));
    mysql_format(
        DB_GetHandle(),
        query,
        sizeof(query),
        "SELECT `id`,`password_hash`,`password_salt`,`skin_id`,`cash`,`score`,`kills`,`deaths`,`headshots`,`best_streak`,`playtime_seconds`,`hitmarker_enabled`,`level`,`xp`,`elo`,`duel_wins`,`duel_losses`,`equipped_hat`,`unlocked_cosmetics`,`admin_level`,`mute_until`,`clan_id`,`clan_rank` FROM `players` WHERE `username`='%e' LIMIT 1",
        name
    );
    mysql_tquery(DB_GetHandle(), query, "OnAccountLookup", "ii", playerid, serial);

    defer Account_AuthTimeout(playerid, serial);
    return 1;
}

hook OnPlayerDisconnect(playerid, reason)
{
    #pragma unused reason
    Account_ResetAuthBuffers(playerid);
    return 1;
}

hook OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    #pragma unused listitem
    if (dialogid == DIALOG_REGISTER)
    {
        if (!response)
        {
            Util_SendInfo(playerid, "Anda membatalkan registrasi.");
            defer Account_KickTimer(playerid);
            return ~1;
        }

        if (!Util_IsValidPassword(inputtext))
        {
            new err[96];
            format(err, sizeof(err), "Password harus %d-%d karakter dan tidak boleh hanya spasi.", MIN_PASSWORD_LEN, MAX_PASSWORD_LEN);
            Account_ShowRegisterDialog(playerid, err);
            return ~1;
        }

        bcrypt_hash(playerid, "OnAccountBcryptHashed", inputtext, BCRYPT_COST);
        return ~1;
    }

    if (dialogid == DIALOG_LOGIN)
    {
        if (!response)
        {
            Util_SendInfo(playerid, "Anda membatalkan login.");
            defer Account_KickTimer(playerid);
            return ~1;
        }

        if (g_StoredHash[playerid][0] == '$' && g_StoredHash[playerid][1] == '2')
        {
            bcrypt_verify(playerid, "OnAccountBcryptVerified", inputtext, g_StoredHash[playerid]);
            return ~1;
        }

        // Legacy SHA-256 verification with automatic upgrade to bcrypt on success
        new computedHash[65];
        Util_HashPassword(inputtext, g_StoredSalt[playerid], computedHash, sizeof(computedHash));

        if (strcmp(computedHash, g_StoredHash[playerid], true) == 0 && computedHash[0] != EOS)
        {
            bcrypt_hash(playerid, "OnAccountBcryptUpgrade", inputtext, BCRYPT_COST);
            g_StoredHash[playerid][0] = EOS;
            g_StoredSalt[playerid][0] = EOS;
            Account_FinishLogin(playerid, false);
        }
        else
        {
            g_LoginAttempts[playerid]++;
            if (g_LoginAttempts[playerid] >= MAX_LOGIN_ATTEMPTS)
            {
                Util_SendError(playerid, "Terlalu banyak percobaan password salah.");
                defer Account_KickTimer(playerid);
            }
            else
            {
                new err[96];
                format(err, sizeof(err), "Password salah! Sisa percobaan: %d.", MAX_LOGIN_ATTEMPTS - g_LoginAttempts[playerid]);
                Account_ShowLoginDialog(playerid, err);
            }
        }
        return ~1;
    }

    return 1;
}
