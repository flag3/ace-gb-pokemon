include "version/crystal.asm"
include "constants/charmap.asm"
include "constants/hardware_constants.asm"
include "macros/farcall.asm"
include "macros/wram.asm"

; Copy the RAM writer from SRAM to wOverworldMapBlocks and run it
WRAM SetUp, $da47
    ld   a,sBox10Bank
    ld   bc,RAM_WRITER_SIZE
    ld   de,wOverworldMapBlocks
    ld   hl,sBox10
    push de
    jp   CopyBoxmonToTempEnd

; Run once from the simple editor: save the RAM writer typed in at
; wRAMWriterInput to SRAM, copy it to wOverworldMapBlocks and run it
WRAM Installer, wRAMWriterInstaller
load "InstallerCode", wramx[wRAMWriterInstaller]
InstallRAMWriter:
    ld   de,sBox10
    call .copy
    ld   de,wOverworldMapBlocks
    push de
.copy:
    ld   a,sBox10Bank
    ld   bc,RAM_WRITER_SIZE
    ld   hl,wRAMWriterInput
    call OpenSRAM
    jp   CopyBytes
endl

WRAM RAMWriter, wOverworldMapBlocks
load "", wram0[wOverworldMapBlocks]
include "ram_writer.inc"
    ASSERT @ - wOverworldMapBlocks == RAM_WRITER_SIZE
