include "version/_current.asm"
include "ram/wram.asm"

SECTION "SimpleEditor", ROM0

; Box nicknames 1-16. The first 15 use all 5 characters, so the 6th byte is
; always the terminator $50, executed as ld d,b or used as an operand.
; or d, or l, sbc a,$50 and adc a,$50 only fill up the 5 characters.
;
; hl = selected address. d-pad: change the value, A: next address,
; B: previous address, SELECT: run the RAM writer, START: exit
load "", wramx[wBoxMon1Nick]
    ld   h,HIGH(wRAMWriterStart - 6)
    or   d
    ld   l,LOW(wRAMWriterStart - 6)
    db   $50
    xor  a
; a = pressed buttons, inverted so that a pressed button clears the carry
Check:
    cpl
    rrca
    ld   de,$50e3
    jr   nc,.nextAddress ; A
    rrca
    jr   nc,.previousAddress ; B
    db   $50
    rrca
    jp   nc,wRAMWriterEntry ; SELECT
    rrca
    db   $50
    ret  nc ; START
    ; turn the d-pad bits into the amount to add:
    ; right = +$10, left = -$10, up = -$01, down = +$01, none = 0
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
    ld   [hl-],a ; hl - 1 + 2 - 1 = same address
    or   l
.nextAddress: ; hl + 2 - 1
    ld   a,[hl+]
    ld   a,[hl+]
    db   $50
.previousAddress:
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
; Print b as two hex digits. e = low byte of the screen address - 1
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
    add  a,$90 ; $90-$9f -> tile of 0-9, A-F
    and  a
    daa
    db   $50
    sub  a,$a0
    ld   [de],a
    ret
    db   $50
    ASSERT @ == $dec3
