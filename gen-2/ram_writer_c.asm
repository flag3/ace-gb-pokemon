include "version/crystal.asm"
include "constants/charmap.asm"
include "constants/hardware_constants.asm"
include "macros/farcall.asm"
include "macros/wram.asm"

WRAM SetUp, $da47
    ld   a,sBox10Bank
    ld   bc,$00af
    ld   de,wOverwoldMapBlocks
    ld   hl,sBox10
    push de
    jp   CopyBoxmonToTempEnd

WRAM RAMWriter, $c800
load "", wram0[$c800]
    call SetDefaultBGPAndOBP
    call WaitBGMap
    call LoadStandardFont
    ld   de,FontExtra
    farcall LoadFontsBattleExtra
    ldh  a,[hROMBank]
    push af
    ld   hl,$d000
Display:
    push hl
    ld   de,-$0008
    add  hl,de
    push hl
    pop  de
    ld   hl,wTilemap + $09
    ldh  a,[hROMBank]
    call OpenSRAM
    call PrintHex
    ld   bc,$000c
.loop:
    ld   a,'│'
    ld   [hl+],a
    ld   a,d
    call PrintHex
    ld   a,e
    call PrintHex
    ld   a,'　'
    ld   [hl+],a
    ld   a,[de]
    call PrintHex
    inc  de
    ld   [hl],'│'
    add  hl,bc
    ld   a,l
    cp   LOW(wTilemap + $0b + 20 * 18)
    jr   nz,.loop
    call CloseSRAM
    ld   a,'▶'
    ld   [wTilemap + $ab],a
    pop  hl
    ld   de,Display
    push de
    call JoyTextDelay_ForcehJoyDown
    ret  z
    ldh  a,[hJoyPressed]
    ld   c,$01
    rlca
    jr   c,.checkIfaButtonOrSelectButtonPressed
    rlca
    jr   c,.negative
    ld   c,$10
    rlca
    jr   c,.negative
    rlca
    jr   c,.checkIfaButtonOrSelectButtonPressed
    ld   c,b
    rlca
    jr   nc,.checkIfaButtonOrSelectButtonPressed
    pop  hl
    pop  af
    rst  Bankswitch
    ld   a,$f9
    ldh  [rSVBK],a
    jp   ReturnToMapFromSubMenu
.negative:
    xor  a
    sub  c
    ld   c,a
    dec  b
.checkIfaButtonOrSelectButtonPressed:
    ldh  a,[hJoyLast]
    rrca
    jr   nc,.aButtonNotPressed
    rrca
    rrca
    jr   nc,.aButtonPressedSelectButtonNotPressed
    jp   hl
.aButtonPressedSelectButtonNotPressed:
    ldh  a,[hROMBank]
    call OpenSRAM
    ld   a,[hl]
    add  a,c
    ld   [hl],a
    ret
.aButtonNotPressed:
    rrca
    jr   nc,.bButtonNotPressed
    ld   b,c
    xor  a
    ld   c,a
.bButtonNotPressed:
    rrca
    jr   nc,.selectButtonNotPressed
    ldh  a,[hROMBank]
    add  a,c
    rst  Bankswitch
    ret
.selectButtonNotPressed:
    add  hl,bc
    ret
PrintHex:
    call .digit
.digit:
    swap a
    push af
    or   $f0
    add  a,'０' - $f0
    or   'A'
    ld   [hl+],a
    pop  af
    ret
