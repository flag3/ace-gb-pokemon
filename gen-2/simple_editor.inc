; Box names 1-9. Each $50 is a string terminator, executed as ld d,b
; or used as the operand of sbc a,$50.
; ld a,a and sbc a,$50 only fill up the 8 characters.
;
; hl = selected address. d-pad: change the value, A: next address,
; B: previous address, SELECT: run the program, START: exit
load "BoxNames", wramx[wBoxNames]
LoadFont:
IF DEF(_CRYSTAL)
    inc  e
ELSE
    dec  de
ENDC
    ld   a,a
    ld   a,FontExtraBank
    rst  FarCall
    call LoadStandardFont
    db   $50
    ld   h,HIGH(wFirstAddress)
    call SetDefaultBGPAndOBP
    ld   l,LOW(wFirstAddress)
    xor  a
    db   $50
; Turn the d-pad bits into the amount to add:
; right = +$10, left = -$10, up = -$01, down = +$01, none = 0
Direction:
    rrca
    adc  a,$48
    ld   a,a
    rrca
    daa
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
    jp   c,wSelectProgram ; SELECT
    db   $50
    rrca
    ret  c ; START
    jr   nc,Direction
IF DEF(_CRYSTAL)
Entry:
    swap h
    jr   nc,LoadFont
ENDC
    db   $50
    ASSERT @ <= wBoxNames + 9 * 9 ; 9 box names of 9 bytes
endl

; Mail message. $4e is the line break, executed as ld c,[hl].
IF DEF(_CRYSTAL)
load "MailMessage", wramx[wTempMailMessage]
ELSE
load "MailMessage", wram0[wTempMailMessage]
ENDC
SetUp:
IF DEF(_CRYSTAL)
    ld   de,FontExtra + $ff
    ld   l,LOW(LoadFontsBattleExtra)
    ld   h,$47 ; swapped at Entry
    jp   Entry
ELSE
    ld   de,FontExtra + 1
    ld   l,LOW(LoadFontsBattleExtra - 1)
    ld   h,HIGH(LoadFontsBattleExtra - 1)
    jp   LoadFont
ENDC
; Print b as two hex digits, then return the pressed buttons in a
PrintB:
    call .digit
.digit:
    inc  e
    swap b
    db   $4e
    ld   a,$0f
    and  b
    adc  a,$f6 ; $00-$0f -> tile of 0-9, A-F (carry is 0 here)
    and  $9f   ; 0-9: $96-$9f, A-F: $00-$05, carry = 0
    sbc  a,$a0
    ld   [de],a
    ld   a,[hJoyPressed]
    ret
Start:
    jr   nc,SetUp
    ASSERT Start == wTempMailMessage + $1f
endl
