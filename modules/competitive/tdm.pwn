/*
 * Velnora Deathmatch - Team Deathmatch (TDM) Mode Module
 */

#if defined _VELNORA_MODULE_TDM
	#endinput
#endif
#define _VELNORA_MODULE_TDM

#include <YSI_Coding\y_hooks>

static g_TDMTeam[MAX_PLAYERS]; // 0 = none, TDM_TEAM_RED (1), TDM_TEAM_BLUE (2)
static g_TDMScoreRed = 0;
static g_TDMScoreBlue = 0;
static g_TDMTimeLeft = TDM_MATCH_DURATION_SEC;

static TDM_CountTeam(teamId)
{
    new cnt = 0;
    foreach (new i : Player)
    {
        if (Player_IsLoggedIn(i) && Player_GetSessionState(i) == SESSION_STATE_TDM && g_TDMTeam[i] == teamId)
        {
            cnt++;
        }
    }
    return cnt;
}

static TDM_SpawnFighter(playerid)
{
    new teamId = g_TDMTeam[playerid];
    if (teamId != TDM_TEAM_RED && teamId != TDM_TEAM_BLUE)
    {
        return 0;
    }

    SetPlayerTeam(playerid, teamId);
    SetPlayerSkin(playerid, g_PlayerData[playerid][pSkinId]);
    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, TDM_WORLD_ID);

    if (teamId == TDM_TEAM_RED)
    {
        SetPlayerColor(playerid, COLOR_ERROR);
        SetPlayerPos(playerid, 345.0, 2505.0 + float(random(10) - 5), 16.48);
        SetPlayerFacingAngle(playerid, 270.0);
    }
    else
    {
        SetPlayerColor(playerid, COLOR_PRIMARY);
        SetPlayerPos(playerid, 435.0, 2505.0 + float(random(10) - 5), 16.48);
        SetPlayerFacingAngle(playerid, 90.0);
    }

    SetCameraBehindPlayer(playerid);
    SetPlayerHealth(playerid, 100.0);
    SetPlayerArmour(playerid, 100.0);

    Player_ClearWeapons(playerid);
    Player_GrantWeapon(playerid, 24, 999); // Deagle
    Player_GrantWeapon(playerid, 25, 999); // Shotgun
    Player_GrantWeapon(playerid, 31, 999); // M4
    return 1;
}

static TDM_FinishRound(winningTeam)
{
    new msg[128];
    if (winningTeam == TDM_TEAM_RED)
    {
        format(msg, sizeof(msg), HEX_ERROR "[TDM] Tim MERAH memenangkan ronde! (%d vs %d) | Bonus +$%d & +%d XP", g_TDMScoreRed, g_TDMScoreBlue, TDM_WIN_CASH_BONUS, TDM_WIN_XP_BONUS);
    }
    else if (winningTeam == TDM_TEAM_BLUE)
    {
        format(msg, sizeof(msg), HEX_PRIMARY "[TDM] Tim BIRU memenangkan ronde! (%d vs %d) | Bonus +$%d & +%d XP", g_TDMScoreBlue, g_TDMScoreRed, TDM_WIN_CASH_BONUS, TDM_WIN_XP_BONUS);
    }
    else
    {
        format(msg, sizeof(msg), HEX_WARNING "[TDM] Ronde berakhir SERI! (%d vs %d)", g_TDMScoreRed, g_TDMScoreBlue);
    }

    foreach (new i : Player)
    {
        if (Player_IsLoggedIn(i) && Player_GetSessionState(i) == SESSION_STATE_TDM)
        {
            SendClientMessage(i, COLOR_WHITE, msg);
            if (winningTeam != 0 && g_TDMTeam[i] == winningTeam)
            {
                g_PlayerData[i][pCash] += TDM_WIN_CASH_BONUS;
                Player_SyncCash(i);
                Progression_GiveXP(i, TDM_WIN_XP_BONUS);
            }
            TDM_SpawnFighter(i);
        }
    }

    g_TDMScoreRed = 0;
    g_TDMScoreBlue = 0;
    g_TDMTimeLeft = TDM_MATCH_DURATION_SEC;
    return 1;
}

stock TDM_GetPlayerTeam(playerid)
{
    return g_TDMTeam[playerid];
}

stock TDM_GetScores(&redScore, &blueScore)
{
    redScore = g_TDMScoreRed;
    blueScore = g_TDMScoreBlue;
    return 1;
}

task TDM_MatchTimer[1000]()
{
    new activePlayers = TDM_CountTeam(TDM_TEAM_RED) + TDM_CountTeam(TDM_TEAM_BLUE);
    if (activePlayers == 0)
    {
        g_TDMScoreRed = 0;
        g_TDMScoreBlue = 0;
        g_TDMTimeLeft = TDM_MATCH_DURATION_SEC;
        return;
    }

    g_TDMTimeLeft--;
    if (g_TDMTimeLeft <= 0)
    {
        if (g_TDMScoreRed > g_TDMScoreBlue) TDM_FinishRound(TDM_TEAM_RED);
        else if (g_TDMScoreBlue > g_TDMScoreRed) TDM_FinishRound(TDM_TEAM_BLUE);
        else TDM_FinishRound(0);
    }
}

hook OnGameModeInit()
{
    // Dynamic cover props for TDM Verdant Meadows (VW 200)
    CreateDynamicObject(2932, 372.0, 2505.0, 16.5, 0.0, 0.0, 90.0, TDM_WORLD_ID, 0);
    CreateDynamicObject(2932, 408.0, 2505.0, 16.5, 0.0, 0.0, 90.0, TDM_WORLD_ID, 0);
    CreateDynamicObject(981, 390.0, 2492.0, 16.0, 0.0, 0.0, 0.0, TDM_WORLD_ID, 0);
    CreateDynamicObject(981, 390.0, 2518.0, 16.0, 0.0, 0.0, 180.0, TDM_WORLD_ID, 0);
    return 1;
}

hook OnPlayerConnect(playerid)
{
    g_TDMTeam[playerid] = 0;
    return 1;
}

hook OnPlayerDisconnect(playerid, reason)
{
    #pragma unused reason
    g_TDMTeam[playerid] = 0;
    return 1;
}

hook OnPlayerSpawn(playerid)
{
    if (Player_IsLoggedIn(playerid) && Player_GetSessionState(playerid) == SESSION_STATE_TDM)
    {
        TDM_SpawnFighter(playerid);
    }
    return 1;
}

hook OnPlayerDeath(playerid, killerid, reason)
{
    #pragma unused reason
    if (Player_GetSessionState(playerid) != SESSION_STATE_TDM)
    {
        return 1;
    }

    if (killerid != INVALID_PLAYER_ID && killerid != playerid && Player_GetSessionState(killerid) == SESSION_STATE_TDM)
    {
        if (g_TDMTeam[killerid] != g_TDMTeam[playerid] && !Player_WasLastKillFarm(killerid))
        {
            if (g_TDMTeam[killerid] == TDM_TEAM_RED) g_TDMScoreRed++;
            else if (g_TDMTeam[killerid] == TDM_TEAM_BLUE) g_TDMScoreBlue++;

            Progression_GiveXP(killerid, XP_PER_KILL);
            g_PlayerData[killerid][pCash] += KILL_REWARD_CASH;
            Player_SyncCash(killerid);

            if (g_TDMScoreRed >= TDM_SCORE_LIMIT)
            {
                TDM_FinishRound(TDM_TEAM_RED);
            }
            else if (g_TDMScoreBlue >= TDM_SCORE_LIMIT)
            {
                TDM_FinishRound(TDM_TEAM_BLUE);
            }
        }
    }
    return 1;
}

forward TDM_JoinFromLobby(playerid);
public TDM_JoinFromLobby(playerid)
{
    if (!Player_IsLoggedIn(playerid))
    {
        return 0;
    }

    if (Player_GetSessionState(playerid) == SESSION_STATE_TDM)
    {
        new msg[96];
        format(msg, sizeof(msg), "Skor TDM: Merah %d - %d Biru | Sisa waktu: %d detik. Ketik /lobby untuk keluar.", g_TDMScoreRed, g_TDMScoreBlue, g_TDMTimeLeft);
        Util_SendInfo(playerid, msg);
        return 1;
    }

    if (Player_GetSessionState(playerid) == SESSION_STATE_DUEL)
    {
        Util_SendError(playerid, "Selesaikan duel atau ketik /leaveduel sebelum masuk TDM.");
        return 0;
    }

    if (Player_GetSessionState(playerid) == SESSION_STATE_SPECTATE)
    {
        Util_SendError(playerid, "Keluar dari mode spectate (/spec off) terlebih dahulu.");
        return 0;
    }

    new redCount = TDM_CountTeam(TDM_TEAM_RED);
    new blueCount = TDM_CountTeam(TDM_TEAM_BLUE);
    g_TDMTeam[playerid] = (redCount <= blueCount) ? TDM_TEAM_RED : TDM_TEAM_BLUE;

    Player_SetSessionState(playerid, SESSION_STATE_TDM);
    SpawnPlayer(playerid);

    new msg[128];
    format(
        msg,
        sizeof(msg),
        "Anda bergabung ke %s" HEX_WHITE " di Team Deathmatch! (Skor: Merah %d - %d Biru)",
        (g_TDMTeam[playerid] == TDM_TEAM_RED) ? HEX_ERROR "Tim MERAH" : HEX_PRIMARY "Tim BIRU",
        g_TDMScoreRed,
        g_TDMScoreBlue
    );
    Util_SendSuccess(playerid, msg);
    return 1;
}

YCMD:tdm(playerid, params[], help)
{
    #pragma unused params
    if (help)
    {
        Util_SendUsage(playerid, "/tdm - Bergabung ke mode Team Deathmatch (Merah vs Biru).");
        return 1;
    }

    TDM_JoinFromLobby(playerid);
    return 1;
}
