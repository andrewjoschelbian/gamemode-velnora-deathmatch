/*
 * Velnora Deathmatch - Modular Monolithic Entrypoint
 * Platform: SA-MP 0.3.7 (Windows) | Compiler: Pawn 3.10.10 (Pawno)
 */

#include <a_samp>
#include <a_mysql>
#include <streamer>
#include <sscanf2>
#include <crashdetect>
#include <samp_bcrypt>

#define YSI_NO_HEAP_MALLOC
#define YSI_NO_VERSION_CHECK
#define YSI_NO_OPTIMISATION_MESSAGE
#define YSI_NO_CACHE_MESSAGE
#include <YSI_Coding\y_hooks>
#include <YSI_Coding\y_timers>
#include <YSI_Data\y_iterate>
#include <YSI_Visual\y_commands>

// Phase 1 - Phase 5 Modules (dependency order)
#include "../modules/core/constants.pwn"
#include "../modules/utilities/helpers.pwn"
#include "../modules/database/database.pwn"
#include "../modules/player/player.pwn"
#include "../modules/account/account.pwn"
#include "../modules/core/core.pwn"
#include "../modules/lobby/lobby.pwn"
#include "../modules/gameplay/arenas.pwn"
#include "../modules/gameplay/combat.pwn"
#include "../modules/progression/progression.pwn"
#include "../modules/competitive/clan.pwn"
#include "../modules/competitive/duel.pwn"
#include "../modules/competitive/tdm.pwn"
#include "../modules/admin/admin.pwn"

main()
{
    print("=================================");
    printf(" %s (%s)", VELNORA_NAME, VELNORA_VERSION);
    print("=================================");
}
