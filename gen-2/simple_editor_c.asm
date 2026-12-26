include "version/crystal.asm"
include "macros/farcall.asm"

SECTION "SimpleEditor", ROM0

; Box names 1-9. Each $50 is a string terminator, executed as ld d,b
; or used as the operand of sub a,$50.
load "BoxNames", wramx[wBoxNames]
LoadFont:
    inc  e
    ld   a,FontExtraBank
    rst  FarCall
    ld   a,a
    call LoadStandardFont
    db   $50
    call SetDefaultBGPAndOBP
    ld   h,$dd
    ld   l,$0b
    xor  a
    db   $50
Direction:
    rrca
    adc  a,$28
    ld   a,a
    rrca
    daa
    sra  a
    db   $50
    sbc  a,$0a
    add  a,[hl]
    ld   [hl-],a
.plus:
    ld   a,[hl+]
    ld   a,[hl+]
.minus:
    dec  hl
    ld   b,h
    db   $50
    ld   de,wTilemap + $2f
    call PrintB
    ld   b,l
    sub  a,$50
    call PrintB
    call GetJoypad
    inc  e
    sub  a,$50
    ld   b,[hl]
    call PrintB
    rrca
    jp   c,.plus
    db   $50
    rrca
    jp   c,.minus
    rrca
    jp   c,$ddd1
    db   $50
    rrca
    ret  c
    jr   nc,Direction
Entry:
    swap h
    jr   nc,LoadFont
    db   $50
    ASSERT @ == $dbb9
endl

; Mail message. $4e is the line break, executed as ld c,[hl].
load "MailMessage", wramx[wTempMailMessage]
SetUp:
    ld   de,FontExtra + $ff
    ld   l,LOW(LoadFontsBattleExtra)
    ld   h,$47 ; swapped at Entry
    jp   Entry
PrintB:
    call .digit
.digit:
    inc  e
    ld   a,$0f
    db   $4e
    swap b
    and  b
    add  a,$90
    and  a
    daa
    sub  a,$a0
    ld   [de],a
    ld   a,[hJoyPressed]
    ret
Start:
    jr   nc,SetUp
    ASSERT Start == $d021
endl
