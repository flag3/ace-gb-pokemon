PrintHex:
    call .digit
.digit:
    swap a
    push af
    and  $0f
    add  a,'０'
    or   'A'
    ld   [hl+],a
    pop  af
    ret
