include "constants/item_constants.asm"
include "constants/misc_constants.asm"
include "macros/farcall.asm"
include "version/_current.asm"
include "ram/wram.asm"

SECTION "CleanupY", ROM0

load "ChangeName", wramx[$d000]
ChangeName:
    farcall ChoosePlayerName ; or ChooseRivalName
    call ReloadMapData
    jp   RestoreScreenTilesAndReloadTilePatterns
    db   $00, $00

load "Remaining", wramx[$d010]
Remaining:
    ; clear the party, the Pokedex, the bag and the money.
    ; the first species and the middle byte of the money are skipped
    xor  a
    ld   hl,wPartyCount
    ld   [hl+],a
    inc  hl
    ld   bc,wPlayerMoney + 1 - (wPartySpecies + 1)
    call FillMemory
    inc  hl
    ld   [hl],a
    ld   [wListScrollOffset],a
    ld   hl,HS_CELADON_MANSION_EEVEE_GIFT
    res  BIT_EEVEE_GIFT_HIDDEN,[hl]
    ld   b,FALCON_BADGE
    jp   GiveItem
