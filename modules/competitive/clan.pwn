/*
 * Velnora Deathmatch - Clan System Module (Dialog & Command Support)
 */

#if defined _VELNORA_MODULE_CLAN
	#endinput
#endif
#define _VELNORA_MODULE_CLAN

#include <YSI_Coding\y_hooks>

static g_ClanInviteId[MAX_PLAYERS];
static g_ClanInviteTag[MAX_PLAYERS][10];
static g_ClanInviteName[MAX_PLAYERS][32];
static g_ClanInviteExpire[MAX_PLAYERS];
static g_PendingClanTag[MAX_PLAYERS][10];

static Clan_ResetPlayer(playerid)
{
    g_PlayerData[playerid][pClanName][0] = EOS;
    g_PlayerData[playerid][pClanTag][0] = EOS;
    g_ClanInviteId[playerid] = 0;
    g_ClanInviteTag[playerid][0] = EOS;
    g_ClanInviteName[playerid][0] = EOS;
    g_ClanInviteExpire[playerid] = 0;
    g_PendingClanTag[playerid][0] = EOS;
    return 1;
}

static bool:Clan_IsValidInput(const text[], bool:tagOnly)
{
    new len = strlen(text);
    for (new i = 0; i < len; i++)
    {
        new ch = text[i];
        if (ch == '{' || ch == '}' || ch < ' ' || ch > '~')
        {
            return false;
        }
        if (tagOnly)
        {
            new bool:isAlphaNum = ((ch >= 'a' && ch <= 'z') || (ch >= 'A' && ch <= 'Z') || (ch >= '0' && ch <= '9') || ch == '_' || ch == '-');
            if (!isAlphaNum)
            {
                return false;
            }
        }
    }
    return true;
}

forward OnClanMetadataLoaded(playerid, clanId);
public OnClanMetadataLoaded(playerid, clanId)
{
    if (!IsPlayerConnected(playerid) || g_PlayerData[playerid][pClanId] != clanId)
    {
        return 1;
    }

    if (cache_num_rows() > 0)
    {
        cache_get_value_name(0, "name", g_PlayerData[playerid][pClanName], 32);
        cache_get_value_name(0, "tag", g_PlayerData[playerid][pClanTag], 10);
    }
    else
    {
        g_PlayerData[playerid][pClanId] = 0;
        g_PlayerData[playerid][pClanRank] = CLAN_RANK_NONE;
        Clan_ResetPlayer(playerid);
    }
    return 1;
}

forward OnClanCreated(playerid, accountId, const tag[], const name[]);
public OnClanCreated(playerid, accountId, const tag[], const name[])
{
    if (!IsPlayerConnected(playerid) || !Player_IsLoggedIn(playerid) || g_PlayerData[playerid][pAccountId] != accountId)
    {
        return 1;
    }

    new insertId = cache_insert_id();
    if (insertId <= 0)
    {
        g_PlayerData[playerid][pCash] += CLAN_CREATE_COST;
        Player_SyncCash(playerid);
        Util_SendError(playerid, "Gagal membuat clan. Nama atau Tag mungkin sudah digunakan.");
        return 1;
    }

    g_PlayerData[playerid][pClanId] = insertId;
    g_PlayerData[playerid][pClanRank] = CLAN_RANK_LEADER;
    format(g_PlayerData[playerid][pClanTag], 10, "%s", tag);
    format(g_PlayerData[playerid][pClanName], 32, "%s", name);
    Player_SaveData(playerid, false);

    new msg[128];
    format(msg, sizeof(msg), "Clan [%s] %s berhasil dibuat! Gunakan /c untuk chat clan.", tag, name);
    Util_SendSuccess(playerid, msg);
    return 1;
}

static Clan_EnsureLoaded(playerid)
{
    if (g_PlayerData[playerid][pClanId] > 0 && g_PlayerData[playerid][pClanTag][0] == EOS && DB_IsConnected())
    {
        new query[160];
        mysql_format(
            DB_GetHandle(),
            query,
            sizeof(query),
            "SELECT `name`, `tag` FROM `clans` WHERE `id`=%d LIMIT 1",
            g_PlayerData[playerid][pClanId]
        );
        mysql_tquery(DB_GetHandle(), query, "OnClanMetadataLoaded", "ii", playerid, g_PlayerData[playerid][pClanId]);
    }
    return 1;
}

static Clan_StartCreate(playerid, const tag[], const cname[])
{
    if (g_PlayerData[playerid][pClanId] > 0)
    {
        Util_SendError(playerid, "Anda sudah tergabung dalam sebuah clan.");
        return 0;
    }

    if (strlen(tag) < 2 || strlen(tag) > 6 || strlen(cname) < 3 || strlen(cname) > 28)
    {
        Util_SendError(playerid, "Tag harus 2-6 karakter dan nama clan 3-28 karakter.");
        return 0;
    }

    if (!Clan_IsValidInput(tag, true) || !Clan_IsValidInput(cname, false))
    {
        Util_SendError(playerid, "Tag hanya boleh huruf/angka/_/- dan nama clan tidak boleh memakai simbol '{' atau '}'.");
        return 0;
    }

    if (g_PlayerData[playerid][pCash] < CLAN_CREATE_COST)
    {
        new err[96];
        format(err, sizeof(err), "Cash tidak cukup. Membuat clan membutuhkan $%d.", CLAN_CREATE_COST);
        Util_SendError(playerid, err);
        return 0;
    }

    if (!DB_IsConnected())
    {
        Util_SendError(playerid, "Database tidak terhubung.");
        return 0;
    }

    g_PlayerData[playerid][pCash] -= CLAN_CREATE_COST;
    Player_SyncCash(playerid);

    new query[256];
    mysql_format(
        DB_GetHandle(),
        query,
        sizeof(query),
        "INSERT INTO `clans` (`name`, `tag`, `owner_id`) VALUES ('%e', '%e', %d)",
        cname,
        tag,
        g_PlayerData[playerid][pAccountId]
    );
    mysql_tquery(DB_GetHandle(), query, "OnClanCreated", "iiss", playerid, g_PlayerData[playerid][pAccountId], tag, cname);
    return 1;
}

static Clan_SendInvite(playerid, targetid)
{
    if (g_PlayerData[playerid][pClanId] == 0 || g_PlayerData[playerid][pClanRank] < CLAN_RANK_OFFICER)
    {
        Util_SendError(playerid, "Hanya Officer/Leader clan yang dapat mengundang anggota.");
        return 0;
    }

    if (targetid == INVALID_PLAYER_ID || !Player_IsLoggedIn(targetid) || targetid == playerid)
    {
        Util_SendError(playerid, "Pemain tujuan tidak valid atau belum login.");
        return 0;
    }

    if (g_PlayerData[targetid][pClanId] != 0)
    {
        Util_SendError(playerid, "Pemain tersebut sudah memiliki clan.");
        return 0;
    }

    g_ClanInviteId[targetid] = g_PlayerData[playerid][pClanId];
    format(g_ClanInviteTag[targetid], 10, "%s", g_PlayerData[playerid][pClanTag]);
    format(g_ClanInviteName[targetid], 32, "%s", g_PlayerData[playerid][pClanName]);
    g_ClanInviteExpire[targetid] = gettime() + 60;

    new msg[128];
    format(msg, sizeof(msg), "Anda diundang bergabung ke Clan [%s] %s. Buka /clan lalu pilih Terima Undangan (60 detik).", g_PlayerData[playerid][pClanTag], g_PlayerData[playerid][pClanName]);
    Util_SendInfo(targetid, msg);
    Util_SendSuccess(playerid, "Undangan clan telah dikirim.");
    return 1;
}

static Clan_AcceptInvite(playerid)
{
    if (g_PlayerData[playerid][pClanId] != 0)
    {
        Util_SendError(playerid, "Anda sudah berada dalam clan.");
        return 0;
    }

    if (g_ClanInviteId[playerid] == 0 || gettime() > g_ClanInviteExpire[playerid])
    {
        g_ClanInviteId[playerid] = 0;
        Util_SendError(playerid, "Tidak ada undangan clan yang aktif.");
        return 0;
    }

    g_PlayerData[playerid][pClanId] = g_ClanInviteId[playerid];
    g_PlayerData[playerid][pClanRank] = CLAN_RANK_MEMBER;
    format(g_PlayerData[playerid][pClanTag], 10, "%s", g_ClanInviteTag[playerid]);
    format(g_PlayerData[playerid][pClanName], 32, "%s", g_ClanInviteName[playerid]);
    g_ClanInviteId[playerid] = 0;
    Player_SaveData(playerid, false);

    new msg[96];
    format(msg, sizeof(msg), "Selamat bergabung di Clan [%s] %s!", g_PlayerData[playerid][pClanTag], g_PlayerData[playerid][pClanName]);
    Util_SendSuccess(playerid, msg);
    return 1;
}

static Clan_KickMember(playerid, targetid)
{
    if (g_PlayerData[playerid][pClanId] == 0 || g_PlayerData[playerid][pClanRank] < CLAN_RANK_OFFICER)
    {
        Util_SendError(playerid, "Hanya Officer/Leader clan yang dapat mengeluarkan anggota.");
        return 0;
    }

    if (targetid == INVALID_PLAYER_ID || !Player_IsLoggedIn(targetid) || targetid == playerid)
    {
        Util_SendError(playerid, "Pemain tujuan tidak valid.");
        return 0;
    }

    if (g_PlayerData[targetid][pClanId] != g_PlayerData[playerid][pClanId] || g_PlayerData[targetid][pClanRank] >= g_PlayerData[playerid][pClanRank])
    {
        Util_SendError(playerid, "Tidak dapat mengeluarkan pemain tersebut.");
        return 0;
    }

    g_PlayerData[targetid][pClanId] = 0;
    g_PlayerData[targetid][pClanRank] = CLAN_RANK_NONE;
    Clan_ResetPlayer(targetid);
    Player_SaveData(targetid, false);
    Util_SendWarning(targetid, "Anda telah dikeluarkan dari clan.");
    Util_SendSuccess(playerid, "Anggota clan dikeluarkan.");
    return 1;
}

static Clan_Leave(playerid)
{
    if (g_PlayerData[playerid][pClanId] == 0)
    {
        Util_SendError(playerid, "Anda tidak tergabung dalam clan.");
        return 0;
    }
    if (g_PlayerData[playerid][pClanRank] == CLAN_RANK_LEADER)
    {
        Util_SendError(playerid, "Leader tidak bisa keluar langsung; pilih Bubarkan Clan.");
        return 0;
    }

    g_PlayerData[playerid][pClanId] = 0;
    g_PlayerData[playerid][pClanRank] = CLAN_RANK_NONE;
    Clan_ResetPlayer(playerid);
    Player_SaveData(playerid, false);
    Util_SendInfo(playerid, "Anda telah keluar dari clan.");
    return 1;
}

static Clan_Disband(playerid)
{
    if (g_PlayerData[playerid][pClanId] == 0 || g_PlayerData[playerid][pClanRank] != CLAN_RANK_LEADER)
    {
        Util_SendError(playerid, "Hanya Leader clan yang dapat membubarkan clan.");
        return 0;
    }

    new clanId = g_PlayerData[playerid][pClanId];
    foreach (new i : Player)
    {
        if (Player_IsLoggedIn(i) && g_PlayerData[i][pClanId] == clanId)
        {
            g_PlayerData[i][pClanId] = 0;
            g_PlayerData[i][pClanRank] = CLAN_RANK_NONE;
            Clan_ResetPlayer(i);
            Player_SaveData(i, false);
            Util_SendWarning(i, "Clan Anda telah dibubarkan oleh Leader.");
        }
    }

    if (DB_IsConnected())
    {
        new query[192];
        mysql_format(DB_GetHandle(), query, sizeof(query), "UPDATE `players` SET `clan_id`=0, `clan_rank`=0 WHERE `clan_id`=%d", clanId);
        mysql_tquery(DB_GetHandle(), query);

        mysql_format(DB_GetHandle(), query, sizeof(query), "DELETE FROM `clans` WHERE `id`=%d LIMIT 1", clanId);
        mysql_tquery(DB_GetHandle(), query);
    }
    return 1;
}

static Clan_ShowInfoDialog(playerid)
{
    if (g_PlayerData[playerid][pClanId] == 0)
    {
        Util_SendInfo(playerid, "Anda belum tergabung dalam clan.");
        return 0;
    }

    new rankName[16];
    new body[512];
    new memberLine[64];
    new mName[MAX_PLAYER_NAME];
    new mRank[16];
    new onlineCount = 0;

    Player_GetClanRankName(g_PlayerData[playerid][pClanRank], rankName, sizeof(rankName));
    format(
        body,
        sizeof(body),
        HEX_PRIMARY "Clan: " HEX_WHITE "[%s] %s\n" \
        HEX_PRIMARY "Rank Anda: " HEX_WARNING "%s\n\n" \
        HEX_PRIMARY "Anggota Online:\n" HEX_WHITE,
        g_PlayerData[playerid][pClanTag],
        g_PlayerData[playerid][pClanName],
        rankName
    );

    foreach (new i : Player)
    {
        if (Player_IsLoggedIn(i) && g_PlayerData[i][pClanId] == g_PlayerData[playerid][pClanId])
        {
            Util_GetName(i, mName, sizeof(mName));
            Player_GetClanRankName(g_PlayerData[i][pClanRank], mRank, sizeof(mRank));
            format(memberLine, sizeof(memberLine), "- %s (ID %d) [%s]\n", mName, i, mRank);
            if (strlen(body) + strlen(memberLine) < sizeof(body) - 1)
            {
                strcat(body, memberLine);
            }
            onlineCount++;
        }
    }

    if (onlineCount == 0)
    {
        strcat(body, "- Tidak ada anggota online.\n");
    }

    Util_ShowDialog(playerid, DIALOG_CLAN_INFO, DIALOG_STYLE_MSGBOX, "Informasi Clan - Velnora DM", body, "Kembali", "Tutup");
    return 1;
}

static Clan_ShowMainMenu(playerid)
{
    new body[320];
    if (g_PlayerData[playerid][pClanId] == 0)
    {
        if (g_ClanInviteId[playerid] > 0 && gettime() <= g_ClanInviteExpire[playerid])
        {
            format(
                body,
                sizeof(body),
                "1. Buat Clan Baru ($%d)\n2. " HEX_SUCCESS "Terima Undangan: [%s] %s",
                CLAN_CREATE_COST,
                g_ClanInviteTag[playerid],
                g_ClanInviteName[playerid]
            );
        }
        else
        {
            format(body, sizeof(body), "1. Buat Clan Baru ($%d)\n2. " HEX_INFO "Terima Undangan (Tidak ada undangan)", CLAN_CREATE_COST);
        }
        Util_ShowDialog(playerid, DIALOG_CLAN_MENU, DIALOG_STYLE_LIST, "Menu Clan - Velnora DM", body, "Pilih", "Tutup");
    }
    else
    {
        new title[64];
        format(title, sizeof(title), "Clan [%s] %s", g_PlayerData[playerid][pClanTag], g_PlayerData[playerid][pClanName]);
        format(
            body,
            sizeof(body),
            "1. Info Clan & Anggota Online\n2. Undang Pemain ke Clan\n3. Keluarkan Anggota\n4. %s",
            (g_PlayerData[playerid][pClanRank] == CLAN_RANK_LEADER) ? HEX_ERROR "Bubarkan Clan" : HEX_WARNING "Keluar dari Clan"
        );
        Util_ShowDialog(playerid, DIALOG_CLAN_MENU, DIALOG_STYLE_LIST, title, body, "Pilih", "Tutup");
    }
    return 1;
}

hook OnPlayerConnect(playerid)
{
    Clan_ResetPlayer(playerid);
    return 1;
}

hook OnPlayerDisconnect(playerid, reason)
{
    #pragma unused reason
    Clan_ResetPlayer(playerid);
    return 1;
}

hook OnPlayerSpawn(playerid)
{
    if (Player_IsLoggedIn(playerid))
    {
        Clan_EnsureLoaded(playerid);
    }
    return 1;
}

hook OnPlayerDeath(playerid, killerid, reason)
{
    #pragma unused playerid, reason
    if (killerid != INVALID_PLAYER_ID && killerid != playerid && Player_IsLoggedIn(killerid))
    {
        if (g_PlayerData[killerid][pClanId] > 0 && !Player_WasLastKillFarm(killerid) && DB_IsConnected())
        {
            new query[128];
            mysql_format(
                DB_GetHandle(),
                query,
                sizeof(query),
                "UPDATE `clans` SET `kills`=`kills`+1 WHERE `id`=%d LIMIT 1",
                g_PlayerData[killerid][pClanId]
            );
            mysql_tquery(DB_GetHandle(), query);
        }
    }
    return 1;
}

hook OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if (dialogid == DIALOG_CLAN_MENU)
    {
        if (!response) return ~1;

        if (g_PlayerData[playerid][pClanId] == 0)
        {
            if (listitem == 0)
            {
                new prompt[160];
                format(prompt, sizeof(prompt), "Masukkan Tag Clan (2-6 huruf/angka, contoh: VLN).\nBiaya pembuatan: $%d", CLAN_CREATE_COST);
                Util_ShowDialog(playerid, DIALOG_CLAN_CREATE_TAG, DIALOG_STYLE_INPUT, "Buat Clan (1/2) - Tag", prompt, "Lanjut", "Batal");
            }
            else if (listitem == 1)
            {
                Clan_AcceptInvite(playerid);
            }
        }
        else
        {
            switch (listitem)
            {
                case 0: Clan_ShowInfoDialog(playerid);
                case 1: Util_ShowDialog(playerid, DIALOG_CLAN_INVITE_INPUT, DIALOG_STYLE_INPUT, "Undang Anggota Clan", "Masukkan ID atau Nama pemain yang ingin diundang:", "Undang", "Batal");
                case 2: Util_ShowDialog(playerid, DIALOG_CLAN_KICK_INPUT, DIALOG_STYLE_INPUT, "Keluarkan Anggota Clan", "Masukkan ID atau Nama anggota yang ingin dikeluarkan:", "Keluarkan", "Batal");
                case 3:
                {
                    if (g_PlayerData[playerid][pClanRank] == CLAN_RANK_LEADER)
                    {
                        Util_ShowDialog(playerid, DIALOG_CLAN_DISBAND_CONFIRM, DIALOG_STYLE_MSGBOX, "Konfirmasi Pembubaran Clan", "Anda yakin ingin membubarkan clan ini secara permanen?", "Bubarkan", "Batal");
                    }
                    else
                    {
                        Clan_Leave(playerid);
                    }
                }
            }
        }
        return ~1;
    }

    if (dialogid == DIALOG_CLAN_CREATE_TAG)
    {
        if (!response)
        {
            Clan_ShowMainMenu(playerid);
            return ~1;
        }

        if (strlen(inputtext) < 2 || strlen(inputtext) > 6)
        {
            Util_SendError(playerid, "Tag clan harus 2-6 karakter.");
            Clan_ShowMainMenu(playerid);
            return ~1;
        }

        format(g_PendingClanTag[playerid], 10, "%s", inputtext);
        Util_ShowDialog(playerid, DIALOG_CLAN_CREATE_NAME, DIALOG_STYLE_INPUT, "Buat Clan (2/2) - Nama", "Masukkan Nama Clan lengkap (3-28 karakter):", "Buat Clan", "Batal");
        return ~1;
    }

    if (dialogid == DIALOG_CLAN_CREATE_NAME)
    {
        if (!response)
        {
            g_PendingClanTag[playerid][0] = EOS;
            Clan_ShowMainMenu(playerid);
            return ~1;
        }

        Clan_StartCreate(playerid, g_PendingClanTag[playerid], inputtext);
        g_PendingClanTag[playerid][0] = EOS;
        return ~1;
    }

    if (dialogid == DIALOG_CLAN_INVITE_INPUT)
    {
        if (!response)
        {
            Clan_ShowMainMenu(playerid);
            return ~1;
        }

        new targetid;
        if (sscanf(inputtext, "u", targetid))
        {
            Util_SendError(playerid, "Input ID/Nama pemain tidak valid.");
            return ~1;
        }
        Clan_SendInvite(playerid, targetid);
        return ~1;
    }

    if (dialogid == DIALOG_CLAN_KICK_INPUT)
    {
        if (!response)
        {
            Clan_ShowMainMenu(playerid);
            return ~1;
        }

        new targetid;
        if (sscanf(inputtext, "u", targetid))
        {
            Util_SendError(playerid, "Input ID/Nama anggota tidak valid.");
            return ~1;
        }
        Clan_KickMember(playerid, targetid);
        return ~1;
    }

    if (dialogid == DIALOG_CLAN_INFO)
    {
        if (response) Clan_ShowMainMenu(playerid);
        return ~1;
    }

    if (dialogid == DIALOG_CLAN_DISBAND_CONFIRM)
    {
        if (response) Clan_Disband(playerid);
        else Clan_ShowMainMenu(playerid);
        return ~1;
    }

    return 1;
}

YCMD:clan(playerid, params[], help)
{
    if (help)
    {
        Util_SendUsage(playerid, "/clan - Membuka menu dialog manajemen Clan.");
        return 1;
    }

    if (isnull(params))
    {
        Clan_ShowMainMenu(playerid);
        return 1;
    }

    new sub[16];
    new rest[64];
    if (sscanf(params, "s[16]S()[64]", sub, rest))
    {
        Clan_ShowMainMenu(playerid);
        return 1;
    }

    if (strcmp(sub, "create", true) == 0)
    {
        new tag[10], cname[32];
        if (sscanf(rest, "s[10]s[32]", tag, cname))
        {
            Util_SendUsage(playerid, "/clan create <tag 2-6> <nama> (atau ketik /clan untuk menu dialog)");
            return 1;
        }
        Clan_StartCreate(playerid, tag, cname);
        return 1;
    }
    if (strcmp(sub, "invite", true) == 0)
    {
        new targetid;
        if (sscanf(rest, "u", targetid)) { Util_SendUsage(playerid, "/clan invite <id/nama>"); return 1; }
        Clan_SendInvite(playerid, targetid);
        return 1;
    }
    if (strcmp(sub, "accept", true) == 0) { Clan_AcceptInvite(playerid); return 1; }
    if (strcmp(sub, "leave", true) == 0) { Clan_Leave(playerid); return 1; }
    if (strcmp(sub, "kick", true) == 0)
    {
        new targetid;
        if (sscanf(rest, "u", targetid)) { Util_SendUsage(playerid, "/clan kick <id/nama>"); return 1; }
        Clan_KickMember(playerid, targetid);
        return 1;
    }
    if (strcmp(sub, "disband", true) == 0) { Clan_Disband(playerid); return 1; }
    if (strcmp(sub, "info", true) == 0) { Clan_ShowInfoDialog(playerid); return 1; }

    Clan_ShowMainMenu(playerid);
    return 1;
}

YCMD:c(playerid, params[], help)
{
    if (help)
    {
        Util_SendUsage(playerid, "/c <pesan> - Mengirim pesan ke chat internal Clan.");
        return 1;
    }

    if (g_PlayerData[playerid][pClanId] == 0)
    {
        Util_SendError(playerid, "Anda tidak tergabung dalam clan.");
        return 1;
    }

    if (g_PlayerData[playerid][pMuteUntil] > gettime())
    {
        Util_SendError(playerid, "Anda sedang di-mute.");
        return 1;
    }

    if (isnull(params))
    {
        Util_SendUsage(playerid, "/c <pesan>");
        return 1;
    }

    new name[MAX_PLAYER_NAME];
    new msg[144];
    Util_GetName(playerid, name, sizeof(name));
    format(msg, sizeof(msg), HEX_SUCCESS "[Clan %s] " HEX_WHITE "%s: %s", g_PlayerData[playerid][pClanTag], name, params);

    foreach (new i : Player)
    {
        if (Player_IsLoggedIn(i) && g_PlayerData[i][pClanId] == g_PlayerData[playerid][pClanId])
        {
            SendClientMessage(i, COLOR_WHITE, msg);
        }
    }
    return 1;
}
