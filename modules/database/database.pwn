/*
 * Velnora Deathmatch - Database Module
 * Edit the MySQL credentials below, then recompile gamemodes/velnora.pwn.
 */

#if defined _VELNORA_MODULE_DATABASE
	#endinput
#endif
#define _VELNORA_MODULE_DATABASE

#include <YSI_Coding\y_hooks>

#define DB_HOST "127.0.0.1"
#define DB_USER "velnora_user"
#define DB_PASS "Ub85Q4G4QTozHZungyYZ"
#define DB_NAME "velnora_dm"

static MySQL:g_DatabaseHandle = MYSQL_INVALID_HANDLE;

stock MySQL:DB_GetHandle()
{
    return g_DatabaseHandle;
}

stock bool:DB_IsConnected()
{
    return (g_DatabaseHandle != MYSQL_INVALID_HANDLE && mysql_errno(g_DatabaseHandle) == 0);
}

hook OnGameModeInit()
{
    mysql_log(ERROR | WARNING);

    g_DatabaseHandle = mysql_connect(DB_HOST, DB_USER, DB_PASS, DB_NAME);

    if (g_DatabaseHandle == MYSQL_INVALID_HANDLE || mysql_errno(g_DatabaseHandle) != 0)
    {
        printf("[MySQL] Connection failed (errno: %d). Check modules/database/database.pwn and MySQL server.", mysql_errno(g_DatabaseHandle));
    }
    else
    {
        mysql_set_charset("utf8mb4", g_DatabaseHandle);
        printf("[MySQL] Connected to %s/%s as %s.", DB_HOST, DB_NAME, DB_USER);
    }
    return 1;
}

hook OnGameModeExit()
{
    if (g_DatabaseHandle != MYSQL_INVALID_HANDLE)
    {
        mysql_close(g_DatabaseHandle);
        g_DatabaseHandle = MYSQL_INVALID_HANDLE;
    }
    return 1;
}

public OnQueryError(errorid, const error[], const callback[], const query[], MySQL:handle)
{
    printf("[MySQL Error #%d] %s | Callback: %s", errorid, error, callback);
    printf("[MySQL Query] %s", query);
    return 1;
}
