/*
 * Velnora Deathmatch - Lobby Safe Zone & Hub Module
 */

#if defined _VELNORA_MODULE_LOBBY
	#endinput
#endif
#define _VELNORA_MODULE_LOBBY

#include <YSI_Coding\y_hooks>

stock Lobby_Enter(playerid)
{
    if (!Player_IsLoggedIn(playerid))
    {
        return 0;
    }

    Player_SetSessionState(playerid, SESSION_STATE_LOBBY);
    SetPlayerTeam(playerid, LOBBY_TEAM_ID);
    Player_ClearWeapons(playerid);
    SpawnPlayer(playerid);

    Util_SendInfo(playerid, "Anda berada di Lobby (Safe Zone). Ketik /arena untuk masuk ke pertempuran atau /loadout untuk pilih senjata.");
    return 1;
}

hook OnGameModeInit()
{
    CreateDynamic3DTextLabel(
        "{38BDF8}VELNORA DEATHMATCH LOBBY\n{FFFFFF}Safe Zone Aktif\n\n{22C55E}/arena {FFFFFF}- Pilih Arena DM\n{22C55E}/loadout {FFFFFF}- Pilih Senjata\n{22C55E}/stats {FFFFFF}- Statistik | {22C55E}/skin {FFFFFF}- Ganti Skin",
        COLOR_WHITE,
        DEFAULT_SPAWN_X,
        DEFAULT_SPAWN_Y,
        DEFAULT_SPAWN_Z + 1.0,
        35.0,
        INVALID_PLAYER_ID,
        INVALID_VEHICLE_ID,
        0,
        LOBBY_WORLD_ID,
        0
    );
    return 1;
}

hook OnPlayerWeaponShot(playerid, weaponid, hittype, hitid, Float:fX, Float:fY, Float:fZ)
{
    #pragma unused weaponid, hittype, hitid, fX, fY, fZ
    if (Player_IsLoggedIn(playerid) && Player_GetSessionState(playerid) == SESSION_STATE_LOBBY)
    {
        return ~0;
    }
    return 1;
}

hook OnPlayerGiveDamage(playerid, damagedid, Float:amount, weaponid, bodypart)
{
    #pragma unused amount, weaponid, bodypart
    if (!Player_IsLoggedIn(playerid) || !Player_IsLoggedIn(damagedid))
    {
        return 1;
    }

    if (Player_GetSessionState(damagedid) == SESSION_STATE_LOBBY || Player_GetSessionState(playerid) == SESSION_STATE_LOBBY)
    {
        SetPlayerHealth(damagedid, 100.0);
        Util_SendWarning(playerid, "Damage diblokir: Lobby adalah Safe Zone.");
        return ~1;
    }
    return 1;
}

YCMD:lobby(playerid, params[], help)
{
    #pragma unused params
    if (help)
    {
        Util_SendUsage(playerid, "/lobby - Kembali ke Lobby Safe Zone.");
        return 1;
    }

    if (Player_GetSessionState(playerid) == SESSION_STATE_LOBBY)
    {
        Util_SendInfo(playerid, "Anda sudah berada di Lobby.");
        return 1;
    }

    if (Player_GetSessionState(playerid) == SESSION_STATE_DUEL)
    {
        Util_SendError(playerid, "Anda sedang dalam Duel 1v1. Gunakan /leaveduel untuk keluar.");
        return 1;
    }

    if (Player_GetSessionState(playerid) == SESSION_STATE_SPECTATE)
    {
        Util_SendError(playerid, "Anda sedang mode spectate. Gunakan /spec off terlebih dahulu.");
        return 1;
    }

    Lobby_Enter(playerid);
    return 1;
}

YCMD:skin(playerid, params[], help)
{
    if (help)
    {
        Util_SendUsage(playerid, "/skin <id 0-311> - Mengganti skin karakter Anda.");
        return 1;
    }

    new skinid;
    if (sscanf(params, "i", skinid))
    {
        Util_SendUsage(playerid, "/skin <id 0-311>");
        return 1;
    }

    if (skinid < 0 || skinid > 311 || skinid == 74)
    {
        Util_SendError(playerid, "ID skin tidak valid (gunakan 0-311, selain 74).");
        return 1;
    }

    g_PlayerData[playerid][pSkinId] = skinid;
    SetPlayerSkin(playerid, skinid);

    new msg[64];
    format(msg, sizeof(msg), "Skin karakter diubah menjadi ID %d.", skinid);
    Util_SendSuccess(playerid, msg);
    return 1;
}
