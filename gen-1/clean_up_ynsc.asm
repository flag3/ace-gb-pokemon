include "macros/farcall.asm"
include "version/_current.asm"
include "ram/wram.asm"

SECTION "CleanupYNSC", ROM0

load "ChangeName", wramx[$d000]
ChangeName:
    farcall ChoosePlayerName ; or ChooseRivalName
    call ReloadMapData
    jp   RestoreScreenTilesAndReloadTilePatterns
