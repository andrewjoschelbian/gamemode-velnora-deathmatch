/*
 * Velnora Deathmatch - Combat Loop, Spawn Protection, Streaks & Live HUD
 */

#if defined _VELNORA_MODULE_COMBAT
	#endinput
#endif
#define _VELNORA_MODULE_COMBAT

#include <YSI_Coding\y_hooks>

static bool:g_SpawnProtected[MAX_PLAYERS];
static g_SpawnProtectSerial[MAX_PLAYERS];
static PlayerText:g_HudTD[MAX_PLAYERS] = { PlayerText:INVALID_TEXT_DRAW, ... };
static bool:g_AntiCBugEnabled = false;
static g_LastFireTick[MAX_PLAYERS];

static Combat_CreateHudTD(playerid)
{
    if (g_HudTD[playerid] != PlayerText:INVALID_TEXT_DRAW)
    {
        PlayerTextDrawDestroy(playerid, g_HudTD[playerid]);
        g_HudTD[playerid] = PlayerText:INVALID_TEXT_DRAW;
    }

    new emptyText[4] = "_";
    new PlayerText:td = CreatePlayerTextDraw(playerid, 628.0, 428.0, emptyText);
    PlayerTextDrawFont(playerid, td, 1);
    PlayerTextDrawLetterSize(playerid, td, 0.24, 1.05);
    PlayerTextDrawSetOutline(playerid, td, 1);
    PlayerTextDrawSetShadow(playerid, td, 0);
    PlayerTextDrawColor(playerid, td, COLOR_WHITE);
    PlayerTextDrawAlignment(playerid, td, 3);
    g_HudTD[playerid] = td;
    return 1;
}

static Combat_DestroyHudTD(playerid)
{
    if (g_HudTD[playerid] != PlayerText:INVALID_TEXT_DRAW)
    {
        PlayerTextDrawDestroy(playerid, g_HudTD[playerid]);
        g_HudTD[playerid] = PlayerText:INVALID_TEXT_DRAW;
    }
    return 1;
}

stock Combat_UpdateHUD(playerid)
{
    if (!Player_IsLoggedIn(playerid) || g_HudTD[playerid] == PlayerText:INVALID_TEXT_DRAW)
    {
        return 0;
    }

    new arenaName[32];
    new E_PLAYER_SESSION_STATE:sState = Player_GetSessionState(playerid);
    if (sState == SESSION_STATE_ARENA)
    {
        Arena_GetName(Arena_GetPlayerArena(playerid), arenaName, sizeof(arenaName));
    }
    else if (sState == SESSION_STATE_DUEL)
    {
        format(arenaName, sizeof(arenaName), "Duel 1v1");
    }
    else if (sState == SESSION_STATE_TDM)
    {
        format(arenaName, sizeof(arenaName), "TDM Mode");
    }
    else
    {
        format(arenaName, sizeof(arenaName), "Lobby (Safe)");
    }

    new hudText[128];
    format(
        hudText,
        sizeof(hudText),
        "~b~%s~w~  |  K: ~g~%d  ~w~D: ~r~%d  ~w~Streak: ~y~%d",
        arenaName,
        g_PlayerData[playerid][pKills],
        g_PlayerData[playerid][pDeaths],
        g_PlayerData[playerid][pCurrentStreak]
    );
    PlayerTextDrawSetString(playerid, g_HudTD[playerid], hudText);
    PlayerTextDrawShow(playerid, g_HudTD[playerid]);
    return 1;
}

static Combat_EndSpawnProtection(playerid, bool:silent = false)
{
    if (!g_SpawnProtected[playerid])
    {
        return 0;
    }

    g_SpawnProtected[playerid] = false;
    g_SpawnProtectSerial[playerid]++;

    if (IsPlayerConnected(playerid) && Player_GetSessionState(playerid) == SESSION_STATE_ARENA)
    {
        new Float:hp;
        GetPlayerHealth(playerid, hp);
        if (hp > 100.0)
        {
            SetPlayerHealth(playerid, 100.0);
        }
        if (!silent)
        {
            new bubble[4] = " ";
            SetPlayerChatBubble(playerid, bubble, COLOR_WHITE, 1.0, 1);
        }
    }
    return 1;
}

timer Combat_SpawnProtectTimer[SPAWN_PROTECTION_MS](playerid, serial)
{
    if (!IsPlayerConnected(playerid) || g_SpawnProtectSerial[playerid] != serial)
    {
        return;
    }
    Combat_EndSpawnProtection(playerid, false);
}

static Combat_StartSpawnProtection(playerid)
{
    g_SpawnProtected[playerid] = true;
    g_SpawnProtectSerial[playerid]++;

    new bubble[32] = "[Spawn Protection]";
    SetPlayerChatBubble(playerid, bubble, COLOR_WARNING, 25.0, SPAWN_PROTECTION_MS);
    GameTextForPlayer(playerid, "~y~SPAWN PROTECTION", 1500, 3);

    defer Combat_SpawnProtectTimer(playerid, g_SpawnProtectSerial[playerid]);
    return 1;
}

static Combat_AnnounceStreak(killerid, streak)
{
    new label[32];
    switch (streak)
    {
        case 3: format(label, sizeof(label), "KILLING SPREE");
        case 5: format(label, sizeof(label), "RAMPAGE");
        case 7: format(label, sizeof(label), "DOMINATING");
        case 10: format(label, sizeof(label), "UNSTOPPABLE");
        case 15: format(label, sizeof(label), "GODLIKE");
        default: return 0;
    }

    new killerName[MAX_PLAYER_NAME];
    new msg[128];

    Util_GetName(killerid, killerName, sizeof(killerName));
    format(msg, sizeof(msg), HEX_WARNING "[Streak] " HEX_PRIMARY "%s " HEX_WHITE "mencapai " HEX_ERROR "%s" HEX_WHITE " (%d kills beruntun)!", killerName, label, streak);
    SendClientMessageToAll(COLOR_WHITE, msg);
    return 1;
}

hook OnPlayerConnect(playerid)
{
    g_SpawnProtected[playerid] = false;
    g_SpawnProtectSerial[playerid] = 0;
    g_LastFireTick[playerid] = 0;
    Combat_CreateHudTD(playerid);
    return 1;
}

hook OnPlayerDisconnect(playerid, reason)
{
    #pragma unused reason
    g_SpawnProtected[playerid] = false;
    g_SpawnProtectSerial[playerid]++;
    Combat_DestroyHudTD(playerid);
    return 1;
}

hook OnPlayerSpawn(playerid)
{
    if (!Player_IsLoggedIn(playerid))
    {
        return 1;
    }

    if (Player_GetSessionState(playerid) == SESSION_STATE_ARENA || Player_GetSessionState(playerid) == SESSION_STATE_TDM)
    {
        Combat_StartSpawnProtection(playerid);
    }
    else
    {
        Combat_EndSpawnProtection(playerid, true);
    }

    Combat_UpdateHUD(playerid);
    return 1;
}

hook OnPlayerWeaponShot(playerid, weaponid, hittype, hitid, Float:fX, Float:fY, Float:fZ)
{
    #pragma unused weaponid, hittype, hitid, fX, fY, fZ
    if (g_SpawnProtected[playerid])
    {
        Combat_EndSpawnProtection(playerid, false);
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

    if (g_SpawnProtected[damagedid])
    {
        SetPlayerHealth(damagedid, 100.0);
        Util_SendWarning(playerid, "Pemain tersebut masih dalam Spawn Protection.");
        return ~1;
    }
    return 1;
}

hook OnPlayerDeath(playerid, killerid, reason)
{
    g_SpawnProtected[playerid] = false;
    g_SpawnProtectSerial[playerid]++;

    SendDeathMessage(killerid, playerid, reason);
    Combat_UpdateHUD(playerid);

    if (killerid != INVALID_PLAYER_ID && killerid != playerid && Player_IsLoggedIn(killerid))
    {
        new Float:kx, Float:ky, Float:kz, Float:kHp;
        new killerName[MAX_PLAYER_NAME];
        new weaponName[24];
        new recap[144];

        GetPlayerPos(killerid, kx, ky, kz);
        GetPlayerHealth(killerid, kHp);
        Util_GetName(killerid, killerName, sizeof(killerName));
        GetWeaponName(reason, weaponName, sizeof(weaponName));
        if (weaponName[0] == EOS) format(weaponName, sizeof(weaponName), "Tangan/Lainnya");

        format(
            recap,
            sizeof(recap),
            HEX_INFO "[Death Recap] " HEX_WHITE "Dibunuh oleh " HEX_ERROR "%s" HEX_WHITE " (%s | Jarak: %.1fm | Sisa HP: %.0f)",
            killerName,
            weaponName,
            GetPlayerDistanceFromPoint(playerid, kx, ky, kz),
            kHp
        );
        SendClientMessage(playerid, COLOR_WHITE, recap);

        if (Player_GetSessionState(killerid) == SESSION_STATE_ARENA && !Player_WasLastKillFarm(killerid))
        {
            new Float:hp;
            new Float:armour;
            GetPlayerHealth(killerid, hp);
            GetPlayerArmour(killerid, armour);

            hp += KILL_REWARD_HP;
            if (hp > 100.0) hp = 100.0;
            SetPlayerHealth(killerid, hp);

            armour += KILL_REWARD_ARMOUR;
            if (armour > 100.0) armour = 100.0;
            SetPlayerArmour(killerid, armour);

            g_PlayerData[killerid][pCash] += KILL_REWARD_CASH;
            GivePlayerMoney(killerid, KILL_REWARD_CASH);
            Arena_GiveLoadoutWeapons(killerid);

            Combat_AnnounceStreak(killerid, g_PlayerData[killerid][pCurrentStreak]);
        }

        Combat_UpdateHUD(killerid);
    }
    return 1;
}

hook OnPlayerKeyStateChange(playerid, newkeys, oldkeys)
{
    #pragma unused oldkeys
    if (!g_AntiCBugEnabled || !Player_IsLoggedIn(playerid))
    {
        return 1;
    }

    if (Player_GetSessionState(playerid) == SESSION_STATE_LOBBY)
    {
        return 1;
    }

    new weaponid = GetPlayerWeapon(playerid);
    if (weaponid == 24 || weaponid == 25 || weaponid == 27)
    {
        if (newkeys & KEY_FIRE)
        {
            g_LastFireTick[playerid] = GetTickCount();
        }
        else if ((newkeys & KEY_CROUCH) && (GetTickCount() - g_LastFireTick[playerid]) <= 350)
        {
            ClearAnimations(playerid, 1);
            Util_SendWarning(playerid, "Anti-C-Bug aktif: hindari crouch cancel setelah menembak.");
        }
    }
    return 1;
}

YCMD:cbug(playerid, params[], help)
{
    #pragma unused params
    if (help)
    {
        Util_SendUsage(playerid, "/cbug - (Admin Lv.2+) Mengaktifkan/menonaktifkan Anti-C-Bug server.");
        return 1;
    }

    if (!IsPlayerAdmin(playerid) && g_PlayerData[playerid][pAdminLevel] < ADMIN_SENIOR)
    {
        Util_SendError(playerid, "Akses ditolak: membutuhkan Admin Level 2+.");
        return 1;
    }

    g_AntiCBugEnabled = !g_AntiCBugEnabled;
    new msg[96];
    format(msg, sizeof(msg), HEX_WARNING "[Server] " HEX_WHITE "Anti-C-Bug sekarang %s.", g_AntiCBugEnabled ? HEX_ERROR "AKTIF" : HEX_SUCCESS "NONAKTIF");
    SendClientMessageToAll(COLOR_WHITE, msg);
    return 1;
}
