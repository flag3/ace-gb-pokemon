include "version/crystal.asm"
include "constants/charmap.asm"
include "constants/hardware_constants.asm"
include "macros/farcall.asm"
include "macros/wram.asm"

WRAM SetUp, $da47
    ld   a,sBox10Bank
    ld   bc,$00b5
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
    cp   $c6
    jr   nz,.loop
    call CloseSRAM
    ld   a,'▶'
    ld   [wTilemap + $ab],a
    pop  hl
    call HandleInput
    jr   Display
HandleInput:
    call JoyTextDelay_ForcehJoyDown
    ret  z
    ldh  a,[hJoyLast]
    ld   e,a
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
    ld   a,e
    rrca
    jr   nc,.aButtonNotPressed
    rrca
    rrca
    jr   nc,.aButtonPressedSelectButtonNotPressed
    jp   hl
.aButtonPressedSelectButtonNotPressed:
    ldh  a,[hROMBank]
    call OpenSRAM
    ld   a,c
    add  a,[hl]
    ld   [hl],a
    jp   CloseSRAM
.aButtonNotPressed:
    rrca
    jr   c,.bButtonPressed
    rrca
    jr   c,.aButtonNotPressedSelectButtonPressed
    add  hl,bc
    ret
.bButtonPressed:
    ld   a,c
    add  a,h
    ld   h,a
    ret
.aButtonNotPressedSelectButtonPressed:
    ldh  a,[hROMBank]
    add  a,c
    rst  Bankswitch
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
