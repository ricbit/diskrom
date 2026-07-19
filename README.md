# Microsol CDX-2 Disk Interface

Complete disassembly of the Microsol CDX-2 MSX floppy-disk interface ROM.

Compile using [sjasmplus](https://github.com/z00m128/sjasmplus).

## Files

The CDX-2 is a 16 KB MSX cartridge ROM mapped into page 1 (4000h–7FFFh). It adds
Disk BASIC and the standard MSX disk-BIOS hooks (DSKIO, DSKCHG, GETDPB, CHOICE,
DSKFMT, DRVOFF) on top of a WD179x floppy controller, and boots MSX-DOS.

| File       | MD5                                | ROM                          |
|------------|------------------------------------|------------------------------|
| `cdx2.asm` | `6b29d76005d573cf7bf7cf04500cff9b` | Microsol CDX-2 cartridge ROM |

## What's in here

The source has symbolic names for all routines and data. I tried to add semantic
information using macros and constants, in order to explain most magic numbers.

## Credits

Disassembly and annotations by Ricardo Bittencourt
(<bluepenguin@gmail.com>).

Presented for historic purposes only, if you are the owner of the IP please
contact me.
