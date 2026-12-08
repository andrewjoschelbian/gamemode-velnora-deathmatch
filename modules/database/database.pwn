/*
 * Velnora Deathmatch - Database Module
 * Loads MySQL credentials from scriptfiles/mysql.ini (outside source control).
 */

#if defined _VELNORA_MODULE_DATABASE
	#endinput
#endif
#define _VELNORA_MODULE_DATABASE

#include <YSI_Coding\y_hooks>

#define DB_CONFIG_FILE      "mysql.ini"
#define DB_DEFAULT_HOST     "127.0.0.1"
#define DB_DEFAULT_USER     "root"
#define DB_DEFAULT_PASS     ""
#define DB_DEFAULT_NAME     "velnora_dm"
#define DB_DEFAULT_PORT     3306

static MySQL:g_DatabaseHandle = MYSQL_INVALID_HANDLE;

stock MySQL:DB_GetHandle()
{
    return g_DatabaseHandle;
}

stock bool:DB_IsConnected()
{
    return (g_DatabaseHandle != MYSQL_INVALID_HANDLE && mysql_errno(g_DatabaseHandle) == 0);
}

static DB_TrimWhitespace(str[])
{
    new len = strlen(str);
    while (len > 0 && (str[len - 1] == '\n' || str[len - 1] == '\r' || str[len - 1] == ' ' || str[len - 1] == '\t'))
    {
        str[--len] = EOS;
    }

    new start = 0;
    while (str[start] == ' ' || str[start] == '\t')
    {
        start++;
    }

    if (start > 0)
    {
        new i = 0;
        while (str[start + i] != EOS)
        {
            str[i] = str[start + i];
            i++;
        }
        str[i] = EOS;
    }
    return 1;
}

static DB_WriteDefaultConfig()
{
    new File:fh = fopen(DB_CONFIG_FILE, io_write);
    if (!fh)
    {
        return 0;
    }

    fwrite(fh, "# Velnora Deathmatch - MySQL Configuration\r\n");
    fwrite(fh, "# Edit credentials below, then restart samp-server.exe (no recompile needed).\r\n");
    fwrite(fh, "hostname = 127.0.0.1\r\n");
    fwrite(fh, "username = root\r\n");
    fwrite(fh, "password = \r\n");
    fwrite(fh, "database = velnora_dm\r\n");
    fwrite(fh, "port = 3306\r\n");
    fclose(fh);
    return 1;
}

static DB_LoadConfig(host[], hostLen, user[], userLen, pass[], passLen, dbname[], dbnameLen, &port)
{
    format(host, hostLen, "%s", DB_DEFAULT_HOST);
    format(user, userLen, "%s", DB_DEFAULT_USER);
    format(pass, passLen, "%s", DB_DEFAULT_PASS);
    format(dbname, dbnameLen, "%s", DB_DEFAULT_NAME);
    port = DB_DEFAULT_PORT;

    if (!fexist(DB_CONFIG_FILE))
    {
        if (DB_WriteDefaultConfig())
        {
            printf("[MySQL] Created scriptfiles/%s with default local settings.", DB_CONFIG_FILE);
        }
        return 0;
    }

    new File:fh = fopen(DB_CONFIG_FILE, io_read);
    if (!fh)
    {
        printf("[MySQL] Warning: Unable to open scriptfiles/%s. Using default credentials.", DB_CONFIG_FILE);
        return 0;
    }

    new line[192];
    new key[32];
    new val[128];

    while (fread(fh, line) > 0)
    {
        DB_TrimWhitespace(line);
        if (line[0] == EOS || line[0] == '#' || line[0] == ';' || line[0] == '[')
        {
            continue;
        }

        new eqPos = strfind(line, "=", false);
        if (eqPos <= 0)
        {
            continue;
        }

        strmid(key, line, 0, eqPos, sizeof(key));
        strmid(val, line, eqPos + 1, strlen(line), sizeof(val));
        DB_TrimWhitespace(key);
        DB_TrimWhitespace(val);

        if (strcmp(key, "hostname", true) == 0 || strcmp(key, "host", true) == 0)
        {
            format(host, hostLen, "%s", val);
        }
        else if (strcmp(key, "username", true) == 0 || strcmp(key, "user", true) == 0)
        {
            format(user, userLen, "%s", val);
        }
        else if (strcmp(key, "password", true) == 0 || strcmp(key, "pass", true) == 0)
        {
            format(pass, passLen, "%s", val);
        }
        else if (strcmp(key, "database", true) == 0 || strcmp(key, "dbname", true) == 0)
        {
            format(dbname, dbnameLen, "%s", val);
        }
        else if (strcmp(key, "port", true) == 0)
        {
            new parsedPort = strval(val);
            if (parsedPort > 0 && parsedPort <= 65535)
            {
                port = parsedPort;
            }
        }
    }

    fclose(fh);
    return 1;
}

hook OnGameModeInit()
{
    mysql_log(ERROR | WARNING);

    new host[64];
    new user[48];
    new pass[64];
    new dbname[48];
    new port;

    DB_LoadConfig(host, sizeof(host), user, sizeof(user), pass, sizeof(pass), dbname, sizeof(dbname), port);

    new MySQLOpt:opt = mysql_init_options();
    mysql_set_option(opt, AUTO_RECONNECT, true);
    mysql_set_option(opt, SERVER_PORT, port);

    g_DatabaseHandle = mysql_connect(host, user, pass, dbname, opt);

    if (g_DatabaseHandle == MYSQL_INVALID_HANDLE || mysql_errno(g_DatabaseHandle) != 0)
    {
        printf("[MySQL] Connection failed (errno: %d). Check scriptfiles/%s and MySQL server.", mysql_errno(g_DatabaseHandle), DB_CONFIG_FILE);
    }
    else
    {
        mysql_set_charset("utf8mb4", g_DatabaseHandle);
        printf("[MySQL] Connected to %s:%d/%s as %s.", host, port, dbname, user);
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
