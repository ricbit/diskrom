# Microsol CDX-2 Disk Interface

Complete disassembly of the Microsol CDX-2 MSX floppy-disk interface ROM.

Compile using [sjasmplus](https://github.com/z00m128/sjasmplus).

## Internals

- The DiskROM is a 16 KB MSX cartridge ROM mapped into page 1 (4000h–7FFFh). It adds
Disk BASIC, usually on top of a WD179x floppy controller, and boots MSX-DOS.

- The DiskROM has two separate blocks. BDOS+BASIC (4000h-xxxx) and the hardware
driver (xxxx-7FFFh). The first block is mostly the same in all cartridges,
while the second block changes depending on the implementation (port-based,
memory-based, different implementations depending on the vendor).

- The BASIC block is heavily dependent on exact addresses of the main BASIC ROM,
in order to reuse parsing and math routines.

- Date format is based on the ID byte read from main ROM (2Bh). If the format
selected is Y-M-A, then it is displayed in kanji (年-月-日), using BASIC's extended
characters.

- It will try to read current date and time from an RTC chip if present, even on MSX1.

- A lot of code is meant to be used relocated from its original address. It
uses dynamic linking, by patching jump addresses after moving the code.

- There is an anti-piracy checksum verifier. This check runs every time you
open a file. If the check fails, it will silently corrupt one byte of memory
(which is very evil).

- There is an easter egg: enter command.com, type any 127 characters, then
enter LF and BS. It will print "MSXDOS BY T PATERSON J SUZUKI".

- Curiously, CALL VERIFY only checks the first two characters of the argument,
so it will work as CALL VERIFY ON and CALL VERIFY OF. No second F is needed.

- File named are always converted to uppercase, notably this include accented
characters. Lowercase letters fold to their uppercase MSX glyph if it exists 
(ä→Ä, ñ→Ñ, ã→Ã, ü→Ü), otherwise to the plain ASCII uppercase (â→A, é→E, ÿ→Y).
There's exactly one exception (é→E even though É exists).

## Files


| File         | MD5 (first half)   | ROM                          |
|--------------|--------------------|------------------------------|
| `cdx2.asm`   | `6b29d76005d573cf` | Microsol CDX-2  |
| `mamute.asm` | `521025e956cd16e5` | AMT Mamute  |


## Quirks

### CDX-2

- There is an off-by-one bug in the error messages, the bad parameter message
displays as "arametro invalido" instead of "Parametro invalido".

### Mamute

- This is straight copy of CDX-2 with the header message changed to "AMT Mamute".
However, it changes the text without changing the checksum, it WILL corrupt
your memory. Don't use this ROM.

## What's in here

The source has symbolic names for all routines and data. I tried to add semantic
information using macros and constants, in order to explain most magic numbers.

## Credits

Disassembly and annotations by Ricardo Bittencourt
(<bluepenguin@gmail.com>).

Presented for historic purposes only, if you are the owner of the IP please
contact me.
