include "constants/misc_constants.asm"
include "version/_current.asm"
include "ram/wram.asm"

SECTION "TradeEvolution", ROM0

; Evolve a Pokemon as if it had just been traded
TradeEvolution:
    xor  a
    add  a,LINK_STATE_TRADING ; clears the zero flag
.setLinkState:
    ld   [wLinkState],a
    ret  z ; second pass, wLinkState is back to 0
    call ItemUseEvoStone
    call PlayDefaultMusic
    call ReloadMapData
    call RestoreScreenTilesAndReloadTilePatterns
    xor  a
    jr   .setLinkState
