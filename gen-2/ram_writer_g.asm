include "version/gold.asm"
include "constants/charmap.asm"
include "macros/farcall.asm"

SECTION "RAMWriter", ROM0

load "", wramx[wRAMWriter]
include "ram_writer.inc"
