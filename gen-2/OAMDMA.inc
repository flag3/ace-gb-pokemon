include "macros/wram.asm"
include "constants/battle_constants.asm"
include "constants/hardware_constants.asm"
include "constants/pokemon_constants.asm"

DEF JR_OPCODE  EQU $18
DEF LDA_OPCODE EQU $3e

; The routine at hTransferShadowOAM runs every frame. SetUp replaces its first
; instruction, ld a,HIGH(wShadowOAM), with a jump to a copy of OAMDMACode at the
; end of HRAM. That calls Routine, then jumps back to the second instruction.
WRAM OAMDMACode, OAMDMACodeAddr
IF DEF(_CRYSTAL)
    ldh  a,[rSVBK]
    sub  a,$f9 ; reads as $f9 while WRAM bank 1 is selected
    call z,Routine
ELSE
    call Routine
ENDC
    ld   a,HIGH(wShadowOAM)
    db   JR_OPCODE, LOW(hTransferShadowOAM + 2 - $ffff) ; the copy ends at $fffe
.end:

DEF OAMDMA_CODE_SIZE EQU OAMDMACodeProg.end - OAMDMACodeProg
DEF hOAMDMACode EQU $ffff - OAMDMA_CODE_SIZE

; Every effect is off by default: xor a clears the carry, so call c is skipped.
; Change an xor a ($af) to scf ($37) to turn on the effect below it.
WRAM Routine, RoutineAddr
    xor  a
    call c,WalkingWalls
    xor  a
    call c,CatchTrainerPokemon
    xor  a
    call c,WildShiny
    xor  a
    call c,EncounterSpecificPokemon
    xor  a
    call c,RAMWriterInBattle
    ret

WRAM SetUp, SetUpAddr
    ld   a,JR_OPCODE
    ld   hl,hTransferShadowOAM
    ld   [hl+],a
    ld   [hl],hOAMDMACode - (hTransferShadowOAM + 2)
    ld   hl,OAMDMACode
    ld   de,hOAMDMACode
    ld   bc,OAMDMA_CODE_SIZE
    jp   CopyBytes

; Hold B to walk through walls
WRAM WalkingWalls, WalkingWallsAddr
    ldh  a,[hJoypadDown]
    bit  B_PAD_B,a
    ret  z
    xor  a
    ld   hl,wTileDown ; the tiles below, above, left and right of the player
    ld   [hl+],a
    ld   [hl+],a
    ld   [hl+],a
    ld   [hl],a
    ret

; Hold SELECT in a trainer battle to turn it into a wild battle
WRAM CatchTrainerPokemon, CatchTrainerPokemonAddr
    ld   hl,wBattleMode
    ld   a,TRAINER_BATTLE
    sub  [hl]
    ret  nz
    ld   b,a
    ldh  a,[hJoypadDown]
    and  PAD_SELECT
    ret  z
    ld   c,a ; bc = 4, the number of moves
    dec  [hl] ; WILD_BATTLE
    ld   de,wWildMonMoves
    ld   hl,wEnemyMonMoves
    jp   CopyBytes

WRAM WildShiny, WildShinyAddr
    ld   hl,wBattleMode
    bit  0,[hl] ; WILD_BATTLE
    ret  z
    ld   hl,wEnemyMonDVs
    ld   [hl],$fa ; Attack 15, Defense 10
    inc  hl
    ld   [hl],$aa ; Speed 10, Special 10
    ret

WRAM EncounterSpecificPokemon, EncounterSpecificPokemonAddr
    ld   hl,wBattleMode
    bit  1,[hl] ; TRAINER_BATTLE
    ret  nz
    ld   hl,wTempEnemyMonSpecies
    ld   [hl],CELEBI
    ld   l,LOW(wEnemyMonLevel)
    ld   [hl],30
    ret

; In battle, choose the TM that runs the RAM writer, then QUIT (やめる) to run it
WRAM RAMWriterInBattle, RAMWriterInBattleAddr
    ld   a,[wMenuSelection]
    cp   RAM_WRITER_ITEM
    ret  nz
    ld   a,[wMenuHeaderUnused]
    cp   $d4
    ret  nz
    ld   a,$0d
    ld   [wMenuCursorY],a
    ret

; Undo SetUp
WRAM CleanUp, CleanUpAddr
    ld   hl,hTransferShadowOAM
    ld   [hl],LDA_OPCODE
    inc  hl
    ld   [hl],HIGH(wShadowOAM)
    ret
