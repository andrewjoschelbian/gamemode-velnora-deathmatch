/*
 * Velnora Deathmatch - Progression, Cosmetic Shop & Leaderboard Module
 */

#if defined _VELNORA_MODULE_PROGRESSION
	#endinput
#endif
#define _VELNORA_MODULE_PROGRESSION

#include <YSI_Coding\y_hooks>

enum E_SHOP_ITEM
{
    sName[32],
    sPrice,
    sModelId,
    sBoneId,
    Float:sOffX,
    Float:sOffY,
    Float:sOffZ,
    Float:sRotX,
    Float:sRotY,
    Float:sRotZ,
    Float:sScaleX,
    Float:sScaleY,
    Float:sScaleZ
};

static const g_ShopItems[MAX_SHOP_ITEMS][E_SHOP_ITEM] = {
    { "Bandana Merah",    500,  18911, 2, 0.08, 0.03, 0.00, 0.0, 90.0, 90.0, 1.0, 1.0, 1.0 },
    { "Topi Hitam",       1000, 18965, 2, 0.13, 0.02, 0.00, 0.0, 0.0,  0.0,  1.0, 1.0, 1.0 },
    { "Kacamata Aviator", 1500, 19006, 2, 0.08, 0.05, 0.00, 90.0, 0.0, 90.0, 1.0, 1.0, 1.0 },
    { "Tas Taktikal",     2500, 19559, 1, -0.05, -0.10, 0.00, 0.0, 90.0, 0.0, 0.9, 0.9, 0.9 }
};

stock Progression_GetRequiredXP(level)
{
    return (level < 1) ? XP_PER_LEVEL_STEP : (level * XP_PER_LEVEL_STEP);
}

stock Progression_GiveXP(playerid, amount)
{
    if (!Player_IsLoggedIn(playerid) || amount <= 0)
    {
        return 0;
    }

    g_PlayerData[playerid][pXP] += amount;

    new bool:leveledUp = false;
    while (g_PlayerData[playerid][pXP] >= Progression_GetRequiredXP(g_PlayerData[playerid][pLevel]))
    {
        g_PlayerData[playerid][pXP] -= Progression_GetRequiredXP(g_PlayerData[playerid][pLevel]);
        g_PlayerData[playerid][pLevel]++;
        g_PlayerData[playerid][pCash] += LEVEL_UP_CASH_BONUS;
        GivePlayerMoney(playerid, LEVEL_UP_CASH_BONUS);
        leveledUp = true;
    }

    if (leveledUp)
    {
        PlayerPlaySound(playerid, 1057, 0.0, 0.0, 0.0);
        new msg[128];
        format(
            msg,
            sizeof(msg),
            "LEVEL UP! Anda naik ke " HEX_WARNING "Level %d" HEX_WHITE " dan mendapat bonus " HEX_SUCCESS "$%d" HEX_WHITE "!",
            g_PlayerData[playerid][pLevel],
            LEVEL_UP_CASH_BONUS
        );
        Util_SendSuccess(playerid, msg);
    }
    return 1;
}

stock Progression_ApplyCosmetic(playerid)
{
    if (!IsPlayerConnected(playerid))
    {
        return 0;
    }

    if (IsPlayerAttachedObjectSlotUsed(playerid, COSMETIC_ATTACH_SLOT))
    {
        RemovePlayerAttachedObject(playerid, COSMETIC_ATTACH_SLOT);
    }

    new itemIndex = g_PlayerData[playerid][pEquippedCosmetic] - 1;
    if (itemIndex < 0 || itemIndex >= MAX_SHOP_ITEMS)
    {
        return 0;
    }

    SetPlayerAttachedObject(
        playerid,
        COSMETIC_ATTACH_SLOT,
        g_ShopItems[itemIndex][sModelId],
        g_ShopItems[itemIndex][sBoneId],
        g_ShopItems[itemIndex][sOffX],
        g_ShopItems[itemIndex][sOffY],
        g_ShopItems[itemIndex][sOffZ],
        g_ShopItems[itemIndex][sRotX],
        g_ShopItems[itemIndex][sRotY],
        g_ShopItems[itemIndex][sRotZ],
        g_ShopItems[itemIndex][sScaleX],
        g_ShopItems[itemIndex][sScaleY],
        g_ShopItems[itemIndex][sScaleZ]
    );
    return 1;
}

static Progression_ShowShopMenu(playerid)
{
    new body[512];
    new line[96];

    format(body, sizeof(body), "Item Kosmetik\tHarga / Status\n");
    for (new i = 0; i < MAX_SHOP_ITEMS; i++)
    {
        new bool:owned = ((g_PlayerData[playerid][pUnlockedCosmetics] & (1 << i)) != 0);
        new bool:equipped = (g_PlayerData[playerid][pEquippedCosmetic] == (i + 1));

        if (equipped)
        {
            format(line, sizeof(line), "%s\t" HEX_SUCCESS "[Terpasang]\n", g_ShopItems[i][sName]);
        }
        else if (owned)
        {
            format(line, sizeof(line), "%s\t" HEX_PRIMARY "[Dimiliki]\n", g_ShopItems[i][sName]);
        }
        else
        {
            format(line, sizeof(line), "%s\t" HEX_WARNING "$%d\n", g_ShopItems[i][sName], g_ShopItems[i][sPrice]);
        }
        strcat(body, line);
    }

    Util_ShowDialog(playerid, DIALOG_SHOP_MENU, DIALOG_STYLE_TABLIST_HEADERS, "Cosmetic Shop - Velnora DM", body, "Pilih", "Tutup");
    return 1;
}

static Progression_ShowTopMenu(playerid)
{
    Util_ShowDialog(
        playerid,
        DIALOG_TOP_MENU,
        DIALOG_STYLE_LIST,
        "Leaderboard - Velnora DM",
        "1. Top Kills\n2. Top Elo Rating\n3. Top Level\n4. Top Duel Wins",
        "Lihat",
        "Tutup"
    );
    return 1;
}

forward OnLeaderboardLoaded(playerid, category);
public OnLeaderboardLoaded(playerid, category)
{
    if (!IsPlayerConnected(playerid))
    {
        return 1;
    }

    new rows = cache_num_rows();
    if (rows == 0)
    {
        Util_SendInfo(playerid, "Belum ada data leaderboard.");
        return 1;
    }

    new title[48];
    new body[768];
    new line[96];
    new name[MAX_PLAYER_NAME];
    new val;

    switch (category)
    {
        case 0:
        {
            format(title, sizeof(title), "Top 10 Kills - Velnora DM");
            format(body, sizeof(body), "#\tPemain\tKills\n");
        }
        case 1:
        {
            format(title, sizeof(title), "Top 10 Elo Rating - Velnora DM");
            format(body, sizeof(body), "#\tPemain\tElo\n");
        }
        case 2:
        {
            format(title, sizeof(title), "Top 10 Level - Velnora DM");
            format(body, sizeof(body), "#\tPemain\tLevel\n");
        }
        default:
        {
            format(title, sizeof(title), "Top 10 Duel Wins - Velnora DM");
            format(body, sizeof(body), "#\tPemain\tDuel Wins\n");
        }
    }

    for (new i = 0; i < rows; i++)
    {
        cache_get_value_name(i, "username", name, sizeof(name));
        cache_get_value_name_int(i, "metric_val", val);
        format(line, sizeof(line), "%d\t%s\t%d\n", i + 1, name, val);
        strcat(body, line);
    }

    Util_ShowDialog(playerid, DIALOG_TOP_RESULT, DIALOG_STYLE_TABLIST_HEADERS, title, body, "Tutup", "");
    return 1;
}

hook OnPlayerSpawn(playerid)
{
    if (Player_IsLoggedIn(playerid))
    {
        Progression_ApplyCosmetic(playerid);
    }
    return 1;
}

hook OnPlayerDeath(playerid, killerid, reason)
{
    #pragma unused playerid, reason
    if (killerid != INVALID_PLAYER_ID && killerid != playerid && Player_IsLoggedIn(killerid))
    {
        if (Player_GetSessionState(killerid) == SESSION_STATE_ARENA && !Player_WasLastKillFarm(killerid))
        {
            new xpGain = XP_PER_KILL;
            if (g_PlayerData[playerid][pLastHitBy] == killerid && g_PlayerData[playerid][pLastHitBodypart] == BODYPART_HEAD)
            {
                xpGain += XP_PER_HEADSHOT;
            }
            Progression_GiveXP(killerid, xpGain);
        }
    }
    return 1;
}

hook OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    #pragma unused inputtext
    if (dialogid == DIALOG_SHOP_MENU)
    {
        if (!response || listitem < 0 || listitem >= MAX_SHOP_ITEMS)
        {
            return ~1;
        }

        new bit = (1 << listitem);
        new bool:owned = ((g_PlayerData[playerid][pUnlockedCosmetics] & bit) != 0);

        if (!owned)
        {
            new price = g_ShopItems[listitem][sPrice];
            if (g_PlayerData[playerid][pCash] < price)
            {
                new err[96];
                format(err, sizeof(err), "Cash tidak cukup. Butuh $%d untuk membeli %s.", price, g_ShopItems[listitem][sName]);
                Util_SendError(playerid, err);
                return ~1;
            }

            g_PlayerData[playerid][pCash] -= price;
            GivePlayerMoney(playerid, -price);
            g_PlayerData[playerid][pUnlockedCosmetics] |= bit;
            g_PlayerData[playerid][pEquippedCosmetic] = listitem + 1;
            Progression_ApplyCosmetic(playerid);
            Player_SaveData(playerid, false);

            new msg[96];
            format(msg, sizeof(msg), "Berhasil membeli dan memasang %s ($%d).", g_ShopItems[listitem][sName], price);
            Util_SendSuccess(playerid, msg);
        }
        else
        {
            if (g_PlayerData[playerid][pEquippedCosmetic] == (listitem + 1))
            {
                g_PlayerData[playerid][pEquippedCosmetic] = 0;
                Progression_ApplyCosmetic(playerid);
                Util_SendInfo(playerid, "Kosmetik dilepas.");
            }
            else
            {
                g_PlayerData[playerid][pEquippedCosmetic] = listitem + 1;
                Progression_ApplyCosmetic(playerid);

                new msg[96];
                format(msg, sizeof(msg), "Kosmetik %s dipasang.", g_ShopItems[listitem][sName]);
                Util_SendSuccess(playerid, msg);
            }
            Player_SaveData(playerid, false);
        }
        return ~1;
    }

    if (dialogid == DIALOG_TOP_MENU)
    {
        if (!response || listitem < 0 || listitem > 3 || !DB_IsConnected())
        {
            return ~1;
        }

        new col[24];
        switch (listitem)
        {
            case 0: format(col, sizeof(col), "kills");
            case 1: format(col, sizeof(col), "elo");
            case 2: format(col, sizeof(col), "level");
            default: format(col, sizeof(col), "duel_wins");
        }

        new query[160];
        mysql_format(
            DB_GetHandle(),
            query,
            sizeof(query),
            "SELECT `username`, `%s` AS `metric_val` FROM `players` ORDER BY `%s` DESC, `id` ASC LIMIT 10",
            col,
            col
        );
        mysql_tquery(DB_GetHandle(), query, "OnLeaderboardLoaded", "ii", playerid, listitem);
        return ~1;
    }

    return 1;
}

YCMD:shop(playerid, params[], help)
{
    #pragma unused params
    if (help)
    {
        Util_SendUsage(playerid, "/shop - Membuka toko kosmetik karakter.");
        return 1;
    }

    Progression_ShowShopMenu(playerid);
    return 1;
}

YCMD:top(playerid, params[], help)
{
    #pragma unused params
    if (help)
    {
        Util_SendUsage(playerid, "/top - Menampilkan papan peringkat Top 10 pemain.");
        return 1;
    }

    Progression_ShowTopMenu(playerid);
    return 1;
}
