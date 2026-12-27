include "version/crystal.asm"
include "macros/farcall.asm"

SECTION "SimpleEditor", ROM0

; Box names 1-9. Each $50 is a string terminator, executed as ld d,b
; or used as the operand of sbc a,$50.
load "BoxNames", wramx[wBoxNames]
LoadFont:
    inc  e
    ld   a,FontExtraBank
    ld   a,a
    rst  FarCall
    call LoadStandardFont
    db   $50
    ld   h,$dd
    call SetDefaultBGPAndOBP
    ld   l,$13
    xor  a
    db   $50
Direction:
    rrca
    adc  a,$28
    rrca
    daa
    ld   a,a
    sra  a
    db   $50
    sbc  a,$0a
    add  a,[hl]
    ld   [hl-],a
.plus:
    ld   a,[hl+]
    ld   a,[hl+]
.minus:
    ld   a,[hl-]
    ld   b,h
    db   $50
    ld   de,wTilemap + $2f
    call PrintB
    ld   b,l
    sbc  a,$50
    call GetJoypad
    call PrintB
    ld   b,[hl]
    sbc  a,$50
    inc  e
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
    swap b
    db   $4e
    ld   a,$0f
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
