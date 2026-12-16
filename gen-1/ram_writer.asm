include "version/_current.asm"
include "constants/charmap.asm"
include "ram/wram.asm"
include "ram/hram.asm"

SECTION "RAMWriter", ROM0

load "", wramx[$d5e9]
HandleInput:
    call Joypad
    ldh  a,[hJoyPressed]
    cp   $10
    jr   c,.notDirection
    rlca
    rlca
    dec  a
    xor  $50
    dec  a
    rra
    sbc  a,$27
    bit  0,e
    jr   nz,.aButtonPressed
    bit  1,e
    jr   nz,.bButtonPressed
    ld   c,a
    sbc  a,a
    ld   b,a
    add  hl,bc
    ret
.aButtonPressed:
    add  a,[hl]
    ld   [hl],a
    ret
.bButtonPressed:
    add  a,h
    ld   h,a
    ret
.notDirection:
    cp   $08
    jr   nc,.startButtonPressed
    cp   $04
    ret  c
    jp   hl
.startButtonPressed:
    pop  hl
    ret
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
RAMWriter:
    ASSERT @ == $d627
    ld   hl,$d000
Display:
    call HandleInput
    push hl
    ld   de,-$0008
    add  hl,de
    push hl
    pop  de
    ld   hl,wTileMap + $0B
    ld   bc,$000c
.loop:
    ld   [hl],'│'
    inc  hl
    ld   a,d
    call PrintHex
    ld   a,e
    call PrintHex
    ld   [hl],'　'
    inc  hl
    ld   a,[de]
    call PrintHex
    inc  de
    ld   [hl],'│'
    add  hl,bc
    ld   a,h
    cp   $c5
    jr   nz,.loop
    ld   a,'▶'
    ld   [wTileMap + $ab],a
    pop  hl
    jr   Display
    ASSERT @ == $d65d
