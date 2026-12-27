include "version/crystal.asm"
include "macros/farcall.asm"

SECTION "SimpleEditor", ROM0

; Box names 1-9. Each $50 is a string terminator, executed as ld d,b
; or used as the operand of sbc a,$50.
;
; hl = selected address. d-pad: change the value, A: next address,
; B: previous address, SELECT: run the program, START: exit
load "BoxNames", wramx[wBoxNames]
LoadFont:
    inc  e
    ld   a,FontExtraBank
    ld   a,a
    rst  FarCall
    call LoadStandardFont
    db   $50
    ld   h,HIGH(wRAMWriterInput)
    call SetDefaultBGPAndOBP
    ld   l,LOW(wRAMWriterInput)
    xor  a
    db   $50
; Turn the d-pad bits into the amount to add:
; right = +$10, left = -$10, up = -$01, down = +$01, none = 0
Direction:
    rrca
    adc  a,$48
    rrca
    daa
    ld   a,a
    sra  a
    db   $50
    sbc  a,$12
    add  a,[hl]
    ld   [hl-],a ; hl - 1 + 2 - 1 = same address
.nextAddress: ; hl + 2 - 1
    ld   a,[hl+]
    ld   a,[hl+]
.previousAddress:
    dec  hl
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
    jp   c,.nextAddress ; A
    db   $50
    rrca
    jp   c,.previousAddress ; B
    rrca
    jp   c,wRAMWriterInstaller ; SELECT
    db   $50
    rrca
    ret  c ; START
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
; Print b as two hex digits, then return the pressed buttons in a
PrintB:
    call .digit
.digit:
    inc  e
    swap b
    db   $4e
    ld   a,$0f
    and  b
    add  a,$90 ; $90-$9f -> tile of 0-9, A-F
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
