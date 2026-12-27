include "version/_current.asm"
include "ram/wram.asm"

SECTION "CompletePokedex", ROM0

CompletePokedex:
    ld   a,$ff
    ld   bc,wPokedexSeenEnd - wPokedexOwned - 1
    ld   hl,wPokedexOwned
    call FillMemory
    ld   a,%01111111 ; the last byte holds only 7 Pokemon (No.145-151)
    ld   [hl],a
    ld   [wPokedexOwnedEnd - 1],a
    ret
