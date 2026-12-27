; hl = selected address. The top left number is the ROM/SRAM bank
; up/down: 1 back/forward, left/right: $10 back/forward
; hold B + d-pad: move by $100 times as much
; hold A + d-pad: change the value instead (up/left: subtract, down/right: add)
; hold SELECT + d-pad: change the bank
; hold A, press SELECT: run the code at the selected address, START: exit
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
    ld   de,-$0008 ; the first line is 8 above the selected address
    add  hl,de
    push hl
    pop  de
    ld   hl,wTilemap + $09
    ldh  a,[hROMBank]
    call OpenSRAM
    call PrintHex
    ld   bc,$000c ; from the end of a line to the start of the next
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
    ld   a,'▶' ; on the 9th line, the selected address
    ld   [wTilemap + $ab],a
    pop  hl
    ld   de,Display
    push de
    call JoyTextDelay_ForcehJoyDown
    ret  z ; to Display
    ldh  a,[hJoyPressed]
    ld   c,$01
    rlca
    jr   c,StepForward ; down
    rlca
    jr   c,StepBackward ; up
    ld   c,$10
    rlca
    jr   c,StepBackward ; left
    rlca
    jr   c,StepForward ; right
    ld   c,b ; no step, b is still 0
    rlca
    jr   nc,StepForward ; not START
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
