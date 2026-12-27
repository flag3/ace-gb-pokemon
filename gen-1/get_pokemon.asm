include "constants/pokemon_constants.asm"
include "version/_current.asm"
include "ram/wram.asm"
include "macros/code.asm"

SECTION "GetPokemon", ROM0

DEF POKEMON_SPECIES EQU MEW
DEF POKEMON_LEVEL   EQU 5

GetPokemon:
    lb   bc,POKEMON_SPECIES,POKEMON_LEVEL
    jp   GivePokemon
