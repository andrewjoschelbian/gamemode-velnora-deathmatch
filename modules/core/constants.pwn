/*
 * Velnora Deathmatch - Global Constants & Enumerations
 */

#if defined _VELNORA_CORE_CONSTANTS
	#endinput
#endif
#define _VELNORA_CORE_CONSTANTS

#define VELNORA_NAME                "Velnora Deathmatch"
#define VELNORA_VERSION             "0.1.0-dev"
#define VELNORA_GAMEMODE_TEXT       "Velnora DM v0.1"

// RGBA Chat Colors
#define COLOR_PRIMARY               0x38BDF8FF
#define COLOR_SUCCESS               0x22C55EFF
#define COLOR_ERROR                 0xEF4444FF
#define COLOR_WARNING               0xF59E0BFF
#define COLOR_INFO                  0x94A3B8FF
#define COLOR_WHITE                 0xFFFFFFFF
#define COLOR_HITMARKER             0xF87171FF

// Embedded Hex Colors for Chat & Dialogs
#define HEX_PRIMARY                 "{38BDF8}"
#define HEX_SUCCESS                 "{22C55E}"
#define HEX_ERROR                   "{EF4444}"
#define HEX_WARNING                 "{F59E0B}"
#define HEX_INFO                    "{94A3B8}"
#define HEX_WHITE                   "{FFFFFF}"

// Authentication & Persistence Settings
#define MIN_PASSWORD_LEN            6
#define MAX_PASSWORD_LEN            64
#define SALT_LENGTH                 16
#define MAX_LOGIN_ATTEMPTS          3
#define AUTH_TIMEOUT_SECONDS        60
#define AUTO_SAVE_INTERVAL_MS       300000

// Default Lobby Spawn (Pershing Square, Los Santos)
#define DEFAULT_SKIN_ID             299
#define DEFAULT_SPAWN_X             1481.0457
#define DEFAULT_SPAWN_Y             -1771.1588
#define DEFAULT_SPAWN_Z             18.7958
#define DEFAULT_SPAWN_A             3.5000

// Combat & Feedback Constants
#define HITMARKER_SOUND_ID          17802
#define HITMARKER_DISPLAY_MS        850
#define BODYPART_HEAD               9
#define KILL_SCORE_REWARD           1
#define HEADSHOT_BONUS_SCORE        1

// Phase 2: Lobby, Arena & Loadout Settings
#define LOBBY_WORLD_ID              0
#define LOBBY_TEAM_ID               250
#define ARENA_BASE_WORLD_ID         10
#define MAX_ARENAS                  4
#define MAX_ARENA_SPAWNS            4
#define MAX_LOADOUTS                4
#define SPAWN_PROTECTION_MS         2500
#define KILL_REWARD_HP              25.0
#define KILL_REWARD_ARMOUR          15.0
#define KILL_REWARD_CASH            250
#define HEADSHOT_REWARD_CASH        150

// Phase 3: Competitive Duel & Progression Settings
#define BASE_ELO                    1000
#define ELO_K_FACTOR                32
#define XP_PER_KILL                 25
#define XP_PER_HEADSHOT             15
#define XP_PER_DUEL_WIN             75
#define XP_PER_LEVEL_STEP           100
#define LEVEL_UP_CASH_BONUS         500
#define DUEL_BASE_WORLD_ID          100
#define DUEL_REQUEST_EXPIRE_SEC     30
#define DUEL_ROUND_PREP_MS          2000
#define DUEL_WIN_CASH_BONUS         500
#define MAX_DUEL_MODES              3
#define MAX_SHOP_ITEMS              8
#define COSMETIC_SLOT_HEAD          0
#define COSMETIC_SLOT_FACE          1
#define COSMETIC_SLOT_EYES          2
#define COSMETIC_SLOT_BACK          3
#define MAX_COSMETIC_SLOTS          4
#define COSMETIC_PACK_FLAG          4096

// Phase 4: Admin, Moderation & Anti-Cheat Settings
#define ADMIN_NONE                  0
#define ADMIN_MODERATOR             1
#define ADMIN_SENIOR                2
#define ADMIN_LEAD                  3
#define MAX_WARNS_BEFORE_KICK       3
#define MAX_PING_LIMIT              450
#define MAX_PING_STRIKES            3
#define ANTI_FARM_COOLDOWN_SEC      15
#define ANTI_FARM_IGNORE_LOCALHOST  1
#define MAX_WEAPON_SLOTS            13
#define MAX_WEAPON_ID               47

// Phase 5: TDM, Clans & Polish Settings
#define TDM_WORLD_ID                200
#define TDM_TEAM_RED                1
#define TDM_TEAM_BLUE               2
#define TDM_SCORE_LIMIT             25
#define TDM_MATCH_DURATION_SEC      300
#define TDM_WIN_CASH_BONUS          400
#define TDM_WIN_XP_BONUS            50
#define CLAN_CREATE_COST            1500
#define CLAN_RANK_NONE              0
#define CLAN_RANK_MEMBER            1
#define CLAN_RANK_OFFICER           2
#define CLAN_RANK_LEADER            3

enum E_LOADOUT_ID
{
    LOADOUT_CLASSIC = 0,
    LOADOUT_RUSHER,
    LOADOUT_SNIPER,
    LOADOUT_DEAGLE
};

// Session State Machine
enum E_PLAYER_SESSION_STATE
{
    SESSION_STATE_NONE = 0,
    SESSION_STATE_AUTH,
    SESSION_STATE_LOBBY,
    SESSION_STATE_ARENA,
    SESSION_STATE_DUEL,
    SESSION_STATE_TDM,
    SESSION_STATE_SPECTATE
};

// Centralized Dialog IDs
enum
{
    DIALOG_NONE = 0,
    DIALOG_REGISTER,
    DIALOG_LOGIN,
    DIALOG_STATS,
    DIALOG_ARENA_MENU,
    DIALOG_LOADOUT_MENU,
    DIALOG_SHOP_MENU,
    DIALOG_TOP_MENU,
    DIALOG_TOP_RESULT,
    DIALOG_HELP_MENU,
    DIALOG_HELP_DETAIL,
    DIALOG_CLAN_MENU,
    DIALOG_CLAN_CREATE_TAG,
    DIALOG_CLAN_CREATE_NAME,
    DIALOG_CLAN_INVITE_INPUT,
    DIALOG_CLAN_KICK_INPUT,
    DIALOG_CLAN_INFO,
    DIALOG_CLAN_DISBAND_CONFIRM
};
