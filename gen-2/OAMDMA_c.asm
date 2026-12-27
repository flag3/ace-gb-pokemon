include "constants/item_constants.asm"
include "version/crystal.asm"

; Where each routine is placed
DEF OAMDMACodeAddr               EQU $d6e9
DEF RoutineAddr                  EQU $d6f4
DEF SetUpAddr                    EQU $dace
DEF WalkingWallsAddr             EQU $db1f
DEF CatchTrainerPokemonAddr      EQU $da86
DEF WildShinyAddr                EQU $da01
DEF EncounterSpecificPokemonAddr EQU $da10
DEF RAMWriterInBattleAddr        EQU $da9e
DEF CleanUpAddr                  EQU $d2b1

DEF RAM_WRITER_ITEM EQU TM17
DEF wMenuHeaderUnused EQU $cf7f

include "OAMDMA.inc"
