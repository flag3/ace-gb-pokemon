include "constants/charmap.asm"
include "constants/hardware.asm"
include "constants/pokemon_constants.asm"
include "macros/code.asm"
include "version/_current.asm"
include "ram/wram.asm"

SECTION "NicknameACETool", ROM0

DEF POKEMON_SPECIES EQU RATTATA
DEF POKEMON_LEVEL   EQU 2
DEF RET_OPCODE      EQU $c9

load "", wramx[wRAMWriterStart]
ShowMenu:
    lb   bc,9,7 ; height, width
    ld   hl,wTileMap + 20 * 3 + 5
    call TextBoxBorder
    ld   de,MenuText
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
    jp   z,GetPokemon
    dec  a
    jp   z,ClearBox
    dec  a
    jp   z,RunBox
    ld   hl,HackableText
    jp   PrintText
GetPokemon:
    lb   bc,POKEMON_SPECIES,POKEMON_LEVEL
    jp   GivePokemon
ClearBox:
    ld   hl,ClearBoxText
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
RunBox:
    ld   hl,RunBoxText
    call PrintText
    call YesNoChoice
    ld   a,[wCurrentMenuItem]
    and  a
    jp   z,wBoxMon1Nick
    ret

load "text", wramx[$d3af]
MenuText:
    db   "にゅうしゅ<NEXT>しょきか<NEXT>じっこう<NEXT>ぜいじゃく@"
; Texts for PrintText start with the command $00
ClearBoxText:
    db   $00, "ボックスを　しょきかしますか？<DONE>"
RunBoxText:
    db   $00, "ボックスを　じっこうしますか？<DONE>"
HackableText:
    db   $00, "ぜいじゃくだなー！<PROMPT>"
