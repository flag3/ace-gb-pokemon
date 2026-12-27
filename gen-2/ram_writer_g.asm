include "version/gold.asm"
include "constants/charmap.asm"
include "macros/farcall.asm"

SECTION "RAMWriter", ROM0

load "", wramx[$d6e6]
include "ram_writer.inc"
