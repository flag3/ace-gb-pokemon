include "version/crystal.asm"
include "constants/charmap.asm"
include "constants/hardware_constants.asm"
include "macros/farcall.asm"
include "macros/wram.asm"

WRAM SetUp, $da47
    ld   a,sBox10Bank
    ld   bc,$00af
    ld   de,wOverworldMapBlocks
    ld   hl,sBox10
    push de
    jp   CopyBoxmonToTempEnd

WRAM RAMWriter, $c800
load "", wram0[$c800]
include "ram_writer.inc"
