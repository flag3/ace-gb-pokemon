include "version/_current.asm"
include "ram/wram.asm"

SECTION "SimpleEditor", ROM0

load "", wramx[wBoxMon1Nick]
    xor  a
    ld   h,$d5
    ld   l,$e3
    db   $50
Check:
    cpl
    rrca
    ld   de,$50e3
    db   $50
    jr   nc,.plus
    rrca
    jr   nc,.minus
    db   $50
    rrca
    jp   nc,$d62b
    rrca
    db   $50
    ret  nc
    rrca
    adc  a,$b3
    rrca
    db   $50
    daa
    cpl
    sra  a
    db   $50, $50
    sbc  a,e
    add  a,[hl]
    ld   [hl-],a
.plus:
    ld   a,[hl+]
    ld   a,[hl+]
    db   $50
.minus:
    dec  hl
    ld   b,h
    call PrintB
    db   $50
    ld   b,l
    call PrintB
    inc  e
    db   $50
    ld   b,[hl]
    call PrintB
    db   $50, $50
    call JoypadBank3
    xor  a
    add  a,d
    db   $50
    and  b
    jr   nc,Check
PrintB:
    ld   c,b
    db   $50, $50
    ld   b,$c3
    call .digit
    db   $50
.digit:
    inc  e
    swap c
    ld   a,$0f
    db   $50
    and  c
    add  a,$90
    and  a
    daa
    db   $50
    sub  a,$a0
    ld   [de],a
    ret
    db   $50
    ASSERT @ == $dec3
