/*
 * Velnora Deathmatch - Shared Utilities & Helpers
 */

#if defined _VELNORA_UTILITIES_HELPERS
	#endinput
#endif
#define _VELNORA_UTILITIES_HELPERS

stock Util_SendInfo(playerid, const message[])
{
    new buffer[144];
    format(buffer, sizeof(buffer), HEX_PRIMARY "[Velnora] " HEX_WHITE "%s", message);
    return SendClientMessage(playerid, COLOR_WHITE, buffer);
}

stock Util_SendSuccess(playerid, const message[])
{
    new buffer[144];
    format(buffer, sizeof(buffer), HEX_SUCCESS "[Sukses] " HEX_WHITE "%s", message);
    return SendClientMessage(playerid, COLOR_WHITE, buffer);
}

stock Util_SendError(playerid, const message[])
{
    new buffer[144];
    format(buffer, sizeof(buffer), HEX_ERROR "[Error] " HEX_WHITE "%s", message);
    return SendClientMessage(playerid, COLOR_WHITE, buffer);
}

stock Util_SendWarning(playerid, const message[])
{
    new buffer[144];
    format(buffer, sizeof(buffer), HEX_WARNING "[Peringatan] " HEX_WHITE "%s", message);
    return SendClientMessage(playerid, COLOR_WHITE, buffer);
}

stock Util_SendUsage(playerid, const usage[])
{
    new buffer[144];
    format(buffer, sizeof(buffer), HEX_INFO "[Pemakaian] " HEX_WHITE "%s", usage);
    return SendClientMessage(playerid, COLOR_WHITE, buffer);
}

stock Util_GetName(playerid, dest[], len = sizeof(dest))
{
    if (!IsPlayerConnected(playerid))
    {
        dest[0] = EOS;
        return 0;
    }
    return GetPlayerName(playerid, dest, len);
}

stock Util_GenerateSalt(dest[], len = sizeof(dest))
{
    static const charset[] = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
    new maxLen = (len > 1) ? (len - 1) : 0;
    new charsetLen = sizeof(charset) - 1;

    for (new i = 0; i < maxLen; i++)
    {
        dest[i] = charset[random(charsetLen)];
    }
    dest[maxLen] = EOS;
    return maxLen;
}

stock Util_HashPassword(const password[], const salt[], dest[], len = sizeof(dest))
{
    // SA-MP 0.3.7 SHA256_PassHash declares non-const input arrays, so copy locally first.
    new passBuf[MAX_PASSWORD_LEN + 1];
    new saltBuf[33];

    format(passBuf, sizeof(passBuf), "%s", password);
    format(saltBuf, sizeof(saltBuf), "%s", salt);

    return SHA256_PassHash(passBuf, saltBuf, dest, len);
}

stock bool:Util_IsValidPassword(const password[])
{
    new len = strlen(password);
    if (len < MIN_PASSWORD_LEN || len > MAX_PASSWORD_LEN)
    {
        return false;
    }

    for (new i = 0; i < len; i++)
    {
        if (password[i] > ' ')
        {
            return true;
        }
    }
    return false;
}

stock Util_FormatDuration(seconds, dest[], len = sizeof(dest))
{
    new hours = seconds / 3600;
    new minutes = (seconds % 3600) / 60;
    new secs = seconds % 60;

    if (hours > 0)
    {
        format(dest, len, "%dj %dm %dd", hours, minutes, secs);
    }
    else if (minutes > 0)
    {
        format(dest, len, "%dm %dd", minutes, secs);
    }
    else
    {
        format(dest, len, "%dd", secs);
    }
    return 1;
}

stock Util_ShowDialog(playerid, dialogid, style, const caption[], const info[], const button1[], const button2[])
{
    new capBuf[64];
    new infoBuf[1024];
    new btn1Buf[32];
    new btn2Buf[32];

    format(capBuf, sizeof(capBuf), "%s", caption);
    format(infoBuf, sizeof(infoBuf), "%s", info);
    format(btn1Buf, sizeof(btn1Buf), "%s", button1);
    format(btn2Buf, sizeof(btn2Buf), "%s", button2);

    return ShowPlayerDialog(playerid, dialogid, style, capBuf, infoBuf, btn1Buf, btn2Buf);
}
