include "constants/charmap.asm"
include "constants/hardware.asm"
include "constants/pokemon_constants.asm"
include "version/_current.asm"
include "ram/wram.asm"
include "ram/hram.asm"

SECTION "InGameTrade", ROM0

DEF CustomGiveMonSpecies EQU PIDGEY
DEF CustomReceiveMonSpecies EQU MEW

load "CustomInGameTrade", wramx[$d000]
CustomInGameTrade:
    ld   hl,wCompletedInGameTradeFlags
    ld   a,[hl]
    push af
    res  0,[hl] ; allow trade 0 again
    ld   hl,TradeData
    ld   a,[hl+]
    ld   [wInGameTradeGiveMonSpecies],a
    ld   a,[hl+]
    ld   [wInGameTradeReceiveMonSpecies],a
    ld   a,InGameTradeBank
    ldh  [hLoadedROMBank],a
    ld   [MBC1RomBank],a
    xor  a
    ld   [wWhichTrade],a
    call InGameTrade
    pop  af
    ld   [wCompletedInGameTradeFlags],a
    ret
TradeData:
    db   CustomGiveMonSpecies
    db   CustomReceiveMonSpecies
    db   "ミュウ@"
