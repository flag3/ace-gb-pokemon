include "version/_current.asm"
include "ram/wram.asm"

SECTION "SimpleEditor", ROM0

; Box nicknames 1-16. The first 15 use all 5 characters, so the 6th byte is
; always the terminator $50, executed as ld d,b or used as an operand.
; or d, or l, sbc a,$50 and adc a,$50 only fill up the 5 characters.
load "", wramx[wBoxMon1Nick]
    ld   h,$d5
    or   d
    ld   l,$e3
    db   $50
    xor  a
Check:
    cpl
    rrca
    ld   de,$50e3
    jr   nc,.plus
    rrca
    jr   nc,.minus
    db   $50
    rrca
    jp   nc,$d63c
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
    sbc  a,e
    db   $50
    add  a,[hl]
    ld   [hl-],a
    or   l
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
    sbc  a,$50
    ld   b,[hl]
    inc  e
    call PrintB
    db   $50
    call JoypadBank3
    xor  a
    add  a,d
    db   $50
    and  b
    jr   nc,Check
PrintB:
    ld   c,b
    adc  a,$50
    ld   b,$c3
    call .digit
.digit:
    db   $50
    swap c
    inc  e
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
