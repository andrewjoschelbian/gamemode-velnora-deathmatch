/*
 * Velnora Deathmatch - Core Lifecycle & Session Guards
 */

#if defined _VELNORA_MODULE_CORE
	#endinput
#endif
#define _VELNORA_MODULE_CORE

#include <YSI_Coding\y_hooks>

hook OnGameModeInit()
{
    SetGameModeText(VELNORA_GAMEMODE_TEXT);
    ShowPlayerMarkers(PLAYER_MARKERS_MODE_GLOBAL);
    ShowNameTags(1);
    UsePlayerPedAnims();
    DisableInteriorEnterExits();
    EnableStuntBonusForAll(0);

    // Fallback spawn class (actual spawn is controlled via SetSpawnInfo after login)
    AddPlayerClass(DEFAULT_SKIN_ID, DEFAULT_SPAWN_X, DEFAULT_SPAWN_Y, DEFAULT_SPAWN_Z, DEFAULT_SPAWN_A, 0, 0, 0, 0, 0, 0);
    return 1;
}

hook OnPlayerRequestClass(playerid, classid)
{
    #pragma unused classid
    if (!Player_IsLoggedIn(playerid))
    {
        return ~0;
    }
    return 1;
}

hook OnPlayerRequestSpawn(playerid)
{
    if (!Player_IsLoggedIn(playerid))
    {
        Util_SendError(playerid, "Anda harus login terlebih dahulu sebelum spawn.");
        return ~0;
    }
    return 1;
}

hook OnPlayerSpawn(playerid)
{
    if (!Player_IsLoggedIn(playerid))
    {
        TogglePlayerSpectating(playerid, true);
        return ~0;
    }

    if (Player_GetSessionState(playerid) == SESSION_STATE_LOBBY)
    {
        SetPlayerTeam(playerid, LOBBY_TEAM_ID);
        Player_ClearWeapons(playerid);
        SetPlayerSkin(playerid, g_PlayerData[playerid][pSkinId]);
        SetPlayerPos(playerid, DEFAULT_SPAWN_X, DEFAULT_SPAWN_Y, DEFAULT_SPAWN_Z);
        SetPlayerFacingAngle(playerid, DEFAULT_SPAWN_A);
        SetCameraBehindPlayer(playerid);
        SetPlayerInterior(playerid, 0);
        SetPlayerVirtualWorld(playerid, LOBBY_WORLD_ID);
        SetPlayerHealth(playerid, 100.0);
        SetPlayerArmour(playerid, 0.0);
    }
    return 1;
}

hook OnPlayerText(playerid, text[])
{
    if (!Player_IsLoggedIn(playerid))
    {
        Util_SendError(playerid, "Silakan login terlebih dahulu sebelum menggunakan chat.");
        return ~0;
    }

    if (g_PlayerData[playerid][pMuteUntil] > gettime())
    {
        new rem = g_PlayerData[playerid][pMuteUntil] - gettime();
        new muteMsg[96];
        format(muteMsg, sizeof(muteMsg), "Anda sedang di-mute (%d detik tersisa).", rem);
        Util_SendError(playerid, muteMsg);
        return ~0;
    }

    new name[MAX_PLAYER_NAME];
    new clanPrefix[24];
    new adminPrefix[20];
    new chatMsg[144];

    Util_GetName(playerid, name, sizeof(name));

    if (IsPlayerAdmin(playerid) || g_PlayerData[playerid][pAdminLevel] > ADMIN_NONE)
    {
        format(adminPrefix, sizeof(adminPrefix), HEX_WARNING "[Admin] ");
    }
    else
    {
        adminPrefix[0] = EOS;
    }

    if (g_PlayerData[playerid][pClanId] > 0 && g_PlayerData[playerid][pClanTag][0] != EOS)
    {
        format(clanPrefix, sizeof(clanPrefix), HEX_SUCCESS "[%s] ", g_PlayerData[playerid][pClanTag]);
    }
    else
    {
        clanPrefix[0] = EOS;
    }

    format(
        chatMsg,
        sizeof(chatMsg),
        HEX_INFO "[Lv.%d] %s%s" HEX_PRIMARY "%s " HEX_INFO "(%d): " HEX_WHITE "%s",
        g_PlayerData[playerid][pLevel],
        adminPrefix,
        clanPrefix,
        name,
        playerid,
        text
    );
    SendClientMessageToAll(COLOR_WHITE, chatMsg);
    return ~0;
}

public e_COMMAND_ERRORS:OnPlayerCommandReceived(playerid, cmdtext[], e_COMMAND_ERRORS:success)
{
    #pragma unused cmdtext
    if (!Player_IsLoggedIn(playerid))
    {
        Util_SendError(playerid, "Silakan login terlebih dahulu sebelum menggunakan command.");
        return COMMAND_SILENT;
    }
    return success;
}

YCMD:ping(playerid, params[], help)
{
    #pragma unused params
    if (help)
    {
        Util_SendUsage(playerid, "/ping - Menampilkan status dan latency koneksi Anda.");
        return 1;
    }

    new msg[96];
    format(msg, sizeof(msg), "Pong! Ping Anda: %d ms | Versi: %s", GetPlayerPing(playerid), VELNORA_VERSION);
    Util_SendInfo(playerid, msg);
    return 1;
}
