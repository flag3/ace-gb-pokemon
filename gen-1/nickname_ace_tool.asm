include "constants/charmap.asm"
include "constants/hardware.asm"
include "constants/pokemon_constants.asm"
include "macros/code.asm"
include "version/_current.asm"
include "ram/wram.asm"

SECTION "Screen", ROM0

DEF POKEMON_SPECIES EQU RATTATA
DEF POKEMON_LEVEL   EQU 2
DEF RET_OPCODE      EQU $c9

load "", wramx[wRAMWriterStart]
Screen:
    lb   bc,9,7 ; height, width
    ld   hl,wTileMap + 20 * 3 + 5
    call TextBoxBorder
    ld   de,Name
    ld   hl,wTileMap + 20 * 5 + 7
    call PlaceString
    ld   a,$05
    ld   [wTopMenuItemY],a
    ld   a,$06
    ld   [wTopMenuItemX],a
    ld   a,PAD_A | PAD_B ; also the last menu item, 3
    ld   [wMaxMenuItem],a
    ld   [wMenuWatchedKeys],a
    call HandleMenuInput
    bit  B_PAD_B,a
    ret  nz
    ld   a,[wCurrentMenuItem]
    and  a
    jp   z,Obtain
    dec  a
    jp   z,Clear
    dec  a
    jp   z,Exec
    ld   hl,HackableText
    jp   PrintText
Obtain:
    lb   bc,POKEMON_SPECIES,POKEMON_LEVEL
    jp   GivePokemon
Clear:
    ld   hl,ClearText
    call PrintText
    call YesNoChoice
    ld   a,[wCurrentMenuItem]
    and  a
    ret  nz
    xor  a
    ld   hl,wBoxCount
    ld   [hl+],a
    dec  a ; $ff, end of the list
    ld   [hl],a
    ld   a,RET_OPCODE
    ld   [wBoxMon1Nick],a
    ret
Exec:
    ld   hl,ExecText
    call PrintText
    call YesNoChoice
    ld   a,[wCurrentMenuItem]
    and  a
    jp   z,wBoxMon1Nick
    ret

load "text", wramx[$d3af]
Name:
    db   "にゅうしゅ<NEXT>しょきか<NEXT>じっこう<NEXT>ぜいじゃく@"
; Texts for PrintText start with the command $00
ClearText:
    db   $00, "ボックスを　しょきかしますか？<DONE>"
ExecText:
    db   $00, "ボックスを　じっこうしますか？<DONE>"
HackableText:
    db   $00, "ぜいじゃくだなー！<PROMPT>"
