/*
 * Velnora Deathmatch - 1v1 Competitive Duel & Elo Rating Module
 */

#if defined _VELNORA_MODULE_DUEL
	#endinput
#endif
#define _VELNORA_MODULE_DUEL

#include <YSI_Coding\y_hooks>

static const g_DuelModeNames[MAX_DUEL_MODES][24] = {
    "Deagle Only",
    "Shotgun + Deagle",
    "M4 + Deagle"
};

// Pending invite state (on target player)
static g_DuelInviteFrom[MAX_PLAYERS] = { INVALID_PLAYER_ID, ... };
static g_DuelInviteMode[MAX_PLAYERS];
static g_DuelInviteRounds[MAX_PLAYERS];
static g_DuelInviteExpire[MAX_PLAYERS];

// Active duel state
static g_DuelOpponent[MAX_PLAYERS] = { INVALID_PLAYER_ID, ... };
static g_DuelWorld[MAX_PLAYERS];
static g_DuelMode[MAX_PLAYERS];
static g_DuelBestOf[MAX_PLAYERS];
static g_DuelScore[MAX_PLAYERS];
static g_DuelSlot[MAX_PLAYERS]; // 0 = challenger, 1 = defender
static g_DuelRoundSerial[MAX_PLAYERS];

static Duel_ResetPlayer(playerid)
{
    g_DuelInviteFrom[playerid] = INVALID_PLAYER_ID;
    g_DuelInviteMode[playerid] = 0;
    g_DuelInviteRounds[playerid] = 3;
    g_DuelInviteExpire[playerid] = 0;

    g_DuelOpponent[playerid] = INVALID_PLAYER_ID;
    g_DuelWorld[playerid] = 0;
    g_DuelMode[playerid] = 0;
    g_DuelBestOf[playerid] = 3;
    g_DuelScore[playerid] = 0;
    g_DuelSlot[playerid] = 0;
    g_DuelRoundSerial[playerid]++;
    return 1;
}

static Duel_GiveWeapons(playerid, mode)
{
    Player_ClearWeapons(playerid);
    switch (mode)
    {
        case 0: Player_GrantWeapon(playerid, 24, 999); // Deagle Only
        case 1:
        {
            Player_GrantWeapon(playerid, 24, 999);
            Player_GrantWeapon(playerid, 25, 999); // Shotgun + Deagle
        }
        default:
        {
            Player_GrantWeapon(playerid, 24, 999);
            Player_GrantWeapon(playerid, 31, 999); // M4 + Deagle
        }
    }
    return 1;
}

static Duel_PlaceFighter(playerid)
{
    SetPlayerTeam(playerid, NO_TEAM);
    SetPlayerSkin(playerid, g_PlayerData[playerid][pSkinId]);
    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, g_DuelWorld[playerid]);

    if (g_DuelSlot[playerid] == 0)
    {
        SetPlayerPos(playerid, 1920.0, -2495.0, 13.54);
        SetPlayerFacingAngle(playerid, 270.0);
    }
    else
    {
        SetPlayerPos(playerid, 1990.0, -2495.0, 13.54);
        SetPlayerFacingAngle(playerid, 90.0);
    }

    SetCameraBehindPlayer(playerid);
    SetPlayerHealth(playerid, 100.0);
    SetPlayerArmour(playerid, 100.0);
    Duel_GiveWeapons(playerid, g_DuelMode[playerid]);
    TogglePlayerControllable(playerid, false);
    return 1;
}

timer Duel_StartRoundFight[DUEL_ROUND_PREP_MS](p1, p2, serial1, serial2)
{
    if (!IsPlayerConnected(p1) || !IsPlayerConnected(p2))
    {
        return;
    }
    if (g_DuelRoundSerial[p1] != serial1 || g_DuelRoundSerial[p2] != serial2)
    {
        return;
    }
    if (Player_GetSessionState(p1) != SESSION_STATE_DUEL || Player_GetSessionState(p2) != SESSION_STATE_DUEL)
    {
        return;
    }

    TogglePlayerControllable(p1, true);
    TogglePlayerControllable(p2, true);
    GameTextForPlayer(p1, "~g~FIGHT!", 1200, 3);
    GameTextForPlayer(p2, "~g~FIGHT!", 1200, 3);
}

static Duel_BeginRound(p1, p2)
{
    if (!IsPlayerConnected(p1) || !IsPlayerConnected(p2))
    {
        return 0;
    }

    g_DuelRoundSerial[p1]++;
    g_DuelRoundSerial[p2]++;

    Duel_PlaceFighter(p1);
    Duel_PlaceFighter(p2);

    new msg[96];
    format(msg, sizeof(msg), "~y~DUEL: ~w~%d - %d (BO%d)", g_DuelScore[p1], g_DuelScore[p2], g_DuelBestOf[p1]);
    GameTextForPlayer(p1, msg, 1800, 3);
    GameTextForPlayer(p2, msg, 1800, 3);

    defer Duel_StartRoundFight(p1, p2, g_DuelRoundSerial[p1], g_DuelRoundSerial[p2]);
    return 1;
}

timer Duel_DelayedNextRound[1500](p1, p2, serial1, serial2)
{
    if (!IsPlayerConnected(p1) || !IsPlayerConnected(p2))
    {
        return;
    }
    if (g_DuelRoundSerial[p1] != serial1 || g_DuelRoundSerial[p2] != serial2)
    {
        return;
    }
    Duel_BeginRound(p1, p2);
}

static Duel_FinishMatch(winnerid, loserid, bool:byForfeit)
{
    new bool:sameIp = Player_AreSameRemoteIP(winnerid, loserid);
    new winnerElo = g_PlayerData[winnerid][pElo];
    new loserElo = g_PlayerData[loserid][pElo];

    new Float:expected = 1.0 / (1.0 + floatpower(10.0, float(loserElo - winnerElo) / 400.0));
    new eloDelta = floatround(float(ELO_K_FACTOR) * (1.0 - expected));
    if (eloDelta < 1)
    {
        eloDelta = 1;
    }

    if (sameIp)
    {
        eloDelta = 0;
        Util_SendWarning(winnerid, "Elo/XP/Cash duel tidak diberikan (IP sama terdeteksi).");
    }
    else
    {
        g_PlayerData[winnerid][pElo] += eloDelta;
        g_PlayerData[winnerid][pDuelWins]++;
        g_PlayerData[winnerid][pCash] += DUEL_WIN_CASH_BONUS;
        GivePlayerMoney(winnerid, DUEL_WIN_CASH_BONUS);

        g_PlayerData[loserid][pElo] -= eloDelta;
        if (g_PlayerData[loserid][pElo] < 100)
        {
            g_PlayerData[loserid][pElo] = 100;
        }
        g_PlayerData[loserid][pDuelLosses]++;
    }

    new winnerName[MAX_PLAYER_NAME];
    new loserName[MAX_PLAYER_NAME];
    new broadcast[144];

    Util_GetName(winnerid, winnerName, sizeof(winnerName));
    Util_GetName(loserid, loserName, sizeof(loserName));

    format(
        broadcast,
        sizeof(broadcast),
        HEX_WARNING "[Duel] " HEX_SUCCESS "%s " HEX_WHITE "mengalahkan " HEX_ERROR "%s" HEX_WHITE " (%s) | +%d Elo",
        winnerName,
        loserName,
        byForfeit ? "Forfeit" : g_DuelModeNames[g_DuelMode[winnerid]],
        eloDelta
    );
    SendClientMessageToAll(COLOR_WHITE, broadcast);

    if (!sameIp)
    {
        Progression_GiveXP(winnerid, XP_PER_DUEL_WIN);
    }
    Player_SaveData(winnerid, false);
    Player_SaveData(loserid, false);

    Duel_ResetPlayer(winnerid);
    if (IsPlayerConnected(winnerid))
    {
        TogglePlayerControllable(winnerid, true);
        Lobby_Enter(winnerid);
    }

    Duel_ResetPlayer(loserid);
    if (IsPlayerConnected(loserid) && !byForfeit)
    {
        TogglePlayerControllable(loserid, true);
        Lobby_Enter(loserid);
    }
    return 1;
}

hook OnPlayerConnect(playerid)
{
    Duel_ResetPlayer(playerid);
    return 1;
}

hook OnPlayerDisconnect(playerid, reason)
{
    #pragma unused reason
    if (Player_GetSessionState(playerid) == SESSION_STATE_DUEL)
    {
        new opp = g_DuelOpponent[playerid];
        if (opp != INVALID_PLAYER_ID && IsPlayerConnected(opp) && g_DuelOpponent[opp] == playerid)
        {
            Duel_FinishMatch(opp, playerid, true);
            return 1;
        }
    }
    Duel_ResetPlayer(playerid);
    return 1;
}

hook OnPlayerSpawn(playerid)
{
    if (Player_IsLoggedIn(playerid) && Player_GetSessionState(playerid) == SESSION_STATE_DUEL)
    {
        new opp = g_DuelOpponent[playerid];
        if (opp != INVALID_PLAYER_ID && IsPlayerConnected(opp))
        {
            Duel_PlaceFighter(playerid);
        }
    }
    return 1;
}

hook OnPlayerDeath(playerid, killerid, reason)
{
    #pragma unused killerid, reason
    if (Player_GetSessionState(playerid) != SESSION_STATE_DUEL)
    {
        return 1;
    }

    new opp = g_DuelOpponent[playerid];
    if (opp == INVALID_PLAYER_ID || !IsPlayerConnected(opp) || g_DuelOpponent[opp] != playerid)
    {
        Duel_ResetPlayer(playerid);
        Lobby_Enter(playerid);
        return 1;
    }

    g_DuelScore[opp]++;
    new neededWins = (g_DuelBestOf[opp] / 2) + 1;

    if (g_DuelScore[opp] >= neededWins)
    {
        Duel_FinishMatch(opp, playerid, false);
    }
    else
    {
        new msg[96];
        format(msg, sizeof(msg), "Round dimenangkan! Skor saat ini: %d - %d (Target %d).", g_DuelScore[opp], g_DuelScore[playerid], neededWins);
        Util_SendInfo(opp, msg);
        Util_SendInfo(playerid, msg);

        defer Duel_DelayedNextRound(opp, playerid, g_DuelRoundSerial[opp], g_DuelRoundSerial[playerid]);
    }
    return 1;
}

YCMD:duel(playerid, params[], help)
{
    if (help)
    {
        Util_SendUsage(playerid, "/duel <id/nama> [mode 1-3] [rounds 1/3/5] - Tantang pemain duel 1v1.");
        return 1;
    }

    if (Player_GetSessionState(playerid) != SESSION_STATE_LOBBY)
    {
        Util_SendError(playerid, "Anda harus berada di Lobby (/lobby) untuk menantang duel.");
        return 1;
    }

    new targetid;
    new mode = 1;
    new rounds = 3;
    if (sscanf(params, "uI(1)I(3)", targetid, mode, rounds))
    {
        Util_SendUsage(playerid, "/duel <id/nama> [mode: 1=Deagle, 2=SG+Deagle, 3=M4+Deagle] [rounds: 1/3/5]");
        return 1;
    }

    if (targetid == INVALID_PLAYER_ID || !IsPlayerConnected(targetid) || targetid == playerid)
    {
        Util_SendError(playerid, "Target pemain tidak valid.");
        return 1;
    }

    if (!Player_IsLoggedIn(targetid) || Player_GetSessionState(targetid) != SESSION_STATE_LOBBY)
    {
        Util_SendError(playerid, "Pemain tersebut harus login dan berada di Lobby.");
        return 1;
    }

    if (mode < 1 || mode > MAX_DUEL_MODES)
    {
        Util_SendError(playerid, "Mode duel harus antara 1 sampai 3.");
        return 1;
    }

    if (rounds != 1 && rounds != 3 && rounds != 5)
    {
        Util_SendError(playerid, "Jumlah round hanya mendukung 1, 3, atau 5.");
        return 1;
    }

    g_DuelInviteFrom[targetid] = playerid;
    g_DuelInviteMode[targetid] = mode - 1;
    g_DuelInviteRounds[targetid] = rounds;
    g_DuelInviteExpire[targetid] = gettime() + DUEL_REQUEST_EXPIRE_SEC;

    new senderName[MAX_PLAYER_NAME];
    new targetName[MAX_PLAYER_NAME];
    new msg[128];

    Util_GetName(playerid, senderName, sizeof(senderName));
    Util_GetName(targetid, targetName, sizeof(targetName));

    format(msg, sizeof(msg), "Tantangan duel (%s, BO%d) dikirim ke %s.", g_DuelModeNames[mode - 1], rounds, targetName);
    Util_SendSuccess(playerid, msg);

    format(msg, sizeof(msg), "%s menantang Anda Duel (%s, BO%d)! Ketik /accept atau /decline (30 detik).", senderName, g_DuelModeNames[mode - 1], rounds);
    Util_SendInfo(targetid, msg);
    return 1;
}

YCMD:accept(playerid, params[], help)
{
    #pragma unused params
    if (help)
    {
        Util_SendUsage(playerid, "/accept - Menerima tantangan duel yang masuk.");
        return 1;
    }

    new challengerid = g_DuelInviteFrom[playerid];
    if (challengerid == INVALID_PLAYER_ID || gettime() > g_DuelInviteExpire[playerid])
    {
        g_DuelInviteFrom[playerid] = INVALID_PLAYER_ID;
        Util_SendError(playerid, "Tidak ada tantangan duel aktif.");
        return 1;
    }

    if (!IsPlayerConnected(challengerid) || Player_GetSessionState(challengerid) != SESSION_STATE_LOBBY || Player_GetSessionState(playerid) != SESSION_STATE_LOBBY)
    {
        g_DuelInviteFrom[playerid] = INVALID_PLAYER_ID;
        Util_SendError(playerid, "Duel dibatalkan karena salah satu pemain tidak lagi di Lobby.");
        return 1;
    }

    new mode = g_DuelInviteMode[playerid];
    new rounds = g_DuelInviteRounds[playerid];
    new world = DUEL_BASE_WORLD_ID + challengerid;

    Duel_ResetPlayer(challengerid);
    Duel_ResetPlayer(playerid);

    Player_SetSessionState(challengerid, SESSION_STATE_DUEL);
    Player_SetSessionState(playerid, SESSION_STATE_DUEL);

    g_DuelOpponent[challengerid] = playerid;
    g_DuelOpponent[playerid] = challengerid;
    g_DuelWorld[challengerid] = world;
    g_DuelWorld[playerid] = world;
    g_DuelMode[challengerid] = mode;
    g_DuelMode[playerid] = mode;
    g_DuelBestOf[challengerid] = rounds;
    g_DuelBestOf[playerid] = rounds;
    g_DuelSlot[challengerid] = 0;
    g_DuelSlot[playerid] = 1;

    Duel_BeginRound(challengerid, playerid);
    return 1;
}

YCMD:decline(playerid, params[], help)
{
    #pragma unused params
    if (help)
    {
        Util_SendUsage(playerid, "/decline - Menolak tantangan duel yang masuk.");
        return 1;
    }

    new challengerid = g_DuelInviteFrom[playerid];
    if (challengerid == INVALID_PLAYER_ID)
    {
        Util_SendError(playerid, "Tidak ada tantangan duel untuk ditolak.");
        return 1;
    }

    g_DuelInviteFrom[playerid] = INVALID_PLAYER_ID;
    Util_SendInfo(playerid, "Anda menolak tantangan duel.");
    if (IsPlayerConnected(challengerid))
    {
        Util_SendWarning(challengerid, "Tantangan duel Anda ditolak.");
    }
    return 1;
}

YCMD:leaveduel(playerid, params[], help)
{
    #pragma unused params
    if (help)
    {
        Util_SendUsage(playerid, "/leaveduel - Menyerah dan keluar dari duel yang sedang berjalan.");
        return 1;
    }

    if (Player_GetSessionState(playerid) != SESSION_STATE_DUEL)
    {
        Util_SendError(playerid, "Anda tidak sedang dalam duel.");
        return 1;
    }

    new opp = g_DuelOpponent[playerid];
    if (opp != INVALID_PLAYER_ID && IsPlayerConnected(opp) && g_DuelOpponent[opp] == playerid)
    {
        Duel_FinishMatch(opp, playerid, true);
        Lobby_Enter(playerid);
    }
    else
    {
        Duel_ResetPlayer(playerid);
        Lobby_Enter(playerid);
    }
    return 1;
}
