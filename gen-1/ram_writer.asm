include "version/_current.asm"
include "constants/charmap.asm"
include "ram/wram.asm"
include "ram/hram.asm"

SECTION "RAMWriter", ROM0

load "", wramx[$d5e9]
PrintHex:
    push af
    swap a
    call .digit
    pop  af
.digit:
    and  $0f
    add  a,'０'
    or   'A'
    ld   [hl+],a
    ret

; Input handling, jumped to from RAMWriter.handleInput. bc = step
StepBackward:
    xor  a
    sub  c
    ld   c,a
    dec  b
StepForward:
    ld   a,e
    rrca
    jr   nc,.aButtonNotPressed
    ld   a,[hl]
    add  a,c
    ld   [hl],a
    jr   Display
.aButtonNotPressed:
    rrca
    jr   nc,.bButtonNotPressed
    ld   b,c
    ld   c,$00
.bButtonNotPressed:
    add  hl,bc

Display:
    push hl
    ld   de,-$0008
    add  hl,de
    push hl
    pop  de
    ld   hl,wTileMap + $0B
    ld   bc,$000c
.loop:
    ld   a,'│'
    ld   [hl+],a
    ld   a,d
    call PrintHex
    ld   a,e
    db   $cd ; call PrintHex
.jumpToHL:
    ASSERT LOW(PrintHex) == $e9 ; jp hl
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
    ld   a,'▶'
    ld   [wTileMap + $ab],a
    pop  hl
    jr   RAMWriter.handleInput

RAMWriter:
    ASSERT @ == $d63c
    ld   hl,$d000
.handleInput:
    call Joypad
    ldh  a,[hJoyPressed]
    ld   bc,$0001
    rlca
    jr   c,StepForward
    rlca
    jr   c,StepBackward
    ld   c,$10
    rlca
    jr   c,StepBackward
    rlca
    jr   c,StepForward
    rlca
    ret  c
    rlca
    call c,Display.jumpToHL
    jr   Display
    ASSERT @ == $d65d
