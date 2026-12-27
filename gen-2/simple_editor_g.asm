include "version/gold.asm"
include "macros/farcall.asm"

SECTION "SimpleEditor", ROM0

DEF wFirstAddress  EQU wRAMWriter ; selected when the editor starts
DEF wSelectProgram EQU wRAMWriter ; run with SELECT

include "simple_editor.inc"
