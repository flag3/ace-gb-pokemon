Init:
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
    ret  z ; to Display
    ldh  a,[hJoyPressed]
    ld   c,$01
    rlca
    jr   c,StepForward
    rlca
    jr   c,StepBackward
    ld   c,$10
    rlca
    jr   c,StepBackward
    rlca
    jr   c,StepForward
    ld   c,b ; no step, b is still 0
    rlca
    jr   nc,StepForward
    pop  hl
    pop  af
    rst  Bankswitch
IF DEF(_CRYSTAL)
    ld   a,$01 ; WRAM bank 1
    ldh  [rSVBK],a
    jp   ReturnToMapFromSubMenu
ELSE
    ret
ENDC

; hl = address, bc = step
StepBackward:
    xor  a
    sub  c
    ld   c,a
    dec  b ; b was 0, so bc = -step
StepForward:
    ldh  a,[hJoyLast]
    rrca
    jr   nc,.aButtonNotPressed
    rrca
    rrca
    jr   nc,.editValue
    jp   hl
.editValue:
    ldh  a,[hROMBank]
    call OpenSRAM
    ld   a,[hl]
    add  a,c
    ld   [hl],a
    ret
.aButtonNotPressed:
    rrca
    jr   nc,.bButtonNotPressed
    ld   b,c ; step * $100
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

include "common/print_hex.asm"
