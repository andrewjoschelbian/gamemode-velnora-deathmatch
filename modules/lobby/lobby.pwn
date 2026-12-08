/*
 * Velnora Deathmatch - Lobby Safe Zone & Interactive Hub Module
 */

#if defined _VELNORA_MODULE_LOBBY
	#endinput
#endif
#define _VELNORA_MODULE_LOBBY

#include <YSI_Coding\y_hooks>

#define MAX_LOBBY_STATIONS  4

enum E_LOBBY_STATION
{
    lsPickupModel,
    Float:lsX,
    Float:lsY,
    Float:lsZ,
    lsCallback[32],
    lsLabel[96]
};

static const g_LobbyStations[MAX_LOBBY_STATIONS][E_LOBBY_STATION] = {
    { 1314, 1475.5, -1766.5, 18.7958, "Arena_OpenMenu",     "{38BDF8}ARENA DEATHMATCH\n{FFFFFF}Tekan {22C55E}Y {FFFFFF}atau {22C55E}/arena" },
    { 1314, 1486.5, -1766.5, 18.7958, "TDM_JoinFromLobby",  "{EF4444}TEAM DEATHMATCH\n{FFFFFF}Tekan {22C55E}Y {FFFFFF}atau {22C55E}/tdm" },
    { 1275, 1475.5, -1775.5, 18.7958, "Progression_OpenShop", "{F59E0B}TOKO KOSMETIK\n{FFFFFF}Tekan {22C55E}Y {FFFFFF}atau {22C55E}/shop" },
    { 1239, 1486.5, -1775.5, 18.7958, "Progression_OpenTop",  "{22C55E}LEADERBOARD TOP 10\n{FFFFFF}Tekan {22C55E}Y {FFFFFF}atau {22C55E}/top" }
};

static g_LobbyPickupIds[MAX_LOBBY_STATIONS] = { INVALID_STREAMER_ID, ... };
static g_LastPickupHintTick[MAX_PLAYERS];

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

    Util_SendInfo(playerid, "Anda berada di Lobby (Safe Zone). Gunakan ikon sekitar (tekan Y) atau /arena, /tdm, /shop, /help.");
    return 1;
}

hook OnGameModeInit()
{
    CreateDynamic3DTextLabel(
        "{38BDF8}VELNORA DEATHMATCH LOBBY\n{FFFFFF}Safe Zone Aktif\n\n{22C55E}Tekan Y {FFFFFF}di ikon sekitar atau ketik:\n{22C55E}/arena {FFFFFF}| {22C55E}/tdm {FFFFFF}| {22C55E}/shop {FFFFFF}| {22C55E}/help",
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

    for (new i = 0; i < MAX_LOBBY_STATIONS; i++)
    {
        g_LobbyPickupIds[i] = CreateDynamicPickup(
            g_LobbyStations[i][lsPickupModel],
            1,
            g_LobbyStations[i][lsX],
            g_LobbyStations[i][lsY],
            g_LobbyStations[i][lsZ],
            LOBBY_WORLD_ID,
            0
        );

        CreateDynamic3DTextLabel(
            g_LobbyStations[i][lsLabel],
            COLOR_WHITE,
            g_LobbyStations[i][lsX],
            g_LobbyStations[i][lsY],
            g_LobbyStations[i][lsZ] + 0.75,
            20.0,
            INVALID_PLAYER_ID,
            INVALID_VEHICLE_ID,
            0,
            LOBBY_WORLD_ID,
            0
        );
    }
    return 1;
}

hook OnPlayerConnect(playerid)
{
    g_LastPickupHintTick[playerid] = 0;
    return 1;
}

hook OnPlayerPickUpDynamicPickup(playerid, pickupid)
{
    if (!Player_IsLoggedIn(playerid) || Player_GetSessionState(playerid) != SESSION_STATE_LOBBY)
    {
        return 1;
    }

    new nowTick = GetTickCount();
    if ((nowTick - g_LastPickupHintTick[playerid]) < 2500)
    {
        return 1;
    }

    for (new i = 0; i < MAX_LOBBY_STATIONS; i++)
    {
        if (pickupid == g_LobbyPickupIds[i])
        {
            g_LastPickupHintTick[playerid] = nowTick;
            GameTextForPlayer(playerid, "~y~Tekan ~g~Y ~y~untuk membuka menu", 1500, 3);
            break;
        }
    }
    return 1;
}

hook OnPlayerKeyStateChange(playerid, newkeys, oldkeys)
{
    if (!Player_IsLoggedIn(playerid) || Player_GetSessionState(playerid) != SESSION_STATE_LOBBY)
    {
        return 1;
    }

    if ((newkeys & KEY_YES) && !(oldkeys & KEY_YES))
    {
        for (new i = 0; i < MAX_LOBBY_STATIONS; i++)
        {
            if (IsPlayerInRangeOfPoint(playerid, 2.8, g_LobbyStations[i][lsX], g_LobbyStations[i][lsY], g_LobbyStations[i][lsZ]))
            {
                new cbName[32];
                format(cbName, sizeof(cbName), "%s", g_LobbyStations[i][lsCallback]);
                CallLocalFunction(cbName, "i", playerid);
                break;
            }
        }
    }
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
