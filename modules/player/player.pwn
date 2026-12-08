/*
 * Velnora Deathmatch - Player Data, Stats & Combat Feedback Module
 */

#if defined _VELNORA_MODULE_PLAYER
	#endinput
#endif
#define _VELNORA_MODULE_PLAYER

#include <YSI_Coding\y_hooks>

enum E_PLAYER_DATA
{
    pAccountId,
    bool:pLoggedIn,
    E_PLAYER_SESSION_STATE:pSessionState,
    pSkinId,
    pCash,
    pScore,
    pKills,
    pDeaths,
    pHeadshots,
    pCurrentStreak,
    pBestStreak,
    pPlaytimeSeconds,
    pLoginTimestamp,
    bool:pHitmarkerEnabled,
    pLevel,
    pXP,
    pElo,
    pDuelWins,
    pDuelLosses,
    pEquippedCosmetic,
    pUnlockedCosmetics,
    pAdminLevel,
    pMuteUntil,
    pClanId,
    pClanRank,
    pClanTag[10],
    pClanName[32],
    pLastHitBy,
    pLastHitBodypart,
    pLastHitTick
};

new g_PlayerData[MAX_PLAYERS][E_PLAYER_DATA];
static PlayerText:g_HitmarkerTD[MAX_PLAYERS] = { PlayerText:INVALID_TEXT_DRAW, ... };
static g_HitmarkerSerial[MAX_PLAYERS];
static bool:g_AllowedWeapons[MAX_PLAYERS][MAX_WEAPON_ID];
static g_LastKillVictim[MAX_PLAYERS] = { INVALID_PLAYER_ID, ... };
static g_LastKillTimestamp[MAX_PLAYERS];
static bool:g_LastKillWasFarm[MAX_PLAYERS];

stock Player_ResetData(playerid)
{
    g_PlayerData[playerid][pAccountId] = 0;
    g_PlayerData[playerid][pLoggedIn] = false;
    g_PlayerData[playerid][pSessionState] = SESSION_STATE_NONE;
    g_PlayerData[playerid][pSkinId] = DEFAULT_SKIN_ID;
    g_PlayerData[playerid][pCash] = 0;
    g_PlayerData[playerid][pScore] = 0;
    g_PlayerData[playerid][pKills] = 0;
    g_PlayerData[playerid][pDeaths] = 0;
    g_PlayerData[playerid][pHeadshots] = 0;
    g_PlayerData[playerid][pCurrentStreak] = 0;
    g_PlayerData[playerid][pBestStreak] = 0;
    g_PlayerData[playerid][pPlaytimeSeconds] = 0;
    g_PlayerData[playerid][pLoginTimestamp] = 0;
    g_PlayerData[playerid][pHitmarkerEnabled] = true;
    g_PlayerData[playerid][pLevel] = 1;
    g_PlayerData[playerid][pXP] = 0;
    g_PlayerData[playerid][pElo] = BASE_ELO;
    g_PlayerData[playerid][pDuelWins] = 0;
    g_PlayerData[playerid][pDuelLosses] = 0;
    g_PlayerData[playerid][pEquippedCosmetic] = 0;
    g_PlayerData[playerid][pUnlockedCosmetics] = 0;
    g_PlayerData[playerid][pAdminLevel] = ADMIN_NONE;
    g_PlayerData[playerid][pMuteUntil] = 0;
    g_PlayerData[playerid][pClanId] = 0;
    g_PlayerData[playerid][pClanRank] = CLAN_RANK_NONE;
    g_PlayerData[playerid][pClanTag][0] = EOS;
    g_PlayerData[playerid][pClanName][0] = EOS;
    g_PlayerData[playerid][pLastHitBy] = INVALID_PLAYER_ID;
    g_PlayerData[playerid][pLastHitBodypart] = 0;
    g_PlayerData[playerid][pLastHitTick] = 0;
    g_HitmarkerSerial[playerid] = 0;
    g_LastKillVictim[playerid] = INVALID_PLAYER_ID;
    g_LastKillTimestamp[playerid] = 0;
    g_LastKillWasFarm[playerid] = false;
    for (new w = 0; w < MAX_WEAPON_ID; w++)
    {
        g_AllowedWeapons[playerid][w] = false;
    }
    return 1;
}

stock Player_ClearWeapons(playerid)
{
    for (new w = 0; w < MAX_WEAPON_ID; w++)
    {
        g_AllowedWeapons[playerid][w] = false;
    }
    return ResetPlayerWeapons(playerid);
}

stock Player_GrantWeapon(playerid, weaponid, ammo)
{
    if (weaponid >= 0 && weaponid < MAX_WEAPON_ID)
    {
        g_AllowedWeapons[playerid][weaponid] = true;
    }
    return GivePlayerWeapon(playerid, weaponid, ammo);
}

stock bool:Player_IsWeaponAllowed(playerid, weaponid)
{
    if (weaponid <= 0 || weaponid >= MAX_WEAPON_ID)
    {
        return true;
    }
    return g_AllowedWeapons[playerid][weaponid];
}

stock bool:Player_AreSameRemoteIP(p1, p2)
{
    new ip1[46];
    new ip2[46];
    GetPlayerIp(p1, ip1, sizeof(ip1));
    GetPlayerIp(p2, ip2, sizeof(ip2));

    #if ANTI_FARM_IGNORE_LOCALHOST
    if (strcmp(ip1, "127.0.0.1", false) == 0 && strcmp(ip2, "127.0.0.1", false) == 0)
    {
        return false;
    }
    #endif

    return (strcmp(ip1, ip2, false) == 0);
}

stock bool:Player_WasLastKillFarm(playerid)
{
    return g_LastKillWasFarm[playerid];
}

stock bool:Player_IsLoggedIn(playerid)
{
    if (playerid < 0 || playerid >= MAX_PLAYERS)
    {
        return false;
    }
    return g_PlayerData[playerid][pLoggedIn];
}

stock E_PLAYER_SESSION_STATE:Player_GetSessionState(playerid)
{
    if (playerid < 0 || playerid >= MAX_PLAYERS)
    {
        return SESSION_STATE_NONE;
    }
    return g_PlayerData[playerid][pSessionState];
}

stock Player_SetSessionState(playerid, E_PLAYER_SESSION_STATE:sessionState)
{
    if (playerid < 0 || playerid >= MAX_PLAYERS)
    {
        return 0;
    }
    g_PlayerData[playerid][pSessionState] = sessionState;
    return 1;
}

stock Player_GetTotalPlaytime(playerid)
{
    new total = g_PlayerData[playerid][pPlaytimeSeconds];
    if (g_PlayerData[playerid][pLoggedIn] && g_PlayerData[playerid][pLoginTimestamp] > 0)
    {
        new elapsed = gettime() - g_PlayerData[playerid][pLoginTimestamp];
        if (elapsed > 0)
        {
            total += elapsed;
        }
    }
    return total;
}

stock Player_GetRequiredXP(level)
{
    return (level < 1) ? XP_PER_LEVEL_STEP : (level * XP_PER_LEVEL_STEP);
}

stock Player_GetEloRank(elo, dest[], len = sizeof(dest))
{
    if (elo >= 1750)
    {
        format(dest, len, "Velnora Master");
    }
    else if (elo >= 1500)
    {
        format(dest, len, "Diamond");
    }
    else if (elo >= 1300)
    {
        format(dest, len, "Platinum");
    }
    else if (elo >= 1100)
    {
        format(dest, len, "Gold");
    }
    else if (elo >= 900)
    {
        format(dest, len, "Silver");
    }
    else
    {
        format(dest, len, "Bronze");
    }
    return 1;
}

stock Player_GetClanRankName(rank, dest[], len = sizeof(dest))
{
    switch (rank)
    {
        case CLAN_RANK_LEADER: format(dest, len, "Leader");
        case CLAN_RANK_OFFICER: format(dest, len, "Officer");
        case CLAN_RANK_MEMBER: format(dest, len, "Member");
        default: format(dest, len, "None");
    }
    return 1;
}

stock Player_SyncCash(playerid)
{
    if (!IsPlayerConnected(playerid))
    {
        return 0;
    }
    ResetPlayerMoney(playerid);
    GivePlayerMoney(playerid, g_PlayerData[playerid][pCash]);
    return 1;
}

stock Player_ApplyWeaponSkills(playerid)
{
    if (!IsPlayerConnected(playerid))
    {
        return 0;
    }
    SetPlayerSkillLevel(playerid, WEAPONSKILL_PISTOL_SILENCED, 999);
    SetPlayerSkillLevel(playerid, WEAPONSKILL_DESERT_EAGLE, 999);
    SetPlayerSkillLevel(playerid, WEAPONSKILL_SHOTGUN, 999);
    SetPlayerSkillLevel(playerid, WEAPONSKILL_SPAS12_SHOTGUN, 999);
    SetPlayerSkillLevel(playerid, WEAPONSKILL_MP5, 999);
    SetPlayerSkillLevel(playerid, WEAPONSKILL_AK47, 999);
    SetPlayerSkillLevel(playerid, WEAPONSKILL_M4, 999);
    SetPlayerSkillLevel(playerid, WEAPONSKILL_SNIPERRIFLE, 999);
    return 1;
}

stock Player_SaveData(playerid, bool:updateLastLogin = false)
{
    if (!Player_IsLoggedIn(playerid) || g_PlayerData[playerid][pAccountId] <= 0 || !DB_IsConnected())
    {
        return 0;
    }

    new now = gettime();
    if (g_PlayerData[playerid][pLoginTimestamp] > 0)
    {
        new elapsed = now - g_PlayerData[playerid][pLoginTimestamp];
        if (elapsed > 0)
        {
            g_PlayerData[playerid][pPlaytimeSeconds] += elapsed;
        }
        g_PlayerData[playerid][pLoginTimestamp] = now;
    }

    new query[768];
    mysql_format(
        DB_GetHandle(),
        query,
        sizeof(query),
        "UPDATE `players` SET `skin_id`=%d, `cash`=%d, `score`=%d, `kills`=%d, `deaths`=%d, `headshots`=%d, `best_streak`=%d, `playtime_seconds`=%d, `hitmarker_enabled`=%d, `level`=%d, `xp`=%d, `elo`=%d, `duel_wins`=%d, `duel_losses`=%d, `equipped_hat`=%d, `unlocked_cosmetics`=%d, `admin_level`=%d, `mute_until`=%d, `clan_id`=%d, `clan_rank`=%d%s WHERE `id`=%d LIMIT 1",
        g_PlayerData[playerid][pSkinId],
        g_PlayerData[playerid][pCash],
        g_PlayerData[playerid][pScore],
        g_PlayerData[playerid][pKills],
        g_PlayerData[playerid][pDeaths],
        g_PlayerData[playerid][pHeadshots],
        g_PlayerData[playerid][pBestStreak],
        g_PlayerData[playerid][pPlaytimeSeconds],
        g_PlayerData[playerid][pHitmarkerEnabled] ? 1 : 0,
        g_PlayerData[playerid][pLevel],
        g_PlayerData[playerid][pXP],
        g_PlayerData[playerid][pElo],
        g_PlayerData[playerid][pDuelWins],
        g_PlayerData[playerid][pDuelLosses],
        g_PlayerData[playerid][pEquippedCosmetic],
        g_PlayerData[playerid][pUnlockedCosmetics],
        g_PlayerData[playerid][pAdminLevel],
        g_PlayerData[playerid][pMuteUntil],
        g_PlayerData[playerid][pClanId],
        g_PlayerData[playerid][pClanRank],
        updateLastLogin ? ", `last_login`=NOW()" : "",
        g_PlayerData[playerid][pAccountId]
    );
    mysql_tquery(DB_GetHandle(), query);
    return 1;
}

static Player_CreateHitmarkerTD(playerid)
{
    if (g_HitmarkerTD[playerid] != PlayerText:INVALID_TEXT_DRAW)
    {
        PlayerTextDrawDestroy(playerid, g_HitmarkerTD[playerid]);
        g_HitmarkerTD[playerid] = PlayerText:INVALID_TEXT_DRAW;
    }

    new emptyText[4] = "_";
    new PlayerText:td = CreatePlayerTextDraw(playerid, 342.0, 224.0, emptyText);
    PlayerTextDrawFont(playerid, td, 1);
    PlayerTextDrawLetterSize(playerid, td, 0.24, 1.05);
    PlayerTextDrawSetOutline(playerid, td, 1);
    PlayerTextDrawSetShadow(playerid, td, 0);
    PlayerTextDrawColor(playerid, td, COLOR_HITMARKER);
    PlayerTextDrawAlignment(playerid, td, 1);
    g_HitmarkerTD[playerid] = td;
    return 1;
}

static Player_DestroyHitmarkerTD(playerid)
{
    if (g_HitmarkerTD[playerid] != PlayerText:INVALID_TEXT_DRAW)
    {
        PlayerTextDrawDestroy(playerid, g_HitmarkerTD[playerid]);
        g_HitmarkerTD[playerid] = PlayerText:INVALID_TEXT_DRAW;
    }
    return 1;
}

timer Player_HideHitmarker[HITMARKER_DISPLAY_MS](playerid, serial)
{
    if (!IsPlayerConnected(playerid) || g_HitmarkerSerial[playerid] != serial)
    {
        return;
    }
    if (g_HitmarkerTD[playerid] != PlayerText:INVALID_TEXT_DRAW)
    {
        PlayerTextDrawHide(playerid, g_HitmarkerTD[playerid]);
    }
}

static Player_ShowHitmarker(playerid, Float:amount, bool:isHeadshot)
{
    if (!g_PlayerData[playerid][pHitmarkerEnabled])
    {
        return 0;
    }

    PlayerPlaySound(playerid, HITMARKER_SOUND_ID, 0.0, 0.0, 0.0);

    if (g_HitmarkerTD[playerid] != PlayerText:INVALID_TEXT_DRAW)
    {
        new text[32];
        if (isHeadshot)
        {
            format(text, sizeof(text), "~r~HEADSHOT -%.0f", amount);
        }
        else
        {
            format(text, sizeof(text), "~w~-%.0f HP", amount);
        }
        PlayerTextDrawSetString(playerid, g_HitmarkerTD[playerid], text);
        PlayerTextDrawShow(playerid, g_HitmarkerTD[playerid]);

        g_HitmarkerSerial[playerid]++;
        defer Player_HideHitmarker(playerid, g_HitmarkerSerial[playerid]);
    }
    return 1;
}

task Player_AutoSaveTask[AUTO_SAVE_INTERVAL_MS]()
{
    foreach (new i : Player)
    {
        if (Player_IsLoggedIn(i))
        {
            Player_SyncCash(i);
            Player_SaveData(i, false);
        }
    }
}

hook OnPlayerConnect(playerid)
{
    Player_ResetData(playerid);
    Player_CreateHitmarkerTD(playerid);
    return 1;
}

hook OnPlayerSpawn(playerid)
{
    if (Player_IsLoggedIn(playerid))
    {
        Player_ApplyWeaponSkills(playerid);
        Player_SyncCash(playerid);
    }
    return 1;
}

hook OnPlayerDisconnect(playerid, reason)
{
    #pragma unused reason
    if (Player_IsLoggedIn(playerid))
    {
        Player_SaveData(playerid, true);
    }
    Player_DestroyHitmarkerTD(playerid);
    Player_ResetData(playerid);
    return 1;
}

hook OnPlayerGiveDamage(playerid, damagedid, Float:amount, weaponid, bodypart)
{
    #pragma unused weaponid
    if (!Player_IsLoggedIn(playerid) || !Player_IsLoggedIn(damagedid) || playerid == damagedid)
    {
        return 1;
    }

    if (Player_GetSessionState(playerid) == SESSION_STATE_LOBBY || Player_GetSessionState(damagedid) == SESSION_STATE_LOBBY)
    {
        return 1;
    }

    g_PlayerData[damagedid][pLastHitBy] = playerid;
    g_PlayerData[damagedid][pLastHitBodypart] = bodypart;
    g_PlayerData[damagedid][pLastHitTick] = GetTickCount();

    Player_ShowHitmarker(playerid, amount, (bodypart == BODYPART_HEAD));
    return 1;
}

hook OnPlayerDeath(playerid, killerid, reason)
{
    #pragma unused reason
    if (Player_IsLoggedIn(playerid))
    {
        g_PlayerData[playerid][pDeaths]++;
        g_PlayerData[playerid][pCurrentStreak] = 0;
    }

    if (killerid != INVALID_PLAYER_ID && killerid != playerid && Player_IsLoggedIn(killerid))
    {
        new now = gettime();
        new bool:isFarm = false;

        if (Player_AreSameRemoteIP(killerid, playerid))
        {
            isFarm = true;
        }
        else if (g_LastKillVictim[killerid] == playerid && (now - g_LastKillTimestamp[killerid]) < ANTI_FARM_COOLDOWN_SEC)
        {
            isFarm = true;
        }

        g_LastKillWasFarm[killerid] = isFarm;
        g_LastKillVictim[killerid] = playerid;
        g_LastKillTimestamp[killerid] = now;

        if (isFarm)
        {
            Util_SendWarning(killerid, "Kill diabaikan oleh Anti-Farming (IP sama atau cooldown berulang).");
        }
        else
        {
            new bool:isHeadshot = (
                g_PlayerData[playerid][pLastHitBy] == killerid &&
                g_PlayerData[playerid][pLastHitBodypart] == BODYPART_HEAD &&
                (GetTickCount() - g_PlayerData[playerid][pLastHitTick]) <= 5000
            );

            g_PlayerData[killerid][pKills]++;
            g_PlayerData[killerid][pCurrentStreak]++;
            g_PlayerData[killerid][pScore] += KILL_SCORE_REWARD;

            if (isHeadshot)
            {
                g_PlayerData[killerid][pHeadshots]++;
                g_PlayerData[killerid][pScore] += HEADSHOT_BONUS_SCORE;
            }

            if (g_PlayerData[killerid][pCurrentStreak] > g_PlayerData[killerid][pBestStreak])
            {
                g_PlayerData[killerid][pBestStreak] = g_PlayerData[killerid][pCurrentStreak];
            }

            SetPlayerScore(killerid, g_PlayerData[killerid][pScore]);
        }
    }

    g_PlayerData[playerid][pLastHitBy] = INVALID_PLAYER_ID;
    g_PlayerData[playerid][pLastHitBodypart] = 0;
    g_PlayerData[playerid][pLastHitTick] = 0;
    return 1;
}

YCMD:stats(playerid, params[], help)
{
    if (help)
    {
        Util_SendUsage(playerid, "/stats [id/nama] - Menampilkan statistik akun pemain.");
        return 1;
    }

    new targetid = playerid;
    if (!isnull(params))
    {
        if (sscanf(params, "u", targetid))
        {
            Util_SendUsage(playerid, "/stats [id/nama]");
            return 1;
        }
        if (targetid == INVALID_PLAYER_ID || !IsPlayerConnected(targetid))
        {
            Util_SendError(playerid, "Pemain tidak ditemukan atau tidak sedang online.");
            return 1;
        }
    }

    if (!Player_IsLoggedIn(targetid))
    {
        Util_SendError(playerid, "Pemain tersebut belum login.");
        return 1;
    }

    new targetName[MAX_PLAYER_NAME];
    new playtimeText[32];
    new eloRank[20];
    new clanText[64];
    new clanRankName[16];

    new Float:kdRatio = (g_PlayerData[targetid][pDeaths] > 0)
        ? (float(g_PlayerData[targetid][pKills]) / float(g_PlayerData[targetid][pDeaths]))
        : float(g_PlayerData[targetid][pKills]);
    new Float:hsRate = (g_PlayerData[targetid][pKills] > 0)
        ? ((float(g_PlayerData[targetid][pHeadshots]) * 100.0) / float(g_PlayerData[targetid][pKills]))
        : 0.0;
    new totalDuels = g_PlayerData[targetid][pDuelWins] + g_PlayerData[targetid][pDuelLosses];
    new Float:duelWinRate = (totalDuels > 0)
        ? ((float(g_PlayerData[targetid][pDuelWins]) * 100.0) / float(totalDuels))
        : 0.0;

    Util_GetName(targetid, targetName, sizeof(targetName));
    Util_FormatDuration(Player_GetTotalPlaytime(targetid), playtimeText, sizeof(playtimeText));
    Player_GetEloRank(g_PlayerData[targetid][pElo], eloRank, sizeof(eloRank));

    if (g_PlayerData[targetid][pClanId] > 0)
    {
        Player_GetClanRankName(g_PlayerData[targetid][pClanRank], clanRankName, sizeof(clanRankName));
        if (g_PlayerData[targetid][pClanTag][0] != EOS)
        {
            format(clanText, sizeof(clanText), "[%s] %s (%s)", g_PlayerData[targetid][pClanTag], g_PlayerData[targetid][pClanName], clanRankName);
        }
        else
        {
            format(clanText, sizeof(clanText), "Memuat... (%s)", clanRankName);
        }
    }
    else
    {
        format(clanText, sizeof(clanText), "Tidak ada");
    }

    new body[1024];
    new reqXP = Player_GetRequiredXP(g_PlayerData[targetid][pLevel]);
    format(
        body,
        sizeof(body),
        HEX_PRIMARY "Akun: " HEX_WHITE "%s (ID #%d)\n" \
        HEX_PRIMARY "Clan: " HEX_WHITE "%s\n" \
        HEX_PRIMARY "Level: " HEX_WHITE "%d (XP: %d / %d)\n" \
        HEX_PRIMARY "Elo Rating: " HEX_WARNING "%d (%s)\n" \
        HEX_PRIMARY "Score: " HEX_WHITE "%d | " HEX_PRIMARY "Cash: " HEX_SUCCESS "$%d\n\n" \
        HEX_PRIMARY "Kills: " HEX_WHITE "%d | " HEX_PRIMARY "Deaths: " HEX_WHITE "%d | " HEX_PRIMARY "K/D: " HEX_WHITE "%.2f\n" \
        HEX_PRIMARY "Headshots: " HEX_WHITE "%d (%.1f%%)\n" \
        HEX_PRIMARY "Streak Saat Ini / Terbaik: " HEX_WHITE "%d / %d\n" \
        HEX_PRIMARY "Duel (Menang / Kalah): " HEX_WHITE "%d / %d (%.1f%%)\n" \
        HEX_PRIMARY "Waktu Bermain: " HEX_WHITE "%s\n" \
        HEX_PRIMARY "Hitmarker: " HEX_WHITE "%s",
        targetName,
        g_PlayerData[targetid][pAccountId],
        clanText,
        g_PlayerData[targetid][pLevel],
        g_PlayerData[targetid][pXP],
        reqXP,
        g_PlayerData[targetid][pElo],
        eloRank,
        g_PlayerData[targetid][pScore],
        g_PlayerData[targetid][pCash],
        g_PlayerData[targetid][pKills],
        g_PlayerData[targetid][pDeaths],
        kdRatio,
        g_PlayerData[targetid][pHeadshots],
        hsRate,
        g_PlayerData[targetid][pCurrentStreak],
        g_PlayerData[targetid][pBestStreak],
        g_PlayerData[targetid][pDuelWins],
        g_PlayerData[targetid][pDuelLosses],
        duelWinRate,
        playtimeText,
        g_PlayerData[targetid][pHitmarkerEnabled] ? "Aktif" : "Nonaktif"
    );

    Util_ShowDialog(playerid, DIALOG_STATS, DIALOG_STYLE_MSGBOX, "Statistik Pemain - Velnora DM", body, "Tutup", "");
    return 1;
}

YCMD:hitmarker(playerid, params[], help)
{
    #pragma unused params
    if (help)
    {
        Util_SendUsage(playerid, "/hitmarker - Mengaktifkan atau menonaktifkan suara dan indikator hitmarker.");
        return 1;
    }

    g_PlayerData[playerid][pHitmarkerEnabled] = !g_PlayerData[playerid][pHitmarkerEnabled];
    if (g_PlayerData[playerid][pHitmarkerEnabled])
    {
        Util_SendSuccess(playerid, "Hitmarker diaktifkan.");
    }
    else
    {
        if (g_HitmarkerTD[playerid] != PlayerText:INVALID_TEXT_DRAW)
        {
            PlayerTextDrawHide(playerid, g_HitmarkerTD[playerid]);
        }
        Util_SendInfo(playerid, "Hitmarker dinonaktifkan.");
    }
    return 1;
}
