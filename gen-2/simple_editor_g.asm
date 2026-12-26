include "version/gold.asm"
include "macros/farcall.asm"

SECTION "SimpleEditor", ROM0

; Box names 1-9. Each $50 is a string terminator, executed as ld d,b
; or used as the operand of sub a,$50.
load "BoxNames", wramx[wBoxNames]
LoadFont:
    dec  de
    ld   a,FontExtraBank
    rst  FarCall
    ld   a,a
    call LoadStandardFont
    db   $50
    call SetDefaultBGPAndOBP
    ld   h,$d6
    ld   l,$e6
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
    jp   c,$d6e6
    db   $50
    rrca
    ret  c
    jr   nc,Direction
Entry:
    jr   nc,LoadFont
    db   $50
    ASSERT @ == $d901
endl

; Mail message. $4e is the line break, executed as ld c,[hl].
load "MailMessage", wram0[wTempMailMessage]
SetUp:
    ld   de,FontExtra + 1
    ld   l,LOW(LoadFontsBattleExtra - 1)
    ld   h,HIGH(LoadFontsBattleExtra - 1)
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
    ASSERT Start == $cf40
endl
