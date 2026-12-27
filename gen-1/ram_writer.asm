include "version/_current.asm"
include "constants/charmap.asm"
include "ram/wram.asm"
include "ram/hram.asm"

SECTION "RAMWriter", ROM0

; hl = selected address
; up/down: 1 back/forward, left/right: $10 back/forward
; hold B + d-pad: move by $100 times as much
; hold A + d-pad: change the value instead (up/left: subtract, down/right: add)
; SELECT: run the code at the selected address, START: exit
load "", wramx[wRAMWriterStart]
include "common/print_hex.asm"

; Input handling, jumped to from RAMWriter.handleInput. bc = step
StepBackward:
    xor  a
    sub  c
    ld   c,a
    dec  b ; b was 0, so bc = -step
StepForward:
    ld   a,e ; buttons held, left by Joypad
    rrca
    jr   nc,.aButtonNotPressed
    ld   a,[hl]
    add  a,c
    ld   [hl],a
    jr   Display
.aButtonNotPressed:
    rrca
    jr   nc,.bButtonNotPressed
    ld   b,c ; step * $100
    ld   c,$00
.bButtonNotPressed:
    add  hl,bc

Display:
    push hl
    ld   de,-$0008 ; the first line is 8 above the selected address
    add  hl,de
    push hl
    pop  de
    ld   hl,wTileMap + $0B
    ld   bc,$000c ; from the end of a line to the start of the next
.loop:
    ld   a,'│'
    ld   [hl+],a
    ld   a,d
    call PrintHex
    ld   a,e
    ; call PrintHex, written as data to label its operand: the low byte of the
    ; address of PrintHex is $e9, so jumping there runs jp hl
    db   $cd
.jumpToHL:
    ASSERT LOW(PrintHex) == $e9
    dw   PrintHex
    ld   a,'　'
    ld   [hl+],a
    ld   a,[de]
    call PrintHex
    inc  de
    ld   [hl],'│'
    add  hl,bc
    ld   a,l
    cp   LOW(wTileMap + $0b + 20 * 18)
    jr   nz,.loop
    ld   a,'▶' ; on the 9th line, the selected address
    ld   [wTileMap + $ab],a
    pop  hl
    jr   RAMWriter.handleInput

RAMWriter:
    ASSERT @ == wRAMWriterEntry
    ld   hl,$d000
.handleInput:
    call Joypad
    ldh  a,[hJoyPressed]
    ld   bc,$0001
    rlca
    jr   c,StepForward ; down
    rlca
    jr   c,StepBackward ; up
    ld   c,$10
    rlca
    jr   c,StepBackward ; left
    rlca
    jr   c,StepForward ; right
    rlca
    ret  c ; START
    rlca
    call c,Display.jumpToHL ; SELECT
    jr   Display
    ASSERT @ == $d65d
