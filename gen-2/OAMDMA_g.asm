include "constants/item_constants.asm"
include "version/gold.asm"

; Where each routine is placed
DEF OAMDMACodeAddr               EQU $d41b
DEF RoutineAddr                  EQU $d422
DEF SetUpAddr                    EQU $d813
DEF WalkingWallsAddr             EQU $d864
DEF CatchTrainerPokemonAddr      EQU $d7cb
DEF WildShinyAddr                EQU $d67a
DEF EncounterSpecificPokemonAddr EQU $d689
DEF RAMWriterInBattleAddr        EQU $d7e3
DEF CleanUpAddr                  EQU $dcc6

DEF RAM_WRITER_ITEM EQU TM33
DEF wMenuHeaderUnused EQU $cef6

include "OAMDMA.inc"
