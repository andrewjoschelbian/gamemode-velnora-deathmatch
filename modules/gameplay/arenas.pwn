/*
 * Velnora Deathmatch - Arenas, Dynamic Cover & Loadout Module
 */

#if defined _VELNORA_MODULE_ARENAS
	#endinput
#endif
#define _VELNORA_MODULE_ARENAS

#include <YSI_Coding\y_hooks>

enum E_ARENA_INFO
{
    aName[32],
    aModeLabel[40],
    aWorldId,
    bool:aAllowCustomLoadout,
    E_LOADOUT_ID:aDefaultLoadout,
    Float:aSpawnX[MAX_ARENA_SPAWNS],
    Float:aSpawnY[MAX_ARENA_SPAWNS],
    Float:aSpawnZ[MAX_ARENA_SPAWNS],
    Float:aSpawnA[MAX_ARENA_SPAWNS]
};

static const g_ArenaList[MAX_ARENAS][E_ARENA_INFO] = {
    {
        "Pershing Courtyard",
        "Classic DM (Custom Loadout)",
        ARENA_BASE_WORLD_ID + 0,
        true,
        LOADOUT_CLASSIC,
        { 1480.0, 1480.0, 1445.0, 1515.0 },
        { -1635.0, -1695.0, -1664.0, -1664.0 },
        { 14.1, 14.1, 14.1, 14.1 },
        { 180.0, 0.0, 270.0, 90.0 }
    },
    {
        "Grove Street",
        "Deagle Only",
        ARENA_BASE_WORLD_ID + 1,
        false,
        LOADOUT_DEAGLE,
        { 2495.0, 2455.0, 2520.0, 2480.0 },
        { -1668.0, -1660.0, -1678.0, -1690.0 },
        { 13.34, 13.30, 13.54, 13.50 },
        { 90.0, 270.0, 90.0, 0.0 }
    },
    {
        "LS Airport Tarmac",
        "Rusher / CQC (Custom Loadout)",
        ARENA_BASE_WORLD_ID + 2,
        true,
        LOADOUT_RUSHER,
        { 1920.0, 1990.0, 1955.0, 1955.0 },
        { -2495.0, -2495.0, -2460.0, -2530.0 },
        { 13.54, 13.54, 13.54, 13.54 },
        { 270.0, 90.0, 180.0, 0.0 }
    },
    {
        "Verdant Meadows",
        "Sniper & Rifle",
        ARENA_BASE_WORLD_ID + 3,
        false,
        LOADOUT_SNIPER,
        { 355.0, 425.0, 390.0, 390.0 },
        { 2505.0, 2505.0, 2475.0, 2535.0 },
        { 16.48, 16.48, 16.48, 16.48 },
        { 270.0, 90.0, 180.0, 0.0 }
    }
};

static const g_LoadoutNames[MAX_LOADOUTS][40] = {
    "Classic (Deagle + SG + M4)",
    "Rusher (Deagle + Combat + MP5)",
    "Sniper (Deagle + Rifle + Sniper)",
    "Deagle Only"
};

static g_PlayerArena[MAX_PLAYERS] = { -1, ... };
static E_LOADOUT_ID:g_PlayerLoadout[MAX_PLAYERS] = { LOADOUT_CLASSIC, ... };

stock Arena_GetPlayerArena(playerid)
{
    if (playerid < 0 || playerid >= MAX_PLAYERS)
    {
        return -1;
    }
    return g_PlayerArena[playerid];
}

stock Arena_GetName(arenaId, dest[], len = sizeof(dest))
{
    if (arenaId < 0 || arenaId >= MAX_ARENAS)
    {
        format(dest, len, "Lobby");
        return 0;
    }
    format(dest, len, "%s", g_ArenaList[arenaId][aName]);
    return 1;
}

stock Arena_CountPlayers(arenaId)
{
    new count = 0;
    foreach (new i : Player)
    {
        if (Player_IsLoggedIn(i) && Player_GetSessionState(i) == SESSION_STATE_ARENA && g_PlayerArena[i] == arenaId)
        {
            count++;
        }
    }
    return count;
}

stock Arena_GiveLoadoutWeapons(playerid)
{
    new arenaId = g_PlayerArena[playerid];
    if (arenaId < 0 || arenaId >= MAX_ARENAS)
    {
        return 0;
    }

    new E_LOADOUT_ID:loadoutId = g_ArenaList[arenaId][aAllowCustomLoadout]
        ? g_PlayerLoadout[playerid]
        : g_ArenaList[arenaId][aDefaultLoadout];

    Player_ClearWeapons(playerid);

    switch (loadoutId)
    {
        case LOADOUT_CLASSIC:
        {
            Player_GrantWeapon(playerid, 24, 999); // Desert Eagle
            Player_GrantWeapon(playerid, 25, 999); // Shotgun
            Player_GrantWeapon(playerid, 31, 999); // M4
        }
        case LOADOUT_RUSHER:
        {
            Player_GrantWeapon(playerid, 24, 999); // Desert Eagle
            Player_GrantWeapon(playerid, 27, 999); // Combat Shotgun
            Player_GrantWeapon(playerid, 29, 999); // MP5
        }
        case LOADOUT_SNIPER:
        {
            Player_GrantWeapon(playerid, 24, 999); // Desert Eagle
            Player_GrantWeapon(playerid, 33, 200); // Country Rifle
            Player_GrantWeapon(playerid, 34, 200); // Sniper Rifle
        }
        case LOADOUT_DEAGLE:
        {
            Player_GrantWeapon(playerid, 24, 999); // Desert Eagle
        }
    }
    return 1;
}

stock Arena_SpawnPlayer(playerid)
{
    new arenaId = g_PlayerArena[playerid];
    if (arenaId < 0 || arenaId >= MAX_ARENAS)
    {
        return 0;
    }

    new spawnIdx = random(MAX_ARENA_SPAWNS);

    SetPlayerTeam(playerid, NO_TEAM);
    SetPlayerSkin(playerid, g_PlayerData[playerid][pSkinId]);
    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, g_ArenaList[arenaId][aWorldId]);
    SetPlayerPos(
        playerid,
        g_ArenaList[arenaId][aSpawnX][spawnIdx],
        g_ArenaList[arenaId][aSpawnY][spawnIdx],
        g_ArenaList[arenaId][aSpawnZ][spawnIdx]
    );
    SetPlayerFacingAngle(playerid, g_ArenaList[arenaId][aSpawnA][spawnIdx]);
    SetCameraBehindPlayer(playerid);
    SetPlayerHealth(playerid, 100.0);
    SetPlayerArmour(playerid, 100.0);

    Arena_GiveLoadoutWeapons(playerid);
    return 1;
}

stock Arena_Join(playerid, arenaId)
{
    if (!Player_IsLoggedIn(playerid) || arenaId < 0 || arenaId >= MAX_ARENAS)
    {
        return 0;
    }

    if (Player_GetSessionState(playerid) == SESSION_STATE_DUEL)
    {
        Util_SendError(playerid, "Selesaikan duel atau ketik /leaveduel sebelum masuk arena.");
        return 0;
    }

    if (Player_GetSessionState(playerid) == SESSION_STATE_SPECTATE)
    {
        Util_SendError(playerid, "Keluar dari mode spectate (/spec off) terlebih dahulu.");
        return 0;
    }

    g_PlayerArena[playerid] = arenaId;
    Player_SetSessionState(playerid, SESSION_STATE_ARENA);

    new msg[128];
    format(
        msg,
        sizeof(msg),
        "Masuk ke arena " HEX_PRIMARY "%s" HEX_WHITE " (%s). Ketik /lobby untuk keluar.",
        g_ArenaList[arenaId][aName],
        g_ArenaList[arenaId][aModeLabel]
    );
    Util_SendSuccess(playerid, msg);

    SpawnPlayer(playerid);
    return 1;
}

static Arena_ShowMenu(playerid)
{
    new body[512];
    new line[112];

    format(body, sizeof(body), "Arena\tMode\tPemain\n");
    for (new i = 0; i < MAX_ARENAS; i++)
    {
        format(
            line,
            sizeof(line),
            "%d. %s\t%s\t%d\n",
            i + 1,
            g_ArenaList[i][aName],
            g_ArenaList[i][aModeLabel],
            Arena_CountPlayers(i)
        );
        strcat(body, line);
    }

    Util_ShowDialog(playerid, DIALOG_ARENA_MENU, DIALOG_STYLE_TABLIST_HEADERS, "Pilih Arena Deathmatch - Velnora DM", body, "Masuk", "Tutup");
    return 1;
}

forward Arena_OpenMenu(playerid);
public Arena_OpenMenu(playerid)
{
    if (!Player_IsLoggedIn(playerid))
    {
        return 0;
    }
    return Arena_ShowMenu(playerid);
}

static Arena_ShowLoadoutMenu(playerid)
{
    new body[320];
    new line[80];

    body[0] = EOS;
    for (new i = 0; i < MAX_LOADOUTS; i++)
    {
        if (E_LOADOUT_ID:i == g_PlayerLoadout[playerid])
        {
            format(line, sizeof(line), HEX_SUCCESS "[Aktif] %s\n", g_LoadoutNames[i]);
        }
        else
        {
            format(line, sizeof(line), HEX_WHITE "%s\n", g_LoadoutNames[i]);
        }
        strcat(body, line);
    }

    Util_ShowDialog(playerid, DIALOG_LOADOUT_MENU, DIALOG_STYLE_LIST, "Pilih Loadout Senjata - Velnora DM", body, "Pilih", "Tutup");
    return 1;
}

static Arena_BuildCoverObjects()
{
    // Pershing Courtyard tactical barriers (World 10)
    new vw0 = g_ArenaList[0][aWorldId];
    CreateDynamicObject(981, 1480.0, -1654.0, 13.5, 0.0, 0.0, 0.0, vw0, 0);
    CreateDynamicObject(981, 1480.0, -1674.0, 13.5, 0.0, 0.0, 180.0, vw0, 0);
    CreateDynamicObject(1224, 1465.0, -1664.0, 13.7, 0.0, 0.0, 45.0, vw0, 0);
    CreateDynamicObject(1224, 1495.0, -1664.0, 13.7, 0.0, 0.0, 45.0, vw0, 0);

    // Grove Street cover crates (World 11)
    new vw1 = g_ArenaList[1][aWorldId];
    CreateDynamicObject(981, 2486.0, -1668.0, 12.9, 0.0, 0.0, 90.0, vw1, 0);
    CreateDynamicObject(1224, 2472.0, -1665.0, 13.0, 0.0, 0.0, 15.0, vw1, 0);
    CreateDynamicObject(1224, 2504.0, -1672.0, 13.0, 0.0, 0.0, 60.0, vw1, 0);

    // LS Airport Tarmac shipping containers & barriers (World 12)
    new vw2 = g_ArenaList[2][aWorldId];
    CreateDynamicObject(2932, 1945.0, -2495.0, 13.5, 0.0, 0.0, 0.0, vw2, 0);
    CreateDynamicObject(2932, 1965.0, -2495.0, 13.5, 0.0, 0.0, 0.0, vw2, 0);
    CreateDynamicObject(981, 1955.0, -2480.0, 13.1, 0.0, 0.0, 0.0, vw2, 0);
    CreateDynamicObject(981, 1955.0, -2510.0, 13.1, 0.0, 0.0, 180.0, vw2, 0);

    // Verdant Meadows Sniper cover (World 13)
    new vw3 = g_ArenaList[3][aWorldId];
    CreateDynamicObject(2932, 378.0, 2505.0, 16.5, 0.0, 0.0, 90.0, vw3, 0);
    CreateDynamicObject(2932, 402.0, 2505.0, 16.5, 0.0, 0.0, 90.0, vw3, 0);
    CreateDynamicObject(981, 390.0, 2492.0, 16.0, 0.0, 0.0, 0.0, vw3, 0);
    CreateDynamicObject(981, 390.0, 2518.0, 16.0, 0.0, 0.0, 180.0, vw3, 0);
    return 1;
}

hook OnGameModeInit()
{
    Arena_BuildCoverObjects();
    return 1;
}

hook OnPlayerConnect(playerid)
{
    g_PlayerArena[playerid] = -1;
    g_PlayerLoadout[playerid] = LOADOUT_CLASSIC;
    return 1;
}

hook OnPlayerDisconnect(playerid, reason)
{
    #pragma unused reason
    g_PlayerArena[playerid] = -1;
    g_PlayerLoadout[playerid] = LOADOUT_CLASSIC;
    return 1;
}

hook OnPlayerSpawn(playerid)
{
    if (Player_IsLoggedIn(playerid) && Player_GetSessionState(playerid) == SESSION_STATE_ARENA)
    {
        Arena_SpawnPlayer(playerid);
    }
    return 1;
}

hook OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    #pragma unused inputtext
    if (dialogid == DIALOG_ARENA_MENU)
    {
        if (response && listitem >= 0 && listitem < MAX_ARENAS)
        {
            Arena_Join(playerid, listitem);
        }
        return ~1;
    }

    if (dialogid == DIALOG_LOADOUT_MENU)
    {
        if (response && listitem >= 0 && listitem < MAX_LOADOUTS)
        {
            g_PlayerLoadout[playerid] = E_LOADOUT_ID:listitem;

            new msg[96];
            format(msg, sizeof(msg), "Loadout dipilih: " HEX_PRIMARY "%s" HEX_WHITE ".", g_LoadoutNames[listitem]);
            Util_SendSuccess(playerid, msg);

            if (Player_GetSessionState(playerid) == SESSION_STATE_ARENA)
            {
                new arenaId = g_PlayerArena[playerid];
                if (arenaId >= 0 && arenaId < MAX_ARENAS && !g_ArenaList[arenaId][aAllowCustomLoadout])
                {
                    Util_SendWarning(playerid, "Arena ini memakai loadout tetap; pilihan Anda akan berlaku di arena custom loadout.");
                }
                else
                {
                    Util_SendInfo(playerid, "Loadout baru akan diterapkan pada respawn berikutnya.");
                }
            }
        }
        return ~1;
    }

    return 1;
}

YCMD:arena(playerid, params[], help)
{
    if (help)
    {
        Util_SendUsage(playerid, "/arena [nomor 1-4] - Membuka menu arena atau langsung masuk ke arena.");
        return 1;
    }

    if (!isnull(params))
    {
        new arenaNum;
        if (sscanf(params, "i", arenaNum) || arenaNum < 1 || arenaNum > MAX_ARENAS)
        {
            new usage[64];
            format(usage, sizeof(usage), "/arena [1-%d]", MAX_ARENAS);
            Util_SendUsage(playerid, usage);
            return 1;
        }
        Arena_Join(playerid, arenaNum - 1);
        return 1;
    }

    Arena_ShowMenu(playerid);
    return 1;
}

YCMD:loadout(playerid, params[], help)
{
    #pragma unused params
    if (help)
    {
        Util_SendUsage(playerid, "/loadout - Memilih paket senjata untuk arena custom loadout.");
        return 1;
    }

    Arena_ShowLoadoutMenu(playerid);
    return 1;
}
