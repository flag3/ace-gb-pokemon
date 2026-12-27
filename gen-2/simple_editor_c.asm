include "version/crystal.asm"
include "macros/farcall.asm"

SECTION "SimpleEditor", ROM0

DEF wFirstAddress  EQU wRAMWriterInput ; selected when the editor starts
DEF wSelectProgram EQU wRAMWriterInstaller ; run with SELECT

include "simple_editor.inc"
