; Microsol CDX-2 Disk Interface (MSX, Microsol, 1980s)
; Disassembled by Ricardo Bittencourt (bluepenguin@gmail.com)
; Last update at 2026-07-18
;
	output "artifacts/cdx2.bin"
	org 04000h

PAGE0_IRQ_VECTOR                 equ     00038h    ; DOS page-0 interrupt entry: jp to the RST38_FORWARD_STUB RAM copy
PAGE0_SLOT_STUB                  equ     0003Bh    ; Page-0 RAM home of PAGE_IN_SLOT (SSLOT family); after the IRQ jp
HPOSD_OVERLAP_TAIL               equ     06F1Dh    ; Overlap byte 73h of jp nz at 6F1Bh: ld (hl),e / pop hl / ret (HPOSD target)
INIT_STACK_TOP                   equ     0C200h    ; Boot/abort stack top: boot-sector buffer C000h + 200h (YC000+512)
PRINT_BANKED_RAM                 equ     0F1C9h    ; RAM copy of PRINT_BANKED_STRING (runs from RAM for slot paging)
BANKED_BLKMOV                    equ     0F1D9h    ; Banked block-move entry within PRINT_BANKED_RAM (relocated 73A7h)
BANKED_CALL_RETURN               equ     0F1DEh    ; call $DOSON + ret tail (73ACh); pushed as CALL_VECTOR_BANKED's return
BANKED_FAR_JUMP                  equ     0F1E2h    ; Banked far-jump trampoline (reloc 73B0h): page DOS out, jp patched target
CALL_VECTOR_BANKED               equ     0F1E8h    ; Banked indirect call (reloc 73B6h): page disk ROM in, call routine at (HL)
SET_LOAD_NAME_RAM                equ     0F1F4h    ; RAM trampoline (relocated 73C2h): jp SET_LOAD_NAME
DEVICE_NAME_RAM                  equ     0F1F7h    ; RAM copy of DEVICE_NAME_TABLE (IONAME); scanned by CHECK_DEVICE_NAME
DIR_ENTRY_BUF                    equ     0F20Bh    ; Directory-entry build buffer (IY base); stamp words at +16h/+18h
DIR_ENTRY_TIME                   equ     0F221h    ; Dir-entry timestamp word at DIR_ENTRY_BUF+16h (written by PACK_DIR_DATE)
DIR_ENTRY_DATE                   equ     0F223h    ; Dir-entry timestamp word at DIR_ENTRY_BUF+18h (written by PACK_DIR_DATE)
MONTH_LENGTH_TABLE               equ     0F22Ah    ; Days-per-month table (RAM); 1-based, Jan..Dec at F22Bh-F236h, Feb leap-adjusted
CURSOR_COLUMN                    equ     0F237h    ; Current text column, tracked by PUT_TTY_CHAR (for TAB/BS)
INPUT_START_COL                  equ     0F238h    ; Console column where the current input line began (saved on BDOS_BUFIN entry)
INSERT_MODE_FLAG                 equ     0F239h    ; Line-editor insert mode: nonzero = insert (INS toggles); 0 = overwrite
EASTER_EGG_ARM                   equ     0F23Ah    ; Line length latched on Ctrl-J; ANDed with current length to gate the credit
PRINTER_ECHO_FLAG                equ     0F23Bh    ; Nonzero = ECHO_CHAR also sends output to the printer (LPTOUT)
DIR_SECTOR_DIRTY                 equ     0F23Ch    ; Nonzero = CACHED_DIR_SECTOR has unwritten changes (flushed by FLUSH_DIR_SECTOR)
DTA_POINTER                      equ     0F23Dh    ; Disk transfer address (set by BDOS_SET_DTA; read/search buffer)
BUFFERED_SECTOR                  equ     0F23Fh    ; Logical sector number currently held in the disk buffer (BUFSEC)
BUFFER_DRIVE                     equ     0F241h    ; Cached buffer's drive (low byte); high bit7 = invalid (BUFDRN)
BUFFER_DIRTY                     equ     0F242h    ; Disk data-buffer dirty flag (DIRTYB)
BUFFER_DRIVE_IX                  equ     0F243h    ; Drive work-block pointer for the cached buffer (BUFDRI)
CACHED_DIR_SECTOR                equ     0F245h    ; The directory sector currently held in the buffer (avoids re-reads)
CACHED_DIR_DRIVE                 equ     0F246h    ; Drive number of the cached directory sector (DIRBFD)
DEFAULT_DRIVE                    equ     0F247h    ; Default drive number (used when a file op gives no explicit drive)
DATE_DAY                         equ     0F248h    ; Day field for the RTC date (order vs RTC reg inferred, not verified)
DATE_MONTH                       equ     0F249h    ; Month field for the RTC date
DATE_YEAR                        equ     0F24Ah    ; Year field for the RTC date
DATE_SERIAL                      equ     0F24Ch    ; Serial day number computed by DATE_TO_DAYS
DAY_OF_WEEK                      equ     0F24Eh    ; Weekday, 0=Sunday (WEEKDA): (DATE_SERIAL+2) mod 7; 1-1-1980 was a Tuesday
HOOK_PROMPT_DISK                 equ     0F24Fh    ; Disk hook 00 (H.PROM): prompt for disk; 35x3-byte RET stubs F24Fh-F2B7h
HOOK_GET_FAT_ENTRY               equ     0F252h    ; Disk hook 01 (H.UNPA): get FAT entry content
HOOK_CHECK_DEVNAME               equ     0F255h    ; Disk hook 02 (H.DEVN): check if device name
HOOK_TRY_NEXT_DIRENT             equ     0F258h    ; Disk hook 03 (H.CONT): try next directory entry
HOOK_GET_NEXT_DIRENT             equ     0F25Bh    ; Disk hook 04 (H.GETE): get next directory entry
HOOK_NEXT_DIRENT                 equ     0F25Eh    ; Disk hook 05 (H.NEXT): next directory entry
HOOK_VALIDATE_FCB                equ     0F261h    ; Disk hook 06 (H.MOVN): validate FCB drive and filename
HOOK_FCB_OPEN                    equ     0F264h    ; Disk hook 07 (H.DOOP): FCB open
HOOK_GET_FAT                     equ     0F267h    ; Disk hook 08 (H.FATR): get latest FAT
HOOK_GET_DPB                     equ     0F26Ah    ; Disk hook 09 (H.GETI): get pointer to DPB of current drive
HOOK_WRITE_FAT                   equ     0F26Dh    ; Disk hook 10 (H.FATW): write FAT
HOOK_READ_SECTOR                 equ     0F270h    ; Disk hook 11 (H.DREA): read sector
HOOK_DISK_ERROR                  equ     0F273h    ; Disk hook 12 (H.FATA): disk error
HOOK_WRITE_DIRSECTOR             equ     0F276h    ; Disk hook 13 (H.DIRW): write directory sector
HOOK_WRITE_SECTOR                equ     0F279h    ; Disk hook 14 (H.DWRI): write sector
HOOK_MULTIPLY                    equ     0F27Ch    ; Disk hook 15 (H.MUL1): multiply
HOOK_DIVIDE                      equ     0F27Fh    ; Disk hook 16 (H.DIV3): divide
HOOK_GET_ABS_CLUSTER             equ     0F282h    ; Disk hook 17 (H.FNDC): get absolute cluster
HOOK_NEXT_ABS_CLUSTER            equ     0F285h    ; Disk hook 18 (H.SKPC): get next absolute cluster
HOOK_PARTIAL_READ                equ     0F288h    ; Disk hook 19 (H.BUFR): partial sector read
HOOK_PARTIAL_WRITE               equ     0F28Bh    ; Disk hook 20 (H.BUFW): partial sector write
HOOK_READ_REC_START              equ     0F28Eh    ; Disk hook 21 (H.ENUF): start read record operation from disk
HOOK_READ_REC_FINISH             equ     0F291h    ; Disk hook 22 (H.SETF): finish read record operation from disk
HOOK_READ_REC_END                equ     0F294h    ; Disk hook 23 (H.SETC): end read record operation from disk
HOOK_REC_ERROR                   equ     0F297h    ; Disk hook 24 (H.WRTE): record operation error at start
HOOK_WRITE_REC_START             equ     0F29Ah    ; Disk hook 25 (H.NORN): start write record operation to disk
HOOK_WRITE_REC_FINISH            equ     0F29Dh    ; Disk hook 26 (H.WRTL): finish write record operation to disk
HOOK_CALC_SEQ_SECTORS            equ     0F2A0h    ; Disk hook 27 (H.OPTI): calculate sequential sectors
HOOK_CLUSTER_TO_SECTOR           equ     0F2A3h    ; Disk hook 28 (H.FIGR): get sector number of cluster
HOOK_ALLOC_FAT_CHAIN             equ     0F2A6h    ; Disk hook 29 (H.ALLO): allocate FAT chain
HOOK_RELEASE_FAT_CHAIN           equ     0F2A9h    ; Disk hook 30 (H.RELB): release FAT chain
HOOK_LINEINPUT_HEAD              equ     0F2ACh    ; Disk hook 31 (H.GETC): line-input head loop
HOOK_CONSOLE_OUT                 equ     0F2AFh    ; Disk hook 32 (H.OUT): console output
HOOK_GET_DATETIME                equ     0F2B2h    ; Disk hook 33 (H.DATE): get time and date for direntry
HOOK_SETUP_FEB_DAYS              equ     0F2B5h    ; Disk hook 34 (H.SETY): setup days in February
DIR_ENTRY_INDEX                  equ     0F2B8h    ; Current directory-entry index during a directory scan
FILENAME_BUFFER                  equ     0F2B9h    ; Parsed 8.3 filename (11 bytes), the FCB name field
FILE_ATTRIBUTE                   equ     0F2C4h    ; FCB drive/attr byte (ATTRIB); bit 7 set = also match hidden/system dir entries
FILENAME_BUFFER_2                equ     0F2C5h    ; Second 8.3 filename buffer, used by RENAME (NAME2)
FILENAME_BUFFER_3                equ     0F2D0h    ; Third 8.3 filename buffer / rename scratch (NAME3)
CREATING_FILE                    equ     0F2DCh    ; Nonzero while creating a new directory entry (CREATI)
SECTOR_IN_CLUSTER                equ     0F2DDh    ; Sector offset within the current cluster (SECCLU)
DISK_ERROR_CODE                  equ     0F2DEh    ; Last disk I/O error code (DSKERR)
TRANSFER_FLAG                    equ     0F2DFh    ; Reset to 0 at the start of a record transfer (TRANS)
PREREAD_OFFSET                   equ     0F2E0h    ; Sector offset saved for the buffer-presence check (PREREA)
ACTIVE_DRIVE                     equ     0F2E1h    ; Resolved drive number for the current file operation
NEXT_TRANSFER_ADDR               equ     0F2E2h    ; Running DTA pointer during a record transfer (NEXTAD)
RECORD_POSITION                  equ     0F2E4h    ; 32-bit record byte position (RECPOS, F2E4-F2E7)
RECORD_POSITION_HI               equ     0F2E6h    ; High word of the 32-bit record position (RECPOS+2)
RECORD_COUNT                     equ     0F2E8h    ; Number of records remaining to transfer (RECCNT)
LAST_POSITION                    equ     0F2EAh    ; Current byte position within the file/cluster (LASTPO)
CURRENT_CLUSTER                  equ     0F2ECh    ; Working cluster number during a file read/write transfer
SECTOR_POSITION                  equ     0F2EEh    ; Sector position within the file being transferred (SECPOS)
TOTAL_SECTORS                    equ     0F2F0h    ; File's total sector count (from DIV32); minus SECTOR_POSITION = remaining
BYTES_IN_SECTOR                  equ     0F2F2h    ; Byte count within the current sector (BYTSEC)
BYTE_POSITION                    equ     0F2F4h    ; Byte position within the current sector (BYTPOS)
BYTE_POSITION_HI                 equ     0F2F6h    ; High word of the 32-bit byte position (BYTE_POSITION+2)
PARTIAL_BYTE_COUNT               equ     0F2F8h    ; Bytes remaining to transfer in the current partial-sector read/write
REMAINDER_BYTES                  equ     0F2FAh    ; Byte remainder from the sector divide (BYTCT2)
SECTOR_COUNT                     equ     0F2FCh    ; Number of sectors to transfer (SECCNT)
FREE_DIR_SLOT                    equ     0F2FEh    ; Index of a free/deleted directory slot found during search (FFh = none)
IO_OPERATION_FLAG                equ     0F2FFh    ; Read/write operation flag (READOP)
CONTINUE_POSITION                equ     0F300h    ; Saved position for resuming a record transfer (CONTPO)
MAX_CLUSTER                      equ     0F302h    ; Highest cluster number on the disk (MAXCLS)
FILE_IO_FLAG                     equ     0F306h    ; Set to 1 by BDOS_CALL_FUNCTION; selects the BDOS-call I/O path
SEARCH_FCB_BASE                  equ     0F307h    ; FCB pointer for the directory search (SRCHFC)
SEARCH_FCB_PTR                   equ     0F309h    ; Saved FCB pointer for BDOS_SEARCH_NEXT to continue the scan
SEARCH_STATE_FLAG                equ     0F30Bh    ; Search continuation state for BDOS_SEARCH_NEXT (SRCHLO)
FCB_EXTENT                       equ     0F30Ch    ; Current FCB extent number (FCBEXT)
WRITE_VERIFY_FLAG                equ     0F30Dh    ; Read-after-write verify flag (RAWFLG); set by BDOS fn 2Eh, default 1
DATE_FORMAT_CODE                 equ     0F30Eh    ; Locale date-order selector read by ENTER_DATE (0/1/>=2)
BIOS_KANJTABLE                   equ     0F30Fh    ; Shift-JIS first-byte limits; reused by the disk ROM for filename char ranges
DISK_ERR_VECTOR_PTR              equ     0F323h    ; RAM vector to the disk error handler (DISKVE)
BREAK_VECTOR                     equ     0F325h    ; Ctrl-STOP break handler vector (BREAKV)
AUXIN_HOOK                       equ     0F327h    ; AUX input hook (AUXBOD, MSXHOOK style); default built in RAM returns CTRL-Z
AUXOUT_HOOK                      equ     0F32Ch    ; AUX output hook (MSXHOOK style, between AUXBOD and BDOSBO)
BDOS_HOOK                        equ     0F331h    ; BDOS hook (BDOSBO, MSXHOOK style); the BDOS trampoline jumps here
KEY_PENDING_FLAG                 equ     0F336h    ; Nonzero = a key was pushed back; CALL_CHGET returns it before CHGET
KEY_PENDING_CHAR                 equ     0F337h    ; The pushed-back key returned by CALL_CHGET when the flag is set
CLOCK_PRESENT                    equ     0F338h    ; Nonzero = RP-5C01 clock chip detected; gates GET_TIME
SAVED_SP                         equ     0F339h    ; FORMAT_COMMAND saves SP here so an abort can unwind the stack
CURRENT_DATE_SERIAL              equ     0F33Bh    ; Days since 1-1-1980, used when no clock chip is present (CURDAT)
RECORD_SIZE                      equ     0F33Dh    ; FCB record size in bytes (RECSIZ)
CURRENT_DRIVE                    equ     0F33Fh    ; Drive number currently being operated on (set by RESOLVE_DRIVE)
NOT_FIRST_INIT                   equ     0F340h    ; Nonzero after the first INIT call (NOTFIR)
RAM_SLOT_0                       equ     0F341h    ; Slot address of RAM in page 0 (RAMAD0)
RAM_SLOT_1                       equ     0F342h    ; Slot address of RAM in page 1 (RAMAD1)
RAM_SLOT_2                       equ     0F343h    ; Slot address of RAM in page 2 (RAMAD2)
RAM_SLOT_3                       equ     0F344h    ; Slot address of RAM in page 3 (RAMAD3)
MAX_FILES                        equ     0F345h    ; Maximum number of open files (FILMAX)
DOS_FLAG                         equ     0F346h    ; MSX-DOS active flag (DOSFLG)
DRIVE_COUNT                      equ     0F347h    ; Number of drives available (drives the FORMAT prompt offers)
BASIC_CALL_MODE                  equ     0F348h    ; Selects the inter-slot call-frame layout (statement vs device handler)
HIMEM_SAVE                       equ     0F349h    ; Saved HIMEM during disk-system init (HIMSAV)
WORK_ALLOC_PTR                   equ     0F34Bh    ; Disk work-area allocation pointer (grows downward, floor C200h)
SECTOR_BUFFER                    equ     0F34Dh    ; Pointer to the 512-byte disk sector I/O buffer
SECTOR_BUFFER_PTR                equ     0F34Fh    ; Pointer to the disk sector buffer (BUFFE)
DIR_BUFFER_PTR                   equ     0F351h    ; Pointer to the directory sector buffer (DIRBU)
FCB_BASE_PTR                     equ     0F353h    ; Pointer to the active FCB (FCBBAS)
DRIVE_WORK_TABLE                 equ     0F355h    ; Per-drive work-block pointer table (indexed by drive number)
HOOK_READ_SLOT_REG               equ     0F365h    ; RAM stub installed by INIT: in a,(0A8h)/ret (read primary slot)
DOS_ON_VECTOR                    equ     0F368h    ; RAM trampoline: page in DOS / BDOS jump vector ($DOSON)
DOS_OFF_VECTOR                   equ     0F36Bh    ; RAM trampoline: page out DOS ($DOSOF)
XFER_VECTOR                      equ     0F36Eh    ; RAM trampoline: inter-slot transfer (XFER)
AUXIN_VECTOR                     equ     0F371h    ; RAM trampoline: auxiliary input ($AUXIN; BDOS fn 03h jumps here)
AUXOUT_VECTOR                    equ     0F374h    ; RAM trampoline: auxiliary output ($AUXOU; BDOS fn 04h jumps here)
BLOAD_VECTOR                     equ     0F377h    ; RAM trampoline: disk-BASIC BLOAD (BLDCHK); stub installed at 5C38h
BSAVE_VECTOR                     equ     0F37Ah    ; RAM trampoline: disk-BASIC BSAVE (BSVCHK); entry inside the BLOAD stub
BDOS                             equ     0F37Dh    ; RAM trampoline (jp F331h) for CP/M-style BDOS calls; C = function
BIOS_RDPRIM                      equ     0F380h    ; Read a byte from a primary slot (RAM workspace routine)
BIOS_WRPRIM                      equ     0F385h    ; Write a byte to a primary slot (RAM workspace routine)
RESUME_TO_BASIC                  equ     0F38Bh    ; Resume/return address (a ret in the WRPRIM tail) patched into the caller frame
BIOS_CLPRIM                      equ     0F38Ch    ; Inter-(primary-)slot call (RAM workspace routine)
BIOS_CLPRM1                      equ     0F398h    ; BIOS inter-slot helper (CLPRM1): JP (IX); call it to invoke the routine in IX
BIOS_LINLEN                      equ     0F3B0h    ; Console text width in columns (LINLEN)
BIOS_CNSDFG                      equ     0F3DEh    ; Function-key display flag (CNSDFG); FFh = keys shown
BIOS_LPTPOS                      equ     0F415h    ; Printer head column position (LPTPOS)
BIOS_PRTFLG                      equ     0F416h    ; Output-to-printer flag (PRTFLG); nonzero routes output to LPT
BIOS_CURLIN                      equ     0F41Ch    ; Current BASIC line number (CURLIN); FFFFh in direct mode
INBUF                            equ     0F459h    ; Console line-input buffer the disk-BASIC editor builds/commits (INBUF)
CONSOLE_BUFFER                   equ     0F4D9h    ; Console line-input buffer (CONBUF)
WORK_FCB                         equ     0F568h    ; Disk-BASIC working File Control Block (drive byte then 11-byte name)
WORK_FCB_NAME                    equ     0F569h    ; WORK_FCB name field (WORK_FCB+1); 11-byte filename written by SET_FCB_NAME
FIELD_OFFSET                     equ     0F56Ah    ; FIELD: running sum of field widths (record-buffer offset); overflow -> error 50
WORK_FCB_EXTENT                  equ     0F574h    ; WORK_FCB extent byte (WORK_FCB+0Ch); zeroed before each directory search
SECOND_FCB                       equ     0F579h    ; WORK_FCB+11h: NAME's new-name slot; also stages the AUTOEXEC.BAS FCB
COPY_DEST_SPEC                   equ     0F58Dh    ; COPY target FCB (drive + wildcard name) built by BASIC_COPY (708Fh)
COPY_DEST_NAME                   equ     0F58Eh    ; Name/body field of COPY_DEST_SPEC (+1); filled from the work FCB / parsed name
BASIC_RET_STUB                   equ     0F59Eh    ; pop hl / ret stub built at 5C04h; runs NTSTOP with HL = staged-cmd ptr
DIR_SEARCH_DTA                   equ     0F5B2h    ; DTA buffer for directory searches (BDOS_SEARCH_FIRST/NEXT); COPY's source FCB
SAVED_CMD_SP                     equ     0F5C0h    ; Saved stack pointer the Ctrl-C / error abort restores (BREAK_ABORT)
DATE_INPUT_BUF                   equ     0F5C2h    ; Date-prompt input buffer (BDOS_BUFIN): maxlen, len, then chars at F5C4
COPY_FILE_DATE                   equ     0F5C6h    ; Source FCB date (DIR_SEARCH_DTA+14h); COPY stamps it onto the dest FCB
COPY_FILE_TIME                   equ     0F5C8h    ; Source FCB time (DIR_SEARCH_DTA+16h); COPY stamps it onto the dest FCB
COPY_DEST_FCB                    equ     0F5D7h    ; COPY dest FCB, wildcards expanded from source; DE for BDOS_CREATE (710Bh)
COPY_DEST_DATE                   equ     0F5EBh    ; Dest FCB date field (COPY_DEST_FCB+14h); set from COPY_FILE_DATE before CLOSE
COPY_DEST_TIME                   equ     0F5EDh    ; Dest FCB time field (COPY_DEST_FCB+16h); set from COPY_FILE_TIME before CLOSE
DAC_SAVE                         equ     0F5FCh    ; 8-byte saved copy of BIOS_DAC during the LINE INPUT# FP math (restored 6E50h)
ERRMSG_STAGED                    equ     0F604h    ; Selected error-message text is copied here (16h bytes) for printing
BIOS_TTYPOS                      equ     0F661h    ; Console (teletype) cursor column position (TTYPOS)
BIOS_VALTYP                      equ     0F663h    ; DAC value type (2=int, 3=string, 4=single, 8=double)
BIOS_MEMSIZ                      equ     0F672h    ; Highest address used by the BASIC interpreter (MEMSIZ)
BIOS_STKTOP                      equ     0F674h    ; Top of the BASIC/Z80 stack; SP is reset from here (STKTOP)
BIOS_TXTTAB                      equ     0F676h    ; Start of the BASIC program text (BOTTOM+1)
BIOS_TEMPPT                      equ     0F678h    ; Pointer to the next free temporary string descriptor (TEMPPT)
BIOS_DSCTMP                      equ     0F698h    ; Temporary string descriptor, 3 bytes: len + data pointer (DSCTMP)
BIOS_FRETOP                      equ     0F69Bh    ; Top of free string space (FRETOP)
BIOS_AUTLIN                      equ     0F6ABh    ; BASIC AUTO line-number cell (AUTLIN); INIT reuses it as max sector size
BIOS_SAVSTK                      equ     0F6B1h    ; Saved Z80 SP for error recovery (SAVSTK)
BIOS_VARTAB                      equ     0F6C2h    ; Start of the BASIC variable area
BIOS_STREND                      equ     0F6C6h    ; End of variables/arrays = start of free string space
BIOS_DAC                         equ     0F7F6h    ; Decimal accumulator: BASIC math operand/result (type per BIOS_VALTYP)
BIOS_DAC_INT                     equ     0F7F8h    ; Integer value in DAC (BIOS_DAC+2; valid when BIOS_VALTYP=2)
BIOS_ARG                         equ     0F847h    ; Secondary floating-point accumulator (ARG); paired with BIOS_DAC
BIOS_MAXFIL                      equ     0F85Fh    ; Number of disk-BASIC file I/O buffers (MAXFIL, default 1)
BIOS_FILTAB                      equ     0F860h    ; Pointer to the disk sector buffer reserved in BASIC memory below HIMEM
BIOS_NULBUF                      equ     0F862h    ; Pointer to the null/scratch I/O file buffer (NULBUF)
BIOS_PTRFIL                      equ     0F864h    ; Pointer to the active sequential-file work block (FCB + buffer + I/O state)
BIOS_FILNAM                      equ     0F866h    ; 11-byte FCB-format parsed filename (8.3 name) built by the filename parser
BIOS_NLONLY                      equ     0F87Ch    ; BASIC load-in-progress / sequential file flag (NLONLY); cleared on close/error
BIOS_SAVEND                      equ     0F87Dh    ; BSAVE end address (SAVEND)
BIOS_HOKVLD                      equ     0FB20h    ; Bit 0 = disk system already initialised (INIT re-entry guard)
BIOS_DRVTBL                      equ     0FB21h    ; Per-interface records {drive count, config ID}, 4 interfaces x 2 bytes
INTERFACE_CONFIG                 equ     0FB22h    ; Slot/config field of the BIOS_DRVTBL records (+1); matched in CHAIN_PREV_TIMI
BIOS_HOOKSA                      equ     0FB29h    ; Per-interface H.TIMI chain vectors: 4 x {slot, addr} CALSLT'd on disk interrupt
BIOS_BOTTOM                      equ     0FC48h    ; Lowest address of free RAM (BIOS work var)
BIOS_HIMEM                       equ     0FC4Ah    ; Highest usable RAM address (BIOS HIMEM)
BIOS_FLBMEM                      equ     0FCAEh    ; File-buffer dirty flag (FLBMEM): FFh after a buffered write (6A5Fh)
BIOS_RUNBNF                      equ     0FCBEh    ; BLOAD run/binary flag (RUNBNF): suffix char 'R'=run, 'S'=load to VRAM; 0=normal
BIOS_SAVENT                      equ     0FCBFh    ; BSAVE/BLOAD entry (exec) address (SAVENT)
BIOS_EXPTBL                      equ     0FCC1h    ; Slot-expansion table (EXPTBL); bit7=expanded; EXPTBL-1 = main-BIOS slot
BIOS_SLTTBL                      equ     0FCC5h    ; Mirror of slot 0's secondary-slot-select register (SLTTBL)
BIOS_SLTATR                      equ     0FCC9h    ; Slot attribute table (SLTATR): expansion-ROM init/statement/device flags
BIOS_SLTWRK                      equ     0FD09h    ; Per-slot work area (SLTWRK), 128 bytes
BIOS_PROCNM                      equ     0FD89h    ; Procedure/device name buffer (PROCNM), 16 bytes
BIOS_DEVICE                      equ     0FD99h    ; Device/interface code 0-3 passed to extension-ROM INIT (BIOS var)
BIOS_HTIMI                       equ     0FD9Fh    ; BIOS timer-interrupt hook (H.TIMI)
BIOS_HDSKO                       equ     0FDEFh    ; BASIC expansion hook H.DSKO ("DSKO$"); BIOS call site 7C16h
BIOS_HNAME                       equ     0FDF9h    ; BASIC expansion hook H.NAME ("NAME"); BIOS call site 7C20h
BIOS_HKILL                       equ     0FDFEh    ; BASIC expansion hook H.KILL ("KILL"); BIOS call site 7C25h
BIOS_HCOPY                       equ     0FE08h    ; BASIC expansion hook H.COPY ("COPY"); BIOS call site 7C2Fh
BIOS_HDSKF                       equ     0FE12h    ; BASIC expansion hook H.DSKF ("DSKF"); BIOS call site 7C39h
BIOS_HDSKI                       equ     0FE17h    ; BASIC expansion hook H.DSKI ("DSKI$"); BIOS call site 7C3Eh
BIOS_HLSET                       equ     0FE21h    ; BASIC expansion hook H.LSET ("LSET"); BIOS call site 7C48h
BIOS_HRSET                       equ     0FE26h    ; BASIC expansion hook H.RSET ("RSET"); BIOS call site 7C4Dh
BIOS_HFIEL                       equ     0FE2Bh    ; BASIC expansion hook H.FIEL ("FIELD"); BIOS call site 7C52h
BIOS_HMKI                        equ     0FE30h    ; BASIC expansion hook H.MKI$ ("MKI$"); BIOS call site 7C57h
BIOS_HMKS                        equ     0FE35h    ; BASIC expansion hook H.MKS$ ("MKS$"); BIOS call site 7C5Ch
BIOS_HMKD                        equ     0FE3Ah    ; BASIC expansion hook H.MKD$ ("MKD$"); BIOS call site 7C61h
BIOS_HCVI                        equ     0FE3Fh    ; BASIC expansion hook H.CVI ("CVI"); BIOS call site 7C66h
BIOS_HCVS                        equ     0FE44h    ; BASIC expansion hook H.CVS ("CVS"); BIOS call site 7C6Bh
BIOS_HCVD                        equ     0FE49h    ; BASIC expansion hook H.CVD ("CVD"); BIOS call site 7C70h
BIOS_HGETP                       equ     0FE4Eh    ; BASIC expansion hook H.GETP (locate FCB); BIOS call site 6A93h
BIOS_HNOFO                       equ     0FE58h    ; BASIC expansion hook H.NOFO ("OPEN"); BIOS call site 6AF6h
BIOS_HNULO                       equ     0FE5Dh    ; BASIC expansion hook H.NULO ("OPEN"); BIOS call site 6B0Fh
BIOS_HNTFL                       equ     0FE62h    ; BASIC expansion hook H.NTFL (close I/O buffer 0); BIOS call site 6B3Bh
BIOS_HBINS                       equ     0FE71h    ; BASIC expansion hook H.BINS ("SAVE"/BSAVE); BIOS call site 6BCEh
BIOS_HBINL                       equ     0FE76h    ; BASIC expansion hook H.BINL ("MERGE/LOAD"/BLOAD); BIOS call site 6BD4h
BIOS_HFILE                       equ     0FE7Bh    ; BASIC expansion hook H.FILE ("FILES"); BIOS call site 6C2Fh
BIOS_HDGET                       equ     0FE80h    ; BASIC expansion hook H.DGET ("GET/PUT"); BIOS call site 6C3Bh
BIOS_HFILO                       equ     0FE85h    ; BASIC expansion hook H.FILO (sequential output); BIOS call site 6C51h
BIOS_HINDS                       equ     0FE8Ah    ; BASIC expansion hook H.INDS (sequential input); BIOS call site 6C79h
BIOS_HLOC                        equ     0FE99h    ; BASIC expansion hook H.LOC ("LOC"); BIOS call site 6D0Fh
BIOS_HLOF                        equ     0FE9Eh    ; BASIC expansion hook H.LOF ("LOF"); BIOS call site 6D20h
BIOS_HEOF                        equ     0FEA3h    ; BASIC expansion hook H.EOF ("EOF"); BIOS call site 6D33h
BIOS_HBAKU                       equ     0FEADh    ; BASIC expansion hook H.BAKU ("LINE INPUT#"); BIOS call site 6E36h
BIOS_HPARD                       equ     0FEB2h    ; BASIC expansion hook H.PARD (parse device name); BIOS call site 6F15h
BIOS_HNODE                       equ     0FEB7h    ; BASIC expansion hook H.NODE (parse device name); BIOS call site 6F33h
BIOS_HPOSD                       equ     0FEBCh    ; BASIC expansion hook H.POSD (parse device name); BIOS call site 6F37h
BIOS_HRUNC                       equ     0FECBh    ; BASIC expansion hook H.RUNC (run-clear); BIOS call site 629Ah
BIOS_HCLEA                       equ     0FED0h    ; BASIC expansion hook H.CLEA (CLEAR statement); BIOS call site 62A1h
BIOS_HLOPD                       equ     0FED5h    ; BIOS H.LOPD hook slot; patched by INSTALL_LOPD_HOOK
BIOS_HSTKE                       equ     0FEDAh    ; BASIC expansion hook H.STKE (stack reset); BIOS call site 62F0h
BIOS_HERRP                       equ     0FEFDh    ; BASIC expansion hook H.ERRP (error handler); BIOS call site 40DCh
BIOS_HISMI                       equ     0FF7Fh    ; BASIC expansion hook H.ISMI (interpreter main loop); BIOS call site 51C3h
BIOS_HPHYD                       equ     0FFA7h    ; BASIC expansion hook H.PHYD (PHYDIO standard routine); BIOS call site 148Ah
BIOS_HFORM                       equ     0FFACh    ; BASIC expansion hook H.FORM (FORMAT standard routine); BIOS call site 148Eh
BIOS_EXTBIO                      equ     0FFCAh    ; Extended-BIOS hook (EXTBIO); DISINT/ENAINT follow, all seeded ret by INIT
BIOS_DISINT                      equ     0FFCFh    ; Disable-interrupt hook (workspace routine) called around disk timing
BIOS_ENAINT                      equ     0FFD4h    ; Enable-interrupt hook (workspace routine) called around disk timing
SUBSLOT_SELECT                   equ     0FFFFh    ; Secondary slot-select register (expanded-slot mirror)

DRVWB_OFFSET_MOTOR_TIMER         equ     00000h    ; +0  motor-off countdown (78h reload; FFh = keep motor on)
DRVWB_OFFSET_MEDIA_VALID0        equ     00001h    ; +1  drive-0 media-valid countdown (3Ch reload)
DRVWB_OFFSET_MEDIA_VALID1        equ     00002h    ; +2  drive-1 media-valid countdown
DRVWB_OFFSET_SIDE                equ     00003h    ; +3  current head/side (0/1), toggled on side change
DRVWB_OFFSET_TRACK_SIDE0         equ     00004h    ; +4  cached FDC track for side 0
DRVWB_OFFSET_TRACK_SIDE1         equ     00005h    ; +5  cached FDC track for side 1
DRVWB_OFFSET_CUR_DRIVE           equ     00006h    ; +6  last-selected physical drive (single-drive swap check)
DRVWB_OFFSET_MEDIA_FLAGS         equ     00007h    ; +7  bit7=0-based sectors (7Ch/7Dh media), bit0=readback-after-write
DRVWB_OFFSET_IO_FLAGS            equ     00008h    ; +8  bit0 = write/format in-progress flag
DRVWB_OFFSET_MEDIA_DESC          equ     00009h    ; +9  media descriptor byte (F8h-FFh, or 7Ch/7Dh)
FMT_OFFSET_BPB                   equ     00000h    ; +0  BPB template pointer (dw; boot-sector layout)
FMT_OFFSET_BPB_HI                equ     00001h    ; +1  BPB template pointer, high byte
FMT_OFFSET_MEDIA                 equ     00002h    ; +2  media descriptor (FCh/FDh/F8h/F9h)
FMT_OFFSET_TOTAL_SEC             equ     00003h    ; +3  total sector count (dw)
FMT_OFFSET_TOTAL_SEC_HI          equ     00004h    ; +4  total sector count, high byte
FMT_OFFSET_TRACK_IMG             equ     00005h    ; +5  track-image buffer pointer (dw; sector buffer+20h)
FMT_OFFSET_TRACK_IMG_HI          equ     00006h    ; +6  track-image buffer pointer, high byte
FMT_OFFSET_SECTOR                equ     00007h    ; +7  first sector number of the track (from SETUP_DRIVE_SECTOR)
FMT_OFFSET_RETRY                 equ     00008h    ; +8  write-track retry counter (reload 5)
FMT_OFFSET_SIDE                  equ     00009h    ; +9  side/head being formatted (0/1)
ERROR_SYNTAX_ERROR               equ     00002h    ; "Syntax error"
ERROR_ILLEGAL_FUNCTION_CALL      equ     00005h    ; "Illegal function call"
ERROR_OUT_OF_MEMORY              equ     00007h    ; "Out of memory"
ERROR_TYPE_MISMATCH              equ     0000Dh    ; "Type mismatch"
ERROR_STRING_FORMULA_TOO_COMPLEX equ     00010h    ; "String formula too complex"
ERROR_FIELD_OVERFLOW             equ     00032h    ; "FIELD overflow"
ERROR_BAD_FILE_NUMBER            equ     00034h    ; "Bad file number"
ERROR_FILE_NOT_FOUND             equ     00035h    ; "File not found"
ERROR_FILE_ALREADY_OPEN          equ     00036h    ; "File already open"
ERROR_INPUT_PAST_END             equ     00037h    ; "Input past end"
ERROR_BAD_FILE_NAME              equ     00038h    ; "Bad file name"
ERROR_FILE_NOT_OPEN              equ     0003Bh    ; "File not OPEN"
BDOS_FN_OPEN_FILE                equ     0000Fh    ; MSX-DOS/CP/M BDOS function 0Fh: Open File (FCB)
BDOS_FN_DIRECT_INPUT             equ     00007h    ; BDOS function 07h: direct console input, no echo (_DIRIN)
BDOS_FN_STRING_OUTPUT            equ     00009h    ; BDOS function 09h: print $-terminated string (_STROUT)
BDOS_FN_SET_DTA                  equ     0001Ah    ; BDOS function 1Ah: set disk transfer address (_SETDTA)
BDOS_FN_RANDOM_BLOCK_READ        equ     00027h    ; BDOS function 27h: random block read via FCB (_RDBLK)
DOS_CMD_ENTRY_POINT              equ     00100h    ; MSX-DOS TPA program entry (loaded command runs from 0100h)
FCB_OFFSET_DRIVE                 equ     00000h    ; +0  DR: drive
FCB_OFFSET_FILENAME              equ     00001h    ; +1  F1-F8: filename (8)
FCB_OFFSET_FILETYPE              equ     00009h    ; +9  T1-T3: filetype (3)
FCB_OFFSET_EXTENT                equ     0000Ch    ; +12 EX: extent
FCB_OFFSET_ATTRIB                equ     0000Dh    ; +13 S1: file attribute
FCB_OFFSET_EXTENT_HIGH           equ     0000Eh    ; +14 S2: extent high / record-size low
FCB_OFFSET_RECORD_COUNT          equ     0000Fh    ; +15 RC: record count / record-size high
FCB_OFFSET_FILESIZE              equ     00010h    ; +16 file size (4)
FCB_OFFSET_DATE                  equ     00014h    ; +20 date (2)
FCB_OFFSET_TIME                  equ     00016h    ; +22 time (2)
FCB_OFFSET_DEVICE                equ     00018h    ; +24 device code
FCB_OFFSET_DIRENTRY              equ     00019h    ; +25 directory-entry number
FCB_OFFSET_START_CLUSTER         equ     0001Ah    ; +26 start cluster (2)
FCB_OFFSET_CURRENT_CLUSTER       equ     0001Ch    ; +28 current cluster (2)
FCB_OFFSET_CURRENT_REL_CLUSTER   equ     0001Eh    ; +30 current relative cluster (2)
FCB_OFFSET_CURRENT_RECORD        equ     00020h    ; +32 CR: record in extent
FCB_OFFSET_RANDOM_RECORD         equ     00021h    ; +33 R0-R2 random access record (3, +R3)
DPB_OFFSET_DRIVE                 equ     00000h    ; +0  drive number
DPB_OFFSET_MEDIA                 equ     00001h    ; +1  media descriptor (F8h-FFh)
DPB_OFFSET_SECTOR_SIZE           equ     00002h    ; +2  bytes per sector (word)
DPB_OFFSET_DIRMSK                equ     00004h    ; +4  directory mask (SECSIZ/32 - 1)
DPB_OFFSET_DIRSHFT               equ     00005h    ; +5  directory shift
DPB_OFFSET_CLUSMSK               equ     00006h    ; +6  cluster mask (sectors/cluster - 1)
DPB_OFFSET_CLUSSHFT              equ     00007h    ; +7  cluster shift
DPB_OFFSET_FIRST_FAT             equ     00008h    ; +8  first FAT sector (word)
DPB_OFFSET_NUM_FATS              equ     0000Ah    ; +10 number of FATs
DPB_OFFSET_DIR_ENTRIES           equ     0000Bh    ; +11 number of directory entries (MAXENT)
DPB_OFFSET_FIRST_DATA            equ     0000Ch    ; +12 first data sector (FIRREC, word)
DPB_OFFSET_MAX_CLUSTER           equ     0000Eh    ; +14 max cluster number (word)
DPB_OFFSET_FAT_SIZE              equ     00010h    ; +16 sectors per FAT
DPB_OFFSET_FIRST_DIR             equ     00011h    ; +17 first directory sector (word)
DPB_OFFSET_FAT_BUFFER            equ     00013h    ; +19 pointer to drive's FAT buffer (word)
DIRENTRY_OFFSET_ATTRIB           equ     0000Bh    ; +11 file attribute byte (bit7=read-only, etc.)
ERROR_BAD_FAT                    equ     0003Ch    ; "Bad FAT"
ERROR_BAD_FILE_MODE              equ     0003Dh    ; "Bad file mode"
ERROR_BAD_DRIVE_NAME             equ     0003Eh    ; "Bad drive name"
ERROR_BAD_SECTOR_NUMBER          equ     0003Fh    ; "Bad sector number"
ERROR_FILE_STILL_OPEN            equ     00040h    ; "File still open"
ERROR_FILE_ALREADY_EXISTS        equ     00041h    ; "File already exists"
ERROR_DISK_FULL                  equ     00042h    ; "Disk full"
ERROR_TOO_MANY_FILES             equ     00043h    ; "Too many files"
ERROR_DISK_WRITE_PROTECTED       equ     00044h    ; "Disk write protected"
ERROR_DISK_IO_ERROR              equ     00045h    ; "Disk I/O error"
ERROR_DISK_OFFLINE               equ     00046h    ; "Disk offline"
ERROR_RENAME_ACROSS_DISK         equ     00047h    ; "Rename across disk"
FDC_CMD_RESTORE                  equ     00001h    ; Type I Restore (seek track 0), step rate r=01
FDC_CMD_SEEK                     equ     00011h    ; Type I Seek (to track in data reg), step rate r=01
FDC_CMD_READ_SECTOR              equ     00080h    ; Type II Read Sector (m=0); side-compare flags OR'd in
FDC_CMD_WRITE_SECTOR             equ     000A0h    ; Type II Write Sector (m=0); side-compare flags OR'd in
FDC_CMD_FORCE_INT                equ     000D0h    ; Type IV Force Interrupt, I3-I0=0 (terminate, no INTRQ)
FDC_CMD_STEP_IN                  equ     00051h    ; Type I Step-in with track update (T=1), step rate r=01
FDC_CMD_WRITE_TRACK              equ     000F4h    ; Type III Write Track (F0h) + E settle flag; format a track
FMT_GAP                          equ     0004Eh    ; Gap/filler byte
FMT_SYNC_A1                      equ     000F5h    ; Sync: write A1 with missing clock, reset CRC
FMT_SYNC_C2                      equ     000F6h    ; Sync: write C2 with missing clock (index)
FMT_WRITE_CRC                    equ     000F7h    ; Generate and write the 2 CRC bytes
FMT_INDEX_MARK                   equ     000FCh    ; Index Address Mark
FMT_ID_MARK                      equ     000FEh    ; ID Address Mark
FMT_DATA_MARK                    equ     000FBh    ; Data Address Mark
FMT_SECTOR_SIZE_CODE             equ     00002h    ; ID-field size code N=2 -> 128<<2 = 512-byte sectors
SECTOR_SIZE                      equ     00200h    ; Disk sector size in bytes (512)
FMT_FILL_BYTE                    equ     00040h    ; New-sector data fill byte written during format
FDC_ST_BUSY                      equ     00001h    ; WD179x status bit 0 = command in progress
FAT12_EOF                        equ     00FF7h    ; sbc comparison base; cluster > 0FF7h (i.e. 0FF8h-0FFFh) is end-of-chain
FAT12_EOF_MARK                   equ     00FFFh    ; FAT12 end-of-chain value written to the last cluster of a file
MEDIA_40SS                       equ     000FCh    ; Media descriptor: 40 tracks, single-sided (180 KB)
MEDIA_40DS                       equ     000FDh    ; Media descriptor: 40 tracks, double-sided (360 KB)
MEDIA_80SS                       equ     000F8h    ; Media descriptor: 80 tracks, single-sided (360 KB)
MEDIA_80DS                       equ     000F9h    ; Media descriptor: 80 tracks, double-sided (720 KB)
MEDIA_80SS_8                     equ     000FAh    ; Media descriptor: 80 tracks, single-sided, 8 sectors/track
MEDIA_80DS_8                     equ     000FBh    ; Media descriptor: 80 tracks, double-sided, 8 sectors/track
MEDIA_40SS_8                     equ     000FEh    ; Media descriptor: 40 tracks, single-sided, 8 sectors/track
MEDIA_40DS_8                     equ     000FFh    ; Media descriptor: 40 tracks, double-sided, 8 sectors/track
DAYS_PER_4YR                     equ     005B5h    ; Days in a 4-year leap cycle (1461 = 3*365 + 366)
BIOS_CHSNS                       equ     0009Ch    ; Sense keyboard buffer status (Z = empty)
BIOS_CHGET                       equ     0009Fh    ; Wait for and read a character from the keyboard
BIOS_BREAKX                      equ     000B7h    ; Test the Ctrl-STOP key directly (CY = pressed)
BIOS_CALBAS                      equ     00159h    ; Inter-slot call into the BASIC interpreter ROM (routine in IX)
RTC_REG_SELECT                   equ     000B4h    ; RP-5C01 clock-chip register-select port
RTC_DATA                         equ     000B5h    ; RP-5C01 clock-chip data port (4-bit registers)
RTC_REG_12_24_SELECT             equ     0000Ah    ; MODE01 reg Ah: 12/24-hour select (D0=1 -> 24h, D1=PM)
RTC_REG_MODE                     equ     0000Dh    ; reg Dh: MODE register (D3=TimerEN D2=AlarmEN D1=M1 D0=M0)
RTC_REG_TEST                     equ     0000Eh    ; reg Eh: TEST register (write-only)
RTC_REG_RESET                    equ     0000Fh    ; reg Fh: RESET controller (D0 alarm, D1 divider, D2 16Hz, D3 1Hz)
RTC_MODE_ALARM_EN                equ     00004h    ; MODE reg D2: alarm-output enable
RTC_MODE_TIMER_EN                equ     00008h    ; MODE reg D3: timer enable (1=counting runs, 0=stopped)
RTC_RESET_DIVIDER                equ     00002h    ; RESET reg D1: reset sub-second divider stages
BIOS_KILBUF                      equ     00156h    ; Clear the keyboard buffer
BIOS_SNSMAT                      equ     00141h    ; Read one row of the keyboard matrix
BIOS_RDSLT                       equ     0000Ch    ; Read a byte from another slot (A=slot, HL=addr)
BIOS_IDBYT0                      equ     0002Bh    ; Main-ROM ID byte 0: bits 4-6 date format, 0-3 charset (IDBYT0)
BIOS_CHAR_16                     equ     00034h    ; Main-ROM double-byte char header ranges, 4 bytes (CHAR_16)
BIOS_OUTDO                       equ     00018h    ; Output A to the current device (rst-callable)
BIOS_DCOMPR                      equ     00020h    ; Compare HL vs DE (rst-callable)
BIOS_CALLF                       equ     00030h    ; Inter-slot call: inline slot byte + word address follow (rst-callable)
BIOS_WRSLT                       equ     00014h    ; Write a byte to another slot (A=slot, HL=addr, E=data)
BIOS_LDIRMV                      equ     00059h    ; Block transfer from VRAM to memory
BIOS_LDIRVM                      equ     0005Ch    ; Block transfer from memory to VRAM
BIOS_CKCNTC                      equ     000BDh    ; Check the Ctrl-STOP key (BASIC)
BIOS_ERAFNK                      equ     000CCh    ; Erase the function-key display
BIOS_TOTEXT                      equ     000D2h    ; Force the screen back to text mode
BIOS_PHYDIO                      equ     00144h    ; Physical disk sector I/O
BIOS_CALSLT                      equ     0001Ch    ; Inter-slot call; routine address in IX, slot in IYH
BIOS_CHPUT                       equ     000A2h    ; Console character output (char in A)
BIOS_LPTOUT                      equ     000A5h    ; Printer character output (char in A)
BASIC_NEWSTT                     equ     04601h    ; NEWSTT: run the next BASIC statement (redbook HNEWS 4601h)
BASIC_GETUINT                    equ     05432h    ; Convert the DAC float to an unsigned integer in DE (disk840620 GETUI)
BASIC_RUN_LOADED                 equ     0739Ah    ; Quit loading and start executing the program (disk840620 M739A)
BASIC_FINPRT                     equ     04AFFh    ; PRINT-statement finalize (redbook HFINP 4AFFh)
BASIC_CRDO                       equ     07328h    ; CRDO: output CR then LF (redbook HCRDO 7328h)
BASIC_ERROR                      equ     0406Fh    ; ERROR: raise a BASIC error, code in E (redbook HERRO 406Fh)
BASIC_GETBYT                     equ     0521Ch    ; Evaluate an operand to a byte 0-255 (redbook 521Ch)
BASIC_GETYPR                     equ     05597h    ; Get the type of the value in DAC (redbook GETYPR 5597h)
BASIC_PTRGET                     equ     05EA4h    ; Variable search: locate/create a variable (redbook 5EA4h)
BASIC_FRMEVL                     equ     04C64h    ; Expression Evaluator (redbook 4C64h)
BASIC_FRESTR                     equ     067D0h    ; Free a string descriptor's storage (redbook 67D0h)
BASIC_GETINT                     equ     0542Fh    ; Evaluate an operand to 0-65535 in BC (redbook 542Fh)
BASIC_GET_FILESPEC               equ     06A0Eh    ; Analyze a filespec/device argument (redbook 6A0Eh)
BASIC_OPEN_BUF0                  equ     06AFAh    ; Open I/O buffer 0 (redbook 6AFAh)
BASIC_CLOSE_BUFFERS              equ     06C1Ch    ; Close all I/O buffers (redbook 6C1Ch)
BASIC_EVAL_ADDR                  equ     06F0Bh    ; Evaluate the next argument as an address/integer (redbook 6F0Bh)
BASIC_GET_FCB                    equ     06A6Dh    ; Evaluate an I/O buffer number and locate its FCB (redbook 6A6Dh)
BASIC_STRCPY                     equ     0668Eh    ; Check string space, copy a string to the string area (redbook 668Eh)
BASIC_EVAL_STRING                equ     04C5Fh    ; Evaluate a string operand (redbook 4C5Fh)
BASIC_FRCBYTE                    equ     0521Fh    ; Convert the DAC value to a single-byte integer (redbook 521Fh)
BASIC_MAKINT                     equ     02F99h    ; Place an integer in DAC (redbook 2F99h)
BASIC_FMULS                      equ     0325Ch    ; Single-precision multiply (redbook 325Ch)
BASIC_FRCDBL                     equ     03042h    ; Convert the operand to double precision (redbook 3042h)
BASIC_MOVE_TO_VAR                equ     02EF3h    ; Copy the DAC value/descriptor to a variable (redbook 2EF3h)
BASIC_DSUB                       equ     0268Ch    ; Double-precision subtract: DAC - ARG -> DAC (redbook 268Ch)
BASIC_DDIV                       equ     0289Fh    ; Double-precision divide (redbook 289Fh)
BASIC_DADD                       equ     0269Ah    ; Double-precision add: DAC + ARG -> DAC (redbook 269Ah)
BASIC_VMOVAD                     equ     02F08h    ; Copy operand ARG -> DAC (redbook VMOVAD 2F05h, +3 entry)
BASIC_VMOVMA                     equ     02F10h    ; Copy operand DAC -> ARG (redbook VMOVMA 2F0Dh, +3 entry)
BASIC_INT                        equ     030D1h    ; Integer part of DAC (redbook INT 30CFh, +2 entry)
BASIC_STRINI                     equ     06627h    ; Check String Storage space for a string of given length (redbook 6627h)
BASIC_RELINK                     equ     04253h    ; Recompute program-line links after an edit (redbook 4253h)
BASIC_UNLINK                     equ     054F7h    ; Convert program-text pointers back to line-number operands (redbook 54F7h)
BASIC_EVAL_INT_ARG               equ     04756h    ; Evaluate an operand to an integer (redbook 4756h; e.g. CLEAR string-space)
BASIC_EVAL_OPERAND               equ     0521Bh    ; Evaluate an operand (redbook 521Bh; SPC/TAB count, buffer number)
BASIC_CHRGTR                     equ     04666h    ; CHRGTR: advance the BASIC text pointer, read the next char (redbook 4666h)
BASIC_CLOSE_BUF                  equ     06B24h    ; Close I/O buffer(s) (redbook 6B24h)
BASIC_CONV_TYPE                  equ     0517Ah    ; Convert DAC to match a variable's type (redbook 517Ah)
BASIC_CRLF                       equ     07323h    ; Issue CR,LF (redbook 7323h)
BASIC_START_SKIP_ROMPRG          equ     07D17h    ; Continue BASIC start, skip ROM BASIC programs (M7D17)
BASIC_INITSCREEN_PTR             equ     07D2Fh    ; Main-ROM cell holding the init-screen routine addr (M7D2F)
BASIC_INIT_SCREEN                equ     07D31h    ; BASIC init screen without INITXT/CNSDFG (M7D31)
BASIC_START_ROM_PROGRAM          equ     07E14h    ; Start the MSX-BASIC program found in a ROM (M7E14)
BASIC_EXEC_STATEMENT             equ     04173h    ; Execute the BASIC statement text at HL (NTSTOP)
BASIC_FLOAT_UHL                  equ     046FFh    ; Float unsigned HL into DAC (single); LOF/LOC 32-bit build
BIOS_VOICEC_QSIZE                equ     0F968h    ; PLAY voice-C queue size cell (CQ Size, redbook F968h)
TOKEN_BASIC_FN_PREFIX            equ     000FFh    ; FFh prefix for function tokens (CVI/MKI$/...)
TOKEN_BASIC_CLEAR                equ     00092h    ; CLEAR statement token
TOKEN_BASIC_EQ                   equ     000EFh    ; '=' operator token
TOKEN_BASIC_TO                   equ     000D9h    ; TO token
Z80_LD_A                         equ     0003Eh    ; Z80 `ld a,n` opcode (3Eh)
Z80_JP                           equ     000C3h    ; Z80 `jp nn` opcode (C3h)
Z80_RET                          equ     000C9h    ; Z80 `ret` opcode (C9h)
Z80_IN_A_N                       equ     000DBh    ; Z80 `in a,(n)` opcode (DBh)
Z80_JR_C                         equ     00038h    ; Z80 `jr c,e` opcode (38h)
VALTYP_STRING                    equ     00003h    ; BIOS_VALTYP code for a string result (DAC+2 = descriptor pointer)
PAGE0_SLOT_STUB_L                equ     00046h    ; SSLOTL sub-entry of PAGE0_SLOT_STUB (out A8h; FFFFh reg from L)
PAGE0_SLOT_STUB_E                equ     0004Bh    ; SSLOTE sub-entry of PAGE0_SLOT_STUB (out A8h; FFFFh reg from E)
RST38_SAVED_SP                   equ     06366h    ; RST 38h saved SP (self-mod ld sp operand at 6365h); nonzero = in progress
EVAL_ADDR_FP_RESUME              equ     06E41h    ; alt entry mid ld de,6053h (ld h,b; FMULS); BAKUPT_FRAME_SLOT return target
Z80_OR                           equ     000F6h    ; Z80 `or n` opcode (F6h)
Z80_LD_BC                        equ     00001h    ; Z80 `ld bc,nn` opcode (01h); 1-byte overlap absorber
Z80_LD_DE                        equ     00011h    ; Z80 `ld de,nn` opcode (11h); 1-byte overlap absorber
Z80_LD_HL                        equ     00021h    ; Z80 `ld hl,nn` opcode (21h); 1-byte overlap absorber
CHAR_CONTROL_C                   equ     00003h    ; Ctrl-C abort key code
CHAR_BELL                        equ     00007h    ; bell / beep control code
CHAR_BS                          equ     00008h    ; backspace
CHAR_TAB                         equ     00009h    ; horizontal tab
CHAR_LF                          equ     0000Ah    ; line feed
CHAR_HOME                        equ     0000Bh    ; cursor home (VT)
CHAR_FF                          equ     0000Ch    ; form feed / clear screen
CHAR_CONTROL_N                   equ     0000Eh    ; Ctrl-N: printer echo off
CHAR_CONTROL_P                   equ     00010h    ; Ctrl-P: printer echo on
CHAR_CONTROL_S                   equ     00013h    ; Ctrl-S: pause output until a key
CHAR_CURSOR_RIGHT                equ     0001Ch    ; cursor right
CHAR_CURSOR_LEFT                 equ     0001Dh    ; cursor left
CHAR_DEL                         equ     0007Fh    ; delete
CHAR_CR                          equ     0000Dh    ; carriage return
CHAR_EOF                         equ     0001Ah    ; CP/M text end-of-file marker (Ctrl-Z)
CHAR_SPACE                       equ     00020h    ; space
DELETED_MARK                     equ     000E5h    ; deleted directory entry: first filename byte
Z80_RST_30                       equ     000F7h    ; Z80 `rst 30h` opcode (F7h); CALLF inter-slot call entry
Z80_POP_HL                       equ     000E1h    ; Z80 `pop hl` opcode (E1h)
ASCII_SPACE                      equ     00020h    ; ASCII space (20h)
BIOS_ENASLT                      equ     00024h    ; Enable a slot in a page (A=slot, H=page address)

        ; EMPTY_FCB name, pad
        ; An 11-byte FCB filename followed by `pad` zero bytes (the zeroed
        ; remainder of the File Control Block).
        macro EMPTY_FCB name, pad
                db      name
                rept    pad
                db      0
                endr
        endm

        ; DAYS_IN_A_YEAR a, b
        ; One YEAR_DAYS_TABLE entry: days/year split as a + b (a=200) so each
        ; half fits in a byte for the byte-wise SUB_DAYS_TABLE / SUM_DAYS_TABLE.
        macro DAYS_IN_A_YEAR a, b
                db      a, b
        endm

        db      "AB"            ; magic                        ;#4000: 41 42
        dw      INIT_DISK_ROM   ; INIT  — cold-start entry, installs disk driver ;#4002: 6F 57
        dw      STATEMENT_HANDLER ; STATEMENT — disk-BASIC statement handler ;#4004: 76 65
        dw      0               ; DEVICE — expansion-device handler (unused) ;#4006: 00 00
        dw      0               ; TEXT  — BASIC program pointer (unused) ;#4008: 00 00
        dw      0               ; reserved                     ;#400A: 00 00
        dw      0               ; reserved                     ;#400C: 00 00
        dw      0               ; reserved                     ;#400E: 00 00

ENTRY_DSKIO:
        ; Cartridge-header disk-driver entry: public DSKIO hook (sector read/write)
        ; Original label: DKRWEN; -DSKIO at 4011h (overlapping entry)
        jp      DSKIO                                          ;#4010: C3 95 74

ENTRY_DSKCHG:
        ; Cartridge-header disk-driver entry: public DSKCHG hook (disk-change test)
        ; Original label: DKCHGE; -DSKCHG at 4014h (overlapping entry)
        jp      DSKCHG                                         ;#4013: C3 98 74

ENTRY_GETDPB:
        ; Cartridge-header disk-driver entry: public GETDPB hook (Drive Parameter Block)
        ; Original label: GTDPBE; -GETDPB at 4017h (overlapping entry)
        jp      GETDPB                                         ;#4016: C3 9B 74

ENTRY_CHOICE:
        ; Cartridge-header disk-driver entry: public CHOICE hook (format-options string)
        ; Original label: CHOIEN; -CHOICE at 401Ah (overlapping entry)
        jp      CHOICE                                         ;#4019: C3 9E 74

ENTRY_DSKFMT:
        ; Cartridge-header disk-driver entry: public DSKFMT hook (format a disk)
        ; Original label: DKFMTE; -DSKFMT at 401Dh (overlapping entry)
        jp      DSKFMT                                         ;#401C: C3 A1 74

ENTRY_DRVOFF:
        ; Cartridge-header disk-driver entry: public DRVOFF hook (drive motors off)
        ; Original label: MTOFFE; -MTOFF at 4020h (overlapping entry)
        jp      DRVOFF                                         ;#401F: C3 A4 74

ENTRY_BASIC:
        ; Header entry (BASENT): jump into MSX-BASIC (5B35h) when the DOS loader gives up
        ; Original label: BASENT
        jp      START_BASIC                                    ;#4022: C3 35 5B
        scf                                                    ;#4025: 37
ENTRY_FORMAT_CF:
        ; Format entry keeping the caller's carry (NC = allocate a work area)
        jp      FORMAT_COMMAND                                 ;#4026: C3 AC 60

ENTRY_STOP_DRIVES:
        ; Kernel "stop all disks" entry: jp STOP_ALL_DRIVES
        jp      STOP_ALL_DRIVES                                ;#4029: C3 14 62
        nop                                                    ;#402C: 00

GET_INTERFACE_CONFIG:
        ; Header API entry: jump to the per-slot disk-config reader
        ; Original label: GETSLO
        jp      GET_INTERFACE_CONFIG_BODY                      ;#402D: C3 AE 5F

GET_DOS_BOTTOM:
        ; Kernel $INIT entry (ABI-pinned 4030h): HL = MSX-DOS bottom (DOSHIM)
        ; Original label: $INIT
        ld      hl,(WORK_ALLOC_PTR)                            ;#4030: 2A 4B F3
        ret                                                    ;#4033: C9

CHECK_BREAK:
        ; Poll Ctrl-STOP (BREAKX); on break, queue a Ctrl-C (03h) key
        ; Original label: $$BIOS, $STAT
        push    ix                                             ;#4034: DD E5
        ld      ix,BIOS_BREAKX                                 ;#4036: DD 21 B7 00
        call    CALL_ROM_SLOT                                  ;#403A: CD AB 40
        pop     ix                                             ;#403D: DD E1
        jr      nc,PEEK_KEY                                    ;#403F: 30 0A
        ld      a,CHAR_CONTROL_C                               ;#4041: 3E 03
        ld      (KEY_PENDING_FLAG),a                           ;#4043: 32 36 F3
        ld      (KEY_PENDING_CHAR),a                           ;#4046: 32 37 F3
        and     a                                              ;#4049: A7
        ret                                                    ;#404A: C9

PEEK_KEY:
        ; Non-blocking: return the pending key or sense+read one (CHSNS/CHGET)
        ld      a,(KEY_PENDING_FLAG)                           ;#404B: 3A 36 F3
        and     a                                              ;#404E: A7
        ld      a,(KEY_PENDING_CHAR)                           ;#404F: 3A 37 F3
        ret     nz                                             ;#4052: C0
        push    ix                                             ;#4053: DD E5
        ld      ix,BIOS_CHSNS                                  ;#4055: DD 21 9C 00
        call    CALL_ROM_SLOT                                  ;#4059: CD AB 40
        pop     ix                                             ;#405C: DD E1
        ret     z                                              ;#405E: C8
        ld      a,0FFh                                         ;#405F: 3E FF
        ld      (KEY_PENDING_FLAG),a                           ;#4061: 32 36 F3
        push    ix                                             ;#4064: DD E5
        ld      ix,BIOS_CHGET                                  ;#4066: DD 21 9F 00
        call    CALL_ROM_SLOT                                  ;#406A: CD AB 40
        pop     ix                                             ;#406D: DD E1
        ld      (KEY_PENDING_CHAR),a                           ;#406F: 32 37 F3
        push    bc                                             ;#4072: C5
        ld      b,0                                            ;#4073: 06 00
        inc     b                                              ;#4075: 04
        pop     bc                                             ;#4076: C1
        ret                                                    ;#4077: C9

CALL_CHGET:
        ; Return the pushed-back key (KEY_PENDING_*) or BIOS CHGET
        ; Original label: $IN
        push    hl                                             ;#4078: E5
        ld      hl,KEY_PENDING_FLAG                            ;#4079: 21 36 F3
        xor     a                                              ;#407C: AF
        cp      (hl)                                           ;#407D: BE
        ld      (hl),a                                         ;#407E: 77
        inc     hl                                             ;#407F: 23
        ld      a,(hl)                                         ;#4080: 7E
        pop     hl                                             ;#4081: E1
        ret     nz                                             ;#4082: C0
        push    ix                                             ;#4083: DD E5
        ld      ix,BIOS_CHGET                                  ;#4085: DD 21 9F 00
        call    CALL_ROM_SLOT                                  ;#4089: CD AB 40
        pop     ix                                             ;#408C: DD E1
        ret                                                    ;#408E: C9

CALL_CHPUT:
        ; Output char in A via main-ROM CHPUT (inter-slot)
        ; Original label: $OUT
        push    ix                                             ;#408F: DD E5
        ld      ix,BIOS_CHPUT                                  ;#4091: DD 21 A2 00
        call    CALL_ROM_SLOT                                  ;#4095: CD AB 40
        pop     ix                                             ;#4098: DD E1
        ret                                                    ;#409A: C9

CALL_LPTOUT:
        ; Output char in A via main-ROM LPTOUT (inter-slot)
        ; Original label: $PRINT
        push    ix                                             ;#409B: DD E5
        ld      ix,BIOS_LPTOUT                                 ;#409D: DD 21 A5 00
        call    CALL_ROM_SLOT                                  ;#40A1: CD AB 40
        pop     ix                                             ;#40A4: DD E1
        ret                                                    ;#40A6: C9

BDOS_TERMINATE:
        ; BDOS fn 00h: terminate the program
        ; Original label: JREADY
        ld      ix,CALL_LPTOUT                                 ;#40A7: DD 21 9B 40
CALL_ROM_SLOT:
        ; Inter-slot call of main-BIOS routine in IX (slot from EXPTBL)
        ; Original label: CALROM
        push    iy                                             ;#40AB: FD E5
        ld      iy,(BIOS_EXPTBL-1)                             ;#40AD: FD 2A C0 FC
        call    BIOS_CALSLT                                    ;#40B1: CD 1C 00
        ei                                                     ;#40B4: FB
        pop     iy                                             ;#40B5: FD E1
        ret                                                    ;#40B7: C9

CHECK_CLOCK:
        ; Probe for the RP-5C01 clock via ports B4h/B5h; set CLOCK_PRESENT (CHKCLK)
        ; Original label: CHKCLK
        ld      a,RTC_REG_MODE                                 ;#40B8: 3E 0D
        out     (RTC_REG_SELECT),a                             ;#40BA: D3 B4
        ld      a,0Ah                                          ;#40BC: 3E 0A
        out     (RTC_DATA),a                                   ;#40BE: D3 B5
        xor     a                                              ;#40C0: AF
        out     (RTC_REG_SELECT),a                             ;#40C1: D3 B4
        ld      b,0Fh                                          ;#40C3: 06 0F
CLOCK_PROBE_LOOP:
        ; Write/read-back each RTC nibble to detect the clock
        in      a,(RTC_DATA)                                   ;#40C5: DB B5
        and     0Fh                                            ;#40C7: E6 0F
        xor     b                                              ;#40C9: A8
        out     (RTC_DATA),a                                   ;#40CA: D3 B5
        ld      c,a                                            ;#40CC: 4F
        nop                                                    ;#40CD: 00
        in      a,(RTC_DATA)                                   ;#40CE: DB B5
        and     0Fh                                            ;#40D0: E6 0F
        cp      c                                              ;#40D2: B9
        ret     nz                                             ;#40D3: C0
        xor     b                                              ;#40D4: A8
        out     (RTC_DATA),a                                   ;#40D5: D3 B5
        djnz    CLOCK_PROBE_LOOP                               ;#40D7: 10 EC
        ld      a,0FFh                                         ;#40D9: 3E FF
        ld      (CLOCK_PRESENT),a                              ;#40DB: 32 38 F3
        ld      a,RTC_REG_MODE                                 ;#40DE: 3E 0D
        out     (RTC_REG_SELECT),a                             ;#40E0: D3 B4
        ld      a,9                                            ;#40E2: 3E 09
        out     (RTC_DATA),a                                   ;#40E4: D3 B5
        ld      a,RTC_REG_12_24_SELECT                         ;#40E6: 3E 0A
        out     (RTC_REG_SELECT),a                             ;#40E8: D3 B4
        ld      a,1                                            ;#40EA: 3E 01
        out     (RTC_DATA),a                                   ;#40EC: D3 B5
        ld      a,RTC_REG_MODE                                 ;#40EE: 3E 0D
        out     (RTC_REG_SELECT),a                             ;#40F0: D3 B4
        xor     a                                              ;#40F2: AF
        out     (RTC_DATA),a                                   ;#40F3: D3 B5
        ld      bc,0D00h                                       ;#40F5: 01 00 0D
RTC_READ_REGS:
        ; Read and stack the RTC control registers (0..0Ch)
        ld      a,c                                            ;#40F8: 79
        out     (RTC_REG_SELECT),a                             ;#40F9: D3 B4
        in      a,(RTC_DATA)                                   ;#40FB: DB B5
        push    af                                             ;#40FD: F5
        inc     c                                              ;#40FE: 0C
        djnz    RTC_READ_REGS                                  ;#40FF: 10 F7
        ld      a,RTC_REG_TEST                                 ;#4101: 3E 0E
        out     (RTC_REG_SELECT),a                             ;#4103: D3 B4
        xor     a                                              ;#4105: AF
        out     (RTC_DATA),a                                   ;#4106: D3 B5
        ld      b,0Dh                                          ;#4108: 06 0D
RTC_WRITE_REGS:
        ; Restore the stacked RTC register values (0Ch..0)
        dec     c                                              ;#410A: 0D
        ld      a,c                                            ;#410B: 79
        out     (RTC_REG_SELECT),a                             ;#410C: D3 B4
        pop     af                                             ;#410E: F1
        out     (RTC_DATA),a                                   ;#410F: D3 B5
        djnz    RTC_WRITE_REGS                                 ;#4111: 10 F7
        jr      RTC_RESUME_TIMER                               ;#4113: 18 39

SET_DATE:
        ; $SETDA entry: store the serial date (CURRENT_DATE_SERIAL), then SET_RTC_DATE
        ; Original label: $SETDA
        ld      (CURRENT_DATE_SERIAL),hl                       ;#4115: 22 3B F3
        ld      a,(CLOCK_PRESENT)                              ;#4118: 3A 38 F3
        and     a                                              ;#411B: A7
        ret     z                                              ;#411C: C8
        ld      a,(DATE_YEAR)                                  ;#411D: 3A 4A F2
        ld      b,a                                            ;#4120: 47
        ld      a,(DATE_MONTH)                                 ;#4121: 3A 49 F2
        ld      c,a                                            ;#4124: 4F
        ld      a,(DATE_DAY)                                   ;#4125: 3A 48 F2
        ld      d,a                                            ;#4128: 57
        ld      e,7                                            ;#4129: 1E 07
        call    RTC_STOP_TIMER                                 ;#412B: CD 59 41
        jr      RTC_WRITE_FIELDS                               ;#412E: 18 12

SET_TIME:
        ; Write the RP-5C01 time registers (reg 0Fh reset, then fields)
        ; Original label: $SETTI
        ld      a,(CLOCK_PRESENT)                              ;#4130: 3A 38 F3
        and     a                                              ;#4133: A7
        ret     z                                              ;#4134: C8
        ld      e,0                                            ;#4135: 1E 00
        call    RTC_STOP_TIMER                                 ;#4137: CD 59 41
        ld      a,RTC_REG_RESET                                ;#413A: 3E 0F
        out     (RTC_REG_SELECT),a                             ;#413C: D3 B4
        ld      a,RTC_RESET_DIVIDER                            ;#413E: 3E 02
        out     (RTC_DATA),a                                   ;#4140: D3 B5
RTC_WRITE_FIELDS:
        ; Write the three BCD date/time fields (D, C, B) to the RTC
        ld      h,d                                            ;#4142: 62
        call    WRITE_RTC_BCD                                  ;#4143: CD 60 41
        ld      h,c                                            ;#4146: 61
        call    WRITE_RTC_BCD                                  ;#4147: CD 60 41
        ld      h,b                                            ;#414A: 60
        call    WRITE_RTC_BCD                                  ;#414B: CD 60 41
RTC_RESUME_TIMER:
        ; MODE reg (0Dh): set TimerEN (D3) so counting runs again; A=new MODE
        ld      a,RTC_REG_MODE                                 ;#414E: 3E 0D
        out     (RTC_REG_SELECT),a                             ;#4150: D3 B4
        in      a,(RTC_DATA)                                   ;#4152: DB B5
        or      RTC_MODE_TIMER_EN                              ;#4154: F6 08
RTC_PUT_DATA:
        ; Write A to the RP-5C01 data port and return (shared RTC-write tail)
        out     (RTC_DATA),a                                   ;#4156: D3 B5
        ret                                                    ;#4158: C9

RTC_STOP_TIMER:
        ; Stop counting (clear TimerEN, keep AlarmEN) before clock register access
        call    RTC_RESUME_TIMER                               ;#4159: CD 4E 41
        and     RTC_MODE_ALARM_EN                              ;#415C: E6 04
        jr      RTC_PUT_DATA                                   ;#415E: 18 F6

WRITE_RTC_BCD:
        ; Convert binary H to BCD and write it to the RTC registers
        xor     a                                              ;#4160: AF
        ld      l,8                                            ;#4161: 2E 08
WRITE_RTC_BCD_LOOP:
        ; Double-dabble loop converting binary H to BCD
        rlc     h                                              ;#4163: CB 04
        adc     a,a                                            ;#4165: 8F
        daa                                                    ;#4166: 27
        dec     l                                              ;#4167: 2D
        jr      nz,WRITE_RTC_BCD_LOOP                          ;#4168: 20 F9
        call    RTC_SELECT_NEXT_REG                            ;#416A: CD 71 41
        rrca                                                   ;#416D: 0F
        rrca                                                   ;#416E: 0F
        rrca                                                   ;#416F: 0F
        rrca                                                   ;#4170: 0F
RTC_SELECT_NEXT_REG:
        ; Select RTC register E (port B4h), advance E, resume the read at 4156h
        push    af                                             ;#4171: F5
        ld      a,e                                            ;#4172: 7B
        inc     e                                              ;#4173: 1C
        out     (RTC_REG_SELECT),a                             ;#4174: D3 B4
        pop     af                                             ;#4176: F1
        jr      RTC_PUT_DATA                                   ;#4177: 18 DD

GET_TIME:
        ; Read date/time from the RP-5C01 into work vars (if CLOCK_PRESENT)
        ; Original label: $GETTI
        ld      a,(CLOCK_PRESENT)                              ;#4179: 3A 38 F3
        and     a                                              ;#417C: A7
        ld      b,a                                            ;#417D: 47
        ld      c,a                                            ;#417E: 4F
        ld      d,a                                            ;#417F: 57
        ld      e,a                                            ;#4180: 5F
        ld      hl,(CURRENT_DATE_SERIAL)                       ;#4181: 2A 3B F3
        ret     z                                              ;#4184: C8
        call    RTC_STOP_TIMER                                 ;#4185: CD 59 41
        ld      e,0Dh                                          ;#4188: 1E 0D
        call    READ_RTC_2DIGIT                                ;#418A: CD AD 41
        call    SET_YEAR_LEAP                                  ;#418D: CD 23 55
        call    READ_RTC_2DIGIT                                ;#4190: CD AD 41
        ld      (DATE_MONTH),a                                 ;#4193: 32 49 F2
        call    READ_RTC_2DIGIT                                ;#4196: CD AD 41
        ld      (DATE_DAY),a                                   ;#4199: 32 48 F2
        dec     e                                              ;#419C: 1D
        call    READ_RTC_2DIGIT                                ;#419D: CD AD 41
        ld      b,a                                            ;#41A0: 47
        call    READ_RTC_2DIGIT                                ;#41A1: CD AD 41
        ld      c,a                                            ;#41A4: 4F
        call    READ_RTC_2DIGIT                                ;#41A5: CD AD 41
        call    RTC_RESUME_TIMER                               ;#41A8: CD 4E 41
        scf                                                    ;#41AB: 37
        ret                                                    ;#41AC: C9

READ_RTC_2DIGIT:
        ; Read a 2-digit BCD field from the RP-5C01 clock (tens E, units E-1)
        xor     a                                              ;#41AD: AF
        call    READ_RTC_NIBBLE                                ;#41AE: CD B5 41
        add     a,a                                            ;#41B1: 87
        add     a,a                                            ;#41B2: 87
        add     a,d                                            ;#41B3: 82
        add     a,a                                            ;#41B4: 87
READ_RTC_NIBBLE:
        ; Select RTC register E-1, read its low nibble, accumulate into D
        ld      d,a                                            ;#41B5: 57
        dec     e                                              ;#41B6: 1D
        ld      a,e                                            ;#41B7: 7B
        out     (RTC_REG_SELECT),a                             ;#41B8: D3 B4
        in      a,(RTC_DATA)                                   ;#41BA: DB B5
        and     0Fh                                            ;#41BC: E6 0F
        add     a,d                                            ;#41BE: 82
        ld      d,a                                            ;#41BF: 57
        ret                                                    ;#41C0: C9

PRINT_SIGNON:
        ; Print the power-up sign-on banner
        ; Original label: $$DOS
        call    PRINT_INLINE_STRING                            ;#41C1: CD 81 5F
SIGNON_TEXT:
        ; "Microsol Tecnologia 1986" banner (CR/LF wrapped, NUL-term)
        ; Sign-on banner text, printed once at INIT via PRINT_INLINE_STRING.
        ; Bytes: 0Dh 0Ah "Microsol Tecnologia 1986" 0Ah 0Dh 00h (CR/LF wrapped,
        ; NUL terminator).
        ;
        ; ; --- Official MSX-DOS/disk-BIOS symbol names (symbols.txt) ---
        db      0Dh, 0Ah, "Microsol Tecnologia 1986", 0Ah, 0Dh, 0  ;#41C4: 0D 0A 4D 69 63 72 6F 73 6F 6C 20 54 65 63 6E 6F 6C 6F 67 69 61 20 31 39 38 36 0A 0D 00
        ld      hl,SUBSLOT_SELECT                              ;#41E1: 21 FF FF
SIGNON_DELAY_LOOP:
        ; Countdown loop body of SIGNON_DELAY (jr target)
        dec     hl                                             ;#41E4: 2B
        ld      a,l                                            ;#41E5: 7D
        or      h                                              ;#41E6: B4
        jr      nz,SIGNON_DELAY_LOOP                           ;#41E7: 20 FB
        jp      ENTRY_RECAL_DRIVES                             ;#41E9: C3 A7 74

UNUSED_FILLER:
        ; Alignment filler (00 00 20h); _DOSCP pins CPMVER at 41EFh
        db      0,0,20h  ; alignment filler: _DOSCP pins CPMVER at 41EFh ;#41EC: 00 00 20

BDOS_VERSION:
        ; BDOS fn 0Ch: return the DOS/MSX version
        ; Original label: CPMVER
        ld      b,0                                            ;#41EF: 06 00
        ld      a,22h                                          ;#41F1: 3E 22
        ret                                                    ;#41F3: C9

READ_FAT_ENTRY:
        ; Read the FAT12 entry for a cluster (byte offset = cluster*3/2)
        ld      e,(ix+DPB_OFFSET_FAT_BUFFER)                   ;#41F4: DD 5E 13
        ld      d,(ix+DPB_OFFSET_FAT_BUFFER+1)                 ;#41F7: DD 56 14
READ_FAT_ENTRY_DE:
        ; Entry with the cluster preset in DE (skips the (ix+13h/14h) load)
        call    HOOK_GET_FAT_ENTRY                             ;#41FA: CD 52 F2
        push    de                                             ;#41FD: D5
        ld      e,l                                            ;#41FE: 5D
        ld      d,h                                            ;#41FF: 54
        srl     h                                              ;#4200: CB 3C
        rr      l                                              ;#4202: CB 1D
        rra                                                    ;#4204: 1F
        add     hl,de                                          ;#4205: 19
        pop     de                                             ;#4206: D1
        add     hl,de                                          ;#4207: 19
        rla                                                    ;#4208: 17
        ld      a,(hl)                                         ;#4209: 7E
        inc     hl                                             ;#420A: 23
        ld      h,(hl)                                         ;#420B: 66
        jr      nc,FAT_ENTRY_MASK12                            ;#420C: 30 0C
        srl     h                                              ;#420E: CB 3C
        rra                                                    ;#4210: 1F
        srl     h                                              ;#4211: CB 3C
        rra                                                    ;#4213: 1F
        srl     h                                              ;#4214: CB 3C
        rra                                                    ;#4216: 1F
        srl     h                                              ;#4217: CB 3C
        rra                                                    ;#4219: 1F
FAT_ENTRY_MASK12:
        ; Mask a read FAT12 entry to 12 bits (shared even/odd tail)
        ld      l,a                                            ;#421A: 6F
        ld      a,h                                            ;#421B: 7C
        and     0Fh                                            ;#421C: E6 0F
        ld      h,a                                            ;#421E: 67
        or      l                                              ;#421F: B5
        ret                                                    ;#4220: C9

WRITE_FAT_ENTRY:
        ; Write a FAT12 entry (offset cluster*3/2); counterpart of READ_FAT_ENTRY
        push    de                                             ;#4221: D5
        ld      e,l                                            ;#4222: 5D
        ld      d,h                                            ;#4223: 54
        srl     h                                              ;#4224: CB 3C
        rr      l                                              ;#4226: CB 1D
        rra                                                    ;#4228: 1F
        add     hl,de                                          ;#4229: 19
        pop     de                                             ;#422A: D1
        add     hl,de                                          ;#422B: 19
        rla                                                    ;#422C: 17
        jr      nc,WRITE_FAT_EVEN                              ;#422D: 30 18
        sla     c                                              ;#422F: CB 21
        rl      b                                              ;#4231: CB 10
        sla     c                                              ;#4233: CB 21
        rl      b                                              ;#4235: CB 10
        sla     c                                              ;#4237: CB 21
        rl      b                                              ;#4239: CB 10
        sla     c                                              ;#423B: CB 21
        rl      b                                              ;#423D: CB 10
        ld      a,(hl)                                         ;#423F: 7E
        and     0Fh                                            ;#4240: E6 0F
        or      c                                              ;#4242: B1
        ld      (hl),a                                         ;#4243: 77
        inc     hl                                             ;#4244: 23
        ld      (hl),b                                         ;#4245: 70
        ret                                                    ;#4246: C9

WRITE_FAT_EVEN:
        ; Store an even-cluster FAT12 entry (low 12 bits) in place
        ld      (hl),c                                         ;#4247: 71
        inc     hl                                             ;#4248: 23
        ld      a,(hl)                                         ;#4249: 7E
        and     0F0h                                           ;#424A: E6 F0
        or      b                                              ;#424C: B0
        ld      (hl),a                                         ;#424D: 77
        ret                                                    ;#424E: C9

MATCH_FILENAME:
        ; Compare B bytes at (HL) against FILENAME_BUFFER; Z if a dir entry matches
        ld      de,FILENAME_BUFFER                             ;#424F: 11 B9 F2
COMPARE_BYTES:
        ; Compare B bytes at (DE) and (HL); Z if equal, NZ on first mismatch
        ld      a,(de)                                         ;#4252: 1A
        cp      (hl)                                           ;#4253: BE
        inc     hl                                             ;#4254: 23
        inc     de                                             ;#4255: 13
        ret     nz                                             ;#4256: C0
        djnz    COMPARE_BYTES                                  ;#4257: 10 F9
        ret                                                    ;#4259: C9

CHECK_DEVICE_NAME:
        ; Test if the filename is a reserved device name (DEVICE_NAME_RAM scan)
        call    HOOK_CHECK_DEVNAME                             ;#425A: CD 55 F2
        ld      hl,DEVICE_NAME_RAM                             ;#425D: 21 F7 F1
        ld      c,5                                            ;#4260: 0E 05
DEVNAME_MATCH_LOOP:
        ; Loop over the reserved-device-name table (IONAME), 5 entries
        ld      b,4                                            ;#4262: 06 04
        call    MATCH_FILENAME                                 ;#4264: CD 4F 42
        jr      nz,DEVNAME_NEXT_ENTRY                          ;#4267: 20 2F
        ld      b,4                                            ;#4269: 06 04
DEVNAME_CHECK_PAD:
        ; Verify the trailing filename chars are spaces (20h)
        ld      a,(de)                                         ;#426B: 1A
        inc     de                                             ;#426C: 13
        cp      CHAR_SPACE                                     ;#426D: FE 20
        jr      nz,DEVNAME_NOT_FOUND                           ;#426F: 20 32
        djnz    DEVNAME_CHECK_PAD                              ;#4271: 10 F8
        ld      a,c                                            ;#4273: 79
        neg                                                    ;#4274: ED 44
        ; device: attribute = -index
        ld      (DIR_ENTRY_BUF+DIRENTRY_OFFSET_ATTRIB),a       ;#4276: 32 16 F2
        ld      hl,FILENAME_BUFFER                             ;#4279: 21 B9 F2
        ld      de,DIR_ENTRY_BUF                               ;#427C: 11 0B F2
        ld      bc,4                                           ;#427F: 01 04 00
        ldir                                                   ;#4282: ED B0
        call    PACK_DIR_DATE                                  ;#4284: CD 96 54
        ld      (DIR_ENTRY_DATE),bc                            ;#4287: ED 43 23 F2
        ld      (DIR_ENTRY_TIME),de                            ;#428B: ED 53 21 F2
        ld      hl,DIR_ENTRY_BUF                               ;#428F: 21 0B F2
        push    hl                                             ;#4292: E5
        pop     iy                                             ;#4293: FD E1
        or      1                                              ;#4295: F6 01
        ret                                                    ;#4297: C9

DEVNAME_NEXT_ENTRY:
        ; Advance HL to the next device-name record and loop
        dec     b                                              ;#4298: 05
        ld      a,l                                            ;#4299: 7D
        add     a,b                                            ;#429A: 80
        ld      l,a                                            ;#429B: 6F
        ld      a,h                                            ;#429C: 7C
        adc     a,0                                            ;#429D: CE 00
        ld      h,a                                            ;#429F: 67
        dec     c                                              ;#42A0: 0D
        jr      nz,DEVNAME_MATCH_LOOP                          ;#42A1: 20 BF
DEVNAME_NOT_FOUND:
        ; Set carry: the filename is not a reserved device name
        scf                                                    ;#42A3: 37
        ret                                                    ;#42A4: C9

PARSE_FCB:
        ; Parse an FCB's drive+filename and clear its current-block field
        push    de                                             ;#42A5: D5
        ld      hl,0Eh                                         ;#42A6: 21 0E 00
        add     hl,de                                          ;#42A9: 19
        ld      (hl),0                                         ;#42AA: 36 00
        call    PARSE_FCB_NAME                                 ;#42AC: CD B1 42
        pop     de                                             ;#42AF: D1
        ret                                                    ;#42B0: C9

PARSE_FCB_NAME:
        ; Core: drive spec (PARSE_DRIVE_SPEC) then the 8.3 filename into the FCB
        call    PARSE_DRIVE_SPEC                               ;#42B1: CD 0E 44
        ret     c                                              ;#42B4: D8
FIND_DIR_FIRST:
        ; Find first dir entry: return if device name, else BEGIN_DIR_SEARCH+FIND_DIR_NEXT
        call    CHECK_DEVICE_NAME                              ;#42B5: CD 5A 42
        ret     nc                                             ;#42B8: D0
        call    BEGIN_DIR_SEARCH                               ;#42B9: CD D3 44
FIND_DIR_NEXT:
        ; Read the next directory entry; skip empty(0)/deleted(E5h); match FILENAME_BUFFER
        call    HOOK_TRY_NEXT_DIRENT                           ;#42BC: CD 58 F2
        call    READ_DIR_ENTRY                                 ;#42BF: CD 0E 43
        ret     c                                              ;#42C2: D8
DIR_SCAN_TEST_ENTRY:
        ; Test entry: empty/deleted slot, else compare name vs search mask
        ld      a,(hl)                                         ;#42C3: 7E
        or      a                                              ;#42C4: B7
        jr      z,CHECK_FREE_DIR_SLOT                          ;#42C5: 28 35
        cp      DELETED_MARK                                   ;#42C7: FE E5
        jr      z,CHECK_FREE_DIR_SLOT                          ;#42C9: 28 31
        push    hl                                             ;#42CB: E5
        ld      b,0Bh                                          ;#42CC: 06 0B
        ld      de,FILENAME_BUFFER                             ;#42CE: 11 B9 F2
MATCH_DIR_NAME_LOOP:
        ; Compare the entry name, honoring '?' wildcard bytes (3Fh)
        call    COMPARE_BYTES                                  ;#42D1: CD 52 42
        jr      z,DIR_ENTRY_MATCHED                            ;#42D4: 28 06
        cp      "?"                                            ;#42D6: FE 3F
        jr      nz,DIR_ENTRY_NO_MATCH                          ;#42D8: 20 1B
        djnz    MATCH_DIR_NAME_LOOP                            ;#42DA: 10 F5
DIR_ENTRY_MATCHED:
        ; A directory entry matched the search name; set up IY
        pop     hl                                             ;#42DC: E1
        push    hl                                             ;#42DD: E5
        pop     iy                                             ;#42DE: FD E1
        ld      a,(FILE_ATTRIBUTE)                             ;#42E0: 3A C4 F2
        xor     80h                                            ;#42E3: EE 80
        bit     7,a                                            ;#42E5: CB 7F
        ret     z                                              ;#42E7: C8
        ld      a,(iy+DIRENTRY_OFFSET_ATTRIB)                  ;#42E8: FD 7E 0B
        and     1Eh                                            ;#42EB: E6 1E
        ret     z                                              ;#42ED: C8
        ld      a,(CREATING_FILE)                              ;#42EE: 3A DC F2
        or      a                                              ;#42F1: B7
        ret     nz                                             ;#42F2: C0
        jr      DIR_SCAN_NEXT                                  ;#42F3: 18 01

DIR_ENTRY_NO_MATCH:
        ; Pop the saved entry pointer and continue the scan
        pop     hl                                             ;#42F5: E1
DIR_SCAN_NEXT:
        ; ADVANCE_DIR_ENTRY then continue the directory scan (loop tail)
        call    ADVANCE_DIR_ENTRY                              ;#42F6: CD 48 43
        jr      nc,DIR_SCAN_TEST_ENTRY                         ;#42F9: 30 C8
        ret                                                    ;#42FB: C9

CHECK_FREE_DIR_SLOT:
        ; Test FREE_DIR_SLOT (FFh = none found) and branch
        ld      a,(FREE_DIR_SLOT)                              ;#42FC: 3A FE F2
        inc     a                                              ;#42FF: 3C
        jr      nz,CHECK_DIR_END                               ;#4300: 20 06
        ld      a,(DIR_ENTRY_INDEX)                            ;#4302: 3A B8 F2
        ld      (FREE_DIR_SLOT),a                              ;#4305: 32 FE F2
CHECK_DIR_END:
        ; Test the entry for the end-of-directory marker (00h)
        ld      a,(hl)                                         ;#4308: 7E
        or      a                                              ;#4309: B7
        jr      nz,DIR_SCAN_NEXT                               ;#430A: 20 EA
        scf                                                    ;#430C: 37
        ret                                                    ;#430D: C9

READ_DIR_ENTRY:
        ; Advance DIR_ENTRY_INDEX; compute the entry address; reload its sector if needed
        ld      a,(DIR_ENTRY_INDEX)                            ;#430E: 3A B8 F2
        inc     a                                              ;#4311: 3C
        cp      (ix+DPB_OFFSET_DIR_ENTRIES)                    ;#4312: DD BE 0B
        jr      nc,FLUSH_DIR_RET_CY                            ;#4315: 30 50
DIR_ENTRY_ADDR:
        ; Compute the directory-buffer address of the entry whose index is in A
        call    HOOK_GET_NEXT_DIRENT                           ;#4317: CD 5B F2
        ld      (DIR_ENTRY_INDEX),a                            ;#431A: 32 B8 F2
        ld      c,a                                            ;#431D: 4F
        and     (ix+DPB_OFFSET_DIRMSK)                         ;#431E: DD A6 04
        ld      l,a                                            ;#4321: 6F
        ld      h,0                                            ;#4322: 26 00
        add     hl,hl                                          ;#4324: 29
        add     hl,hl                                          ;#4325: 29
        add     hl,hl                                          ;#4326: 29
        add     hl,hl                                          ;#4327: 29
        add     hl,hl                                          ;#4328: 29
        ld      de,(DIR_BUFFER_PTR)                            ;#4329: ED 5B 51 F3
        add     hl,de                                          ;#432D: 19
        ld      b,(ix+DPB_OFFSET_DIRSHFT)                      ;#432E: DD 46 05
DIR_SECTOR_SHIFT:
        ; Shift loop computing the entry's sector number
        srl     c                                              ;#4331: CB 39
        djnz    DIR_SECTOR_SHIFT                               ;#4333: 10 FC
        ld      a,(CACHED_DIR_SECTOR)                          ;#4335: 3A 45 F2
        cp      c                                              ;#4338: B9
        jr      nz,RELOAD_DIR_SECTOR                           ;#4339: 20 07
        ld      a,(CACHED_DIR_DRIVE)                           ;#433B: 3A 46 F2
        cp      (ix)                                           ;#433E: DD BE 00
        ret     z                                              ;#4341: C8
RELOAD_DIR_SECTOR:
        ; Reload the directory sector cached for this entry
        push    hl                                             ;#4342: E5
        call    LOAD_DIR_SECTOR                                ;#4343: CD A4 46
        pop     hl                                             ;#4346: E1
        ret                                                    ;#4347: C9

ADVANCE_DIR_ENTRY:
        ; Advance DIR_ENTRY_INDEX; fail (4367h) if past the entry count (ix+0Bh)
        call    HOOK_NEXT_DIRENT                               ;#4348: CD 5E F2
        ld      a,(DIR_ENTRY_INDEX)                            ;#434B: 3A B8 F2
        inc     a                                              ;#434E: 3C
        cp      (ix+DPB_OFFSET_DIR_ENTRIES)                    ;#434F: DD BE 0B
        jr      nc,FLUSH_DIR_RET_CY                            ;#4352: 30 13
        ld      (DIR_ENTRY_INDEX),a                            ;#4354: 32 B8 F2
        ld      de,20h                                         ;#4357: 11 20 00
        add     hl,de                                          ;#435A: 19
        and     (ix+DPB_OFFSET_DIRMSK)                         ;#435B: DD A6 04
        ret     nz                                             ;#435E: C0
        inc     c                                              ;#435F: 0C
        call    LOAD_DIR_SECTOR                                ;#4360: CD A4 46
        ld      hl,(DIR_BUFFER_PTR)                            ;#4363: 2A 51 F3
        ret                                                    ;#4366: C9

FLUSH_DIR_RET_CY:
        ; Flush the directory sector (FLUSH_DIR_SECTOR), set carry, return
        call    FLUSH_DIR_SECTOR                               ;#4367: CD 43 47
        scf                                                    ;#436A: 37
        ret                                                    ;#436B: C9

BDOS_DELETE:
        ; BDOS fn 13h: delete file(s) matching the FCB
        ; BDOS_DELETE deletes every directory entry matching the FCB: it marks the
        ; entry deleted (first byte = 0E5h), frees the file's cluster chain
        ; (FREE_CLUSTER_CHAIN from the start cluster (iy+1Ah/1Bh)), then loops via
        ; FIND_DIR_NEXT, finally flushing the directory.
        ; Original label: DELETE.
        call    PARSE_DRIVE_SPEC                               ;#436C: CD 0E 44
        call    nc,FIND_DIR_FIRST                              ;#436F: D4 B5 42
        ld      a,0FFh                                         ;#4372: 3E FF
        ret     c                                              ;#4374: D8
        ret     nz                                             ;#4375: C0
DELETE_ENTRY_LOOP:
        ; Mark each matching entry deleted (E5h) and free its chain
        ld      a,DELETED_MARK                                 ;#4376: 3E E5
        ld      (DIR_SECTOR_DIRTY),a                           ;#4378: 32 3C F2
        ld      (hl),a                                         ;#437B: 77
        ld      l,(iy+FCB_OFFSET_START_CLUSTER)                ;#437C: FD 6E 1A
        ld      h,(iy+FCB_OFFSET_START_CLUSTER+1)              ;#437F: FD 66 1B
        ld      a,h                                            ;#4382: 7C
        or      l                                              ;#4383: B5
        call    nz,FREE_CLUSTER_CHAIN                          ;#4384: C4 9B 4F
        call    FIND_DIR_NEXT                                  ;#4387: CD BC 42
        jr      nc,DELETE_ENTRY_LOOP                           ;#438A: 30 EA
        call    DIR_DONE_OK                                    ;#438C: CD 03 44
        jp      FLUSH_FAT_AND_DATA                             ;#438F: C3 CF 45

BDOS_RENAME:
        ; BDOS fn 17h: rename file (FCB)
        ; Original label: RENAME
        call    PARSE_DRIVE_SPEC                               ;#4392: CD 0E 44
        jr      c,BDOS_RET_ERROR                               ;#4395: 38 74
        ld      de,5                                           ;#4397: 11 05 00
        add     hl,de                                          ;#439A: 19
        ld      de,FILENAME_BUFFER_2                           ;#439B: 11 C5 F2
        call    SET_LOAD_NAME_RAM                              ;#439E: CD F4 F1
        call    nc,FIND_DIR_FIRST                              ;#43A1: D4 B5 42
        jr      c,BDOS_RET_ERROR                               ;#43A4: 38 65
        jr      nz,BDOS_RET_ERROR                              ;#43A6: 20 63
        ld      hl,FILENAME_BUFFER                             ;#43A8: 21 B9 F2
        ld      de,FILENAME_BUFFER_3                           ;#43AB: 11 D0 F2
        ld      bc,0Ch                                         ;#43AE: 01 0C 00
        ldir                                                   ;#43B1: ED B0
RENAME_APPLY_LOOP:
        ; Apply the new name to each matching directory entry
        ld      hl,FILENAME_BUFFER_2                           ;#43B3: 21 C5 F2
        ld      de,FILENAME_BUFFER                             ;#43B6: 11 B9 F2
        ld      b,0Bh                                          ;#43B9: 06 0B
RENAME_MERGE_LOOP:
        ; Merge the new name, keeping old chars where '?' wildcards
        ld      a,(hl)                                         ;#43BB: 7E
        cp      "?"                                            ;#43BC: FE 3F
        jr      nz,RENAME_STORE_CHAR                           ;#43BE: 20 03
        ld      a,(iy)                                         ;#43C0: FD 7E 00
RENAME_STORE_CHAR:
        ; Store the resolved name char into the entry
        ld      (de),a                                         ;#43C3: 12
        inc     hl                                             ;#43C4: 23
        inc     de                                             ;#43C5: 13
        inc     iy                                             ;#43C6: FD 23
        djnz    RENAME_MERGE_LOOP                              ;#43C8: 10 F1
        ld      a,80h                                          ;#43CA: 3E 80
        ld      (de),a                                         ;#43CC: 12
        call    CHECK_DEVICE_NAME                              ;#43CD: CD 5A 42
        jr      nc,FLUSH_DIR_THEN_FAIL                         ;#43D0: 30 36
        ld      a,(DIR_ENTRY_INDEX)                            ;#43D2: 3A B8 F2
        push    af                                             ;#43D5: F5
        ld      a,0FFh                                         ;#43D6: 3E FF
        ld      (DIR_ENTRY_INDEX),a                            ;#43D8: 32 B8 F2
        call    FIND_DIR_NEXT                                  ;#43DB: CD BC 42
        pop     bc                                             ;#43DE: C1
        jr      nc,FLUSH_DIR_THEN_FAIL                         ;#43DF: 30 27
        ld      a,b                                            ;#43E1: 78
        call    DIR_ENTRY_ADDR                                 ;#43E2: CD 17 43
        ex      de,hl                                          ;#43E5: EB
        ld      hl,FILENAME_BUFFER                             ;#43E6: 21 B9 F2
        ld      bc,0Bh                                         ;#43E9: 01 0B 00
        ldir                                                   ;#43EC: ED B0
        ld      a,0FFh                                         ;#43EE: 3E FF
        ld      (DIR_SECTOR_DIRTY),a                           ;#43F0: 32 3C F2
        ld      hl,FILENAME_BUFFER_3                           ;#43F3: 21 D0 F2
        ld      de,FILENAME_BUFFER                             ;#43F6: 11 B9 F2
        ld      bc,0Ch                                         ;#43F9: 01 0C 00
        ldir                                                   ;#43FC: ED B0
        call    FIND_DIR_NEXT                                  ;#43FE: CD BC 42
        jr      nc,RENAME_APPLY_LOOP                           ;#4401: 30 B0
DIR_DONE_OK:
        ; Flush the directory sector (FLUSH_DIR_SECTOR) and return A=0
        call    FLUSH_DIR_SECTOR                               ;#4403: CD 43 47
        xor     a                                              ;#4406: AF
        ret                                                    ;#4407: C9

FLUSH_DIR_THEN_FAIL:
        ; Flush the directory sector, then fall into BDOS_RET_ERROR
        call    FLUSH_DIR_SECTOR                               ;#4408: CD 43 47
BDOS_RET_ERROR:
        ; Return A=FFh (BDOS error / not found) — shared error exit
        ld      a,0FFh                                         ;#440B: 3E FF
        ret                                                    ;#440D: C9

PARSE_DRIVE_SPEC:
        ; Save the FCB drive/attr byte to FILE_ATTRIBUTE; resolve drive (low nibble)
        call    HOOK_VALIDATE_FCB                              ;#440E: CD 61 F2
        xor     a                                              ;#4411: AF
        ld      (CREATING_FILE),a                              ;#4412: 32 DC F2
        ex      de,hl                                          ;#4415: EB
        ld      a,(hl)                                         ;#4416: 7E
        inc     hl                                             ;#4417: 23
        ld      (FILE_ATTRIBUTE),a                             ;#4418: 32 C4 F2
        and     0Fh                                            ;#441B: E6 0F
        call    SET_ACTIVE_DRIVE                               ;#441D: CD 27 44
        ret     c                                              ;#4420: D8
        ld      de,FILENAME_BUFFER                             ;#4421: 11 B9 F2
        jp      SET_LOAD_NAME_RAM                              ;#4424: C3 F4 F1

SET_ACTIVE_DRIVE:
        ; Validate drive vs DRIVE_COUNT (0 -> DEFAULT_DRIVE); store ACTIVE_DRIVE
        ld      c,a                                            ;#4427: 4F
        ld      a,(DRIVE_COUNT)                                ;#4428: 3A 47 F3
        cp      c                                              ;#442B: B9
        ret     c                                              ;#442C: D8
        ld      a,c                                            ;#442D: 79
        dec     a                                              ;#442E: 3D
        jp      p,STORE_ACTIVE_DRIVE                           ;#442F: F2 35 44
        ld      a,(DEFAULT_DRIVE)                              ;#4432: 3A 47 F2
STORE_ACTIVE_DRIVE:
        ; Store A into ACTIVE_DRIVE (F2E1h) and return
        ld      (ACTIVE_DRIVE),a                               ;#4435: 32 E1 F2
        ret                                                    ;#4438: C9

FCB_TO_SECTOR:
        ; Convert the FCB cluster field (iy+1Ch..1Eh) to a disk sector
        ld      a,(iy+FCB_OFFSET_CURRENT_REL_CLUSTER+1)        ;#4439: FD 7E 1F
        or      a                                              ;#443C: B7
        jr      nz,FCB_SECTOR_INVALID                          ;#443D: 20 1F
        ld      a,(iy+FCB_OFFSET_CURRENT_CLUSTER)              ;#443F: FD 7E 1C
        ld      c,(iy+FCB_OFFSET_CURRENT_CLUSTER+1)            ;#4442: FD 4E 1D
        ld      b,(iy+FCB_OFFSET_CURRENT_REL_CLUSTER)          ;#4445: FD 46 1E
        add     a,a                                            ;#4448: 87
        rl      c                                              ;#4449: CB 11
        rl      b                                              ;#444B: CB 10
        jr      c,FCB_SECTOR_INVALID                           ;#444D: 38 0F
        or      a                                              ;#444F: B7
        jr      z,FCB_SECTOR_SHIFT                             ;#4450: 28 05
        inc     bc                                             ;#4452: 03
        ld      a,b                                            ;#4453: 78
        or      c                                              ;#4454: B1
        jr      z,FCB_SECTOR_INVALID                           ;#4455: 28 07
FCB_SECTOR_SHIFT:
        ; Final doubling that forms the sector number from the cluster
        ld      a,c                                            ;#4457: 79
        res     7,c                                            ;#4458: CB B9
        add     a,a                                            ;#445A: 87
        rl      b                                              ;#445B: CB 10
        ret     nc                                             ;#445D: D0
FCB_SECTOR_INVALID:
        ; Return BC = FF7Fh sentinel for an invalid/empty cluster
        ld      bc,BIOS_HISMI                                  ;#445E: 01 7F FF
        ret                                                    ;#4461: C9

BDOS_OPEN:
        ; BDOS fn 0Fh: open file (FCB)
        ; Original label: OPEN
        call    PARSE_FCB                                      ;#4462: CD A5 42
        jr      c,BDOS_RET_ERROR                               ;#4465: 38 A4
        call    FCB_TO_SECTOR                                  ;#4467: CD 39 44
        ld      a,(FCB_EXTENT)                                 ;#446A: 3A 0C F3
        inc     b                                              ;#446D: 04
        cp      b                                              ;#446E: B8
        jr      nc,BDOS_RET_ERROR                              ;#446F: 30 9A
OPEN_COMPUTE_SECTOR:
        ; After FCB open (HOOK_FCB_OPEN), compute the file's first sector (FCB_TO_SECTOR)
        call    HOOK_FCB_OPEN                                  ;#4471: CD 64 F2
        ex      de,hl                                          ;#4474: EB
        ld      bc,0Fh                                         ;#4475: 01 0F 00
        add     hl,bc                                          ;#4478: 09
        call    FCB_TO_SECTOR                                  ;#4479: CD 39 44
        ld      a,(FCB_EXTENT)                                 ;#447C: 3A 0C F3
        cp      b                                              ;#447F: B8
        jr      z,OPEN_COPY_DIRENT                             ;#4480: 28 06
        ld      c,80h                                          ;#4482: 0E 80
        jr      c,OPEN_COPY_DIRENT                             ;#4484: 38 02
        ld      c,0                                            ;#4486: 0E 00
OPEN_COPY_DIRENT:
        ; Copy the matched directory entry's fields into the FCB
        ld      (hl),c                                         ;#4488: 71
        inc     hl                                             ;#4489: 23
        ex      de,hl                                          ;#448A: EB
        call    OPEN_BANNER_CHECK                              ;#448B: CD 20 6F
        add     hl,bc                                          ;#448E: 09
        ld      c,4                                            ;#448F: 0E 04
        ldir                                                   ;#4491: ED B0
        ld      bc,-8                                          ;#4493: 01 F8 FF
        add     hl,bc                                          ;#4496: 09
        ldi                                                    ;#4497: ED A0
        ldi                                                    ;#4499: ED A0
        ld      c,0FCh                                         ;#449B: 0E FC
        add     hl,bc                                          ;#449D: 09
        ldi                                                    ;#449E: ED A0
        ldi                                                    ;#44A0: ED A0
        ld      a,(iy+DIRENTRY_OFFSET_ATTRIB)                  ;#44A2: FD 7E 0B
        bit     7,a                                            ;#44A5: CB 7F
        jr      nz,OPEN_STORE_DRIVE                            ;#44A7: 20 05
        ld      a,(ix)                                         ;#44A9: DD 7E 00
        or      40h                                            ;#44AC: F6 40
OPEN_STORE_DRIVE:
        ; Store the FCB drive/attribute byte and dir index
        ld      (de),a                                         ;#44AE: 12
        inc     de                                             ;#44AF: 13
        ld      a,(DIR_ENTRY_INDEX)                            ;#44B0: 3A B8 F2
        ld      (de),a                                         ;#44B3: 12
        inc     de                                             ;#44B4: 13
        ld      a,(iy+FCB_OFFSET_START_CLUSTER)                ;#44B5: FD 7E 1A
        ld      (de),a                                         ;#44B8: 12
        inc     de                                             ;#44B9: 13
        inc     de                                             ;#44BA: 13
        ld      (de),a                                         ;#44BB: 12
        dec     de                                             ;#44BC: 1B
        ld      a,(iy+FCB_OFFSET_START_CLUSTER+1)              ;#44BD: FD 7E 1B
        ld      (de),a                                         ;#44C0: 12
        inc     de                                             ;#44C1: 13
        inc     de                                             ;#44C2: 13
        ld      (de),a                                         ;#44C3: 12
        inc     de                                             ;#44C4: 13
        xor     a                                              ;#44C5: AF
        ld      (de),a                                         ;#44C6: 12
        inc     de                                             ;#44C7: 13
        ld      (de),a                                         ;#44C8: 12
        ret                                                    ;#44C9: C9

DISK_CHANGED_RETRY:
        ; On disk change, raise the disk error then retry the load
        ld      c,a                                            ;#44CA: 4F
        ld      a,(ACTIVE_DRIVE)                               ;#44CB: 3A E1 F2
        call    INVOKE_DISK_ERROR                              ;#44CE: CD 0A 47
        jr      LOAD_FAT_AND_DRIVE                             ;#44D1: 18 08

BEGIN_DIR_SEARCH:
        ; Start a directory scan: reset DIR_ENTRY_INDEX and FREE_DIR_SLOT to FFh
        ld      a,0FFh                                         ;#44D3: 3E FF
        ld      (DIR_ENTRY_INDEX),a                            ;#44D5: 32 B8 F2
        ld      (FREE_DIR_SLOT),a                              ;#44D8: 32 FE F2
LOAD_FAT_AND_DRIVE:
        ; Refresh the FAT (HOOK_GET_FAT) and load the active drive's work block
        call    HOOK_GET_FAT                                   ;#44DB: CD 67 F2
        call    GET_DRIVE_WORK_IX                              ;#44DE: CD 55 45
        ld      a,(ACTIVE_DRIVE)                               ;#44E1: 3A E1 F2
        ld      c,(ix+DPB_OFFSET_MEDIA)                        ;#44E4: DD 4E 01
        ld      b,0                                            ;#44E7: 06 00
        or      a                                              ;#44E9: B7
        call    DISK_CHANGED                                   ;#44EA: CD 62 60
        jr      c,DISK_CHANGED_RETRY                           ;#44ED: 38 DB
        call    SET_DRIVE_WORK_PTR                             ;#44EF: CD 36 45
        ld      l,(ix+DPB_OFFSET_FAT_BUFFER)                   ;#44F2: DD 6E 13
        ld      h,(ix+DPB_OFFSET_FAT_BUFFER+1)                 ;#44F5: DD 66 14
        dec     hl                                             ;#44F8: 2B
        ld      a,b                                            ;#44F9: 78
        or      (hl)                                           ;#44FA: B6
        ld      a,(ACTIVE_DRIVE)                               ;#44FB: 3A E1 F2
        ld      hl,(BUFFER_DRIVE)                              ;#44FE: 2A 41 F2
        jp      m,OPEN_RESET_BUFFER                            ;#4501: FA 0A 45
        ret     nz                                             ;#4504: C0
        cp      l                                              ;#4505: BD
        jr      nz,LOAD_FCB_FRESH                              ;#4506: 20 0E
        dec     h                                              ;#4508: 25
        ret     z                                              ;#4509: C8
OPEN_RESET_BUFFER:
        ; Conditionally invalidate the sector buffer, then LOAD_FCB_FIELDS
        sub     l                                              ;#450A: 95
        jr      nz,LOAD_FCB_FRESH                              ;#450B: 20 09
        ld      l,a                                            ;#450D: 6F
        ld      h,a                                            ;#450E: 67
        ld      (BUFFERED_SECTOR),hl                           ;#450F: 22 3F F2
        dec     l                                              ;#4512: 2D
        ld      (BUFFER_DRIVE),hl                              ;#4513: 22 41 F2
LOAD_FCB_FRESH:
        ; Invalidate the dir cache (CACHED_DIR_DRIVE=FFh) then LOAD_FCB_FIELDS
        ld      a,0FFh                                         ;#4516: 3E FF
        ld      (CACHED_DIR_DRIVE),a                           ;#4518: 32 46 F2
        call    LOAD_FCB_FIELDS                                ;#451B: CD FA 45
        dec     hl                                             ;#451E: 2B
        ld      (hl),0                                         ;#451F: 36 00
        inc     hl                                             ;#4521: 23
LOAD_DPB_LOOP:
        ; Read the boot/DPB sector, retrying on error
        push    af                                             ;#4522: F5
        call    READ_SECTOR_IX                                 ;#4523: CD D7 46
        jr      c,DPB_READ_RETRY                               ;#4526: 38 19
        pop     af                                             ;#4528: F1
BUILD_DPB:
        ; Build the DPB from the boot sector (DISK_GET_DPB)
        ld      b,(hl)                                         ;#4529: 46
        ld      a,(ACTIVE_DRIVE)                               ;#452A: 3A E1 F2
        ld      c,(ix+DPB_OFFSET_MEDIA)                        ;#452D: DD 4E 01
        push    ix                                             ;#4530: DD E5
        pop     hl                                             ;#4532: E1
        call    DISK_GET_DPB                                   ;#4533: CD 6A 60
SET_DRIVE_WORK_PTR:
        ; Store pointer DE into the active drive's DRIVE_WORK_TABLE slot
        push    hl                                             ;#4536: E5
        pop     ix                                             ;#4537: DD E1
        ex      de,hl                                          ;#4539: EB
        call    LOOKUP_DRIVE_WORK                              ;#453A: CD 63 45
        ld      (hl),e                                         ;#453D: 73
        inc     hl                                             ;#453E: 23
        ld      (hl),d                                         ;#453F: 72
        ret                                                    ;#4540: C9

DPB_READ_RETRY:
        ; On a read error, advance the buffer to the next sector
        ld      a,e                                            ;#4541: 7B
        add     a,c                                            ;#4542: 81
        ld      e,a                                            ;#4543: 5F
        jr      nc,DPB_RETRY_LOOP                              ;#4544: 30 01
        inc     d                                              ;#4546: 14
DPB_RETRY_LOOP:
        ; Decrement the retry count and loop, else re-read the FCB
        pop     af                                             ;#4547: F1
        dec     a                                              ;#4548: 3D
        jr      nz,LOAD_DPB_LOOP                               ;#4549: 20 D7
        call    LOAD_FCB_FIELDS                                ;#454B: CD FA 45
        push    hl                                             ;#454E: E5
        call    READ_FILE_SECTORS                              ;#454F: CD C5 46
        pop     hl                                             ;#4552: E1
        jr      BUILD_DPB                                      ;#4553: 18 D4

GET_DRIVE_WORK_IX:
        ; Load IX with the active drive's work block (via DRIVE_WORK_TABLE)
        call    HOOK_GET_DPB                                   ;#4555: CD 6A F2
        call    LOOKUP_DRIVE_WORK                              ;#4558: CD 63 45
        ld      a,(hl)                                         ;#455B: 7E
        inc     hl                                             ;#455C: 23
        ld      h,(hl)                                         ;#455D: 66
        ld      l,a                                            ;#455E: 6F
        push    hl                                             ;#455F: E5
        pop     ix                                             ;#4560: DD E1
        ret                                                    ;#4562: C9

LOOKUP_DRIVE_WORK:
        ; Index DRIVE_WORK_TABLE (F355h) by ACTIVE_DRIVE; return HL = &pointer
        ld      a,(ACTIVE_DRIVE)                               ;#4563: 3A E1 F2
        ld      hl,DRIVE_WORK_TABLE                            ;#4566: 21 55 F3
        add     a,a                                            ;#4569: 87
        add     a,l                                            ;#456A: 85
        ld      l,a                                            ;#456B: 6F
        ret     nc                                             ;#456C: D0
        inc     h                                              ;#456D: 24
        ret                                                    ;#456E: C9

BDOS_CLOSE:
        ; BDOS fn 10h: close file (flush FCB)
        ; Original label: CLOSE
        push    de                                             ;#456F: D5
        pop     iy                                             ;#4570: FD E1
        call    PARSE_DRIVE_SPEC                               ;#4572: CD 0E 44
        ld      a,0FFh                                         ;#4575: 3E FF
        ret     c                                              ;#4577: D8
        ld      a,(iy+FCB_OFFSET_DEVICE)                       ;#4578: FD 7E 18
        and     0C0h                                           ;#457B: E6 C0
        ld      a,0                                            ;#457D: 3E 00
        ret     nz                                             ;#457F: C0
        ld      a,(ACTIVE_DRIVE)                               ;#4580: 3A E1 F2
        ld      hl,(BUFFER_DRIVE)                              ;#4583: 2A 41 F2
        cp      l                                              ;#4586: BD
        call    z,FLUSH_DIRTY_BUFFER                           ;#4587: CC 2D 47
        call    GET_DRIVE_WORK_IX                              ;#458A: CD 55 45
        ld      a,(iy+FCB_OFFSET_DIRENTRY)                     ;#458D: FD 7E 19
        call    DIR_ENTRY_ADDR                                 ;#4590: CD 17 43
        ld      b,0Bh                                          ;#4593: 06 0B
        call    MATCH_FILENAME                                 ;#4595: CD 4F 42
        jr      nz,CLOSE_NAME_MISMATCH                         ;#4598: 20 54
        push    iy                                             ;#459A: FD E5
        pop     de                                             ;#459C: D1
        ld      c,0Bh                                          ;#459D: 0E 0B
        add     hl,bc                                          ;#459F: 09
        ex      de,hl                                          ;#45A0: EB
        ld      c,16h                                          ;#45A1: 0E 16
        add     hl,bc                                          ;#45A3: 09
        ldi                                                    ;#45A4: ED A0
        ldi                                                    ;#45A6: ED A0
        ; step HL back 4 (add hl,bc) between 6-byte copies
        ld      bc,-4                                          ;#45A8: 01 FC FF
        add     hl,bc                                          ;#45AB: 09
        ldi                                                    ;#45AC: ED A0
        ldi                                                    ;#45AE: ED A0
        ld      bc,4                                           ;#45B0: 01 04 00
        add     hl,bc                                          ;#45B3: 09
        ldi                                                    ;#45B4: ED A0
        ldi                                                    ;#45B6: ED A0
        ; step HL back 12 (add hl,bc) to next source row
        ld      bc,-12                                         ;#45B8: 01 F4 FF
        add     hl,bc                                          ;#45BB: 09
        ld      bc,4                                           ;#45BC: 01 04 00
        ldir                                                   ;#45BF: ED B0
        call    WRITE_DIR_SECTOR                               ;#45C1: CD 48 47
FLUSH_FAT_IF_DIRTY:
        ; Flush only if the work block's dirty flag (byte before (ix+13h/14h) ptr) == 1
        ld      l,(ix+DPB_OFFSET_FAT_BUFFER)                   ;#45C4: DD 6E 13
        ld      h,(ix+DPB_OFFSET_FAT_BUFFER+1)                 ;#45C7: DD 66 14
        dec     hl                                             ;#45CA: 2B
        ld      a,(hl)                                         ;#45CB: 7E
        cp      1                                              ;#45CC: FE 01
        ret     nz                                             ;#45CE: C0
FLUSH_FAT_AND_DATA:
        ; Write FAT (H.FATW), then flush the open file's data sectors (FCB in IX)
        call    HOOK_WRITE_FAT                                 ;#45CF: CD 6D F2
        call    LOAD_FCB_FIELDS                                ;#45D2: CD FA 45
        dec     hl                                             ;#45D5: 2B
        ld      (hl),0                                         ;#45D6: 36 00
        inc     hl                                             ;#45D8: 23
FLUSH_DATA_LOOP:
        ; Loop writing each of the open file's data sectors
        push    af                                             ;#45D9: F5
        push    de                                             ;#45DA: D5
        push    bc                                             ;#45DB: C5
        push    hl                                             ;#45DC: E5
        call    WRITE_FILE_SECTORS                             ;#45DD: CD 55 47
        pop     hl                                             ;#45E0: E1
        pop     bc                                             ;#45E1: C1
        pop     de                                             ;#45E2: D1
        ld      a,e                                            ;#45E3: 7B
        add     a,b                                            ;#45E4: 80
        ld      e,a                                            ;#45E5: 5F
        jr      nc,FLUSH_DATA_NEXT                             ;#45E6: 30 01
        inc     d                                              ;#45E8: 14
FLUSH_DATA_NEXT:
        ; Advance the sector count and loop to FLUSH_DATA_LOOP
        pop     af                                             ;#45E9: F1
        dec     a                                              ;#45EA: 3D
        jr      nz,FLUSH_DATA_LOOP                             ;#45EB: 20 EC
        ret                                                    ;#45ED: C9

CLOSE_NAME_MISMATCH:
        ; Clear the dirty byte and return A=FFh (entry name mismatch)
        ld      l,(ix+DPB_OFFSET_FAT_BUFFER)                   ;#45EE: DD 6E 13
        ld      h,(ix+DPB_OFFSET_FAT_BUFFER+1)                 ;#45F1: DD 66 14
        dec     hl                                             ;#45F4: 2B
        ld      (hl),0                                         ;#45F5: 36 00
        ld      a,0FFh                                         ;#45F7: 3E FF
        ret                                                    ;#45F9: C9

LOAD_FCB_FIELDS:
        ; Unpack the open-file FCB fields (position/size/cluster) into registers
        ld      a,(ix+DPB_OFFSET_NUM_FATS)                     ;#45FA: DD 7E 0A
        ld      l,(ix+DPB_OFFSET_FAT_BUFFER)                   ;#45FD: DD 6E 13
        ld      h,(ix+DPB_OFFSET_FAT_BUFFER+1)                 ;#4600: DD 66 14
        ld      b,(ix+DPB_OFFSET_FAT_SIZE)                     ;#4603: DD 46 10
        ld      e,(ix+DPB_OFFSET_FIRST_FAT)                    ;#4606: DD 5E 08
        ld      d,(ix+DPB_OFFSET_FIRST_FAT+1)                  ;#4609: DD 56 09
        ret                                                    ;#460C: C9

SETUP_SECTOR_IO:
        ; 1-sector I/O setup: DE = base sector (ix+11h)+A, HL = buffer (F351), B=1
        add     a,(ix+DPB_OFFSET_FIRST_DIR)                    ;#460D: DD 86 11
        ld      e,a                                            ;#4610: 5F
        ld      d,(ix+DPB_OFFSET_FIRST_DIR+1)                  ;#4611: DD 56 12
        jr      nc,SETUP_SECTOR_BUF                            ;#4614: 30 01
        inc     d                                              ;#4616: 14
SETUP_SECTOR_BUF:
        ; Load HL = DIR_BUFFER_PTR and B=1 (1-sector I/O buffer)
        ld      hl,(DIR_BUFFER_PTR)                            ;#4617: 2A 51 F3
        ld      b,1                                            ;#461A: 06 01
        ret                                                    ;#461C: C9

BDOS_CREATE:
        ; BDOS fn 16h: create/truncate file (FCB)
        ; BDOS_CREATE rejects wildcard names (`?` in FILENAME_BUFFER), then either
        ; truncates an existing match or, using the `FREE_DIR_SLOT` (F2FEh) found
        ; during the directory search, writes a fresh entry at that slot
        ; (DIR_ENTRY_ADDR gives its buffer address).
        ; Original label: CREATE.
        push    de                                             ;#461D: D5
        call    PARSE_DRIVE_SPEC                               ;#461E: CD 0E 44
        jr      c,BDOS_FAIL_DE                                 ;#4621: 38 2A
        inc     hl                                             ;#4623: 23
        inc     hl                                             ;#4624: 23
        ld      (hl),0                                         ;#4625: 36 00
        ld      hl,FILENAME_BUFFER                             ;#4627: 21 B9 F2
        ld      a,"?"                                          ;#462A: 3E 3F
        ld      bc,0Bh                                         ;#462C: 01 0B 00
        cpir                                                   ;#462F: ED B1
        jr      z,BDOS_FAIL_DE                                 ;#4631: 28 1A
        call    FIND_DIR_FIRST                                 ;#4633: CD B5 42
        jr      nc,CREATE_FOUND_EXISTING                       ;#4636: 30 19
        ld      a,(FREE_DIR_SLOT)                              ;#4638: 3A FE F2
        cp      0FFh                                           ;#463B: FE FF
        jr      z,BDOS_FAIL_DE                                 ;#463D: 28 0E
        call    DIR_ENTRY_ADDR                                 ;#463F: CD 17 43
        push    hl                                             ;#4642: E5
        pop     iy                                             ;#4643: FD E1
        jr      CREATE_WRITE_DIRENT                            ;#4645: 18 22

CREATE_CHECK_ATTR:
        ; Check the existing entry's attribute bit 7 (read-only)
        bit     7,(iy+DIRENTRY_OFFSET_ATTRIB)                  ;#4647: FD CB 0B 7E
        jr      nz,CREATE_OPEN_FILE                            ;#464B: 20 50
BDOS_FAIL_DE:
        ; Restore DE and return A=FFh (shared error exit for the file functions)
        pop     de                                             ;#464D: D1
        ld      a,0FFh                                         ;#464E: 3E FF
        ret                                                    ;#4650: C9

CREATE_FOUND_EXISTING:
        ; File exists: truncate its cluster chain if a data file
        jr      nz,CREATE_CHECK_ATTR                           ;#4651: 20 F4
        ld      a,(FCB_EXTENT)                                 ;#4653: 3A 0C F3
        or      a                                              ;#4656: B7
        jr      nz,CREATE_OPEN_FILE                            ;#4657: 20 44
        ld      l,(iy+FCB_OFFSET_START_CLUSTER)                ;#4659: FD 6E 1A
        ld      h,(iy+FCB_OFFSET_START_CLUSTER+1)              ;#465C: FD 66 1B
        ld      a,h                                            ;#465F: 7C
        or      l                                              ;#4660: B5
        jr      z,CREATE_WRITE_DIRENT                          ;#4661: 28 06
        call    FREE_CLUSTER_CHAIN                             ;#4663: CD 9B 4F
        call    FLUSH_FAT_AND_DATA                             ;#4666: CD CF 45
CREATE_WRITE_DIRENT:
        ; Fill in the directory entry from FILENAME_BUFFER
        push    iy                                             ;#4669: FD E5
        pop     de                                             ;#466B: D1
        ld      hl,FILENAME_BUFFER                             ;#466C: 21 B9 F2
        ld      bc,0Bh                                         ;#466F: 01 0B 00
        ldir                                                   ;#4672: ED B0
        ld      a,(hl)                                         ;#4674: 7E
        rla                                                    ;#4675: 17
        ld      a,0                                            ;#4676: 3E 00
        jr      nc,CREATE_STORE_ATTR                           ;#4678: 30 02
        ld      a,6                                            ;#467A: 3E 06
CREATE_STORE_ATTR:
        ; Store the new entry's attribute byte
        ld      (de),a                                         ;#467C: 12
        inc     de                                             ;#467D: 13
        ex      de,hl                                          ;#467E: EB
        ld      b,0Ah                                          ;#467F: 06 0A
        xor     a                                              ;#4681: AF
CREATE_ZERO_FIELDS:
        ; Zero-fill 10 reserved bytes of the new entry
        ld      (hl),a                                         ;#4682: 77
        inc     hl                                             ;#4683: 23
        djnz    CREATE_ZERO_FIELDS                             ;#4684: 10 FC
        push    hl                                             ;#4686: E5
        call    PACK_DIR_DATE                                  ;#4687: CD 96 54
        pop     hl                                             ;#468A: E1
        ld      (hl),e                                         ;#468B: 73
        inc     hl                                             ;#468C: 23
        ld      (hl),d                                         ;#468D: 72
        inc     hl                                             ;#468E: 23
        ld      (hl),c                                         ;#468F: 71
        inc     hl                                             ;#4690: 23
        ld      (hl),b                                         ;#4691: 70
        inc     hl                                             ;#4692: 23
        xor     a                                              ;#4693: AF
        ld      b,6                                            ;#4694: 06 06
CREATE_ZERO_TAIL:
        ; Zero-fill the 6-byte tail of the new entry
        ld      (hl),a                                         ;#4696: 77
        inc     hl                                             ;#4697: 23
        djnz    CREATE_ZERO_TAIL                               ;#4698: 10 FC
        call    WRITE_DIR_SECTOR                               ;#469A: CD 48 47
CREATE_OPEN_FILE:
        ; Finalize: open the freshly created file (OPEN_COMPUTE_SECTOR)
        push    iy                                             ;#469D: FD E5
        pop     hl                                             ;#469F: E1
        pop     de                                             ;#46A0: D1
        jp      OPEN_COMPUTE_SECTOR                            ;#46A1: C3 71 44

LOAD_DIR_SECTOR:
        ; Flush the current dir sector, cache a new one from (ix) and set up its I/O
        push    bc                                             ;#46A4: C5
        call    FLUSH_DIR_SECTOR                               ;#46A5: CD 43 47
        pop     bc                                             ;#46A8: C1
        ld      b,(ix)                                         ;#46A9: DD 46 00
        ld      (CACHED_DIR_SECTOR),bc                         ;#46AC: ED 43 45 F2
        push    bc                                             ;#46B0: C5
        ld      a,c                                            ;#46B1: 79
        call    SETUP_SECTOR_IO                                ;#46B2: CD 0D 46
        call    READ_FILE_SECTORS                              ;#46B5: CD C5 46
        pop     bc                                             ;#46B8: C1
        ret                                                    ;#46B9: C9

BDOS_READ_ABS:
        ; BDOS fn 2Fh: absolute sector read
        ; Original label: ABSREA
        ld      b,h                                            ;#46BA: 44
        ld      a,l                                            ;#46BB: 7D
        ld      (ACTIVE_DRIVE),a                               ;#46BC: 32 E1 F2
        call    GET_DRIVE_WORK_IX                              ;#46BF: CD 55 45
        ld      hl,(DTA_POINTER)                               ;#46C2: 2A 3D F2
READ_FILE_SECTORS:
        ; Read the file record's sectors in a loop (READ_SECTOR_IX each pass)
        call    HOOK_READ_SECTOR                               ;#46C5: CD 70 F2
        xor     a                                              ;#46C8: AF
        ld      (IO_OPERATION_FLAG),a                          ;#46C9: 32 FF F2
        call    READ_SECTOR_IX                                 ;#46CC: CD D7 46
        ret     nc                                             ;#46CF: D0
        call    COMPUTE_FILE_OFFSET                            ;#46D0: CD E8 46
        dec     a                                              ;#46D3: 3D
        jr      z,READ_FILE_SECTORS                            ;#46D4: 28 EF
        ret                                                    ;#46D6: C9

READ_SECTOR_IX:
        ; Read one sector (number at ix+0/ix+1) via DISK_READ
        ld      a,(ix)                                         ;#46D7: DD 7E 00
        ld      c,(ix+DPB_OFFSET_MEDIA)                        ;#46DA: DD 4E 01
        push    hl                                             ;#46DD: E5
        push    de                                             ;#46DE: D5
        push    bc                                             ;#46DF: C5
        call    DISK_READ                                      ;#46E0: CD 4D 60
        pop     de                                             ;#46E3: D1
        ld      c,d                                            ;#46E4: 4A
        pop     de                                             ;#46E5: D1
        pop     hl                                             ;#46E6: E1
        ret                                                    ;#46E7: C9

COMPUTE_FILE_OFFSET:
        ; Compute a byte/sector offset within the file (cluster via MUL16)
        push    af                                             ;#46E8: F5
        ld      a,c                                            ;#46E9: 79
        sub     b                                              ;#46EA: 90
        ld      c,a                                            ;#46EB: 4F
        push    bc                                             ;#46EC: C5
        ld      b,0                                            ;#46ED: 06 00
        ex      de,hl                                          ;#46EF: EB
        add     hl,bc                                          ;#46F0: 09
        push    hl                                             ;#46F1: E5
        push    de                                             ;#46F2: D5
        ld      e,(ix+DPB_OFFSET_SECTOR_SIZE)                  ;#46F3: DD 5E 02
        ld      d,(ix+DPB_OFFSET_SECTOR_SIZE+1)                ;#46F6: DD 56 03
        call    MUL16                                          ;#46F9: CD 16 49
        pop     hl                                             ;#46FC: E1
        pop     de                                             ;#46FD: D1
        add     hl,bc                                          ;#46FE: 09
        pop     bc                                             ;#46FF: C1
        pop     af                                             ;#4700: F1
        ld      c,a                                            ;#4701: 4F
        ld      a,(IO_OPERATION_FLAG)                          ;#4702: 3A FF F2
        or      c                                              ;#4705: B1
        ld      c,a                                            ;#4706: 4F
        ld      a,(ix)                                         ;#4707: DD 7E 00
INVOKE_DISK_ERROR:
        ; Call the disk-error handler: HOOK_DISK_ERROR then jump through DISKVE (F323h)
        call    HOOK_DISK_ERROR                                ;#470A: CD 73 F2
        push    bc                                             ;#470D: C5
        push    de                                             ;#470E: D5
        push    hl                                             ;#470F: E5
        ld      hl,(DISK_ERR_VECTOR_PTR)                       ;#4710: 2A 23 F3
        call    CALL_VECTOR_BANKED                             ;#4713: CD E8 F1
        ld      a,c                                            ;#4716: 79
        pop     hl                                             ;#4717: E1
        pop     de                                             ;#4718: D1
        pop     bc                                             ;#4719: C1
        cp      2                                              ;#471A: FE 02
        ret     nz                                             ;#471C: C0
        jp      BANKED_FAR_JUMP                                ;#471D: C3 E2 F1

BDOS_WRITE_ABS:
        ; BDOS fn 30h: absolute sector write (counterpart of BDOS_READ_ABS / ABSREA)
        ; Original label: ABSWRI
        ld      b,h                                            ;#4720: 44
        ld      a,l                                            ;#4721: 7D
        ld      (ACTIVE_DRIVE),a                               ;#4722: 32 E1 F2
        call    GET_DRIVE_WORK_IX                              ;#4725: CD 55 45
        ld      hl,(DTA_POINTER)                               ;#4728: 2A 3D F2
        jr      WRITE_FILE_SECTORS                             ;#472B: 18 28

FLUSH_DIRTY_BUFFER:
        ; Write back the cached disk buffer if dirty (F242h), then clear the flag
        ld      hl,BUFFER_DIRTY                                ;#472D: 21 42 F2
        xor     a                                              ;#4730: AF
        cp      (hl)                                           ;#4731: BE
        ld      (hl),a                                         ;#4732: 77
        ret     z                                              ;#4733: C8
        ld      ix,(BUFFER_DRIVE_IX)                           ;#4734: DD 2A 43 F2
        ld      hl,(SECTOR_BUFFER_PTR)                         ;#4738: 2A 4F F3
        ld      b,1                                            ;#473B: 06 01
        ld      de,(BUFFERED_SECTOR)                           ;#473D: ED 5B 3F F2
        jr      WRITE_FILE_SECTORS                             ;#4741: 18 12

FLUSH_DIR_SECTOR:
        ; Write back CACHED_DIR_SECTOR if DIR_SECTOR_DIRTY (HOOK_WRITE_DIRSECTOR)
        ld      a,(DIR_SECTOR_DIRTY)                           ;#4743: 3A 3C F2
        or      a                                              ;#4746: B7
        ret     z                                              ;#4747: C8
WRITE_DIR_SECTOR:
        ; Write the cached directory sector: clear DIR_SECTOR_DIRTY, set up I/O, write
        call    HOOK_WRITE_DIRSECTOR                           ;#4748: CD 76 F2
        xor     a                                              ;#474B: AF
        ld      (DIR_SECTOR_DIRTY),a                           ;#474C: 32 3C F2
        ld      a,(CACHED_DIR_SECTOR)                          ;#474F: 3A 45 F2
        call    SETUP_SECTOR_IO                                ;#4752: CD 0D 46
WRITE_FILE_SECTORS:
        ; Write the file record's sectors in a loop (DISK_WRITE each pass)
        call    HOOK_WRITE_SECTOR                              ;#4755: CD 79 F2
        ld      a,1                                            ;#4758: 3E 01
        ld      (IO_OPERATION_FLAG),a                          ;#475A: 32 FF F2
        ld      a,(ix)                                         ;#475D: DD 7E 00
        ld      c,(ix+DPB_OFFSET_MEDIA)                        ;#4760: DD 4E 01
        push    hl                                             ;#4763: E5
        push    de                                             ;#4764: D5
        push    bc                                             ;#4765: C5
        call    DISK_WRITE                                     ;#4766: CD 4F 60
        pop     de                                             ;#4769: D1
        ld      c,d                                            ;#476A: 4A
        pop     de                                             ;#476B: D1
        pop     hl                                             ;#476C: E1
        ret     nc                                             ;#476D: D0
        call    COMPUTE_FILE_OFFSET                            ;#476E: CD E8 46
        dec     a                                              ;#4771: 3D
        jr      z,WRITE_FILE_SECTORS                           ;#4772: 28 E1
        ret                                                    ;#4774: C9

BDOS_READ_SEQ:
        ; BDOS fn 14h: read next sequential record
        ; Original label: SEQRD
        call    SET_RECORD_POS                                 ;#4775: CD F8 4E
        call    FILE_READ_CORE                                 ;#4778: CD 23 4B
        jr      SEQ_IO_ADVANCE                                 ;#477B: 18 06

BDOS_WRITE_SEQ:
        ; BDOS fn 15h: write next sequential record
        ; Original label: SEQWRT
        call    SET_RECORD_POS                                 ;#477D: CD F8 4E
        call    FILE_WRITE_CORE                                ;#4780: CD A3 4C
SEQ_IO_ADVANCE:
        ; Advance the file position (INC32_DEHL) after a sequential record
        call    INC32_DEHL                                     ;#4783: CD 6A 48
        jr      UPDATE_FCB_RECORD                              ;#4786: 18 14

BDOS_READ_RANDOM:
        ; BDOS fn 21h: read random record
        ; Original label: RNDRD
        call    LOAD_FILE_POS_1REC                             ;#4788: CD 57 48
        call    FILE_READ_CORE                                 ;#478B: CD 23 4B
        jr      RANDOM_IO_DONE                                 ;#478E: 18 09

BDOS_WRITE_RANDOM_IY:
        ; Pre-entry: copy FCB ptr IY->DE, then fall into BDOS_WRITE_RANDOM
        push    iy                                             ;#4790: FD E5
        pop     de                                             ;#4792: D1
BDOS_WRITE_RANDOM:
        ; BDOS fn 22h: write random record
        ; Original label: RNDWRT
        call    LOAD_FILE_POS_1REC                             ;#4793: CD 57 48
        call    FILE_WRITE_CORE                                ;#4796: CD A3 4C
RANDOM_IO_DONE:
        ; Store the file position, then update the FCB current-record fields
        call    STORE_FILE_POSITION                            ;#4799: CD 44 48
UPDATE_FCB_RECORD:
        ; Write current-record / extent / cluster fields into the FCB from the position
        ld      a,l                                            ;#479C: 7D
        and     7Fh                                            ;#479D: E6 7F
        ld      (iy+FCB_OFFSET_CURRENT_RECORD),a               ;#479F: FD 77 20
        sla     l                                              ;#47A2: CB 25
        rl      h                                              ;#47A4: CB 14
        ld      (iy+FCB_OFFSET_EXTENT),h                       ;#47A6: FD 74 0C
        rl      e                                              ;#47A9: CB 13
        ld      (iy+FCB_OFFSET_EXTENT_HIGH),e                  ;#47AB: FD 73 0E
GET_DISK_ERROR:
        ; Return the disk error code DSKERR (F2DEh) in A
        ld      a,(DISK_ERROR_CODE)                            ;#47AE: 3A DE F2
        ret                                                    ;#47B1: C9

BDOS_READ_RANDOM_BLOCK:
        ; BDOS fn 27h: random block read (BC records)
        ; Original label: BLKRD
        xor     a                                              ;#47B2: AF
        ld      (FILE_IO_FLAG),a                               ;#47B3: 32 06 F3
        call    LOAD_FILE_POSITION                             ;#47B6: CD 5A 48
        call    FILE_READ_CORE                                 ;#47B9: CD 23 4B
        jr      BLOCK_IO_DONE                                  ;#47BC: 18 0A

BDOS_WRITE_RANDOM_BLOCK:
        ; BDOS fn 26h: random block write (BC records)
        ; Original label: BLKWRT
        xor     a                                              ;#47BE: AF
        ld      (FILE_IO_FLAG),a                               ;#47BF: 32 06 F3
        call    LOAD_FILE_POSITION                             ;#47C2: CD 5A 48
        call    FILE_WRITE_CORE                                ;#47C5: CD A3 4C
BLOCK_IO_DONE:
        ; Block I/O finish: INC32_DEHL position, STORE_FILE_POSITION, return count
        call    INC32_DEHL                                     ;#47C8: CD 6A 48
        call    STORE_FILE_POSITION                            ;#47CB: CD 44 48
        ld      l,c                                            ;#47CE: 69
        ld      h,b                                            ;#47CF: 60
        ret                                                    ;#47D0: C9

BDOS_WRITE_RANDOM_FILL:
        ; BDOS fn 28h: write random record, zero-filling
        ; Original label: ZWRITE
        push    de                                             ;#47D1: D5
        pop     iy                                             ;#47D2: FD E1
        ld      a,(iy+FCB_OFFSET_FILESIZE)                     ;#47D4: FD 7E 10
        ld      c,(iy+FCB_OFFSET_FILESIZE+1)                   ;#47D7: FD 4E 11
        ld      b,(iy+FCB_OFFSET_FILESIZE+2)                   ;#47DA: FD 46 12
        ld      e,(iy+FCB_OFFSET_FILESIZE+3)                   ;#47DD: FD 5E 13
        add     a,a                                            ;#47E0: 87
        rl      c                                              ;#47E1: CB 11
        rl      b                                              ;#47E3: CB 10
        rl      e                                              ;#47E5: CB 13
        or      a                                              ;#47E7: B7
        jr      z,ZWRITE_COMPARE_POS                           ;#47E8: 28 06
        inc     bc                                             ;#47EA: 03
        ld      a,b                                            ;#47EB: 78
        or      c                                              ;#47EC: B1
        jr      nz,ZWRITE_COMPARE_POS                          ;#47ED: 20 01
        inc     e                                              ;#47EF: 1C
ZWRITE_COMPARE_POS:
        ; Compare the requested record vs the FCB file size (iy+21h)
        ld      l,(iy+FCB_OFFSET_RANDOM_RECORD)                ;#47F0: FD 6E 21
        ld      h,(iy+FCB_OFFSET_RANDOM_RECORD+1)              ;#47F3: FD 66 22
        sbc     hl,bc                                          ;#47F6: ED 42
        jr      z,BDOS_WRITE_RANDOM_IY                         ;#47F8: 28 96
        ld      a,(iy+FCB_OFFSET_RANDOM_RECORD+2)              ;#47FA: FD 7E 23
        sbc     a,e                                            ;#47FD: 9B
        jr      c,BDOS_WRITE_RANDOM_IY                         ;#47FE: 38 90
        push    hl                                             ;#4800: E5
        call    BDOS_WRITE_RANDOM_IY                           ;#4801: CD 90 47
        pop     de                                             ;#4804: D1
        or      a                                              ;#4805: B7
        ret     nz                                             ;#4806: C0
        ld      hl,(DTA_POINTER)                               ;#4807: 2A 3D F2
        push    hl                                             ;#480A: E5
        ld      hl,(DIR_BUFFER_PTR)                            ;#480B: 2A 51 F3
        ld      (DTA_POINTER),hl                               ;#480E: 22 3D F2
        ld      b,80h                                          ;#4811: 06 80
ZWRITE_CLEAR_BUF:
        ; Zero a 128-byte record buffer for the fill region
        ld      (hl),a                                         ;#4813: 77
        inc     hl                                             ;#4814: 23
        djnz    ZWRITE_CLEAR_BUF                               ;#4815: 10 FC
        dec     a                                              ;#4817: 3D
        ld      (CACHED_DIR_DRIVE),a                           ;#4818: 32 46 F2
        ld      l,(iy+FCB_OFFSET_RANDOM_RECORD)                ;#481B: FD 6E 21
        ld      h,(iy+FCB_OFFSET_RANDOM_RECORD+1)              ;#481E: FD 66 22
        sbc     hl,de                                          ;#4821: ED 52
        ld      c,l                                            ;#4823: 4D
        ld      b,h                                            ;#4824: 44
        ex      de,hl                                          ;#4825: EB
        ld      d,0                                            ;#4826: 16 00
        ld      a,(iy+FCB_OFFSET_RANDOM_RECORD+2)              ;#4828: FD 7E 23
        sbc     a,d                                            ;#482B: 9A
        ld      e,a                                            ;#482C: 5F
ZWRITE_FILL_LOOP:
        ; Write the zero-fill records one at a time
        push    hl                                             ;#482D: E5
        ld      hl,1                                           ;#482E: 21 01 00
        call    FILE_WRITE_CORE                                ;#4831: CD A3 4C
        call    INC32_DEHL                                     ;#4834: CD 6A 48
        ld      c,l                                            ;#4837: 4D
        ld      b,h                                            ;#4838: 44
        pop     hl                                             ;#4839: E1
        dec     hl                                             ;#483A: 2B
        ld      a,h                                            ;#483B: 7C
        or      l                                              ;#483C: B5
        jr      nz,ZWRITE_FILL_LOOP                            ;#483D: 20 EE
        pop     hl                                             ;#483F: E1
        ld      (DTA_POINTER),hl                               ;#4840: 22 3D F2
        ret                                                    ;#4843: C9

STORE_FILE_POSITION:
        ; Write the 32-bit file position (HL:DE) into FCB offset +21h
        ld      a,(DISK_ERROR_CODE)                            ;#4844: 3A DE F2
        ld      (iy+FCB_OFFSET_RANDOM_RECORD),l                ;#4847: FD 75 21
        ld      (iy+FCB_OFFSET_RANDOM_RECORD+1),h              ;#484A: FD 74 22
        ld      (iy+FCB_OFFSET_RANDOM_RECORD+2),e              ;#484D: FD 73 23
        inc     d                                              ;#4850: 14
        dec     d                                              ;#4851: 15
        ret     z                                              ;#4852: C8
        ld      (iy+FCB_OFFSET_RANDOM_RECORD+3),d              ;#4853: FD 72 24
        ret                                                    ;#4856: C9

LOAD_FILE_POS_1REC:
        ; Load the FCB file position (LOAD_FILE_POSITION) with record count HL=1
        ld      hl,1                                           ;#4857: 21 01 00
LOAD_FILE_POSITION:
        ; Read the 32-bit file position from FCB offset +21h into BC:DE
        push    de                                             ;#485A: D5
        pop     iy                                             ;#485B: FD E1
        ld      c,(iy+FCB_OFFSET_RANDOM_RECORD)                ;#485D: FD 4E 21
        ld      b,(iy+FCB_OFFSET_RANDOM_RECORD+1)              ;#4860: FD 46 22
        ld      e,(iy+FCB_OFFSET_RANDOM_RECORD+2)              ;#4863: FD 5E 23
        ld      d,(iy+FCB_OFFSET_RANDOM_RECORD+3)              ;#4866: FD 56 24
        ret                                                    ;#4869: C9

INC32_DEHL:
        ; 32-bit increment of DE:HL (carry from HL into DE), if not Z
        ret     z                                              ;#486A: C8
        inc     hl                                             ;#486B: 23
        ld      a,h                                            ;#486C: 7C
        or      l                                              ;#486D: B5
        ret     nz                                             ;#486E: C0
        inc     de                                             ;#486F: 13
        ret                                                    ;#4870: C9

RECORD_IO_ABORT:
        ; Abort: set DISK_ERROR_CODE=1, return BC=0 to the caller's caller
        pop     hl                                             ;#4871: E1
        ld      l,c                                            ;#4872: 69
        ld      h,b                                            ;#4873: 60
        ld      a,1                                            ;#4874: 3E 01
        ld      (DISK_ERROR_CODE),a                            ;#4876: 32 DE F2
        xor     a                                              ;#4879: AF
        ld      c,a                                            ;#487A: 4F
        ld      b,a                                            ;#487B: 47
        ret                                                    ;#487C: C9

STORE_RECORD_PARAMS:
        ; Store record position (F2E4h, BC:DE) and count (F2E8h, HL); select FCB drive
        ld      (RECORD_COUNT),hl                              ;#487D: 22 E8 F2
        ld      (RECORD_POSITION),bc                           ;#4880: ED 43 E4 F2
        ld      (RECORD_POSITION_HI),de                        ;#4884: ED 53 E6 F2
        ld      a,(iy)                                         ;#4888: FD 7E 00
        call    SET_ACTIVE_DRIVE                               ;#488B: CD 27 44
        jr      c,RECORD_IO_ABORT                              ;#488E: 38 E1
        ld      de,80h                                         ;#4890: 11 80 00
        ld      a,(FILE_IO_FLAG)                               ;#4893: 3A 06 F3
        or      a                                              ;#4896: B7
        jr      nz,RECORD_CHECK_SIZE                           ;#4897: 20 0F
        ld      a,(iy+FCB_OFFSET_EXTENT_HIGH)                  ;#4899: FD 7E 0E
        ld      d,(iy+FCB_OFFSET_RECORD_COUNT)                 ;#489C: FD 56 0F
        ld      e,a                                            ;#489F: 5F
        or      d                                              ;#48A0: B2
        jr      nz,RECORD_CHECK_SIZE                           ;#48A1: 20 05
        ld      e,80h                                          ;#48A3: 1E 80
        ld      (iy+FCB_OFFSET_EXTENT_HIGH),e                  ;#48A5: FD 73 0E
RECORD_CHECK_SIZE:
        ; Test the FCB record size (defaults to 80h when zero)
        inc     d                                              ;#48A8: 14
        dec     d                                              ;#48A9: 15
        jr      nz,RECORD_CLEAR_HI                             ;#48AA: 20 05
        ld      a,e                                            ;#48AC: 7B
        cp      40h                                            ;#48AD: FE 40
        jr      c,RECORD_SETUP_XFER                            ;#48AF: 38 04
RECORD_CLEAR_HI:
        ; Clear the top byte of the 32-bit record position (RECPOS+3)
        xor     a                                              ;#48B1: AF
        ld      (RECORD_POSITION+3),a                          ;#48B2: 32 E7 F2
RECORD_SETUP_XFER:
        ; Set up the transfer address and clear the I/O flags
        ld      hl,(DTA_POINTER)                               ;#48B5: 2A 3D F2
        ld      (NEXT_TRANSFER_ADDR),hl                        ;#48B8: 22 E2 F2
        xor     a                                              ;#48BB: AF
        ld      (DISK_ERROR_CODE),a                            ;#48BC: 32 DE F2
        ld      (TRANSFER_FLAG),a                              ;#48BF: 32 DF F2
        ld      bc,(RECORD_COUNT)                              ;#48C2: ED 4B E8 F2
        call    MUL16                                          ;#48C6: CD 16 49
        ld      a,(iy+FCB_OFFSET_DEVICE)                       ;#48C9: FD 7E 18
        or      a                                              ;#48CC: B7
        ret     m                                              ;#48CD: F8
        push    bc                                             ;#48CE: C5
        call    GET_DRIVE_WORK_IX                              ;#48CF: CD 55 45
        ld      bc,(RECORD_POSITION)                           ;#48D2: ED 4B E4 F2
        call    MUL16                                          ;#48D6: CD 16 49
        ld      (BYTE_POSITION),bc                             ;#48D9: ED 43 F4 F2
        push    bc                                             ;#48DD: C5
        ld      bc,(RECORD_POSITION_HI)                        ;#48DE: ED 4B E6 F2
        call    MUL16_ADD                                      ;#48E2: CD 1C 49
        ld      (BYTE_POSITION_HI),bc                          ;#48E5: ED 43 F6 F2
        ld      h,b                                            ;#48E9: 60
        ld      l,c                                            ;#48EA: 69
        pop     bc                                             ;#48EB: C1
        ld      e,(ix+DPB_OFFSET_SECTOR_SIZE)                  ;#48EC: DD 5E 02
        ld      d,(ix+DPB_OFFSET_SECTOR_SIZE+1)                ;#48EF: DD 56 03
        call    DIV32                                          ;#48F2: CD 32 49
        ld      (BYTES_IN_SECTOR),hl                           ;#48F5: 22 F2 F2
        ld      (SECTOR_POSITION),bc                           ;#48F8: ED 43 EE F2
        ld      a,(ix+DPB_OFFSET_CLUSMSK)                      ;#48FC: DD 7E 06
        and     c                                              ;#48FF: A1
        ld      (SECTOR_IN_CLUSTER),a                          ;#4900: 32 DD F2
        ld      a,(ix+DPB_OFFSET_CLUSSHFT)                     ;#4903: DD 7E 07
CLUSTER_SHIFT_LOOP:
        ; Shift BC right CLUSSHFT-1 times (= divide relative sector by spc -> cluster)
        dec     a                                              ;#4906: 3D
        jr      z,CLUSTER_SHIFT_DONE                           ;#4907: 28 06
        srl     b                                              ;#4909: CB 38
        rr      c                                              ;#490B: CB 19
        jr      CLUSTER_SHIFT_LOOP                             ;#490D: 18 F7

CLUSTER_SHIFT_DONE:
        ; Store the computed cluster into CURRENT_CLUSTER and return
        ld      (CURRENT_CLUSTER),bc                           ;#490F: ED 43 EC F2
        pop     bc                                             ;#4913: C1
        xor     a                                              ;#4914: AF
        ret                                                    ;#4915: C9

MUL16:
        ; Unsigned BC*DE -> 32-bit product HL:BC (shift-and-add); companion to DIV16
        ; Original label: MUL16
        call    HOOK_MULTIPLY                                  ;#4916: CD 7C F2
        ld      hl,0                                           ;#4919: 21 00 00
MUL16_ADD:
        ; Multiply-add entry: HL:BC = BC*DE + HL (HL is an input addend, not zeroed)
        ; Original label: MULADD
        ld      a,b                                            ;#491C: 78
        ld      b,11h                                          ;#491D: 06 11
        jr      MUL16_SHIFT_BIT                                ;#491F: 18 07

MUL16_LOOP:
        ; MUL16 shift-and-add loop body
        jr      nc,MUL16_SHIFT_HL                              ;#4921: 30 01
        add     hl,de                                          ;#4923: 19
MUL16_SHIFT_HL:
        ; Shift the partial product (H,L) right
        rr      h                                              ;#4924: CB 1C
        rr      l                                              ;#4926: CB 1D
MUL16_SHIFT_BIT:
        ; Shift the next multiplier bit through A:C (loop entry)
        rra                                                    ;#4928: 1F
        rr      c                                              ;#4929: CB 19
        djnz    MUL16_LOOP                                     ;#492B: 10 F4
        ld      b,a                                            ;#492D: 47
        ret                                                    ;#492E: C9

DIV16:
        ; Unsigned BC/DE -> quotient BC, remainder HL (HL preset 0); e.g. LBA->trk/sec
        ; Original label: DIV16
        ld      hl,0                                           ;#492F: 21 00 00
DIV32:
        ; Divide HL:BC by DE -> quotient BC, remainder HL (HOOK_DIVIDE); DIV16 zeroes HL
        call    HOOK_DIVIDE                                    ;#4932: CD 7F F2
        ld      a,b                                            ;#4935: 78
        ld      b,10h                                          ;#4936: 06 10
        rl      c                                              ;#4938: CB 11
        rla                                                    ;#493A: 17
DIV16_LOOP:
        ; DIV16 shift-and-subtract loop body
        rl      l                                              ;#493B: CB 15
        rl      h                                              ;#493D: CB 14
        jr      c,DIV16_HIBIT                                  ;#493F: 38 0D
        sbc     hl,de                                          ;#4941: ED 52
        jr      nc,DIV16_QUOT_BIT                              ;#4943: 30 01
        add     hl,de                                          ;#4945: 19
DIV16_QUOT_BIT:
        ; Record the quotient bit after the trial subtraction
        ccf                                                    ;#4946: 3F
DIV16_QUOT_BIT1:
        ; Record a forced quotient bit (skips the ccf in DIV16_QUOT_BIT)
        rl      c                                              ;#4947: CB 11
        rla                                                    ;#4949: 17
        djnz    DIV16_LOOP                                     ;#494A: 10 EF
        ld      b,a                                            ;#494C: 47
        ret                                                    ;#494D: C9

DIV16_HIBIT:
        ; High dividend bit set: force the subtraction
        or      a                                              ;#494E: B7
        sbc     hl,de                                          ;#494F: ED 52
        jr      DIV16_QUOT_BIT1                                ;#4951: 18 F4

CLAMP_TRANSFER:
        ; Clamp the byte count BC to BYTSEC (F2F2h) and the (ix+2/3) transfer limit
        ld      h,b                                            ;#4953: 60
        ld      l,c                                            ;#4954: 69
        ld      bc,(BYTES_IN_SECTOR)                           ;#4955: ED 4B F2 F2
        ld      a,b                                            ;#4959: 78
        or      c                                              ;#495A: B1
        ld      e,a                                            ;#495B: 5F
        ld      d,a                                            ;#495C: 57
        jr      z,SET_PARTIAL_COUNT                            ;#495D: 28 13
        ld      e,(ix+DPB_OFFSET_SECTOR_SIZE)                  ;#495F: DD 5E 02
        ld      d,(ix+DPB_OFFSET_SECTOR_SIZE+1)                ;#4962: DD 56 03
        ex      de,hl                                          ;#4965: EB
        sbc     hl,bc                                          ;#4966: ED 42
        ex      de,hl                                          ;#4968: EB
        sbc     hl,de                                          ;#4969: ED 52
        jr      nc,SET_PARTIAL_COUNT                           ;#496B: 30 05
        add     hl,de                                          ;#496D: 19
        ex      de,hl                                          ;#496E: EB
        ld      hl,0                                           ;#496F: 21 00 00
SET_PARTIAL_COUNT:
        ; Store DE into PARTIAL_BYTE_COUNT (bytes left in the partial transfer)
        ld      (PARTIAL_BYTE_COUNT),de                        ;#4972: ED 53 F8 F2
        ld      c,l                                            ;#4976: 4D
        ld      b,h                                            ;#4977: 44
        ld      e,(ix+DPB_OFFSET_SECTOR_SIZE)                  ;#4978: DD 5E 02
        ld      d,(ix+DPB_OFFSET_SECTOR_SIZE+1)                ;#497B: DD 56 03
        call    DIV16                                          ;#497E: CD 2F 49
        ld      (REMAINDER_BYTES),hl                           ;#4981: 22 FA F2
        ld      (SECTOR_COUNT),bc                              ;#4984: ED 43 FC F2
        ret                                                    ;#4988: C9

LOCATE_CLUSTER:
        ; Locate the cluster holding the current record (FCB +1Ch..1Fh position)
        call    HOOK_GET_ABS_CLUSTER                           ;#4989: CD 82 F2
        ld      l,(iy+FCB_OFFSET_CURRENT_CLUSTER)              ;#498C: FD 6E 1C
        ld      h,(iy+FCB_OFFSET_CURRENT_CLUSTER+1)            ;#498F: FD 66 1D
        ld      e,(iy+FCB_OFFSET_CURRENT_REL_CLUSTER)          ;#4992: FD 5E 1E
        ld      d,(iy+FCB_OFFSET_CURRENT_REL_CLUSTER+1)        ;#4995: FD 56 1F
        ld      a,l                                            ;#4998: 7D
        or      h                                              ;#4999: B4
        jr      z,CLUSTER_AT_START                             ;#499A: 28 33
        push    bc                                             ;#499C: C5
        ld      a,c                                            ;#499D: 79
        sub     e                                              ;#499E: 93
        ld      c,a                                            ;#499F: 4F
        ld      a,b                                            ;#49A0: 78
        sbc     a,d                                            ;#49A1: 9A
        ld      b,a                                            ;#49A2: 47
        jr      nc,FAT_WALK_RESUME                             ;#49A3: 30 0B
        pop     bc                                             ;#49A5: C1
        ld      de,0                                           ;#49A6: 11 00 00
        ld      l,(iy+FCB_OFFSET_START_CLUSTER)                ;#49A9: FD 6E 1A
        ld      h,(iy+FCB_OFFSET_START_CLUSTER+1)              ;#49AC: FD 66 1B
        push    af                                             ;#49AF: F5
FAT_WALK_RESUME:
        ; Balance the stack and walk the FAT chain from the current cluster
        pop     af                                             ;#49B0: F1
FAT_NEXT_CLUSTER:
        ; Read cluster BC's FAT entry (READ_FAT_ENTRY); end-of-chain if >= 0FF8h
        call    HOOK_NEXT_ABS_CLUSTER                          ;#49B1: CD 85 F2
        ld      a,b                                            ;#49B4: 78
        or      c                                              ;#49B5: B1
        ret     z                                              ;#49B6: C8
        push    de                                             ;#49B7: D5
        push    hl                                             ;#49B8: E5
        call    READ_FAT_ENTRY                                 ;#49B9: CD F4 41
        pop     de                                             ;#49BC: D1
        ld      a,h                                            ;#49BD: 7C
        cp      0Fh                                            ;#49BE: FE 0F
        jr      c,FAT_CHAIN_STEP                               ;#49C0: 38 05
        ld      a,l                                            ;#49C2: 7D
        cp      0F8h                                           ;#49C3: FE F8
        jr      nc,FAT_CHAIN_END                               ;#49C5: 30 05
FAT_CHAIN_STEP:
        ; Advance to the next cluster in the chain (not end-of-chain)
        pop     de                                             ;#49C7: D1
        inc     de                                             ;#49C8: 13
        dec     bc                                             ;#49C9: 0B
        jr      FAT_NEXT_CLUSTER                               ;#49CA: 18 E5

FAT_CHAIN_END:
        ; End of the cluster chain reached (>= 0FF8h)
        ex      de,hl                                          ;#49CC: EB
        pop     de                                             ;#49CD: D1
        ret                                                    ;#49CE: C9

CLUSTER_AT_START:
        ; File position is at the very start (cluster field zero)
        inc     bc                                             ;#49CF: 03
        dec     de                                             ;#49D0: 1B
        ret                                                    ;#49D1: C9

CHECK_SECTOR_BUFFERED:
        ; Compute CURRENT_CLUSTER's sector; reload (49F0h) if it differs from BUFSEC
        ld      (PREREAD_OFFSET),a                             ;#49D2: 32 E0 F2
        ld      hl,(CURRENT_CLUSTER)                           ;#49D5: 2A EC F2
        ld      a,(SECTOR_IN_CLUSTER)                          ;#49D8: 3A DD F2
        call    CLUSTER_TO_SECTOR                              ;#49DB: CD DB 4E
        ex      de,hl                                          ;#49DE: EB
        ld      hl,(BUFFERED_SECTOR)                           ;#49DF: 2A 3F F2
        sbc     hl,de                                          ;#49E2: ED 52
        jr      nz,RELOAD_SECTOR_BUFFER                        ;#49E4: 20 0A
        ld      a,(ACTIVE_DRIVE)                               ;#49E6: 3A E1 F2
        ld      l,a                                            ;#49E9: 6F
        ld      a,(BUFFER_DRIVE)                               ;#49EA: 3A 41 F2
        cp      l                                              ;#49ED: BD
        jr      z,SECTOR_READY                                 ;#49EE: 28 2B
RELOAD_SECTOR_BUFFER:
        ; Flush the dirty buffer and read the needed sector
        push    de                                             ;#49F0: D5
        push    ix                                             ;#49F1: DD E5
        call    FLUSH_DIRTY_BUFFER                             ;#49F3: CD 2D 47
        pop     ix                                             ;#49F6: DD E1
        pop     de                                             ;#49F8: D1
        ld      a,(PREREAD_OFFSET)                             ;#49F9: 3A E0 F2
        or      a                                              ;#49FC: B7
        jr      nz,MARK_SECTOR_BUFFERED                        ;#49FD: 20 0E
        dec     a                                              ;#49FF: 3D
        ld      (BUFFER_DRIVE),a                               ;#4A00: 32 41 F2
        ld      hl,(SECTOR_BUFFER_PTR)                         ;#4A03: 2A 4F F3
        ld      b,1                                            ;#4A06: 06 01
        push    de                                             ;#4A08: D5
        call    READ_FILE_SECTORS                              ;#4A09: CD C5 46
        pop     de                                             ;#4A0C: D1
MARK_SECTOR_BUFFERED:
        ; Record the newly buffered sector and drive
        ld      (BUFFERED_SECTOR),de                           ;#4A0D: ED 53 3F F2
        ld      a,(ACTIVE_DRIVE)                               ;#4A11: 3A E1 F2
        ld      (BUFFER_DRIVE),a                               ;#4A14: 32 41 F2
        ld      (BUFFER_DRIVE_IX),ix                           ;#4A17: DD 22 43 F2
SECTOR_READY:
        ; Sector already in the buffer; set up the transfer pointer
        ld      a,1                                            ;#4A1B: 3E 01
        ld      (TRANSFER_FLAG),a                              ;#4A1D: 32 DF F2
        ld      hl,(NEXT_TRANSFER_ADDR)                        ;#4A20: 2A E2 F2
        push    hl                                             ;#4A23: E5
        ld      bc,(PARTIAL_BYTE_COUNT)                        ;#4A24: ED 4B F8 F2
        add     hl,bc                                          ;#4A28: 09
        ld      (NEXT_TRANSFER_ADDR),hl                        ;#4A29: 22 E2 F2
        ld      hl,(SECTOR_BUFFER_PTR)                         ;#4A2C: 2A 4F F3
        ld      de,(BYTES_IN_SECTOR)                           ;#4A2F: ED 5B F2 F2
        add     hl,de                                          ;#4A33: 19
        pop     de                                             ;#4A34: D1
        ret                                                    ;#4A35: C9

PARTIAL_READ:
        ; Partial-sector read: move PARTIAL_BYTE_COUNT bytes from disk buffer to DTA
        call    HOOK_PARTIAL_READ                              ;#4A36: CD 88 F2
        ld      hl,(PARTIAL_BYTE_COUNT)                        ;#4A39: 2A F8 F2
        ld      a,h                                            ;#4A3C: 7C
        or      l                                              ;#4A3D: B5
        ret     z                                              ;#4A3E: C8
        xor     a                                              ;#4A3F: AF
        call    CHECK_SECTOR_BUFFERED                          ;#4A40: CD D2 49
        jp      BANKED_BLKMOV                                  ;#4A43: C3 D9 F1

PARTIAL_WRITE:
        ; Partial-sector write: move PARTIAL_BYTE_COUNT bytes from DTA to disk buffer
        call    HOOK_PARTIAL_WRITE                             ;#4A46: CD 8B F2
        ld      hl,(PARTIAL_BYTE_COUNT)                        ;#4A49: 2A F8 F2
        ld      a,h                                            ;#4A4C: 7C
        or      l                                              ;#4A4D: B5
        ret     z                                              ;#4A4E: C8
        ld      hl,(SECTOR_POSITION)                           ;#4A4F: 2A EE F2
        inc     hl                                             ;#4A52: 23
        ld      (SECTOR_POSITION),hl                           ;#4A53: 22 EE F2
        xor     a                                              ;#4A56: AF
        ex      de,hl                                          ;#4A57: EB
        ld      hl,(TOTAL_SECTORS)                             ;#4A58: 2A F0 F2
        sbc     hl,de                                          ;#4A5B: ED 52
        rra                                                    ;#4A5D: 1F
        call    CHECK_SECTOR_BUFFERED                          ;#4A5E: CD D2 49
        ex      de,hl                                          ;#4A61: EB
        call    BANKED_BLKMOV                                  ;#4A62: CD D9 F1
        ld      a,1                                            ;#4A65: 3E 01
        ld      (BUFFER_DIRTY),a                               ;#4A67: 32 42 F2
        ret                                                    ;#4A6A: C9

INIT_PARTIAL_COUNT:
        ; Zero BYTSEC (F2F2h), set PARTIAL_BYTE_COUNT from BYTCT2 (F2FAh); CY if nonzero
        ld      hl,0                                           ;#4A6B: 21 00 00
        ld      (BYTES_IN_SECTOR),hl                           ;#4A6E: 22 F2 F2
        ld      hl,(REMAINDER_BYTES)                           ;#4A71: 2A FA F2
        ld      (PARTIAL_BYTE_COUNT),hl                        ;#4A74: 22 F8 F2
        ld      a,h                                            ;#4A77: 7C
        or      l                                              ;#4A78: B5
        scf                                                    ;#4A79: 37
        ret     z                                              ;#4A7A: C8
NEXT_CLUSTER:
        ; Follow the FAT12 chain: next cluster via READ_FAT_ENTRY; EOF if cluster >= 0FF8h
        ld      a,(TRANSFER_FLAG)                              ;#4A7B: 3A DF F2
        or      a                                              ;#4A7E: B7
        ret     z                                              ;#4A7F: C8
        ld      a,(SECTOR_IN_CLUSTER)                          ;#4A80: 3A DD F2
        cp      (ix+DPB_OFFSET_CLUSMSK)                        ;#4A83: DD BE 06
        jr      c,ADVANCE_IN_CLUSTER                           ;#4A86: 38 1A
        ld      de,(CURRENT_CLUSTER)                           ;#4A88: ED 5B EC F2
        ld      hl,FAT12_EOF                                   ;#4A8C: 21 F7 0F
        sbc     hl,de                                          ;#4A8F: ED 52
        ret     c                                              ;#4A91: D8
        ex      de,hl                                          ;#4A92: EB
        call    READ_FAT_ENTRY                                 ;#4A93: CD F4 41
        ld      (CURRENT_CLUSTER),hl                           ;#4A96: 22 EC F2
        ld      hl,(LAST_POSITION)                             ;#4A99: 2A EA F2
        inc     hl                                             ;#4A9C: 23
        ld      (LAST_POSITION),hl                             ;#4A9D: 22 EA F2
        ld      a,0FFh                                         ;#4AA0: 3E FF
ADVANCE_IN_CLUSTER:
        ; Bump SECTOR_IN_CLUSTER, staying within the current cluster (no chain follow)
        inc     a                                              ;#4AA2: 3C
        ld      (SECTOR_IN_CLUSTER),a                          ;#4AA3: 32 DD F2
        or      a                                              ;#4AA6: B7
        ret                                                    ;#4AA7: C9

COPY_UNTIL_CR:
        ; Copy bytes HL->DE (ldi) until a CR (0Dh) is seen
        ld      a,(hl)                                         ;#4AA8: 7E
        ldi                                                    ;#4AA9: ED A0
        cp      CHAR_CR                                        ;#4AAB: FE 0D
        jr      nz,COPY_CHECK_LF                               ;#4AAD: 20 02
        ld      (hl),CHAR_LF                                   ;#4AAF: 36 0A
COPY_CHECK_LF:
        ; COPY_UNTIL_CR: after the CR, test/append LF and check for the line end
        cp      CHAR_LF                                        ;#4AB1: FE 0A
        jr      z,COPY_LINE_DONE                               ;#4AB3: 28 15
        ld      a,b                                            ;#4AB5: 78
        or      c                                              ;#4AB6: B1
        jr      nz,COPY_UNTIL_CR                               ;#4AB7: 20 EF
SAVE_XFER_STATE:
        ; Save CONTINUE_POSITION (HL) and NEXT_TRANSFER_ADDR (DE) after a record read
        ld      (CONTINUE_POSITION),hl                         ;#4AB9: 22 00 F3
SAVE_XFER_ADDR:
        ; SAVE_XFER_STATE alt entry: store NEXT_TRANSFER_ADDR only
        ld      (NEXT_TRANSFER_ADDR),de                        ;#4ABC: ED 53 E2 F2
        jp      nz,COMPUTE_BYTES_READ                          ;#4AC0: C2 E2 4B
        res     6,(iy+FCB_OFFSET_DEVICE)                       ;#4AC3: FD CB 18 B6
        jp      COMPUTE_BYTES_READ                             ;#4AC7: C3 E2 4B

COPY_LINE_DONE:
        ; COPY_UNTIL_CR: line terminator reached, emit it and finish
        call    PUT_TTY_CHAR                                   ;#4ACA: CD A8 53
        ld      hl,0                                           ;#4ACD: 21 00 00
        ld      a,c                                            ;#4AD0: 79
        or      b                                              ;#4AD1: B0
        jr      nz,PREP_CONSOLE_LINE                           ;#4AD2: 20 25
        inc     a                                              ;#4AD4: 3C
        jr      SAVE_XFER_STATE                                ;#4AD5: 18 E2

READ_AUX_BYTE:
        ; Read a byte from the AUX device (BDOS_AUXIN) into the DTA; 1Ah = EOF
        ld      de,(NEXT_TRANSFER_ADDR)                        ;#4AD7: ED 5B E2 F2
        inc     a                                              ;#4ADB: 3C
        jr      z,RESUME_OR_READLINE                           ;#4ADC: 28 14
        inc     a                                              ;#4ADE: 3C
        jr      nz,SAVE_XFER_ADDR                              ;#4ADF: 20 DB
AUX_READ_LOOP:
        ; Read AUX bytes into the DTA until the count is 0 or EOF (1Ah) is seen
        call    BDOS_AUXIN                                     ;#4AE1: CD 6E 54
        ld      (de),a                                         ;#4AE4: 12
        inc     de                                             ;#4AE5: 13
        cp      CHAR_EOF                                       ;#4AE6: FE 1A
        jr      z,SAVE_XFER_ADDR                               ;#4AE8: 28 D2
        dec     bc                                             ;#4AEA: 0B
        ld      a,b                                            ;#4AEB: 78
        or      c                                              ;#4AEC: B1
        jr      nz,AUX_READ_LOOP                               ;#4AED: 20 F2
        inc     a                                              ;#4AEF: 3C
        jr      SAVE_XFER_ADDR                                 ;#4AF0: 18 CA

RESUME_OR_READLINE:
        ; Resume the buffered copy (CONTINUE_POSITION) or read a fresh console line
        ld      hl,(CONTINUE_POSITION)                         ;#4AF2: 2A 00 F3
        ld      a,h                                            ;#4AF5: 7C
        or      l                                              ;#4AF6: B5
        jr      nz,COPY_UNTIL_CR                               ;#4AF7: 20 AF
PREP_CONSOLE_LINE:
        ; Set the CONSOLE_BUFFER max length before reading a line
        ld      hl,80h                                         ;#4AF9: 21 80 00
        ld      a,(CONSOLE_BUFFER)                             ;#4AFC: 3A D9 F4
        cp      l                                              ;#4AFF: BD
        jr      z,READ_CONSOLE_LINE                            ;#4B00: 28 03
        ld      (CONSOLE_BUFFER),hl                            ;#4B02: 22 D9 F4
READ_CONSOLE_LINE:
        ; Save regs and read a console line via BDOS_BUFIN
        push    bc                                             ;#4B05: C5
        push    de                                             ;#4B06: D5
        ld      de,CONSOLE_BUFFER                              ;#4B07: 11 D9 F4
        call    BDOS_BUFIN                                     ;#4B0A: CD E0 50
        pop     de                                             ;#4B0D: D1
        pop     bc                                             ;#4B0E: C1
        ; first typed char
        ld      hl,CONSOLE_BUFFER+2                            ;#4B0F: 21 DB F4
        ld      a,(hl)                                         ;#4B12: 7E
        cp      CHAR_EOF                                       ;#4B13: FE 1A
        jr      nz,COPY_UNTIL_CR                               ;#4B15: 20 91
        ld      (de),a                                         ;#4B17: 12
        inc     de                                             ;#4B18: 13
        ld      a,CHAR_LF                                      ;#4B19: 3E 0A
        call    PUT_TTY_CHAR                                   ;#4B1B: CD A8 53
        xor     a                                              ;#4B1E: AF
        ld      h,a                                            ;#4B1F: 67
        ld      l,a                                            ;#4B20: 6F
        jr      SAVE_XFER_STATE                                ;#4B21: 18 96

FILE_READ_CORE:
        ; Read-transfer core: clamp to remaining bytes, follow chain, copy to DTA
        call    STORE_RECORD_PARAMS                            ;#4B23: CD 7D 48
        jp      m,READ_AUX_BYTE                                ;#4B26: FA D7 4A
        ld      l,(iy+FCB_OFFSET_FILESIZE)                     ;#4B29: FD 6E 10
        ld      h,(iy+FCB_OFFSET_FILESIZE+1)                   ;#4B2C: FD 66 11
        ld      de,(BYTE_POSITION)                             ;#4B2F: ED 5B F4 F2
        or      a                                              ;#4B33: B7
        sbc     hl,de                                          ;#4B34: ED 52
        push    hl                                             ;#4B36: E5
        ld      l,(iy+FCB_OFFSET_FILESIZE+2)                   ;#4B37: FD 6E 12
        ld      h,(iy+FCB_OFFSET_FILESIZE+3)                   ;#4B3A: FD 66 13
        ld      de,(BYTE_POSITION_HI)                          ;#4B3D: ED 5B F6 F2
        sbc     hl,de                                          ;#4B41: ED 52
        pop     hl                                             ;#4B43: E1
        jp      c,RECORD_IO_ERROR                              ;#4B44: DA 97 4C
        jr      nz,FILE_READ_START                             ;#4B47: 20 0D
        ld      a,h                                            ;#4B49: 7C
        or      l                                              ;#4B4A: B5
        jp      z,RECORD_IO_ERROR                              ;#4B4B: CA 97 4C
        push    hl                                             ;#4B4E: E5
        sbc     hl,bc                                          ;#4B4F: ED 42
        pop     hl                                             ;#4B51: E1
        jr      nc,FILE_READ_START                             ;#4B52: 30 02
        ld      b,h                                            ;#4B54: 44
        ld      c,l                                            ;#4B55: 4D
FILE_READ_START:
        ; Begin the read transfer: clamp count, locate the cluster
        call    HOOK_READ_REC_START                            ;#4B56: CD 8E F2
        call    CLAMP_TRANSFER                                 ;#4B59: CD 53 49
        ld      bc,(CURRENT_CLUSTER)                           ;#4B5C: ED 4B EC F2
        call    LOCATE_CLUSTER                                 ;#4B60: CD 89 49
        ld      a,b                                            ;#4B63: 78
        or      c                                              ;#4B64: B1
        jp      nz,RECORD_IO_ERROR                             ;#4B65: C2 97 4C
        ld      (CURRENT_CLUSTER),hl                           ;#4B68: 22 EC F2
        ld      (LAST_POSITION),de                             ;#4B6B: ED 53 EA F2
        call    PARTIAL_READ                                   ;#4B6F: CD 36 4A
        ld      hl,(SECTOR_COUNT)                              ;#4B72: 2A FC F2
        ld      a,h                                            ;#4B75: 7C
        or      l                                              ;#4B76: B5
        jp      z,DO_PARTIAL_READ                              ;#4B77: CA DC 4B
        call    NEXT_CLUSTER                                   ;#4B7A: CD 7B 4A
        jr      c,COMPUTE_BYTES_READ                           ;#4B7D: 38 63
        ld      a,1                                            ;#4B7F: 3E 01
        ld      (TRANSFER_FLAG),a                              ;#4B81: 32 DF F2
        ld      a,(SECTOR_IN_CLUSTER)                          ;#4B84: 3A DD F2
        ld      bc,(SECTOR_COUNT)                              ;#4B87: ED 4B FC F2
        ld      hl,(CURRENT_CLUSTER)                           ;#4B8B: 2A EC F2
READ_SEQ_SECTORS:
        ; Read a run of contiguous sectors directly into the DTA
        push    bc                                             ;#4B8E: C5
        call    CALC_SEQ_SECTORS                               ;#4B8F: CD 48 4E
        push    bc                                             ;#4B92: C5
        push    af                                             ;#4B93: F5
        ld      b,a                                            ;#4B94: 47
        call    READ_FILE_SECTORS                              ;#4B95: CD C5 46
        pop     af                                             ;#4B98: F1
        ld      c,a                                            ;#4B99: 4F
        ld      b,0                                            ;#4B9A: 06 00
        jr      c,READ_SECTORS_DONE                            ;#4B9C: 38 23
        ld      a,(BUFFER_DIRTY)                               ;#4B9E: 3A 42 F2
        or      a                                              ;#4BA1: B7
        jr      z,READ_SECTORS_DONE                            ;#4BA2: 28 1D
        push    bc                                             ;#4BA4: C5
        ld      c,(ix+DPB_OFFSET_SECTOR_SIZE)                  ;#4BA5: DD 4E 02
        ld      b,(ix+DPB_OFFSET_SECTOR_SIZE+1)                ;#4BA8: DD 46 03
        push    bc                                             ;#4BAB: C5
        push    hl                                             ;#4BAC: E5
        ld      hl,(BUFFERED_SECTOR)                           ;#4BAD: 2A 3F F2
        sbc     hl,de                                          ;#4BB0: ED 52
        ex      de,hl                                          ;#4BB2: EB
        call    MUL16                                          ;#4BB3: CD 16 49
        pop     hl                                             ;#4BB6: E1
        add     hl,bc                                          ;#4BB7: 09
        pop     bc                                             ;#4BB8: C1
        ex      de,hl                                          ;#4BB9: EB
        ld      hl,(SECTOR_BUFFER_PTR)                         ;#4BBA: 2A 4F F3
        call    BANKED_BLKMOV                                  ;#4BBD: CD D9 F1
        pop     bc                                             ;#4BC0: C1
READ_SECTORS_DONE:
        ; After the sector run, account the bytes transferred
        pop     de                                             ;#4BC1: D1
        pop     hl                                             ;#4BC2: E1
        or      a                                              ;#4BC3: B7
        sbc     hl,bc                                          ;#4BC4: ED 42
        jr      z,DO_PARTIAL_READ                              ;#4BC6: 28 14
        ld      c,l                                            ;#4BC8: 4D
        ld      b,h                                            ;#4BC9: 44
        ld      hl,FAT12_EOF                                   ;#4BCA: 21 F7 0F
        sbc     hl,de                                          ;#4BCD: ED 52
        jr      c,COMPUTE_BYTES_READ                           ;#4BCF: 38 11
        ld      hl,(LAST_POSITION)                             ;#4BD1: 2A EA F2
        inc     hl                                             ;#4BD4: 23
        ld      (LAST_POSITION),hl                             ;#4BD5: 22 EA F2
        xor     a                                              ;#4BD8: AF
        ex      de,hl                                          ;#4BD9: EB
        jr      READ_SEQ_SECTORS                               ;#4BDA: 18 B2

DO_PARTIAL_READ:
        ; INIT_PARTIAL_COUNT then PARTIAL_READ: transfer the leading partial-sector bytes
        call    INIT_PARTIAL_COUNT                             ;#4BDC: CD 6B 4A
        call    nc,PARTIAL_READ                                ;#4BDF: D4 36 4A
COMPUTE_BYTES_READ:
        ; After a record read (HOOK_READ_REC_FINISH): BC = NEXTAD (F2E2h) - DTA
        call    HOOK_READ_REC_FINISH                           ;#4BE2: CD 91 F2
        ld      hl,(NEXT_TRANSFER_ADDR)                        ;#4BE5: 2A E2 F2
        ld      de,(DTA_POINTER)                               ;#4BE8: ED 5B 3D F2
        or      a                                              ;#4BEC: B7
        sbc     hl,de                                          ;#4BED: ED 52
        ld      c,l                                            ;#4BEF: 4D
        ld      b,h                                            ;#4BF0: 44
        ld      de,80h                                         ;#4BF1: 11 80 00
        ld      a,(FILE_IO_FLAG)                               ;#4BF4: 3A 06 F3
        or      a                                              ;#4BF7: B7
        jr      nz,BYTES_TO_RECORDS                            ;#4BF8: 20 06
        ld      e,(iy+FCB_OFFSET_EXTENT_HIGH)                  ;#4BFA: FD 5E 0E
        ld      d,(iy+FCB_OFFSET_RECORD_COUNT)                 ;#4BFD: FD 56 0F
BYTES_TO_RECORDS:
        ; Divide the bytes read by the record size to get a record count
        call    DIV16                                          ;#4C00: CD 2F 49
        ld      a,h                                            ;#4C03: 7C
        or      l                                              ;#4C04: B5
        jr      z,CHECK_RECORD_COUNT                           ;#4C05: 28 10
        inc     bc                                             ;#4C07: 03
        ex      de,hl                                          ;#4C08: EB
        sbc     hl,de                                          ;#4C09: ED 52
        ld      de,(NEXT_TRANSFER_ADDR)                        ;#4C0B: ED 5B E2 F2
PAD_LAST_RECORD:
        ; Zero-pad the trailing partial record
        xor     a                                              ;#4C0F: AF
        ld      (de),a                                         ;#4C10: 12
        inc     de                                             ;#4C11: 13
        dec     hl                                             ;#4C12: 2B
        ld      a,h                                            ;#4C13: 7C
        or      l                                              ;#4C14: B5
        jr      nz,PAD_LAST_RECORD                             ;#4C15: 20 F8
CHECK_RECORD_COUNT:
        ; Compare records transferred vs requested; flag EOF if short
        ld      hl,(RECORD_COUNT)                              ;#4C17: 2A E8 F2
        sbc     hl,bc                                          ;#4C1A: ED 42
        jr      z,SAVE_FCB_POSITION                            ;#4C1C: 28 04
        inc     a                                              ;#4C1E: 3C
        ld      (DISK_ERROR_CODE),a                            ;#4C1F: 32 DE F2
SAVE_FCB_POSITION:
        ; Save CURRENT_CLUSTER and LASTPO into the FCB position fields (iy+1Ch..1Fh)
        call    HOOK_READ_REC_END                              ;#4C22: CD 94 F2
        ld      hl,(CURRENT_CLUSTER)                           ;#4C25: 2A EC F2
        ld      (iy+FCB_OFFSET_CURRENT_CLUSTER),l              ;#4C28: FD 75 1C
        ld      (iy+FCB_OFFSET_CURRENT_CLUSTER+1),h            ;#4C2B: FD 74 1D
        ld      hl,(LAST_POSITION)                             ;#4C2E: 2A EA F2
        ld      (iy+FCB_OFFSET_CURRENT_REL_CLUSTER),l          ;#4C31: FD 75 1E
        ld      (iy+FCB_OFFSET_CURRENT_REL_CLUSTER+1),h        ;#4C34: FD 74 1F
LOAD_RECORD_POS:
        ; Load the 32-bit RECORD_POSITION into HL:DE
        ld      hl,(RECORD_POSITION)                           ;#4C37: 2A E4 F2
        ld      de,(RECORD_POSITION_HI)                        ;#4C3A: ED 5B E6 F2
        ld      a,b                                            ;#4C3E: 78
        or      c                                              ;#4C3F: B1
        ret     z                                              ;#4C40: C8
        dec     bc                                             ;#4C41: 0B
        add     hl,bc                                          ;#4C42: 09
        inc     bc                                             ;#4C43: 03
        ret     nc                                             ;#4C44: D0
        inc     de                                             ;#4C45: 13
        ret                                                    ;#4C46: C9

WRITE_TO_DEVICE:
        ; Write the record to a character device (CON/AUX/LST)
        ld      hl,(DTA_POINTER)                               ;#4C47: 2A 3D F2
        or      40h                                            ;#4C4A: F6 40
        inc     a                                              ;#4C4C: 3C
        jr      z,CONOUT_LOOP                                  ;#4C4D: 28 24
        inc     a                                              ;#4C4F: 3C
        jr      z,AUXOUT_LOOP                                  ;#4C50: 28 11
        inc     a                                              ;#4C52: 3C
LPTOUT_LOOP:
        ; Send successive (HL) bytes to the printer via LPTOUT_CHECKED
        jr      z,LOAD_REC_COUNT_POS                           ;#4C53: 28 2C
        ld      a,(hl)                                         ;#4C55: 7E
        inc     hl                                             ;#4C56: 23
        cp      CHAR_EOF                                       ;#4C57: FE 1A
        jr      z,LOAD_REC_COUNT_POS                           ;#4C59: 28 26
        call    LPTOUT_CHECKED                                 ;#4C5B: CD 66 54
        dec     bc                                             ;#4C5E: 0B
        ld      a,b                                            ;#4C5F: 78
        or      c                                              ;#4C60: B1
        jr      LPTOUT_LOOP                                    ;#4C61: 18 F0

AUXOUT_LOOP:
        ; Send successive (HL) bytes to the aux device via AUXOUT_CHECKED
        ld      a,(hl)                                         ;#4C63: 7E
        inc     hl                                             ;#4C64: 23
        call    AUXOUT_CHECKED                                 ;#4C65: CD 75 54
        cp      CHAR_EOF                                       ;#4C68: FE 1A
        jr      z,LOAD_REC_COUNT_POS                           ;#4C6A: 28 15
        dec     bc                                             ;#4C6C: 0B
        ld      a,b                                            ;#4C6D: 78
        or      c                                              ;#4C6E: B1
        jr      nz,AUXOUT_LOOP                                 ;#4C6F: 20 F2
        jr      LOAD_REC_COUNT_POS                             ;#4C71: 18 0E

CONOUT_LOOP:
        ; Send successive (HL) bytes to the console via PUT_TTY_CHAR
        ld      a,(hl)                                         ;#4C73: 7E
        inc     hl                                             ;#4C74: 23
        cp      CHAR_EOF                                       ;#4C75: FE 1A
        jr      z,LOAD_REC_COUNT_POS                           ;#4C77: 28 08
        call    PUT_TTY_CHAR                                   ;#4C79: CD A8 53
        dec     bc                                             ;#4C7C: 0B
        ld      a,b                                            ;#4C7D: 78
        or      c                                              ;#4C7E: B1
        jr      nz,CONOUT_LOOP                                 ;#4C7F: 20 F2
LOAD_REC_COUNT_POS:
        ; Load RECORD_COUNT into BC, then fall into LOAD_RECORD_POS
        ld      bc,(RECORD_COUNT)                              ;#4C81: ED 4B E8 F2
        jr      LOAD_RECORD_POS                                ;#4C85: 18 B0

WRITE_NEXT_CLUSTER:
        ; Next cluster (FAT_NEXT_CLUSTER), or ALLOC_CLUSTERS if the chain ended
        ld      c,e                                            ;#4C87: 4B
        ld      b,d                                            ;#4C88: 42
        call    FAT_NEXT_CLUSTER                               ;#4C89: CD B1 49
        ld      a,b                                            ;#4C8C: 78
        or      c                                              ;#4C8D: B1
        jp      z,WRITE_PARTIAL_TAIL                           ;#4C8E: CA 41 4D
        call    ALLOC_CLUSTERS                                 ;#4C91: CD 12 4F
        jp      nc,WRITE_PARTIAL_TAIL                          ;#4C94: D2 41 4D
RECORD_IO_ERROR:
        ; Record I/O error: HOOK_REC_ERROR, set DSKERR (F2DEh), clear count, rejoin 4C37h
        call    HOOK_REC_ERROR                                 ;#4C97: CD 97 F2
        xor     a                                              ;#4C9A: AF
        ld      c,a                                            ;#4C9B: 4F
        ld      b,a                                            ;#4C9C: 47
        inc     a                                              ;#4C9D: 3C
        ld      (DISK_ERROR_CODE),a                            ;#4C9E: 32 DE F2
        jr      LOAD_RECORD_POS                                ;#4CA1: 18 94

FILE_WRITE_CORE:
        ; Write-transfer core: extend the file as needed, copy from the DTA
        call    STORE_RECORD_PARAMS                            ;#4CA3: CD 7D 48
        push    af                                             ;#4CA6: F5
        push    bc                                             ;#4CA7: C5
        call    PACK_DIR_DATE                                  ;#4CA8: CD 96 54
        ld      (iy+FCB_OFFSET_DATE),c                         ;#4CAB: FD 71 14
        ld      (iy+FCB_OFFSET_DATE+1),b                       ;#4CAE: FD 70 15
        ld      (iy+FCB_OFFSET_TIME),e                         ;#4CB1: FD 73 16
        ld      (iy+FCB_OFFSET_TIME+1),d                       ;#4CB4: FD 72 17
        pop     bc                                             ;#4CB7: C1
        pop     af                                             ;#4CB8: F1
        jp      m,WRITE_TO_DEVICE                              ;#4CB9: FA 47 4C
        res     6,(iy+FCB_OFFSET_DEVICE)                       ;#4CBC: FD CB 18 B6
        push    bc                                             ;#4CC0: C5
        call    CLAMP_TRANSFER                                 ;#4CC1: CD 53 49
        pop     bc                                             ;#4CC4: C1
        ld      hl,(BYTE_POSITION)                             ;#4CC5: 2A F4 F2
        ld      de,(BYTE_POSITION_HI)                          ;#4CC8: ED 5B F6 F2
        ld      a,b                                            ;#4CCC: 78
        or      c                                              ;#4CCD: B1
        jp      z,EXTEND_FILE                                  ;#4CCE: CA DD 4D
        dec     bc                                             ;#4CD1: 0B
        add     hl,bc                                          ;#4CD2: 09
        jr      nc,WRITE_CALC_SECTOR                           ;#4CD3: 30 01
        inc     de                                             ;#4CD5: 13
WRITE_CALC_SECTOR:
        ; Compute the end sector of the write (DIV32 by sector size)
        ld      b,h                                            ;#4CD6: 44
        ld      c,l                                            ;#4CD7: 4D
        ex      de,hl                                          ;#4CD8: EB
        ld      e,(ix+DPB_OFFSET_SECTOR_SIZE)                  ;#4CD9: DD 5E 02
        ld      d,(ix+DPB_OFFSET_SECTOR_SIZE+1)                ;#4CDC: DD 56 03
        call    DIV32                                          ;#4CDF: CD 32 49
        ld      h,b                                            ;#4CE2: 60
        ld      l,c                                            ;#4CE3: 69
        ld      b,(ix+DPB_OFFSET_CLUSSHFT)                     ;#4CE4: DD 46 07
        dec     b                                              ;#4CE7: 05
        jr      z,WRITE_CALC_START                             ;#4CE8: 28 06
WRITE_CLUSTER_SHIFT:
        ; Shift the sector index down to a cluster index
        srl     h                                              ;#4CEA: CB 3C
        rr      l                                              ;#4CEC: CB 1D
        djnz    WRITE_CLUSTER_SHIFT                            ;#4CEE: 10 FA
WRITE_CALC_START:
        ; Compute the starting cluster of the write region
        push    hl                                             ;#4CF0: E5
        ld      c,(iy+FCB_OFFSET_FILESIZE)                     ;#4CF1: FD 4E 10
        ld      b,(iy+FCB_OFFSET_FILESIZE+1)                   ;#4CF4: FD 46 11
        ld      l,(iy+FCB_OFFSET_FILESIZE+2)                   ;#4CF7: FD 6E 12
        ld      h,(iy+FCB_OFFSET_FILESIZE+3)                   ;#4CFA: FD 66 13
        call    DIV32                                          ;#4CFD: CD 32 49
        ld      a,h                                            ;#4D00: 7C
        or      l                                              ;#4D01: B5
        jr      z,WRITE_LOCATE_CLUSTER                         ;#4D02: 28 01
        inc     bc                                             ;#4D04: 03
WRITE_LOCATE_CLUSTER:
        ; Record the sector count and locate the starting cluster
        call    HOOK_WRITE_REC_START                           ;#4D05: CD 9A F2
        ld      (TOTAL_SECTORS),bc                             ;#4D08: ED 43 F0 F2
        ld      bc,(CURRENT_CLUSTER)                           ;#4D0C: ED 4B EC F2
        call    LOCATE_CLUSTER                                 ;#4D10: CD 89 49
        ld      (CURRENT_CLUSTER),hl                           ;#4D13: 22 EC F2
        ld      (LAST_POSITION),de                             ;#4D16: ED 53 EA F2
        ex      (sp),hl                                        ;#4D1A: E3
        or      a                                              ;#4D1B: B7
        sbc     hl,de                                          ;#4D1C: ED 52
        ex      de,hl                                          ;#4D1E: EB
        pop     hl                                             ;#4D1F: E1
        jr      z,WRITE_PARTIAL_TAIL                           ;#4D20: 28 1F
        ld      a,b                                            ;#4D22: 78
        or      c                                              ;#4D23: B1
        jp      z,WRITE_NEXT_CLUSTER                           ;#4D24: CA 87 4C
        push    bc                                             ;#4D27: C5
        ld      c,e                                            ;#4D28: 4B
        ld      b,d                                            ;#4D29: 42
        call    ALLOC_CLUSTERS                                 ;#4D2A: CD 12 4F
        pop     bc                                             ;#4D2D: C1
        jp      c,RECORD_IO_ERROR                              ;#4D2E: DA 97 4C
        ld      de,(LAST_POSITION)                             ;#4D31: ED 5B EA F2
        inc     de                                             ;#4D35: 13
        dec     bc                                             ;#4D36: 0B
        call    FAT_NEXT_CLUSTER                               ;#4D37: CD B1 49
        ld      (CURRENT_CLUSTER),hl                           ;#4D3A: 22 EC F2
        ld      (LAST_POSITION),de                             ;#4D3D: ED 53 EA F2
WRITE_PARTIAL_TAIL:
        ; Write the trailing partial sector (PARTIAL_WRITE), advance the sector count
        call    PARTIAL_WRITE                                  ;#4D41: CD 46 4A
        ld      hl,(SECTOR_COUNT)                              ;#4D44: 2A FC F2
        ld      a,h                                            ;#4D47: 7C
        or      l                                              ;#4D48: B5
        jr      z,FINISH_RECORD_WRITE                          ;#4D49: 28 41
        ld      de,(SECTOR_POSITION)                           ;#4D4B: ED 5B EE F2
        add     hl,de                                          ;#4D4F: 19
        ld      (SECTOR_POSITION),hl                           ;#4D50: 22 EE F2
        call    NEXT_CLUSTER                                   ;#4D53: CD 7B 4A
        ld      a,1                                            ;#4D56: 3E 01
        ld      (TRANSFER_FLAG),a                              ;#4D58: 32 DF F2
        ld      a,(SECTOR_IN_CLUSTER)                          ;#4D5B: 3A DD F2
        ld      hl,(CURRENT_CLUSTER)                           ;#4D5E: 2A EC F2
        ld      bc,(SECTOR_COUNT)                              ;#4D61: ED 4B FC F2
WRITE_SEQ_SECTORS:
        ; Write a run of contiguous sectors directly from the DTA
        push    bc                                             ;#4D65: C5
        call    CALC_SEQ_SECTORS                               ;#4D66: CD 48 4E
        push    bc                                             ;#4D69: C5
        push    af                                             ;#4D6A: F5
        ld      b,a                                            ;#4D6B: 47
        jr      c,WRITE_DO_SECTORS                             ;#4D6C: 38 05
        ld      a,0FFh                                         ;#4D6E: 3E FF
        ld      (BUFFER_DRIVE),a                               ;#4D70: 32 41 F2
WRITE_DO_SECTORS:
        ; Call WRITE_FILE_SECTORS for the run (cache already handled)
        call    WRITE_FILE_SECTORS                             ;#4D73: CD 55 47
        pop     af                                             ;#4D76: F1
        pop     de                                             ;#4D77: D1
        pop     hl                                             ;#4D78: E1
        ld      c,a                                            ;#4D79: 4F
        xor     a                                              ;#4D7A: AF
        ld      b,a                                            ;#4D7B: 47
        sbc     hl,bc                                          ;#4D7C: ED 42
        jr      z,FINISH_RECORD_WRITE                          ;#4D7E: 28 0C
        ld      c,l                                            ;#4D80: 4D
        ld      b,h                                            ;#4D81: 44
        ld      hl,(LAST_POSITION)                             ;#4D82: 2A EA F2
        inc     hl                                             ;#4D85: 23
        ld      (LAST_POSITION),hl                             ;#4D86: 22 EA F2
        ex      de,hl                                          ;#4D89: EB
        jr      WRITE_SEQ_SECTORS                              ;#4D8A: 18 D9

FINISH_RECORD_WRITE:
        ; Finish a record write: HOOK_WRITE_REC_FINISH, then partial-write the tail
        call    HOOK_WRITE_REC_FINISH                          ;#4D8C: CD 9D F2
        call    INIT_PARTIAL_COUNT                             ;#4D8F: CD 6B 4A
        call    nc,PARTIAL_WRITE                               ;#4D92: D4 46 4A
        ld      hl,(NEXT_TRANSFER_ADDR)                        ;#4D95: 2A E2 F2
        ld      de,(DTA_POINTER)                               ;#4D98: ED 5B 3D F2
        or      a                                              ;#4D9C: B7
        sbc     hl,de                                          ;#4D9D: ED 52
        ld      de,(BYTE_POSITION)                             ;#4D9F: ED 5B F4 F2
        add     hl,de                                          ;#4DA3: 19
        ld      de,(BYTE_POSITION_HI)                          ;#4DA4: ED 5B F6 F2
        jr      nc,UPDATE_BYTE_POSITION                        ;#4DA8: 30 01
        inc     de                                             ;#4DAA: 13
UPDATE_BYTE_POSITION:
        ; Store the new byte position after the write
        ld      (BYTE_POSITION),hl                             ;#4DAB: 22 F4 F2
        ld      (BYTE_POSITION_HI),de                          ;#4DAE: ED 53 F6 F2
        ld      c,(iy+FCB_OFFSET_FILESIZE)                     ;#4DB2: FD 4E 10
        ld      b,(iy+FCB_OFFSET_FILESIZE+1)                   ;#4DB5: FD 46 11
        or      a                                              ;#4DB8: B7
        sbc     hl,bc                                          ;#4DB9: ED 42
        ld      c,(iy+FCB_OFFSET_FILESIZE+2)                   ;#4DBB: FD 4E 12
        ld      b,(iy+FCB_OFFSET_FILESIZE+3)                   ;#4DBE: FD 46 13
        ex      de,hl                                          ;#4DC1: EB
        sbc     hl,bc                                          ;#4DC2: ED 42
        jr      c,WRITE_SAVE_POSITION                          ;#4DC4: 38 10
STORE_FCB_SIZE:
        ; Copy BYTE_POSITION into the FCB size field (iy+10h..13h)
        push    iy                                             ;#4DC6: FD E5
        pop     hl                                             ;#4DC8: E1
        ld      de,10h                                         ;#4DC9: 11 10 00
        add     hl,de                                          ;#4DCC: 19
        ex      de,hl                                          ;#4DCD: EB
        ld      hl,BYTE_POSITION                               ;#4DCE: 21 F4 F2
        ld      bc,4                                           ;#4DD1: 01 04 00
        ldir                                                   ;#4DD4: ED B0
WRITE_SAVE_POSITION:
        ; Load the record count and save the FCB position
        ld      bc,(RECORD_COUNT)                              ;#4DD6: ED 4B E8 F2
        jp      SAVE_FCB_POSITION                              ;#4DDA: C3 22 4C

EXTEND_FILE:
        ; Compute clusters needed past EOF and allocate them via ALLOC_CLUSTERS
        ld      a,h                                            ;#4DDD: 7C
        or      l                                              ;#4DDE: B5
        or      d                                              ;#4DDF: B2
        or      e                                              ;#4DE0: B3
        jr      z,EXTEND_TRUNCATE                              ;#4DE1: 28 4F
        ld      bc,1                                           ;#4DE3: 01 01 00
        sbc     hl,bc                                          ;#4DE6: ED 42
        ex      de,hl                                          ;#4DE8: EB
        dec     bc                                             ;#4DE9: 0B
        sbc     hl,bc                                          ;#4DEA: ED 42
        ld      b,d                                            ;#4DEC: 42
        ld      c,e                                            ;#4DED: 4B
        ld      e,(ix+DPB_OFFSET_SECTOR_SIZE)                  ;#4DEE: DD 5E 02
        ld      d,(ix+DPB_OFFSET_SECTOR_SIZE+1)                ;#4DF1: DD 56 03
        call    DIV32                                          ;#4DF4: CD 32 49
        ld      a,(ix+DPB_OFFSET_CLUSSHFT)                     ;#4DF7: DD 7E 07
EXTEND_CLUSTER_SHIFT:
        ; Shift the needed-sector count down to clusters
        dec     a                                              ;#4DFA: 3D
        jr      z,EXTEND_ALLOC                                 ;#4DFB: 28 06
        srl     b                                              ;#4DFD: CB 38
        rr      c                                              ;#4DFF: CB 19
        jr      EXTEND_CLUSTER_SHIFT                           ;#4E01: 18 F7

EXTEND_ALLOC:
        ; Locate the chain end then allocate the new clusters
        call    LOCATE_CLUSTER                                 ;#4E03: CD 89 49
        ld      a,b                                            ;#4E06: 78
        or      c                                              ;#4E07: B1
        jr      z,EXTEND_SET_EOF                               ;#4E08: 28 1C
        call    ALLOC_CLUSTERS                                 ;#4E0A: CD 12 4F
        jp      c,RECORD_IO_ERROR                              ;#4E0D: DA 97 4C
RESET_RECORD_POS:
        ; Zero RECORD_COUNT and LAST_POSITION (reset the record cursor)
        ld      bc,0                                           ;#4E10: 01 00 00
        ld      (RECORD_COUNT),bc                              ;#4E13: ED 43 E8 F2
        ld      (LAST_POSITION),bc                             ;#4E17: ED 43 EA F2
        ld      l,(iy+FCB_OFFSET_START_CLUSTER)                ;#4E1B: FD 6E 1A
        ld      h,(iy+FCB_OFFSET_START_CLUSTER+1)              ;#4E1E: FD 66 1B
        ld      (CURRENT_CLUSTER),hl                           ;#4E21: 22 EC F2
        jr      STORE_FCB_SIZE                                 ;#4E24: 18 A0

EXTEND_SET_EOF:
        ; Write the 0FFFh EOF marker into the new last cluster
        ld      bc,FAT12_EOF_MARK                              ;#4E26: 01 FF 0F
        call    SWAP_FAT_ENTRY                                 ;#4E29: CD 9E 4F
MARK_FAT_DIRTY:
        ; Set the FAT dirty-flag byte, then reset the cursor
        dec     de                                             ;#4E2C: 1B
        ld      a,0FFh                                         ;#4E2D: 3E FF
        ld      (de),a                                         ;#4E2F: 12
        jr      RESET_RECORD_POS                               ;#4E30: 18 DE

EXTEND_TRUNCATE:
        ; File shrinks to zero clusters: free the existing chain
        ld      l,(iy+FCB_OFFSET_START_CLUSTER)                ;#4E32: FD 6E 1A
        ld      h,(iy+FCB_OFFSET_START_CLUSTER+1)              ;#4E35: FD 66 1B
        ld      a,h                                            ;#4E38: 7C
        or      l                                              ;#4E39: B5
        jr      z,RESET_RECORD_POS                             ;#4E3A: 28 D4
        xor     a                                              ;#4E3C: AF
        ld      (iy+FCB_OFFSET_START_CLUSTER),a                ;#4E3D: FD 77 1A
        ld      (iy+FCB_OFFSET_START_CLUSTER+1),a              ;#4E40: FD 77 1B
        call    FREE_CLUSTER_CHAIN                             ;#4E43: CD 9B 4F
        jr      MARK_FAT_DIRTY                                 ;#4E46: 18 E4

CALC_SEQ_SECTORS:
        ; Compute the run of sequential sectors to transfer (HOOK_CALC_SEQ_SECTORS)
        call    HOOK_CALC_SEQ_SECTORS                          ;#4E48: CD A0 F2
        ld      d,a                                            ;#4E4B: 57
        push    hl                                             ;#4E4C: E5
        inc     b                                              ;#4E4D: 04
        dec     b                                              ;#4E4E: 05
        jr      z,CALC_SEQ_SETUP                               ;#4E4F: 28 02
        ld      c,0FFh                                         ;#4E51: 0E FF
CALC_SEQ_SETUP:
        ; Set up the cluster scan (run limit, current cluster)
        ld      e,c                                            ;#4E53: 59
        push    de                                             ;#4E54: D5
        ld      a,(ix+DPB_OFFSET_CLUSMSK)                      ;#4E55: DD 7E 06
        ld      (SECTOR_IN_CLUSTER),a                          ;#4E58: 32 DD F2
        inc     a                                              ;#4E5B: 3C
        sub     d                                              ;#4E5C: 92
        ld      b,a                                            ;#4E5D: 47
CALC_SEQ_WALK:
        ; Walk the FAT chain while the clusters stay contiguous
        ld      (CURRENT_CLUSTER),hl                           ;#4E5E: 22 EC F2
        push    hl                                             ;#4E61: E5
        call    READ_FAT_ENTRY                                 ;#4E62: CD F4 41
        pop     de                                             ;#4E65: D1
        ld      a,c                                            ;#4E66: 79
        sub     b                                              ;#4E67: 90
        ld      c,a                                            ;#4E68: 4F
        jr      z,CALC_SEQ_FINISH                              ;#4E69: 28 0D
        ld      b,(ix+DPB_OFFSET_CLUSMSK)                      ;#4E6B: DD 46 06
        jr      c,CALC_SEQ_CLAMP                               ;#4E6E: 38 5A
        inc     b                                              ;#4E70: 04
        inc     de                                             ;#4E71: 13
        ex      de,hl                                          ;#4E72: EB
        sbc     hl,de                                          ;#4E73: ED 52
        ex      de,hl                                          ;#4E75: EB
        jr      z,CALC_SEQ_WALK                                ;#4E76: 28 E6
CALC_SEQ_FINISH:
        ; Compute the run's byte length and sector range
        pop     de                                             ;#4E78: D1
        ex      (sp),hl                                        ;#4E79: E3
        push    hl                                             ;#4E7A: E5
        push    de                                             ;#4E7B: D5
        ld      a,e                                            ;#4E7C: 7B
        sub     c                                              ;#4E7D: 91
        ld      e,a                                            ;#4E7E: 5F
        ld      d,0                                            ;#4E7F: 16 00
        ld      c,(ix+DPB_OFFSET_SECTOR_SIZE)                  ;#4E81: DD 4E 02
        ld      b,(ix+DPB_OFFSET_SECTOR_SIZE+1)                ;#4E84: DD 46 03
        call    MUL16                                          ;#4E87: CD 16 49
        pop     af                                             ;#4E8A: F1
        ld      hl,(NEXT_TRANSFER_ADDR)                        ;#4E8B: 2A E2 F2
        push    hl                                             ;#4E8E: E5
        add     hl,bc                                          ;#4E8F: 09
        ld      (NEXT_TRANSFER_ADDR),hl                        ;#4E90: 22 E2 F2
        pop     bc                                             ;#4E93: C1
        pop     hl                                             ;#4E94: E1
        push    bc                                             ;#4E95: C5
        push    de                                             ;#4E96: D5
        ex      de,hl                                          ;#4E97: EB
        ld      hl,(CURRENT_CLUSTER)                           ;#4E98: 2A EC F2
        sbc     hl,de                                          ;#4E9B: ED 52
        ld      bc,(LAST_POSITION)                             ;#4E9D: ED 4B EA F2
        add     hl,bc                                          ;#4EA1: 09
        ld      (LAST_POSITION),hl                             ;#4EA2: 22 EA F2
        ex      de,hl                                          ;#4EA5: EB
        call    CLUSTER_TO_SECTOR                              ;#4EA6: CD DB 4E
        ex      de,hl                                          ;#4EA9: EB
        pop     bc                                             ;#4EAA: C1
        ld      a,(BUFFER_DRIVE)                               ;#4EAB: 3A 41 F2
        cp      (ix)                                           ;#4EAE: DD BE 00
        ld      a,c                                            ;#4EB1: 79
        scf                                                    ;#4EB2: 37
        jr      nz,CALC_SEQ_RET                                ;#4EB3: 20 12
        ld      hl,(BUFFERED_SECTOR)                           ;#4EB5: 2A 3F F2
        or      a                                              ;#4EB8: B7
        sbc     hl,de                                          ;#4EB9: ED 52
        jr      c,CALC_SEQ_RET                                 ;#4EBB: 38 0A
        ld      h,b                                            ;#4EBD: 60
        ld      l,c                                            ;#4EBE: 69
        add     hl,de                                          ;#4EBF: 19
        dec     hl                                             ;#4EC0: 2B
        ld      bc,(BUFFERED_SECTOR)                           ;#4EC1: ED 4B 3F F2
        sbc     hl,bc                                          ;#4EC5: ED 42
CALC_SEQ_RET:
        ; Restore registers and return the contiguous-run count
        pop     hl                                             ;#4EC7: E1
        pop     bc                                             ;#4EC8: C1
        ret                                                    ;#4EC9: C9

CALC_SEQ_CLAMP:
        ; Chain broke: clamp the run to the current cluster
        add     a,b                                            ;#4ECA: 80
        ld      (SECTOR_IN_CLUSTER),a                          ;#4ECB: 32 DD F2
        ld      c,0                                            ;#4ECE: 0E 00
        jr      CALC_SEQ_FINISH                                ;#4ED0: 18 A6

DECODE_EGG_CHAR:
        ; Read a fake-FAT entry (41FAh) and extract a 6-bit easter-egg char (A&3Fh)
        call    READ_FAT_ENTRY_DE                              ;#4ED2: CD FA 41
        ld      a,l                                            ;#4ED5: 7D
        add     hl,hl                                          ;#4ED6: 29
        add     hl,hl                                          ;#4ED7: 29
        and     3Fh                                            ;#4ED8: E6 3F
        ret                                                    ;#4EDA: C9

CLUSTER_TO_SECTOR:
        ; Cluster -> abs sector: (cluster-2)*spc + A (sector-in-cluster) + first-data base
        call    HOOK_CLUSTER_TO_SECTOR                         ;#4EDB: CD A3 F2
        push    bc                                             ;#4EDE: C5
        ld      b,(ix+DPB_OFFSET_CLUSSHFT)                     ;#4EDF: DD 46 07
        dec     hl                                             ;#4EE2: 2B
        dec     hl                                             ;#4EE3: 2B
        dec     b                                              ;#4EE4: 05
        jr      z,CLUSTER_ADD_BASE                             ;#4EE5: 28 06
CLUSTER_SHIFT_SECTOR:
        ; Shift (cluster-2) left CLUSSHFT-1 times (= multiply by spc = 2^(CLUSSHFT-1))
        sla     l                                              ;#4EE7: CB 25
        rl      h                                              ;#4EE9: CB 14
        djnz    CLUSTER_SHIFT_SECTOR                           ;#4EEB: 10 FA
CLUSTER_ADD_BASE:
        ; Add the sector-in-cluster offset and first-data-sector base
        or      l                                              ;#4EED: B5
        ld      l,a                                            ;#4EEE: 6F
        ld      c,(ix+DPB_OFFSET_FIRST_DATA)                   ;#4EEF: DD 4E 0C
        ld      b,(ix+DPB_OFFSET_FIRST_DATA+1)                 ;#4EF2: DD 46 0D
        add     hl,bc                                          ;#4EF5: 09
        pop     bc                                             ;#4EF6: C1
        ret                                                    ;#4EF7: C9

SET_RECORD_POS:
        ; Pack the FCB record number (extent*128 + CR) into E:B:C; HL=1 (one record)
        push    de                                             ;#4EF8: D5
        pop     iy                                             ;#4EF9: FD E1
        ld      c,(iy+FCB_OFFSET_CURRENT_RECORD)               ;#4EFB: FD 4E 20
        ld      b,(iy+FCB_OFFSET_EXTENT)                       ;#4EFE: FD 46 0C
        ld      e,(iy+FCB_OFFSET_EXTENT_HIGH)                  ;#4F01: FD 5E 0E
        ld      d,0                                            ;#4F04: 16 00
        sla     c                                              ;#4F06: CB 21
        srl     e                                              ;#4F08: CB 3B
        rr      b                                              ;#4F0A: CB 18
        rr      c                                              ;#4F0C: CB 19
        ld      hl,1                                           ;#4F0E: 21 01 00
        ret                                                    ;#4F11: C9

ALLOC_CLUSTERS:
        ; Allocate a chain of free clusters, linking each and EOF-marking the last
        call    HOOK_ALLOC_FAT_CHAIN                           ;#4F12: CD A6 F2
        ld      e,(ix+DPB_OFFSET_FAT_BUFFER)                   ;#4F15: DD 5E 13
        ld      d,(ix+DPB_OFFSET_FAT_BUFFER+1)                 ;#4F18: DD 56 14
        ex      de,hl                                          ;#4F1B: EB
        ld      a,(hl)                                         ;#4F1C: 7E
        inc     hl                                             ;#4F1D: 23
        ld      h,(hl)                                         ;#4F1E: 66
        ld      l,a                                            ;#4F1F: 6F
        push    hl                                             ;#4F20: E5
        ex      de,hl                                          ;#4F21: EB
        ld      e,(ix+DPB_OFFSET_MAX_CLUSTER)                  ;#4F22: DD 5E 0E
        ld      d,(ix+DPB_OFFSET_MAX_CLUSTER+1)                ;#4F25: DD 56 0F
        ld      (MAX_CLUSTER),de                               ;#4F28: ED 53 02 F3
        push    hl                                             ;#4F2C: E5
ALLOC_NEXT_CLUSTER:
        ; Allocate the next cluster of the chain
        push    bc                                             ;#4F2D: C5
        push    hl                                             ;#4F2E: E5
        ld      d,h                                            ;#4F2F: 54
        ld      e,l                                            ;#4F30: 5D
ALLOC_SEARCH_FREE:
        ; Search up/down from the hint for a free cluster (bounds MAX_CLUSTER)
        push    de                                             ;#4F31: D5
        ex      de,hl                                          ;#4F32: EB
        ld      hl,(MAX_CLUSTER)                               ;#4F33: 2A 02 F3
        dec     hl                                             ;#4F36: 2B
        or      a                                              ;#4F37: B7
        sbc     hl,de                                          ;#4F38: ED 52
        ex      de,hl                                          ;#4F3A: EB
        pop     de                                             ;#4F3B: D1
        jr      nc,ALLOC_SEARCH_UP                             ;#4F3C: 30 10
        ld      a,e                                            ;#4F3E: 7B
        or      d                                              ;#4F3F: B2
        jr      nz,ALLOC_SEARCH_DOWN                           ;#4F40: 20 14
        pop     hl                                             ;#4F42: E1
        pop     hl                                             ;#4F43: E1
        pop     hl                                             ;#4F44: E1
        ld      bc,FAT12_EOF_MARK                              ;#4F45: 01 FF 0F
        call    SWAP_FAT_ENTRY                                 ;#4F48: CD 9E 4F
        scf                                                    ;#4F4B: 37
        jr      ALLOC_CLUSTERS_RET                             ;#4F4C: 18 46

ALLOC_SEARCH_UP:
        ; Probe the cluster above the hint
        inc     hl                                             ;#4F4E: 23
        call    CHECK_CLUSTER_FREE                             ;#4F4F: CD 5E 4F
        ld      a,e                                            ;#4F52: 7B
        or      d                                              ;#4F53: B2
        jr      z,ALLOC_SEARCH_FREE                            ;#4F54: 28 DB
ALLOC_SEARCH_DOWN:
        ; Probe the cluster below the hint
        dec     de                                             ;#4F56: 1B
        ex      de,hl                                          ;#4F57: EB
        call    CHECK_CLUSTER_FREE                             ;#4F58: CD 5E 4F
        ex      de,hl                                          ;#4F5B: EB
        jr      ALLOC_SEARCH_FREE                              ;#4F5C: 18 D3

CHECK_CLUSTER_FREE:
        ; Read a cluster's FAT entry (READ_FAT_ENTRY); Z if free (0)
        push    hl                                             ;#4F5E: E5
        push    de                                             ;#4F5F: D5
        call    READ_FAT_ENTRY                                 ;#4F60: CD F4 41
        pop     de                                             ;#4F63: D1
        pop     hl                                             ;#4F64: E1
        ret     nz                                             ;#4F65: C0
        pop     bc                                             ;#4F66: C1
        ld      c,l                                            ;#4F67: 4D
        ld      b,h                                            ;#4F68: 44
        ex      (sp),hl                                        ;#4F69: E3
        ld      e,(ix+DPB_OFFSET_FAT_BUFFER)                   ;#4F6A: DD 5E 13
        ld      d,(ix+DPB_OFFSET_FAT_BUFFER+1)                 ;#4F6D: DD 56 14
        call    WRITE_FAT_ENTRY                                ;#4F70: CD 21 42
        pop     hl                                             ;#4F73: E1
        pop     bc                                             ;#4F74: C1
        dec     bc                                             ;#4F75: 0B
        ld      a,b                                            ;#4F76: 78
        or      c                                              ;#4F77: B1
        jr      nz,ALLOC_NEXT_CLUSTER                          ;#4F78: 20 B3
        ld      bc,FAT12_EOF_MARK                              ;#4F7A: 01 FF 0F
        call    WRITE_FAT_ENTRY                                ;#4F7D: CD 21 42
        dec     de                                             ;#4F80: 1B
        ld      a,1                                            ;#4F81: 3E 01
        ld      (de),a                                         ;#4F83: 12
        pop     hl                                             ;#4F84: E1
        push    hl                                             ;#4F85: E5
        call    READ_FAT_ENTRY                                 ;#4F86: CD F4 41
        pop     bc                                             ;#4F89: C1
        ld      a,c                                            ;#4F8A: 79
        or      b                                              ;#4F8B: B0
        jr      nz,ALLOC_CLUSTERS_RET                          ;#4F8C: 20 06
        ld      (iy+FCB_OFFSET_START_CLUSTER),l                ;#4F8E: FD 75 1A
        ld      (iy+FCB_OFFSET_START_CLUSTER+1),h              ;#4F91: FD 74 1B
ALLOC_CLUSTERS_RET:
        ; Store the allocated chain head pointer and return (CY = disk full)
        ex      de,hl                                          ;#4F94: EB
        pop     bc                                             ;#4F95: C1
        ld      (hl),c                                         ;#4F96: 71
        inc     hl                                             ;#4F97: 23
        ld      (hl),b                                         ;#4F98: 70
        ex      de,hl                                          ;#4F99: EB
        ret                                                    ;#4F9A: C9

FREE_CLUSTER_CHAIN:
        ; Walk the cluster chain writing 0 to each FAT entry, until EOF (>=0FF8h)
        ld      bc,0                                           ;#4F9B: 01 00 00
SWAP_FAT_ENTRY:
        ; Write HL into a cluster's FAT entry (WRITE_FAT_ENTRY), return its old value
        call    HOOK_RELEASE_FAT_CHAIN                         ;#4F9E: CD A9 F2
        push    hl                                             ;#4FA1: E5
        call    READ_FAT_ENTRY                                 ;#4FA2: CD F4 41
        ex      (sp),hl                                        ;#4FA5: E3
        call    WRITE_FAT_ENTRY                                ;#4FA6: CD 21 42
        pop     hl                                             ;#4FA9: E1
        ld      a,h                                            ;#4FAA: 7C
        or      l                                              ;#4FAB: B5
        ret     z                                              ;#4FAC: C8
        ld      a,h                                            ;#4FAD: 7C
        cp      0Fh                                            ;#4FAE: FE 0F
        jr      c,FREE_CLUSTER_CHAIN                           ;#4FB0: 38 E9
        ld      a,l                                            ;#4FB2: 7D
        cp      0F8h                                           ;#4FB3: FE F8
        jr      c,FREE_CLUSTER_CHAIN                           ;#4FB5: 38 E4
        ret                                                    ;#4FB7: C9

BDOS_SEARCH_FIRST:
        ; BDOS fn 11h: search for first matching directory entry
        ; Original label: SRCHFR
        call    PARSE_FCB                                      ;#4FB8: CD A5 42
SEARCH_RESULT:
        ; Handle the directory-search result (CY = not found)
        jr      c,SEARCH_END                                   ;#4FBB: 38 43
        ld      a,(DIR_ENTRY_INDEX)                            ;#4FBD: 3A B8 F2
        jr      z,SEARCH_SAVE_STATE                            ;#4FC0: 28 02
        ld      a,0FFh                                         ;#4FC2: 3E FF
SEARCH_SAVE_STATE:
        ; Save the search state (entry index, FCB ptr) for SEARCH_NEXT
        ld      (SEARCH_STATE_FLAG),a                          ;#4FC4: 32 0B F3
        ld      (SEARCH_FCB_PTR),ix                            ;#4FC7: DD 22 09 F3
        ld      de,(DTA_POINTER)                               ;#4FCB: ED 5B 3D F2
        ld      a,(ACTIVE_DRIVE)                               ;#4FCF: 3A E1 F2
        inc     a                                              ;#4FD2: 3C
        ld      (de),a                                         ;#4FD3: 12
        inc     de                                             ;#4FD4: 13
        ld      a,(hl)                                         ;#4FD5: 7E
        cp      5                                              ;#4FD6: FE 05
        jr      nz,SEARCH_COPY_ENTRY                           ;#4FD8: 20 02
        ld      (hl),DELETED_MARK                              ;#4FDA: 36 E5
SEARCH_COPY_ENTRY:
        ; Copy the 32-byte directory entry into the DTA
        ld      bc,20h                                         ;#4FDC: 01 20 00
        call    BANKED_BLKMOV                                  ;#4FDF: CD D9 F1
        call    FCB_TO_SECTOR                                  ;#4FE2: CD 39 44
        ld      a,(FCB_EXTENT)                                 ;#4FE5: 3A 0C F3
        cp      b                                              ;#4FE8: B8
        jr      z,SEARCH_STORE_INFO                            ;#4FE9: 28 04
        jr      nc,SEARCH_END                                  ;#4FEB: 30 13
        ld      c,80h                                          ;#4FED: 0E 80
SEARCH_STORE_INFO:
        ; Store extent/size info into the DTA FCB image
        ld      hl,(DTA_POINTER)                               ;#4FEF: 2A 3D F2
        ld      de,0Ch                                         ;#4FF2: 11 0C 00
        add     hl,de                                          ;#4FF5: 19
        ld      b,(hl)                                         ;#4FF6: 46
        ld      (hl),a                                         ;#4FF7: 77
        inc     hl                                             ;#4FF8: 23
        ld      (hl),b                                         ;#4FF9: 70
        inc     hl                                             ;#4FFA: 23
        ld      (hl),d                                         ;#4FFB: 72
        inc     hl                                             ;#4FFC: 23
        ld      (hl),c                                         ;#4FFD: 71
        xor     a                                              ;#4FFE: AF
        ret                                                    ;#4FFF: C9

SEARCH_END:
        ; Set SEARCH_STATE_FLAG=FFh and return (shared search-exhausted exit)
        ld      a,0FFh                                         ;#5000: 3E FF
        ld      (SEARCH_STATE_FLAG),a                          ;#5002: 32 0B F3
        ret                                                    ;#5005: C9

BDOS_SEARCH_NEXT:
        ; BDOS fn 12h: search for next matching directory entry
        ; Original label: SRCHNX
        call    PARSE_DRIVE_SPEC                               ;#5006: CD 0E 44
        jr      c,SEARCH_END                                   ;#5009: 38 F5
        ld      a,(SEARCH_STATE_FLAG)                          ;#500B: 3A 0B F3
        cp      0FFh                                           ;#500E: FE FF
        jr      z,SEARCH_END                                   ;#5010: 28 EE
        ld      (DIR_ENTRY_INDEX),a                            ;#5012: 32 B8 F2
        ld      ix,(SEARCH_FCB_PTR)                            ;#5015: DD 2A 09 F3
        call    FIND_DIR_NEXT                                  ;#5019: CD BC 42
        jr      SEARCH_RESULT                                  ;#501C: 18 9D

BDOS_FILE_SIZE:
        ; BDOS fn 23h: compute file size into the FCB random record
        ; Original label: FILESI
        call    PARSE_FCB                                      ;#501E: CD A5 42
        ld      a,0FFh                                         ;#5021: 3E FF
        ret     c                                              ;#5023: D8
        push    de                                             ;#5024: D5
        pop     ix                                             ;#5025: DD E1
        ld      a,(iy+FCB_OFFSET_CURRENT_CLUSTER)              ;#5027: FD 7E 1C
        ld      c,(iy+FCB_OFFSET_CURRENT_CLUSTER+1)            ;#502A: FD 4E 1D
        ld      b,(iy+FCB_OFFSET_CURRENT_REL_CLUSTER)          ;#502D: FD 46 1E
        ld      e,(iy+FCB_OFFSET_CURRENT_REL_CLUSTER+1)        ;#5030: FD 5E 1F
        add     a,a                                            ;#5033: 87
        rl      c                                              ;#5034: CB 11
        rl      b                                              ;#5036: CB 10
        rl      e                                              ;#5038: CB 13
        or      a                                              ;#503A: B7
        jr      z,FILESIZE_STORE                               ;#503B: 28 06
        inc     bc                                             ;#503D: 03
        ld      a,b                                            ;#503E: 78
        or      c                                              ;#503F: B1
        jr      nz,FILESIZE_STORE                              ;#5040: 20 01
        inc     e                                              ;#5042: 1C
FILESIZE_STORE:
        ; Store the computed size into the FCB random-record field
        ld      (ix+FCB_OFFSET_RANDOM_RECORD),c                ;#5043: DD 71 21
        ld      (ix+FCB_OFFSET_RANDOM_RECORD+1),b              ;#5046: DD 70 22
        ld      (ix+FCB_OFFSET_RANDOM_RECORD+2),e              ;#5049: DD 73 23
        xor     a                                              ;#504C: AF
        ret                                                    ;#504D: C9

BDOS_LOGIN_VECTOR:
        ; BDOS fn 18h: return the logged-in drive bitmap
        ; Original label: LOGIN
        ld      a,(DRIVE_COUNT)                                ;#504E: 3A 47 F3
        ld      b,a                                            ;#5051: 47
        xor     a                                              ;#5052: AF
LOGIN_SHIFT_LOOP:
        ; Build the drive bitmap (one set bit per drive)
        scf                                                    ;#5053: 37
        rla                                                    ;#5054: 17
        djnz    LOGIN_SHIFT_LOOP                               ;#5055: 10 FC
        ret                                                    ;#5057: C9

BDOS_SET_DTA:
        ; BDOS fn 1Ah: set the disk transfer address (DTA)
        ; Original label: SETDMA
        ld      (DTA_POINTER),de                               ;#5058: ED 53 3D F2
        ret                                                    ;#505C: C9

BDOS_ALLOC_INFO:
        ; BDOS fn 1Bh: HL=free clusters, DE=total clusters, A=spc, BC=bytes/sector
        ; Original label: GETEFA
        xor     a                                              ;#505D: AF
        ld      (FILE_IO_FLAG),a                               ;#505E: 32 06 F3
        ld      a,e                                            ;#5061: 7B
        call    SET_ACTIVE_DRIVE                               ;#5062: CD 27 44
        ld      a,0FFh                                         ;#5065: 3E FF
        ret     c                                              ;#5067: D8
        call    LOAD_FAT_AND_DRIVE                             ;#5068: CD DB 44
        ld      e,(ix+DPB_OFFSET_FAT_BUFFER)                   ;#506B: DD 5E 13
        ld      d,(ix+DPB_OFFSET_FAT_BUFFER+1)                 ;#506E: DD 56 14
        push    de                                             ;#5071: D5
        pop     iy                                             ;#5072: FD E1
        ld      hl,2                                           ;#5074: 21 02 00
        ld      b,h                                            ;#5077: 44
        ld      c,h                                            ;#5078: 4C
        ld      e,(ix+DPB_OFFSET_MAX_CLUSTER)                  ;#5079: DD 5E 0E
        ld      d,(ix+DPB_OFFSET_MAX_CLUSTER+1)                ;#507C: DD 56 0F
        dec     de                                             ;#507F: 1B
        push    de                                             ;#5080: D5
ALLOC_COUNT_LOOP:
        ; Count free clusters across the FAT
        push    de                                             ;#5081: D5
        push    hl                                             ;#5082: E5
        call    READ_FAT_ENTRY                                 ;#5083: CD F4 41
        pop     hl                                             ;#5086: E1
        pop     de                                             ;#5087: D1
        jr      nz,ALLOC_COUNT_NEXT                            ;#5088: 20 01
        inc     bc                                             ;#508A: 03
ALLOC_COUNT_NEXT:
        ; Advance to the next cluster in the free-count loop
        inc     hl                                             ;#508B: 23
        dec     de                                             ;#508C: 1B
        ld      a,e                                            ;#508D: 7B
        or      d                                              ;#508E: B2
        jr      nz,ALLOC_COUNT_LOOP                            ;#508F: 20 F0
        ld      h,b                                            ;#5091: 60
        ld      l,c                                            ;#5092: 69
        pop     de                                             ;#5093: D1
        ld      a,(ix+DPB_OFFSET_CLUSMSK)                      ;#5094: DD 7E 06
        inc     a                                              ;#5097: 3C
        ld      c,(ix+DPB_OFFSET_SECTOR_SIZE)                  ;#5098: DD 4E 02
        ld      b,(ix+DPB_OFFSET_SECTOR_SIZE+1)                ;#509B: DD 46 03
        ret                                                    ;#509E: C9

BDOS_DISK_RESET:
        ; BDOS fn 0Dh: disk reset (flush buffers)
        ; Original label: DSKRES
        ld      hl,80h                                         ;#509F: 21 80 00
        ld      (DTA_POINTER),hl                               ;#50A2: 22 3D F2
        xor     a                                              ;#50A5: AF
        ld      (DEFAULT_DRIVE),a                              ;#50A6: 32 47 F2
        ; Original label: WRTFAT
        call    FLUSH_DIRTY_BUFFER                             ;#50A9: CD 2D 47
        ld      hl,DRIVE_WORK_TABLE                            ;#50AC: 21 55 F3
        ld      a,(DRIVE_COUNT)                                ;#50AF: 3A 47 F3
DISK_RESET_LOOP:
        ; Flush each drive's FAT in turn (DRIVE_WORK_TABLE walk)
        ld      e,(hl)                                         ;#50B2: 5E
        inc     hl                                             ;#50B3: 23
        ld      d,(hl)                                         ;#50B4: 56
        inc     hl                                             ;#50B5: 23
        push    hl                                             ;#50B6: E5
        push    af                                             ;#50B7: F5
        push    de                                             ;#50B8: D5
        pop     ix                                             ;#50B9: DD E1
        call    FLUSH_FAT_IF_DIRTY                             ;#50BB: CD C4 45
        pop     af                                             ;#50BE: F1
        pop     hl                                             ;#50BF: E1
        dec     a                                              ;#50C0: 3D
        jr      nz,DISK_RESET_LOOP                             ;#50C1: 20 EF
        ret                                                    ;#50C3: C9

BDOS_CURRENT_DRIVE:
        ; BDOS fn 19h: return the current default drive
        ; Original label: GETDRV
        ld      a,(DEFAULT_DRIVE)                              ;#50C4: 3A 47 F2
        ret                                                    ;#50C7: C9

BDOS_SET_RANDOM_REC:
        ; BDOS fn 24h: set the FCB random record from the current position
        ; Original label: SETRND
        call    SET_RECORD_POS                                 ;#50C8: CD F8 4E
        ld      (iy+FCB_OFFSET_RANDOM_RECORD),l                ;#50CB: FD 75 21
        ld      (iy+FCB_OFFSET_RANDOM_RECORD+1),h              ;#50CE: FD 74 22
        ld      (iy+FCB_OFFSET_RANDOM_RECORD+2),e              ;#50D1: FD 73 23
        ret                                                    ;#50D4: C9

BDOS_SELECT_DISK:
        ; BDOS fn 0Eh: select the default drive
        ; Original label: SELDSK
        ld      a,(DRIVE_COUNT)                                ;#50D5: 3A 47 F3
        cp      e                                              ;#50D8: BB
        ret     c                                              ;#50D9: D8
        ret     z                                              ;#50DA: C8
        ld      hl,DEFAULT_DRIVE                               ;#50DB: 21 47 F2
        ld      (hl),e                                         ;#50DE: 73
        ret                                                    ;#50DF: C9

BDOS_BUFIN:
        ; BDOS fn 0Ah: buffered line input
        ; Original label: BUFIN
        push    de                                             ;#50E0: D5
        ld      a,(CURSOR_COLUMN)                              ;#50E1: 3A 37 F2
        ld      (INPUT_START_COL),a                            ;#50E4: 32 38 F2
        xor     a                                              ;#50E7: AF
        ld      (INSERT_MODE_FLAG),a                           ;#50E8: 32 39 F2
        ld      h,d                                            ;#50EB: 62
        ld      l,e                                            ;#50EC: 6B
        ld      b,a                                            ;#50ED: 47
        ld      c,(hl)                                         ;#50EE: 4E
        inc     hl                                             ;#50EF: 23
        ld      d,a                                            ;#50F0: 57
        ld      e,(hl)                                         ;#50F1: 5E
        inc     hl                                             ;#50F2: 23
        ld      ix,INBUF                                       ;#50F3: DD 21 59 F4
        ld      a,e                                            ;#50F7: 7B
        cp      c                                              ;#50F8: B9
        jr      nc,BUFIN_NO_RESUME                             ;#50F9: 30 08
        push    hl                                             ;#50FB: E5
        add     hl,de                                          ;#50FC: 19
        ld      a,(hl)                                         ;#50FD: 7E
        pop     hl                                             ;#50FE: E1
        cp      CHAR_CR                                        ;#50FF: FE 0D
        jr      z,EDIT_DISPATCH_KEY                            ;#5101: 28 01
BUFIN_NO_RESUME:
        ; Start a fresh edit (no resumable prior input line)
        ld      e,d                                            ;#5103: 5A
EDIT_DISPATCH_KEY:
        ; Read console char (BDOS_INNOE), find in EDIT_KEY_TABLE, jump via EDIT_KEY_VEC
        call    HOOK_LINEINPUT_HEAD                            ;#5104: CD AC F2
        call    BDOS_INNOE                                     ;#5107: CD 4E 54
EDIT_DISPATCH_CHAR:
        ; Dispatch the char already in A via EDIT_KEY_TABLE (alt entry, skips the read)
        push    hl                                             ;#510A: E5
        push    bc                                             ;#510B: C5
        ld      hl,EDIT_KEY_TABLE                              ;#510C: 21 74 53
        ld      bc,11h                                         ;#510F: 01 11 00
        cpir                                                   ;#5112: ED B1
        add     hl,bc                                          ;#5114: 09
        add     hl,bc                                          ;#5115: 09
        add     hl,bc                                          ;#5116: 09
        ld      c,(hl)                                         ;#5117: 4E
        inc     hl                                             ;#5118: 23
        ld      h,(hl)                                         ;#5119: 66
        ld      l,c                                            ;#511A: 69
        pop     bc                                             ;#511B: C1
        ex      (sp),hl                                        ;#511C: E3
        ret                                                    ;#511D: C9

EDIT_KEY_LITERAL_NEXT:
        ; Ctrl-A (01h): read next key; if 40h-5Fh, insert it literally with a 01h marker
        call    BDOS_INNOE                                     ;#511E: CD 4E 54
        cp      40h                                            ;#5121: FE 40
        jr      c,EDIT_DISPATCH_CHAR                           ;#5123: 38 E5
        cp      60h                                            ;#5125: FE 60
        jr      nc,EDIT_DISPATCH_CHAR                          ;#5127: 30 E1
        push    af                                             ;#5129: F5
        ld      a,b                                            ;#512A: 78
        inc     a                                              ;#512B: 3C
        cp      c                                              ;#512C: B9
        jr      nc,EDIT_BEEP                                   ;#512D: 30 2F
        ld      a,1                                            ;#512F: 3E 01
        ld      (ix),a                                         ;#5131: DD 77 00
        inc     ix                                             ;#5134: DD 23
        inc     b                                              ;#5136: 04
        call    ECHO_CHAR_VISIBLE                              ;#5137: CD 5D 53
        pop     af                                             ;#513A: F1
EDIT_KEY_INSERT_CHAR:
        ; No-match default: store the typed char in the edit buffer (IX) and echo it
        push    af                                             ;#513B: F5
        ld      a,b                                            ;#513C: 78
        cp      c                                              ;#513D: B9
        jr      nc,EDIT_BEEP                                   ;#513E: 30 1E
        pop     af                                             ;#5140: F1
        ld      (ix),a                                         ;#5141: DD 77 00
        inc     ix                                             ;#5144: DD 23
        inc     b                                              ;#5146: 04
        call    ECHO_CHAR_VISIBLE                              ;#5147: CD 5D 53
        ld      a,(INSERT_MODE_FLAG)                           ;#514A: 3A 39 F2
        or      a                                              ;#514D: B7
        jr      nz,EDIT_DISPATCH_KEY                           ;#514E: 20 B4
        inc     d                                              ;#5150: 14
        ld      a,e                                            ;#5151: 7B
        cp      d                                              ;#5152: BA
        jr      c,EDIT_DISPATCH_KEY                            ;#5153: 38 AF
        ld      a,(hl)                                         ;#5155: 7E
        dec     a                                              ;#5156: 3D
        inc     hl                                             ;#5157: 23
        jr      nz,EDIT_DISPATCH_KEY                           ;#5158: 20 AA
        inc     d                                              ;#515A: 14
        inc     hl                                             ;#515B: 23
        jr      EDIT_DISPATCH_KEY                              ;#515C: 18 A6

EDIT_BEEP:
        ; Ring the bell (emit 07h via PUT_TTY_CHAR) on an editor error
        pop     af                                             ;#515E: F1
        ld      a,CHAR_BELL                                    ;#515F: 3E 07
        call    PUT_TTY_CHAR                                   ;#5161: CD A8 53
        jr      EDIT_DISPATCH_KEY                              ;#5164: 18 9E

RESTART_INPUT_LINE:
        ; Erase all chars typed on this line (to INPUT_START_COL), restart BDOS_BUFIN
        pop     de                                             ;#5166: D1
        ld      a,(INPUT_START_COL)                            ;#5167: 3A 38 F2
        ld      b,a                                            ;#516A: 47
        ld      a,(CURSOR_COLUMN)                              ;#516B: 3A 37 F2
        sub     b                                              ;#516E: 90
        jr      z,RESTART_BUFIN                                ;#516F: 28 06
        ld      b,a                                            ;#5171: 47
ERASE_LINE_LOOP:
        ; Erase each typed char back to the start column
        call    ERASE_CHAR_ECHO                                ;#5172: CD 4F 53
        djnz    ERASE_LINE_LOOP                                ;#5175: 10 FB
RESTART_BUFIN:
        ; Restart the line input (jp BDOS_BUFIN)
        jp      BDOS_BUFIN                                     ;#5177: C3 E0 50

EDIT_KEY_LINEFEED:
        ; Ctrl-J (LF) key: latch current line length into EASTER_EGG_ARM, emit CRLF
        ld      a,b                                            ;#517A: 78
        ld      (EASTER_EGG_ARM),a                             ;#517B: 32 3A F2
        call    EMIT_CRLF                                      ;#517E: CD 83 51
EDIT_DISPATCH_RELAY:
        ; jr relay to EDIT_DISPATCH_KEY (for handlers beyond jr range)
        jr      EDIT_DISPATCH_KEY                              ;#5181: 18 81

EMIT_CRLF:
        ; Output CR (0Dh) then LF (0Ah) via PUT_TTY_CHAR
        ; Original label: CRLF
        ld      a,CHAR_CR                                      ;#5183: 3E 0D
        call    PUT_TTY_CHAR                                   ;#5185: CD A8 53
        ld      a,CHAR_LF                                      ;#5188: 3E 0A
        jp      PUT_TTY_CHAR                                   ;#518A: C3 A8 53

EDIT_KEY_ACCEPT_LINE:
        ; CR (0Dh) key: commit the typed line to INBUF (F459h), return to the BUFIN caller
        pop     de                                             ;#518D: D1
EGG_EMIT_CHAR:
        ; Print a char (PUT_TTY_CHAR) and buffer B; used by SHOW_EASTER_EGG
        call    PUT_TTY_CHAR                                   ;#518E: CD A8 53
        push    de                                             ;#5191: D5
        inc     de                                             ;#5192: 13
        ld      a,b                                            ;#5193: 78
        ld      (de),a                                         ;#5194: 12
        cp      c                                              ;#5195: B9
        push    af                                             ;#5196: F5
        inc     de                                             ;#5197: 13
        ld      c,b                                            ;#5198: 48
        xor     a                                              ;#5199: AF
        ld      b,a                                            ;#519A: 47
        or      c                                              ;#519B: B1
        jr      z,ACCEPT_COPY_DONE                             ;#519C: 28 05
        ld      hl,INBUF                                       ;#519E: 21 59 F4
        ldir                                                   ;#51A1: ED B0
ACCEPT_COPY_DONE:
        ; After copying the line to INBUF, append the CR terminator
        pop     af                                             ;#51A3: F1
        jr      z,ACCEPT_LINE_RET                              ;#51A4: 28 03
        ld      a,CHAR_CR                                      ;#51A6: 3E 0D
        ld      (de),a                                         ;#51A8: 12
ACCEPT_LINE_RET:
        ; Restore DE and return to the BUFIN caller
        pop     de                                             ;#51A9: D1
        ret                                                    ;#51AA: C9

EDIT_KEY_BACKSPACE:
        ; Backspace/cursor-left key; also gates SHOW_EASTER_EGG (see comment)
        ; Easter-egg trigger. On entry B = current line length and EASTER_EGG_ARM
        ; (F23Ah) = the line length latched the last time Ctrl-J (LF) was pressed
        ; (EDIT_KEY_LINEFEED). When (EASTER_EGG_ARM AND B) == 7Fh the handler jumps to
        ; SHOW_EASTER_EGG instead of deleting. The simplest way to satisfy it: fill the
        ; input line to 127 (7Fh) characters, press Ctrl-J, then press Backspace —
        ; 7Fh AND 7Fh = 7Fh — which prints the hidden "MSXDOS BY T PATERSON J SUZUKI"
        ; credit. Otherwise this is the normal backspace / cursor-left key handler.
        ld      a,(EASTER_EGG_ARM)                             ;#51AB: 3A 3A F2
        and     b                                              ;#51AE: A0
        cp      CHAR_DEL                                       ;#51AF: FE 7F
        jp      z,SHOW_EASTER_EGG                              ;#51B1: CA 44 52
        inc     b                                              ;#51B4: 04
        dec     b                                              ;#51B5: 05
        jr      z,EDIT_CHECK_INSERT                            ;#51B6: 28 24
        dec     b                                              ;#51B8: 05
        dec     ix                                             ;#51B9: DD 2B
        call    ERASE_CHAR_ECHO                                ;#51BB: CD 4F 53
        inc     b                                              ;#51BE: 04
        dec     b                                              ;#51BF: 05
        jr      z,BACKSPACE_CHECK_CTRL                         ;#51C0: 28 0C
        dec     b                                              ;#51C2: 05
        dec     ix                                             ;#51C3: DD 2B
        ld      a,(ix)                                         ;#51C5: DD 7E 00
        dec     a                                              ;#51C8: 3D
        jr      z,EDIT_CHECK_INSERT                            ;#51C9: 28 11
        inc     b                                              ;#51CB: 04
        inc     ix                                             ;#51CC: DD 23
BACKSPACE_CHECK_CTRL:
        ; Check if the deleted char was a control char (double-width erase)
        ld      a,(ix)                                         ;#51CE: DD 7E 00
        cp      CHAR_SPACE                                     ;#51D1: FE 20
        jr      nc,EDIT_CHECK_INSERT                           ;#51D3: 30 07
        cp      CHAR_TAB                                       ;#51D5: FE 09
        jr      z,BACKSPACE_RETAB                              ;#51D7: 28 22
        call    ERASE_CHAR_ECHO                                ;#51D9: CD 4F 53
EDIT_CHECK_INSERT:
        ; If INSERT_MODE_FLAG is set, divert to dispatch (insert-mode gate)
        ld      a,(INSERT_MODE_FLAG)                           ;#51DC: 3A 39 F2
        or      a                                              ;#51DF: B7
        jr      nz,EDIT_DISPATCH_RELAY                         ;#51E0: 20 9F
        inc     d                                              ;#51E2: 14
        dec     d                                              ;#51E3: 15
        jr      z,EDIT_DISPATCH_RELAY                          ;#51E4: 28 9B
        dec     d                                              ;#51E6: 15
        ld      a,d                                            ;#51E7: 7A
        cp      e                                              ;#51E8: BB
        jr      nc,EDIT_DISPATCH_RELAY                         ;#51E9: 30 96
        dec     hl                                             ;#51EB: 2B
        ld      a,d                                            ;#51EC: 7A
        cp      1                                              ;#51ED: FE 01
        jr      c,EDIT_DISPATCH_RELAY                          ;#51EF: 38 90
        dec     hl                                             ;#51F1: 2B
        ld      a,(hl)                                         ;#51F2: 7E
        dec     a                                              ;#51F3: 3D
        inc     hl                                             ;#51F4: 23
        jr      nz,EDIT_DISPATCH_RELAY                         ;#51F5: 20 8A
        dec     d                                              ;#51F7: 15
        dec     hl                                             ;#51F8: 2B
        jr      EDIT_DISPATCH_RELAY                            ;#51F9: 18 86

BACKSPACE_RETAB:
        ; Recompute the cursor column after deleting a tab
        push    hl                                             ;#51FB: E5
        push    bc                                             ;#51FC: C5
        ld      a,(INPUT_START_COL)                            ;#51FD: 3A 38 F2
        ld      c,a                                            ;#5200: 4F
        inc     b                                              ;#5201: 04
        dec     b                                              ;#5202: 05
        jr      z,RETAB_ERASE                                  ;#5203: 28 15
        ld      hl,INBUF                                       ;#5205: 21 59 F4
RETAB_SCAN_LOOP:
        ; Rescan the buffer recomputing the display column
        ld      a,(hl)                                         ;#5208: 7E
        inc     hl                                             ;#5209: 23
        cp      1                                              ;#520A: FE 01
        jr      z,RETAB_NEXT_CHAR                              ;#520C: 28 0A
        inc     c                                              ;#520E: 0C
        cp      CHAR_SPACE                                     ;#520F: FE 20
        jr      nc,RETAB_NEXT_CHAR                             ;#5211: 30 05
        cp      CHAR_TAB                                       ;#5213: FE 09
        jr      z,RETAB_TAB_STOP                               ;#5215: 28 13
        inc     c                                              ;#5217: 0C
RETAB_NEXT_CHAR:
        ; Advance to the next char in the column rescan
        djnz    RETAB_SCAN_LOOP                                ;#5218: 10 EE
RETAB_ERASE:
        ; Erase the display back to the recomputed column
        ld      a,(CURSOR_COLUMN)                              ;#521A: 3A 37 F2
        sub     c                                              ;#521D: 91
        jr      z,RETAB_DONE                                   ;#521E: 28 06
        ld      b,a                                            ;#5220: 47
RETAB_ERASE_LOOP:
        ; Erase-char loop for the tab recompute
        call    ERASE_CHAR_ECHO                                ;#5221: CD 4F 53
        djnz    RETAB_ERASE_LOOP                               ;#5224: 10 FB
RETAB_DONE:
        ; Restore registers and continue (insert-mode gate)
        pop     bc                                             ;#5226: C1
        pop     hl                                             ;#5227: E1
        jr      EDIT_CHECK_INSERT                              ;#5228: 18 B2

RETAB_TAB_STOP:
        ; Round the column up to the next tab stop (multiple of 8)
        ld      a,c                                            ;#522A: 79
        add     a,7                                            ;#522B: C6 07
        and     0F8h                                           ;#522D: E6 F8
        ld      c,a                                            ;#522F: 4F
        jr      RETAB_NEXT_CHAR                                ;#5230: 18 E6

TOGGLE_INSERT_MODE:
        ; Toggle INSERT_MODE_FLAG (F239) then resume EDIT_DISPATCH_KEY (the INS key)
        ld      a,(INSERT_MODE_FLAG)                           ;#5232: 3A 39 F2
        xor     1                                              ;#5235: EE 01
        jr      EDIT_APPLY_INSERT                              ;#5237: 18 05
        xor     a                                              ;#5239: AF
        jr      EDIT_APPLY_INSERT                              ;#523A: 18 02
        ld      a,1                                            ;#523C: 3E 01

EDIT_APPLY_INSERT:
        ; Store A into INSERT_MODE_FLAG, then dispatch the next key
        ld      (INSERT_MODE_FLAG),a                           ;#523E: 32 39 F2
        jp      EDIT_DISPATCH_KEY                              ;#5241: C3 04 51

SHOW_EASTER_EGG:
        ; Decode EASTER_EGG_CREDIT (16 fake-FAT entries) to 32 chars and print them
        xor     a                                              ;#5244: AF
        ld      (EASTER_EGG_ARM),a                             ;#5245: 32 3A F2
        push    bc                                             ;#5248: C5
        ld      b,10h                                          ;#5249: 06 10
        ld      de,EASTER_EGG_CREDIT                           ;#524B: 11 7D 54
        ld      hl,0                                           ;#524E: 21 00 00
EGG_DECODE_LOOP:
        ; Decode and print each pair of easter-egg chars
        push    hl                                             ;#5251: E5
        call    DECODE_EGG_CHAR                                ;#5252: CD D2 4E
        add     a,20h                                          ;#5255: C6 20
        call    PUT_TTY_CHAR                                   ;#5257: CD A8 53
        ld      a,h                                            ;#525A: 7C
        add     a,20h                                          ;#525B: C6 20
        call    PUT_TTY_CHAR                                   ;#525D: CD A8 53
        pop     hl                                             ;#5260: E1
        inc     hl                                             ;#5261: 23
        djnz    EGG_DECODE_LOOP                                ;#5262: 10 ED
        pop     bc                                             ;#5264: C1
EDIT_KEY_KILL_LINE:
        ; Ctrl-K: echo '@' (40h), CRLF, re-indent, restart input (line kill)
        ld      a,40h                                          ;#5265: 3E 40
        pop     de                                             ;#5267: D1
        call    EGG_EMIT_CHAR                                  ;#5268: CD 8E 51
        call    EMIT_CRLF                                      ;#526B: CD 83 51
        ld      a,(INPUT_START_COL)                            ;#526E: 3A 38 F2
        or      a                                              ;#5271: B7
        jp      z,BDOS_BUFIN                                   ;#5272: CA E0 50
        ld      b,a                                            ;#5275: 47
        ld      a,CHAR_SPACE                                   ;#5276: 3E 20
EGG_REINDENT_LOOP:
        ; Re-emit leading spaces to restore the prompt indent
        call    PUT_TTY_CHAR                                   ;#5278: CD A8 53
        djnz    EGG_REINDENT_LOOP                              ;#527B: 10 FB
        jp      BDOS_BUFIN                                     ;#527D: C3 E0 50

EDIT_KEY_CURSOR_END:
        ; Cursor-down (1Fh): move to end of line (A=FFh into EDIT_CURSOR_FORWARD)
        ld      a,0FFh                                         ;#5280: 3E FF
        jr      EDIT_CURSOR_FORWARD                            ;#5282: 18 31

EDIT_KEY_SEEK_CHAR:
        ; Ctrl-L (0Ch): read a char, seek cursor to its next occurrence (silent)
        call    READ_GRAPH_CHAR                                ;#5284: CD E3 52
        jp      c,EDIT_DISPATCH_KEY                            ;#5287: DA 04 51
        push    bc                                             ;#528A: C5
        ld      c,a                                            ;#528B: 4F
        ld      b,0                                            ;#528C: 06 00
        add     hl,bc                                          ;#528E: 09
        pop     bc                                             ;#528F: C1
        add     a,d                                            ;#5290: 82
        ld      d,a                                            ;#5291: 57
        jp      EDIT_DISPATCH_KEY                              ;#5292: C3 04 51

EDIT_KEY_SEEK_ECHO:
        ; Ctrl-X (18h): read a char, seek cursor to its next occurrence, re-echoing
        call    READ_GRAPH_CHAR                                ;#5295: CD E3 52
        jp      c,EDIT_DISPATCH_KEY                            ;#5298: DA 04 51
        jr      EDIT_CURSOR_FORWARD                            ;#529B: 18 18

EDIT_KEY_DEL:
        ; DEL (7Fh): advance cursor one logical char (acts as cursor-right)
        ld      a,d                                            ;#529D: 7A
        cp      e                                              ;#529E: BB
        jp      nc,EDIT_DISPATCH_KEY                           ;#529F: D2 04 51
        inc     d                                              ;#52A2: 14
        ld      a,(hl)                                         ;#52A3: 7E
        dec     a                                              ;#52A4: 3D
        inc     hl                                             ;#52A5: 23
        jp      nz,EDIT_DISPATCH_KEY                           ;#52A6: C2 04 51
        inc     d                                              ;#52A9: 14
        inc     hl                                             ;#52AA: 23
        jp      EDIT_DISPATCH_KEY                              ;#52AB: C3 04 51

EDIT_KEY_CURSOR_RIGHT:
        ; Cursor-right (1Ch): advance one char (1-2 cols) via EDIT_CURSOR_FORWARD
        ld      a,(hl)                                         ;#52AE: 7E
        dec     a                                              ;#52AF: 3D
        ld      a,1                                            ;#52B0: 3E 01
        jr      nz,EDIT_CURSOR_FORWARD                         ;#52B2: 20 01
        inc     a                                              ;#52B4: 3C
EDIT_CURSOR_FORWARD:
        ; Move the edit cursor right by A chars (FFh = end of line); clears insert mode
        push    af                                             ;#52B5: F5
        xor     a                                              ;#52B6: AF
        ld      (INSERT_MODE_FLAG),a                           ;#52B7: 32 39 F2
        ld      a,b                                            ;#52BA: 78
        cp      c                                              ;#52BB: B9
        jr      nc,EDIT_POP_DISPATCH                           ;#52BC: 30 21
        ld      a,d                                            ;#52BE: 7A
        cp      e                                              ;#52BF: BB
        jr      nc,EDIT_POP_DISPATCH                           ;#52C0: 30 1D
        ld      a,(hl)                                         ;#52C2: 7E
        cp      1                                              ;#52C3: FE 01
        jr      nz,CURSOR_FWD_CHAR                             ;#52C5: 20 06
        ld      a,b                                            ;#52C7: 78
        inc     a                                              ;#52C8: 3C
        cp      c                                              ;#52C9: B9
        jr      nc,EDIT_POP_DISPATCH                           ;#52CA: 30 13
        ld      a,(hl)                                         ;#52CC: 7E
CURSOR_FWD_CHAR:
        ; Echo one char and advance the cursor one position
        inc     hl                                             ;#52CD: 23
        ld      (ix),a                                         ;#52CE: DD 77 00
        inc     ix                                             ;#52D1: DD 23
        call    ECHO_CHAR_VISIBLE                              ;#52D3: CD 5D 53
        inc     b                                              ;#52D6: 04
        inc     d                                              ;#52D7: 14
        pop     af                                             ;#52D8: F1
        dec     a                                              ;#52D9: 3D
        jr      nz,EDIT_CURSOR_FORWARD                         ;#52DA: 20 D9
        jp      EDIT_DISPATCH_KEY                              ;#52DC: C3 04 51

EDIT_POP_DISPATCH:
        ; Pop AF and dispatch the next key (shared editor key-handler exit)
        pop     af                                             ;#52DF: F1
        jp      EDIT_DISPATCH_KEY                              ;#52E0: C3 04 51

READ_GRAPH_CHAR:
        ; Read a console char (01h prefix = 40h-5Fh graphic), then SEARCH_EDIT_LINE
        call    BDOS_INNOE                                     ;#52E3: CD 4E 54
        cp      1                                              ;#52E6: FE 01
        jr      nz,SEARCH_EDIT_LINE                            ;#52E8: 20 35
        call    BDOS_INNOE                                     ;#52EA: CD 4E 54
        cp      40h                                            ;#52ED: FE 40
        jr      c,SEARCH_EDIT_LINE                             ;#52EF: 38 2E
        cp      60h                                            ;#52F1: FE 60
        jr      nc,SEARCH_EDIT_LINE                            ;#52F3: 30 2A
        push    hl                                             ;#52F5: E5
        push    de                                             ;#52F6: D5
        push    bc                                             ;#52F7: C5
        ld      iy,0                                           ;#52F8: FD 21 00 00
SEEK_SCAN_LOOP:
        ; Scan forward for the next occurrence of the target char
        scf                                                    ;#52FC: 37
        push    af                                             ;#52FD: F5
        ld      a,1                                            ;#52FE: 3E 01
        call    SEARCH_EDIT_LINE                               ;#5300: CD 1F 53
        jr      c,SEEK_DONE                                    ;#5303: 38 15
        ld      c,a                                            ;#5305: 4F
        ld      b,0                                            ;#5306: 06 00
        add     hl,bc                                          ;#5308: 09
        add     a,d                                            ;#5309: 82
        ld      d,a                                            ;#530A: 57
        push    iy                                             ;#530B: FD E5
        pop     af                                             ;#530D: F1
        add     a,c                                            ;#530E: 81
        push    af                                             ;#530F: F5
        pop     iy                                             ;#5310: FD E1
        inc     hl                                             ;#5312: 23
        pop     af                                             ;#5313: F1
        cp      (hl)                                           ;#5314: BE
        dec     hl                                             ;#5315: 2B
        jr      nz,SEEK_SCAN_LOOP                              ;#5316: 20 E4
        push    iy                                             ;#5318: FD E5
SEEK_DONE:
        ; Restore registers and return the seek offset
        pop     af                                             ;#531A: F1
        pop     bc                                             ;#531B: C1
        pop     de                                             ;#531C: D1
        pop     hl                                             ;#531D: E1
        ret                                                    ;#531E: C9

SEARCH_EDIT_LINE:
        ; Search the edit line (cursor D..end E) for char A; A=offset, CY clear=found
        push    bc                                             ;#531F: C5
        push    af                                             ;#5320: F5
        ld      a,e                                            ;#5321: 7B
        sub     d                                              ;#5322: 92
        jr      c,SEARCH_LINE_FAIL                             ;#5323: 38 26
        jr      z,SEARCH_LINE_FAIL                             ;#5325: 28 24
        dec     a                                              ;#5327: 3D
        jr      z,SEARCH_LINE_FAIL                             ;#5328: 28 21
        ld      c,a                                            ;#532A: 4F
        ld      b,0                                            ;#532B: 06 00
        pop     af                                             ;#532D: F1
        push    hl                                             ;#532E: E5
        push    af                                             ;#532F: F5
        ld      a,(hl)                                         ;#5330: 7E
        dec     a                                              ;#5331: 3D
        jr      nz,SEARCH_LINE_CHECK                           ;#5332: 20 02
        inc     hl                                             ;#5334: 23
        dec     c                                              ;#5335: 0D
SEARCH_LINE_CHECK:
        ; Check the remaining scan count before the cpir
        pop     af                                             ;#5336: F1
        inc     c                                              ;#5337: 0C
        dec     c                                              ;#5338: 0D
        jr      nz,SEARCH_LINE_CPIR                            ;#5339: 20 04
        pop     hl                                             ;#533B: E1
        pop     bc                                             ;#533C: C1
        scf                                                    ;#533D: 37
        ret                                                    ;#533E: C9

SEARCH_LINE_CPIR:
        ; Scan the buffer with cpir for the target char
        inc     hl                                             ;#533F: 23
        cpir                                                   ;#5340: ED B1
        pop     hl                                             ;#5342: E1
        jr      nz,SEARCH_CPIR_FAIL                            ;#5343: 20 07
        ld      a,e                                            ;#5345: 7B
        sub     d                                              ;#5346: 92
        dec     a                                              ;#5347: 3D
        sub     c                                              ;#5348: 91
        pop     bc                                             ;#5349: C1
        ret                                                    ;#534A: C9

SEARCH_LINE_FAIL:
        ; Not found: restore AF and fall into the no-match exit
        pop     af                                             ;#534B: F1
SEARCH_CPIR_FAIL:
        ; cpir no match: restore BC, set carry, return
        pop     bc                                             ;#534C: C1
        scf                                                    ;#534D: 37
        ret                                                    ;#534E: C9

ERASE_CHAR_ECHO:
        ; Destructive backspace: emit BS, space, BS (erase the char under the cursor)
        ld      a,CHAR_BS                                      ;#534F: 3E 08
        call    PUT_TTY_CHAR                                   ;#5351: CD A8 53
        ld      a,CHAR_SPACE                                   ;#5354: 3E 20
        call    PUT_TTY_CHAR                                   ;#5356: CD A8 53
        ld      a,CHAR_BS                                      ;#5359: 3E 08
        jr      PUT_TTY_CHAR                                   ;#535B: 18 4B

ECHO_CHAR_VISIBLE:
        ; Echo char: printable/TAB/CTRL-A as-is, else '^'+(char|40h) caret notation
        ; Original label: BUFOUT
        cp      CHAR_SPACE                                     ;#535D: FE 20
        jr      nc,PUT_TTY_CHAR                                ;#535F: 30 47
        cp      9                                              ;#5361: FE 09
        jr      z,PUT_TTY_CHAR                                 ;#5363: 28 43
        cp      1                                              ;#5365: FE 01
        jr      z,PUT_TTY_CHAR                                 ;#5367: 28 3F
        push    af                                             ;#5369: F5
        ld      a,5Eh                                          ;#536A: 3E 5E
        call    PUT_TTY_CHAR                                   ;#536C: CD A8 53
        pop     af                                             ;#536F: F1
        or      40h                                            ;#5370: F6 40
        jr      PUT_TTY_CHAR                                   ;#5372: 18 34

EDIT_KEY_TABLE:
        ; 17 line-editor control-key codes (BS, CR, cursor, ins); parallel EDIT_KEY_VEC
        dh      "067F080D0A150B0C1B12181C1D1E1F01"             ;#5374: 06 7F 08 0D 0A 15 0B 0C 1B 12 18 1C 1D 1E 1F 01
        dh      "08"                                           ;#5384: 08

EDIT_KEY_VECTORS:
        ; 17 line-editor key handler addresses, one per EDIT_KEY_TABLE byte
        dw      EDIT_KEY_INSERT_CHAR                           ;#5385: 3B 51
        dw      EDIT_KEY_LITERAL_NEXT                          ;#5387: 1E 51
        dw      EDIT_KEY_CURSOR_END                            ;#5389: 80 52
        dw      RESTART_INPUT_LINE                             ;#538B: 66 51
        dw      EDIT_KEY_BACKSPACE                             ;#538D: AB 51
        dw      EDIT_KEY_CURSOR_RIGHT                          ;#538F: AE 52
        dw      EDIT_KEY_SEEK_ECHO                             ;#5391: 95 52
        dw      TOGGLE_INSERT_MODE                             ;#5393: 32 52
        dw      RESTART_INPUT_LINE                             ;#5395: 66 51
        dw      EDIT_KEY_SEEK_CHAR                             ;#5397: 84 52
        dw      EDIT_KEY_KILL_LINE                             ;#5399: 65 52
        dw      RESTART_INPUT_LINE                             ;#539B: 66 51
        dw      EDIT_KEY_LINEFEED                              ;#539D: 7A 51
        dw      EDIT_KEY_ACCEPT_LINE                           ;#539F: 8D 51
        dw      EDIT_KEY_BACKSPACE                             ;#53A1: AB 51
        dw      EDIT_KEY_DEL                                   ;#53A3: 9D 52
        dw      EDIT_DISPATCH_KEY                              ;#53A5: 04 51

BDOS_CONOUT:
        ; BDOS fn 02h: console output (-> PUT_TTY_CHAR)
        ; Original label: CONOUT
        ld      a,e                                            ;#53A7: 7B
PUT_TTY_CHAR:
        ; Output A: 0B/0C/0D reset col, 08/7F/1D dec, 09 tab; tracks CURSOR_COLUMN
        ; Original label: OUT
        call    HOOK_CONSOLE_OUT                               ;#53A8: CD AF F2
        cp      CHAR_HOME                                      ;#53AB: FE 0B
        jr      z,TTY_RESET_COLUMN                             ;#53AD: 28 39
        cp      CHAR_FF                                        ;#53AF: FE 0C
        jr      z,TTY_RESET_COLUMN                             ;#53B1: 28 35
        cp      CHAR_CURSOR_RIGHT                              ;#53B3: FE 1C
        jr      z,ECHO_CHAR                                    ;#53B5: 28 1E
        cp      CHAR_CURSOR_LEFT                               ;#53B7: FE 1D
        jr      z,TTY_DEC_COLUMN                               ;#53B9: 28 35
        cp      CHAR_CR                                        ;#53BB: FE 0D
        jr      z,TTY_RESET_COLUMN                             ;#53BD: 28 29
        cp      CHAR_BS                                        ;#53BF: FE 08
        jr      z,TTY_DEC_COLUMN                               ;#53C1: 28 2D
        cp      CHAR_TAB                                       ;#53C3: FE 09
        jr      z,TTY_TAB                                      ;#53C5: 28 31
        cp      CHAR_DEL                                       ;#53C7: FE 7F
        jr      z,TTY_DEC_COLUMN                               ;#53C9: 28 25
        cp      CHAR_SPACE                                     ;#53CB: FE 20
        jr      c,ECHO_CHAR                                    ;#53CD: 38 06
        push    hl                                             ;#53CF: E5
        ld      hl,CURSOR_COLUMN                               ;#53D0: 21 37 F2
        inc     (hl)                                           ;#53D3: 34
        pop     hl                                             ;#53D4: E1
ECHO_CHAR:
        ; Echo char to console (and printer if PRINTER_ECHO_FLAG), bump column
        push    bc                                             ;#53D5: C5
        ld      b,a                                            ;#53D6: 47
        call    CHECK_BREAK_PAUSE                              ;#53D7: CD 12 54
        ld      a,b                                            ;#53DA: 78
        call    CALL_CHPUT                                     ;#53DB: CD 8F 40
        ld      a,(PRINTER_ECHO_FLAG)                          ;#53DE: 3A 3B F2
        or      a                                              ;#53E1: B7
        ld      a,b                                            ;#53E2: 78
        pop     bc                                             ;#53E3: C1
        ret     z                                              ;#53E4: C8
        jp      CALL_LPTOUT                                    ;#53E5: C3 9B 40

TTY_RESET_COLUMN:
        ; CR/clear/home: zero CURSOR_COLUMN, then echo
        push    af                                             ;#53E8: F5
        xor     a                                              ;#53E9: AF
        ld      (CURSOR_COLUMN),a                              ;#53EA: 32 37 F2
        pop     af                                             ;#53ED: F1
        jr      ECHO_CHAR                                      ;#53EE: 18 E5

TTY_DEC_COLUMN:
        ; Backspace/left/delete: decrement CURSOR_COLUMN, then echo
        push    hl                                             ;#53F0: E5
        ld      hl,CURSOR_COLUMN                               ;#53F1: 21 37 F2
        dec     (hl)                                           ;#53F4: 35
        pop     hl                                             ;#53F5: E1
        jr      ECHO_CHAR                                      ;#53F6: 18 DD

TTY_TAB:
        ; Tab: output spaces until CURSOR_COLUMN reaches the next 8-col stop
        ld      a,CHAR_SPACE                                   ;#53F8: 3E 20
        call    PUT_TTY_CHAR                                   ;#53FA: CD A8 53
        ld      a,(CURSOR_COLUMN)                              ;#53FD: 3A 37 F2
        and     7                                              ;#5400: E6 07
        jr      nz,TTY_TAB                                     ;#5402: 20 F4
        ret                                                    ;#5404: C9

BREAK_HANDLE_KEY:
        ; Dispatch Ctrl-P/Ctrl-N/Ctrl-C read during the pause check
        cp      CHAR_CONTROL_P                                 ;#5405: FE 10
        jr      z,INNOE_READ_KEY                               ;#5407: 28 14
        cp      CHAR_CONTROL_N                                 ;#5409: FE 0E
        jr      z,INNOE_READ_KEY                               ;#540B: 28 10
        cp      CHAR_CONTROL_C                                 ;#540D: FE 03
        jr      z,INNOE_READ_KEY                               ;#540F: 28 0C
        ret                                                    ;#5411: C9

CHECK_BREAK_PAUSE:
        ; Per-char output flow control: Ctrl-STOP aborts, Ctrl-S pauses for a key
        call    CHECK_BREAK                                    ;#5412: CD 34 40
        ret     z                                              ;#5415: C8
        cp      CHAR_CONTROL_S                                 ;#5416: FE 13
        jr      nz,BREAK_HANDLE_KEY                            ;#5418: 20 EB
        call    CALL_CHGET                                     ;#541A: CD 78 40
INNOE_READ_KEY:
        ; Read a key (CALL_CHGET) and handle Ctrl-P/Ctrl-N/Ctrl-C for console input
        call    CALL_CHGET                                     ;#541D: CD 78 40
        cp      CHAR_CONTROL_P                                 ;#5420: FE 10
        jr      z,INNOE_PRINTER_ON                             ;#5422: 28 0D
        cp      CHAR_CONTROL_N                                 ;#5424: FE 0E
        jr      z,INNOE_PRINTER_OFF                            ;#5426: 28 0F
        cp      CHAR_CONTROL_C                                 ;#5428: FE 03
        ret     nz                                             ;#542A: C0
        ld      hl,(BREAK_VECTOR)                              ;#542B: 2A 25 F3
        jp      CALL_VECTOR_BANKED                             ;#542E: C3 E8 F1

INNOE_PRINTER_ON:
        ; Ctrl-P: enable printer echo (PRINTER_ECHO_FLAG=1)
        ld      a,1                                            ;#5431: 3E 01
        ld      (PRINTER_ECHO_FLAG),a                          ;#5433: 32 3B F2
        ret                                                    ;#5436: C9

INNOE_PRINTER_OFF:
        ; Ctrl-N: disable printer echo (PRINTER_ECHO_FLAG=0)
        xor     a                                              ;#5437: AF
        ld      (PRINTER_ECHO_FLAG),a                          ;#5438: 32 3B F2
        ret                                                    ;#543B: C9

BDOS_CONST:
        ; BDOS fn 0Bh: console status
        ; Original label: CONSTA
        call    CHECK_BREAK_PAUSE                              ;#543C: CD 12 54
        ld      a,0                                            ;#543F: 3E 00
        ret     z                                              ;#5441: C8
        or      0FFh                                           ;#5442: F6 FF
        ret                                                    ;#5444: C9

BDOS_CONIN:
        ; BDOS fn 01h: console input (echoed)
        ; Original label: CONIN
        call    BDOS_INNOE                                     ;#5445: CD 4E 54
        push    af                                             ;#5448: F5
        call    PUT_TTY_CHAR                                   ;#5449: CD A8 53
        pop     af                                             ;#544C: F1
        ret                                                    ;#544D: C9

BDOS_INNOE:
        ; BDOS fn 08h: console input, no echo
        ; Original label: IN
        call    INNOE_READ_KEY                                 ;#544E: CD 1D 54
        jr      z,BDOS_INNOE                                   ;#5451: 28 FB
        ret                                                    ;#5453: C9

BDOS_DIRIO:
        ; BDOS fn 06h: direct console I/O
        ; Original label: RAWIO
        ld      a,e                                            ;#5454: 7B
        cp      0FFh                                           ;#5455: FE FF
        jp      nz,CALL_CHPUT                                  ;#5457: C2 8F 40
        call    CHECK_BREAK                                    ;#545A: CD 34 40
        jp      nz,CALL_CHGET                                  ;#545D: C2 78 40
        xor     a                                              ;#5460: AF
        ret                                                    ;#5461: C9

BDOS_DIRIN:
        ; BDOS fn 07h: direct console input
        ; Original label: RAWINP
        jp      CALL_CHGET                                     ;#5462: C3 78 40

BDOS_LSTOUT:
        ; BDOS fn 05h: printer (list) output
        ; Original label: LIST
        ld      a,e                                            ;#5465: 7B
LPTOUT_CHECKED:
        ; Output A to the printer (CALL_LPTOUT) after a Ctrl-STOP/Ctrl-S flow check
        push    af                                             ;#5466: F5
        call    CHECK_BREAK_PAUSE                              ;#5467: CD 12 54
        pop     af                                             ;#546A: F1
        jp      CALL_LPTOUT                                    ;#546B: C3 9B 40

BDOS_AUXIN:
        ; BDOS fn 03h: auxiliary input
        ; Original label: READER
        call    CHECK_BREAK_PAUSE                              ;#546E: CD 12 54
        jp      AUXIN_VECTOR                                   ;#5471: C3 71 F3

BDOS_AUXOUT:
        ; BDOS fn 04h: auxiliary output
        ; Original label: PUNCH
        ld      a,e                                            ;#5474: 7B
AUXOUT_CHECKED:
        ; Output A to the aux device ($AUXOU F374h) after a Ctrl-STOP/Ctrl-S check
        push    af                                             ;#5475: F5
        call    CHECK_BREAK_PAUSE                              ;#5476: CD 12 54
        pop     af                                             ;#5479: F1
        jp      AUXOUT_VECTOR                                  ;#547A: C3 74 F3

EASTER_EGG_CREDIT:
        ; Hidden credit "MSXDOS BY T PATERSON J SUZUKI" as a 12-bit fake FAT (2 ch/entry)
        dh      "ED8C93EF0C88394003704897F2FCBA80"             ;#547D: ED 8C 93 EF 0C 88 39 40 03 70 48 97 F2 FC BA 80
        dh      "0ACCB55EAF290000C9"                           ;#548D: 0A CC B5 5E AF 29 00 00 C9

PACK_DIR_DATE:
        ; Read current date (hook 33) and pack the dir-entry stamp words (BC and DE)
        call    HOOK_GET_DATETIME                              ;#5496: CD B2 F2
        call    SERIAL_TO_DATE                                 ;#5499: CD C0 54
        ld      a,c                                            ;#549C: 79
        add     a,a                                            ;#549D: 87
        add     a,a                                            ;#549E: 87
        add     a,a                                            ;#549F: 87
        rl      b                                              ;#54A0: CB 10
        add     a,a                                            ;#54A2: 87
        rl      b                                              ;#54A3: CB 10
        add     a,a                                            ;#54A5: 87
        rl      b                                              ;#54A6: CB 10
        srl     d                                              ;#54A8: CB 3A
        or      d                                              ;#54AA: B2
        ld      e,a                                            ;#54AB: 5F
        ld      d,b                                            ;#54AC: 50
        ld      bc,(DATE_MONTH)                                ;#54AD: ED 4B 49 F2
        ld      a,c                                            ;#54B1: 79
        add     a,a                                            ;#54B2: 87
        add     a,a                                            ;#54B3: 87
        add     a,a                                            ;#54B4: 87
        add     a,a                                            ;#54B5: 87
        add     a,a                                            ;#54B6: 87
        rl      b                                              ;#54B7: CB 10
        ld      c,a                                            ;#54B9: 4F
        ld      a,(DATE_DAY)                                   ;#54BA: 3A 48 F2
        or      c                                              ;#54BD: B1
        ld      c,a                                            ;#54BE: 4F
        ret                                                    ;#54BF: C9

SERIAL_TO_DATE:
        ; Convert DATE_SERIAL back to DATE_DAY/MONTH/YEAR (inverse of DATE_TO_DAYS)
        call    GET_TIME                                       ;#54C0: CD 79 41
        jr      c,STD_NO_RTC                                   ;#54C3: 38 46
        push    de                                             ;#54C5: D5
        push    hl                                             ;#54C6: E5
        ld      de,(DATE_SERIAL)                               ;#54C7: ED 5B 4C F2
        or      a                                              ;#54CB: B7
        sbc     hl,de                                          ;#54CC: ED 52
        pop     hl                                             ;#54CE: E1
        pop     de                                             ;#54CF: D1
        ret     z                                              ;#54D0: C8
        ld      (DATE_SERIAL),hl                               ;#54D1: 22 4C F2
        push    bc                                             ;#54D4: C5
        push    de                                             ;#54D5: D5
        ld      c,l                                            ;#54D6: 4D
        ld      b,h                                            ;#54D7: 44
        ld      de,DAYS_PER_4YR                                ;#54D8: 11 B5 05
        call    DIV16                                          ;#54DB: CD 2F 49
        ld      a,c                                            ;#54DE: 79
        add     a,a                                            ;#54DF: 87
        add     a,a                                            ;#54E0: 87
        add     a,a                                            ;#54E1: 87
        ld      b,0                                            ;#54E2: 06 00
        ld      de,YEAR_DAYS_TABLE                             ;#54E4: 11 34 55
        call    SUB_DAYS_TABLE                                 ;#54E7: CD 15 55
        srl     a                                              ;#54EA: CB 3F
        jr      nc,STD_COMPUTE_MONTH                           ;#54EC: 30 04
        ld      de,0C8h                                        ;#54EE: 11 C8 00
        add     hl,de                                          ;#54F1: 19
STD_COMPUTE_MONTH:
        ; Set the year (leap), then find the month from the day-of-year
        call    SET_YEAR_LEAP                                  ;#54F2: CD 23 55
        ld      a,1                                            ;#54F5: 3E 01
        ; January slot
        ld      de,MONTH_LENGTH_TABLE+1                        ;#54F7: 11 2B F2
        call    SUB_DAYS_TABLE                                 ;#54FA: CD 15 55
        ld      (DATE_MONTH),a                                 ;#54FD: 32 49 F2
        inc     l                                              ;#5500: 2C
        ld      a,l                                            ;#5501: 7D
        ld      (DATE_DAY),a                                   ;#5502: 32 48 F2
STD_FINISH:
        ; Compute the weekday and return (SERIAL_TO_DATE tail)
        call    SERIAL_TO_WEEKDAY                              ;#5505: CD 88 55
        pop     de                                             ;#5508: D1
        pop     bc                                             ;#5509: C1
        ret                                                    ;#550A: C9

STD_NO_RTC:
        ; No clock: derive the serial from the stored DATE_YEAR
        push    bc                                             ;#550B: C5
        push    de                                             ;#550C: D5
        ld      hl,(DATE_YEAR)                                 ;#550D: 2A 4A F2
        call    DATE_TO_DAYS                                   ;#5510: CD 9D 55
        jr      STD_FINISH                                     ;#5513: 18 F0

SUB_DAYS_TABLE:
        ; Subtract byte entries (high byte B) from HL; A += how many fit whole
        ex      de,hl                                          ;#5515: EB
        ld      c,(hl)                                         ;#5516: 4E
        inc     hl                                             ;#5517: 23
        ex      de,hl                                          ;#5518: EB
        or      a                                              ;#5519: B7
        sbc     hl,bc                                          ;#551A: ED 42
        jr      c,SUB_DAYS_DONE                                ;#551C: 38 03
        inc     a                                              ;#551E: 3C
        jr      SUB_DAYS_TABLE                                 ;#551F: 18 F4

SUB_DAYS_DONE:
        ; Restore the last subtraction and return the fitted count
        add     hl,bc                                          ;#5521: 09
        ret                                                    ;#5522: C9

SET_YEAR_LEAP:
        ; Store DATE_YEAR; set February's length (28/29) for the leap year
        ; Original label: SETYEA
        call    HOOK_SETUP_FEB_DAYS                            ;#5523: CD B5 F2
        ld      (DATE_YEAR),a                                  ;#5526: 32 4A F2
SET_FEB_LENGTH:
        ; Set February's length in MONTH_LENGTH_TABLE (F22Ch) to 28/29 from (A AND 3)
        and     3                                              ;#5529: E6 03
        ld      a,1Ch                                          ;#552B: 3E 1C
        jr      nz,STORE_FEB_LENGTH                            ;#552D: 20 01
        inc     a                                              ;#552F: 3C
STORE_FEB_LENGTH:
        ; Store the computed February day count (28 or 29)
        ; February slot
        ld      (MONTH_LENGTH_TABLE+2),a                       ;#5530: 32 2C F2
        ret                                                    ;#5533: C9

YEAR_DAYS_TABLE:
        ; Days/year over a 4-year leap cycle, 2 bytes/yr (200+rem): 366,365,365,365
        DAYS_IN_A_YEAR 200, 166                                ;#5534: C8 A6
        DAYS_IN_A_YEAR 200, 165                                ;#5536: C8 A5
        DAYS_IN_A_YEAR 200, 165                                ;#5538: C8 A5
        DAYS_IN_A_YEAR 200, 165                                ;#553A: C8 A5

BDOS_GET_DATE:
        ; BDOS fn 2Ah: get the date (year/month/day + weekday)
        ; Original label: GETDAT
        xor     a                                              ;#553C: AF
        ld      (FILE_IO_FLAG),a                               ;#553D: 32 06 F3
        call    SERIAL_TO_DATE                                 ;#5540: CD C0 54
        ld      hl,(DATE_YEAR)                                 ;#5543: 2A 4A F2
        ld      de,7BCh                                        ;#5546: 11 BC 07
        add     hl,de                                          ;#5549: 19
        ld      de,(DATE_DAY)                                  ;#554A: ED 5B 48 F2
        ld      a,(DAY_OF_WEEK)                                ;#554E: 3A 4E F2
        ret                                                    ;#5551: C9

BDOS_SET_DATE:
        ; BDOS fn 2Bh: validate (year 1980-2099, month 1-12, day<=leap month len) and set
        ; -1980: validate the entered year
        ld      bc,-1980                                       ;#5552: 01 44 F8
        add     hl,bc                                          ;#5555: 09
        jr      nc,SET_DATETIME_FAIL                           ;#5556: 30 42
        ld      a,h                                            ;#5558: 7C
        or      a                                              ;#5559: B7
        jr      nz,SET_DATETIME_FAIL                           ;#555A: 20 3E
        ld      a,l                                            ;#555C: 7D
        cp      78h                                            ;#555D: FE 78
        jr      nc,SET_DATETIME_FAIL                           ;#555F: 30 39
        call    SET_FEB_LENGTH                                 ;#5561: CD 29 55
        inc     e                                              ;#5564: 1C
        dec     e                                              ;#5565: 1D
        jr      z,SET_DATETIME_FAIL                            ;#5566: 28 32
        ld      a,d                                            ;#5568: 7A
        or      a                                              ;#5569: B7
        jr      z,SET_DATETIME_FAIL                            ;#556A: 28 2E
        cp      0Dh                                            ;#556C: FE 0D
        jr      nc,SET_DATETIME_FAIL                           ;#556E: 30 2A
        push    hl                                             ;#5570: E5
        ld      hl,MONTH_LENGTH_TABLE                          ;#5571: 21 2A F2
        add     a,l                                            ;#5574: 85
        ld      l,a                                            ;#5575: 6F
        jr      nc,MONTH_LEN_READ                              ;#5576: 30 01
        inc     h                                              ;#5578: 24
MONTH_LEN_READ:
        ; Fetch the days-in-month for the date-validity check
        ld      a,(hl)                                         ;#5579: 7E
        pop     hl                                             ;#557A: E1
        cp      e                                              ;#557B: BB
        jr      c,SET_DATETIME_FAIL                            ;#557C: 38 1C
        ld      (DATE_DAY),de                                  ;#557E: ED 53 48 F2
COMPUTE_DAY_OF_WEEK:
        ; DATE_TO_DAYS then /7 -> DAY_OF_WEEK (F24Eh)
        call    DATE_TO_DAYS                                   ;#5582: CD 9D 55
        call    SET_DATE                                       ;#5585: CD 15 41
SERIAL_TO_WEEKDAY:
        ; Compute DAY_OF_WEEK = (DATE_SERIAL + 2) mod 7 via DIV16
        ld      bc,(DATE_SERIAL)                               ;#5588: ED 4B 4C F2
        ld      de,7                                           ;#558C: 11 07 00
        inc     bc                                             ;#558F: 03
        inc     bc                                             ;#5590: 03
        call    DIV16                                          ;#5591: CD 2F 49
        ld      a,l                                            ;#5594: 7D
        ld      (DAY_OF_WEEK),a                                ;#5595: 32 4E F2
        xor     a                                              ;#5598: AF
        ret                                                    ;#5599: C9

SET_DATETIME_FAIL:
        ; Invalid SET DATE/TIME field: return A=FFh (shared error exit for 5552h/55E6h)
        ld      a,0FFh                                         ;#559A: 3E FF
        ret                                                    ;#559C: C9

DATE_TO_DAYS:
        ; Convert DATE_DAY/MONTH/YEAR to a serial day number (leap-aware)
        ld      a,l                                            ;#559D: 7D
        call    SET_YEAR_LEAP                                  ;#559E: CD 23 55
        ld      c,l                                            ;#55A1: 4D
        srl     c                                              ;#55A2: CB 39
        srl     c                                              ;#55A4: CB 39
        ld      b,0                                            ;#55A6: 06 00
        ld      de,DAYS_PER_4YR                                ;#55A8: 11 B5 05
        call    MUL16                                          ;#55AB: CD 16 49
        ld      l,c                                            ;#55AE: 69
        ld      h,b                                            ;#55AF: 60
        ld      a,(DATE_YEAR)                                  ;#55B0: 3A 4A F2
        and     3                                              ;#55B3: E6 03
        add     a,a                                            ;#55B5: 87
        ld      de,YEAR_DAYS_TABLE                             ;#55B6: 11 34 55
        ld      b,0                                            ;#55B9: 06 00
        inc     a                                              ;#55BB: 3C
        call    SUM_DAYS_TABLE                                 ;#55BC: CD D2 55
        ; January slot
        ld      de,MONTH_LENGTH_TABLE+1                        ;#55BF: 11 2B F2
        ld      a,(DATE_MONTH)                                 ;#55C2: 3A 49 F2
        call    SUM_DAYS_TABLE                                 ;#55C5: CD D2 55
        ld      a,(DATE_DAY)                                   ;#55C8: 3A 48 F2
        dec     a                                              ;#55CB: 3D
        ld      c,a                                            ;#55CC: 4F
        add     hl,bc                                          ;#55CD: 09
        ld      (DATE_SERIAL),hl                               ;#55CE: 22 4C F2
        ret                                                    ;#55D1: C9

SUM_DAYS_TABLE:
        ; Add the first A-1 byte entries of a days table into HL (B = high byte)
        dec     a                                              ;#55D2: 3D
        ret     z                                              ;#55D3: C8
        ex      de,hl                                          ;#55D4: EB
        ld      c,(hl)                                         ;#55D5: 4E
        inc     hl                                             ;#55D6: 23
        ex      de,hl                                          ;#55D7: EB
        add     hl,bc                                          ;#55D8: 09
        jr      SUM_DAYS_TABLE                                 ;#55D9: 18 F7

BDOS_GET_TIME:
        ; BDOS fn 2Ch: get the time
        ; Original label: GETTIM
        xor     a                                              ;#55DB: AF
        ld      (FILE_IO_FLAG),a                               ;#55DC: 32 06 F3
        call    SERIAL_TO_DATE                                 ;#55DF: CD C0 54
        ld      h,b                                            ;#55E2: 60
        ld      l,c                                            ;#55E3: 69
        xor     a                                              ;#55E4: AF
        ret                                                    ;#55E5: C9

BDOS_SET_TIME:
        ; BDOS fn 2Dh: set the time
        ; Original label: SETTIM
        ld      b,h                                            ;#55E6: 44
        ld      c,l                                            ;#55E7: 4D
        ld      a,b                                            ;#55E8: 78
        cp      18h                                            ;#55E9: FE 18
        jr      nc,SET_DATETIME_FAIL                           ;#55EB: 30 AD
        ; 3Bh = 59, the maximum minutes/seconds value (time-field validation), not
        ; the PAGE0_SLOT_STUB address.
        ld      a,3Bh                                          ;#55ED: 3E 3B
        cp      c                                              ;#55EF: B9
        jr      c,SET_DATETIME_FAIL                            ;#55F0: 38 A8
        cp      d                                              ;#55F2: BA
        jr      c,SET_DATETIME_FAIL                            ;#55F3: 38 A5
        ld      a,e                                            ;#55F5: 7B
        cp      64h                                            ;#55F6: FE 64
        jr      nc,SET_DATETIME_FAIL                           ;#55F8: 30 A0
        call    SET_TIME                                       ;#55FA: CD 30 41
        xor     a                                              ;#55FD: AF
        ret                                                    ;#55FE: C9

BDOS_SET_VERIFY:
        ; BDOS fn 2Eh: set the write-verify flag
        ; Original label: SETRAW
        ld      a,e                                            ;#55FF: 7B
        ld      (WRITE_VERIFY_FLAG),a                          ;#5600: 32 0D F3
        ret                                                    ;#5603: C9

SET_LOAD_NAME:
        ; SLODNA: copy the load/save filename, mapping a leading E5h to 05h (CP/M escape)
        ; Original label: SLODNA
        ld      a,(hl)                                         ;#5604: 7E
        cp      CHAR_SPACE                                     ;#5605: FE 20
        scf                                                    ;#5607: 37
        ret     z                                              ;#5608: C8
        ld      bc,802h                                        ;#5609: 01 02 08
        cp      DELETED_MARK                                   ;#560C: FE E5
        jr      nz,SLODNA_COPY_LOOP                            ;#560E: 20 12
        ld      a,5                                            ;#5610: 3E 05
        ld      (de),a                                         ;#5612: 12
        inc     hl                                             ;#5613: 23
        inc     de                                             ;#5614: 13
        dec     b                                              ;#5615: 05
        ld      a,DELETED_MARK                                 ;#5616: 3E E5
        call    CHECK_CHAR_RANGES                              ;#5618: CD 81 56
        jr      nc,SLODNA_COPY_LOOP                            ;#561B: 30 05
        ld      a,(hl)                                         ;#561D: 7E
        ld      (de),a                                         ;#561E: 12
        inc     hl                                             ;#561F: 23
        inc     de                                             ;#5620: 13
        dec     b                                              ;#5621: 05
SLODNA_COPY_LOOP:
        ; Copy each filename char with validation/upcasing
        ld      a,(hl)                                         ;#5622: 7E
        call    CHECK_CHAR_RANGES                              ;#5623: CD 81 56
        jr      nc,SLODNA_INTL_CHAR                            ;#5626: 30 09
        ld      (de),a                                         ;#5628: 12
        inc     hl                                             ;#5629: 23
        inc     de                                             ;#562A: 13
        dec     b                                              ;#562B: 05
        scf                                                    ;#562C: 37
        ret     z                                              ;#562D: C8
        ld      a,(hl)                                         ;#562E: 7E
        jr      SLODNA_STORE_CHAR                              ;#562F: 18 36

SLODNA_INTL_CHAR:
        ; Map an accented char (80h-B9h) to ASCII via the table at 5696h
        ld      a,(DATE_FORMAT_CODE)                           ;#5631: 3A 0E F3
        and     a                                              ;#5634: A7
        ld      a,(hl)                                         ;#5635: 7E
        jr      z,SLODNA_UPCASE                                ;#5636: 28 14
        cp      80h                                            ;#5638: FE 80
        jr      c,SLODNA_UPCASE                                ;#563A: 38 10
        cp      0BAh                                           ;#563C: FE BA
        jr      nc,SLODNA_UPCASE                               ;#563E: 30 0C
        push    hl                                             ;#5640: E5
        push    bc                                             ;#5641: C5
        ld      c,a                                            ;#5642: 4F
        ld      b,0                                            ;#5643: 06 00
        ; chars 80h-B9h index directly
        ld      hl,CHAR_TRANSLATE_TABLE-80h                    ;#5645: 21 16 56
        add     hl,bc                                          ;#5648: 09
        ld      a,(hl)                                         ;#5649: 7E
        pop     bc                                             ;#564A: C1
        pop     hl                                             ;#564B: E1
SLODNA_UPCASE:
        ; Uppercase a lowercase letter (a-z -> A-Z)
        cp      61h                                            ;#564C: FE 61
        jr      c,SLODNA_CHECK_ILLEGAL                         ;#564E: 38 06
        cp      7Bh                                            ;#5650: FE 7B
        jr      nc,SLODNA_CHECK_ILLEGAL                        ;#5652: 30 02
        sub     20h                                            ;#5654: D6 20
SLODNA_CHECK_ILLEGAL:
        ; Reject control chars and illegal FCB chars (ILLEGAL_FCB_CHARS)
        cp      CHAR_SPACE                                     ;#5656: FE 20
        ret     c                                              ;#5658: D8
        push    hl                                             ;#5659: E5
        push    bc                                             ;#565A: C5
        ld      hl,ILLEGAL_FCB_CHARS                           ;#565B: 21 77 56
        ld      bc,0Ah                                         ;#565E: 01 0A 00
        cpir                                                   ;#5661: ED B1
        pop     bc                                             ;#5663: C1
        pop     hl                                             ;#5664: E1
        scf                                                    ;#5665: 37
        ret     z                                              ;#5666: C8
SLODNA_STORE_CHAR:
        ; Store the validated char and continue the copy
        ld      (de),a                                         ;#5667: 12
        inc     hl                                             ;#5668: 23
        inc     de                                             ;#5669: 13
        djnz    SLODNA_COPY_LOOP                               ;#566A: 10 B6
        ld      b,3                                            ;#566C: 06 03
        dec     c                                              ;#566E: 0D
        jr      nz,SLODNA_COPY_LOOP                            ;#566F: 20 B1
        or      a                                              ;#5671: B7
        ld      a,(hl)                                         ;#5672: 7E
        ld      (FCB_EXTENT),a                                 ;#5673: 32 0C F3
        ret                                                    ;#5676: C9

ILLEGAL_FCB_CHARS:
        ; Chars rejected in an FCB filename: . " / [ ] : + = ; , (cpir at 5661h)
        db      ".", 22h, "/[]:+=;,"                           ;#5677: 2E 22 2F 5B 5D 3A 2B 3D 3B 2C

CHECK_CHAR_RANGES:
        ; Test A against the range-byte table at F30Fh; reject (5694h) if outside
        push    hl                                             ;#5681: E5
        ld      hl,BIOS_KANJTABLE                              ;#5682: 21 0F F3
        cp      (hl)                                           ;#5685: BE
        ccf                                                    ;#5686: 3F
        jr      nc,CHECK_CHAR_RANGES_RET                       ;#5687: 30 0B
        inc     hl                                             ;#5689: 23
        cp      (hl)                                           ;#568A: BE
        jr      c,CHECK_CHAR_RANGES_RET                        ;#568B: 38 07
        inc     hl                                             ;#568D: 23
        cp      (hl)                                           ;#568E: BE
        ccf                                                    ;#568F: 3F
        jr      nc,CHECK_CHAR_RANGES_RET                       ;#5690: 30 02
        inc     hl                                             ;#5692: 23
        cp      (hl)                                           ;#5693: BE
CHECK_CHAR_RANGES_RET:
        ; Restore HL and return the range verdict
        pop     hl                                             ;#5694: E1
        ret                                                    ;#5695: C9

CHAR_TRANSLATE_TABLE:
        ; Uppercase/accent-fold, chars 80h-B9h (verify_char_translate.py)
        dh      "809A45418E418F804545454949498E8F"             ;#5696: 80 9A 45 41 8E 41 8F 80 45 45 45 49 49 49 8E 8F
        dh      "9092924F994F555559999A9B9C9D9E9F"             ;#56A6: 90 92 92 4F 99 4F 55 55 59 99 9A 9B 9C 9D 9E 9F
        dh      "41494F55A5A5A6A7A8A9AAABACADAEAF"             ;#56B6: 41 49 4F 55 A5 A5 A6 A7 A8 A9 AA AB AC AD AE AF
        dh      "B0B0B2B2B4B4B6B6B8B8"                         ;#56C6: B0 B0 B2 B2 B4 B4 B6 B6 B8 B8

BDOS_INVALID_FN:
        ; Default handler for unused BDOS function codes (1Ch-20h, 25h, 29h)
        ; Original label: $$DISP
        xor     a                                              ;#56D0: AF
        ld      b,a                                            ;#56D1: 47
        ret                                                    ;#56D2: C9

BDOS_CALL_FUNCTION:
        ; Validate the BDOS function code C (<49) and dispatch via BDOS_FUNCTION_TABLE
        ; Original label: FUNCTI
        ei                                                     ;#56D3: FB
        ld      a,1                                            ;#56D4: 3E 01
        ld      (FILE_IO_FLAG),a                               ;#56D6: 32 06 F3
        ld      a,c                                            ;#56D9: 79
        cp      31h                                            ;#56DA: FE 31
        jr      nc,BDOS_INVALID_FN                             ;#56DC: 30 F2
        sub     11h                                            ;#56DE: D6 11
        jr      nz,DISPATCH_CHECK_SRCHNX                       ;#56E0: 20 04
        ld      (SEARCH_FCB_BASE),de                           ;#56E2: ED 53 07 F3
DISPATCH_CHECK_SRCHNX:
        ; Restore the SEARCH_NEXT (fn 12h) FCB base before dispatch
        dec     a                                              ;#56E6: 3D
        jr      nz,DISPATCH_CALL                               ;#56E7: 20 04
        ld      de,(SEARCH_FCB_BASE)                           ;#56E9: ED 5B 07 F3
DISPATCH_CALL:
        ; Push the DISPATCH_RETURN epilogue and jump via BDOS_FUNCTION_TABLE
        push    hl                                             ;#56ED: E5
        ld      hl,DISPATCH_RETURN                             ;#56EE: 21 00 57
        ex      (sp),hl                                        ;#56F1: E3
        push    hl                                             ;#56F2: E5
        ld      hl,BDOS_FUNCTION_TABLE                         ;#56F3: 21 0D 57
        ld      b,0                                            ;#56F6: 06 00
        add     hl,bc                                          ;#56F8: 09
        add     hl,bc                                          ;#56F9: 09
        ld      b,(hl)                                         ;#56FA: 46
        inc     hl                                             ;#56FB: 23
        ld      h,(hl)                                         ;#56FC: 66
        ld      l,b                                            ;#56FD: 68
        ex      (sp),hl                                        ;#56FE: E3
        ret                                                    ;#56FF: C9

DISPATCH_RETURN:
        ; Common epilogue pushed by the dispatcher; FILE_IO_FLAG set -> HL = B:A
        push    af                                             ;#5700: F5
        ld      a,(FILE_IO_FLAG)                               ;#5701: 3A 06 F3
        or      a                                              ;#5704: B7
        jr      z,DISPATCH_RET_RAW                             ;#5705: 28 04
        pop     af                                             ;#5707: F1
        ld      l,a                                            ;#5708: 6F
        ld      h,b                                            ;#5709: 60
        ret                                                    ;#570A: C9

DISPATCH_RET_RAW:
        ; FILE_IO_FLAG clear: return without the HL = B:A result packing
        pop     af                                             ;#570B: F1
        ret                                                    ;#570C: C9

BDOS_FUNCTION_TABLE:
        ; 49 BDOS-function handler pointers, indexed by function code C
        ; BDOS_FUNCTION_TABLE — 49 little-endian handler pointers for the disk-function
        ; dispatch. BDOS_CALL_FUNCTION (56D3h) bounds-checks the code in C against 31h
        ; (49) and loads BDOS_FUNCTION_TABLE[C] to jump to, after pushing DISPATCH_RETURN
        ; (5700h) as the epilogue. The table runs 570Dh..576Eh, ending exactly at
        ; INIT_DISK_ROM. (Its bytes are data, not the ASCII they superficially
        ; resemble.)
        dw      BDOS_TERMINATE                                 ;#570D: A7 40
        dw      BDOS_CONIN                                     ;#570F: 45 54
        dw      BDOS_CONOUT                                    ;#5711: A7 53
        dw      BDOS_AUXIN                                     ;#5713: 6E 54
        dw      BDOS_AUXOUT                                    ;#5715: 74 54
        dw      BDOS_LSTOUT                                    ;#5717: 65 54
        dw      BDOS_DIRIO                                     ;#5719: 54 54
        dw      BDOS_DIRIN                                     ;#571B: 62 54
        dw      BDOS_INNOE                                     ;#571D: 4E 54
        dw      PRINT_BANKED_RAM                               ;#571F: C9 F1
        dw      BDOS_BUFIN                                     ;#5721: E0 50
        dw      BDOS_CONST                                     ;#5723: 3C 54
        dw      BDOS_VERSION                                   ;#5725: EF 41
        dw      BDOS_DISK_RESET                                ;#5727: 9F 50
        dw      BDOS_SELECT_DISK                               ;#5729: D5 50
        dw      BDOS_OPEN                                      ;#572B: 62 44
        dw      BDOS_CLOSE                                     ;#572D: 6F 45
        dw      BDOS_SEARCH_FIRST                              ;#572F: B8 4F
        dw      BDOS_SEARCH_NEXT                               ;#5731: 06 50
        dw      BDOS_DELETE                                    ;#5733: 6C 43
        dw      BDOS_READ_SEQ                                  ;#5735: 75 47
        dw      BDOS_WRITE_SEQ                                 ;#5737: 7D 47
        dw      BDOS_CREATE                                    ;#5739: 1D 46
        dw      BDOS_RENAME                                    ;#573B: 92 43
        dw      BDOS_LOGIN_VECTOR                              ;#573D: 4E 50
        dw      BDOS_CURRENT_DRIVE                             ;#573F: C4 50
        dw      BDOS_SET_DTA                                   ;#5741: 58 50
        dw      BDOS_ALLOC_INFO                                ;#5743: 5D 50
        dw      BDOS_INVALID_FN                                ;#5745: D0 56
        dw      BDOS_INVALID_FN                                ;#5747: D0 56
        dw      BDOS_INVALID_FN                                ;#5749: D0 56
        dw      BDOS_INVALID_FN                                ;#574B: D0 56
        dw      BDOS_INVALID_FN                                ;#574D: D0 56
        dw      BDOS_READ_RANDOM                               ;#574F: 88 47
        dw      BDOS_WRITE_RANDOM                              ;#5751: 93 47
        dw      BDOS_FILE_SIZE                                 ;#5753: 1E 50
        dw      BDOS_SET_RANDOM_REC                            ;#5755: C8 50
        dw      BDOS_INVALID_FN                                ;#5757: D0 56
        dw      BDOS_WRITE_RANDOM_BLOCK                        ;#5759: BE 47
        dw      BDOS_READ_RANDOM_BLOCK                         ;#575B: B2 47
        dw      BDOS_WRITE_RANDOM_FILL                         ;#575D: D1 47
        dw      BDOS_INVALID_FN                                ;#575F: D0 56
        dw      BDOS_GET_DATE                                  ;#5761: 3C 55
        dw      BDOS_SET_DATE                                  ;#5763: 52 55
        dw      BDOS_GET_TIME                                  ;#5765: DB 55
        dw      BDOS_SET_TIME                                  ;#5767: E6 55
        dw      BDOS_SET_VERIFY                                ;#5769: FF 55
        dw      BDOS_READ_ABS                                  ;#576B: BA 46
        dw      BDOS_WRITE_ABS                                 ;#576D: 20 47

INIT_DISK_ROM:
        ; INIT entry — install disk system at power-on
        ; Cartridge INIT entry. The main BIOS calls this once per expansion
        ; slot while building the disk system; DEVICE (FD99h) carries the
        ; interface index. First call (DEVICE=0) sizes and allocates the shared
        ; drive work area below BOTTOM and installs hooks; later calls (DEVICE!=0,
        ; -> INIT_TALLY_DRIVES) tally each interface's BIOS_DRVTBL drive count.
        ; rst 18h = OUTDO (here `ld a,7`+`rst 18h` rings the bell on an error),
        ; rst 20h = DCOMPR (compare HL,DE), rst 30h = CALLF (inter-slot call).
        ; Original label: $$INIT, INIT; -INIHRD at 5770h (overlapping entry).
        call    PRINT_SIGNON                                   ;#576F: CD C1 41
        di                                                     ;#5772: F3
        ld      a,(BIOS_DEVICE)                                ;#5773: 3A 99 FD
        and     a                                              ;#5776: A7
        ret     m                                              ;#5777: F8
        jp      nz,INIT_TALLY_DRIVES                           ;#5778: C2 0C 58
        ld      hl,BIOS_HOKVLD                                 ;#577B: 21 20 FB
        bit     0,(hl)                                         ;#577E: CB 46
        jr      nz,INIT_CHECK_RAM                              ;#5780: 20 0C
        set     0,(hl)                                         ;#5782: CB C6
        ld      hl,BIOS_EXTBIO                                 ;#5784: 21 CA FF
        ld      b,0Fh                                          ;#5787: 06 0F
INIT_CLEAR_HOOKS_LOOP:
        ; Seed the EXTBIO/DISINT/ENAINT hooks (FFCAh..FFD8h) with RET
        ld      (hl),Z80_RET                                   ;#5789: 36 C9
        inc     hl                                             ;#578B: 23
        djnz    INIT_CLEAR_HOOKS_LOOP                          ;#578C: 10 FB
INIT_CHECK_RAM:
        ; Compare BOTTOM with C001h — has a prior interface lowered RAM?
        ld      hl,(BIOS_BOTTOM)                               ;#578E: 2A 48 FC
        ld      de,0C001h                                      ;#5791: 11 01 C0
        rst     BIOS_DCOMPR                                    ;#5794: E7
        jr      nc,INIT_MARK_DONE                              ;#5795: 30 0C
        ; SNSMAT row 6, rrca -> CF = bit 0 = SHIFT (active low): held (NC) aborts the
        ; whole disk-system init (beep 07h, DEVICE = FFh). The CTRL one-drive check is
        ; the second row-6 read at 57E8h.
        ld      a,6                                            ;#5797: 3E 06
        call    BIOS_SNSMAT                                    ;#5799: CD 41 01
        di                                                     ;#579C: F3
        rrca                                                   ;#579D: 0F
        jr      c,INIT_BUILD_WORKAREA                          ;#579E: 38 09
        ld      a,CHAR_BELL                                    ;#57A0: 3E 07
        rst     BIOS_OUTDO                                     ;#57A2: DF

INIT_MARK_DONE:
        ; Flag DEVICE=FFh (this interface initialised) and return
        ld      a,0FFh                                         ;#57A3: 3E FF
        ld      (BIOS_DEVICE),a                                ;#57A5: 32 99 FD
        ret                                                    ;#57A8: C9

INIT_BUILD_WORKAREA:
        ; Size/allocate/zero the disk work area, install RAM hooks
        ; HL = F38Ah - F1C9h, the size of the relocated RAM workspace the init
        ; requires (PRINT_BANKED_RAM through the WRPRIM tail).
        ld      hl,0F38Ah                                      ;#57A9: 21 8A F3
        ld      de,PRINT_BANKED_RAM                            ;#57AC: 11 C9 F1
        and     a                                              ;#57AF: A7
        sbc     hl,de                                          ;#57B0: ED 52
        call    nc,MOVE_BASIC_AREAS_DOWN                       ;#57B2: D4 E3 5E
        ret     c                                              ;#57B5: D8
        push    hl                                             ;#57B6: E5
        ld      hl,BIOS_HCVD                                   ;#57B7: 21 49 FE
        ld      bc,PRINT_BANKED_RAM                            ;#57BA: 01 C9 F1
INIT_ZERO_WORKAREA:
        ; Zero the disk work-area RAM up to HCVD
        xor     a                                              ;#57BD: AF
        ld      (bc),a                                         ;#57BE: 02
        inc     bc                                             ;#57BF: 03
        inc     hl                                             ;#57C0: 23
        ld      a,l                                            ;#57C1: 7D
        or      h                                              ;#57C2: B4
        jr      nz,INIT_ZERO_WORKAREA                          ;#57C3: 20 F8
        ld      (BIOS_AUTLIN),hl                               ;#57C5: 22 AB F6
        ld      b,14h                                          ;#57C8: 06 14
        ld      hl,BIOS_DRVTBL                                 ;#57CA: 21 21 FB
INIT_ZERO_DRVINF:
        ; Zero the 20-byte BIOS_DRVTBL drive-info table
        ld      (hl),a                                         ;#57CD: 77
        inc     hl                                             ;#57CE: 23
        djnz    INIT_ZERO_DRVINF                               ;#57CF: 10 FC
        ld      hl,HOOK_PROMPT_DISK                            ;#57D1: 21 4F F2
        ld      b,69h                                          ;#57D4: 06 69
INIT_RAM_HOOKS_LOOP:
        ; Seed the RAM hook area (F24Fh+) with RET stubs
        ld      (hl),Z80_RET                                   ;#57D6: 36 C9
        inc     hl                                             ;#57D8: 23
        djnz    INIT_RAM_HOOKS_LOOP                            ;#57D9: 10 FB
        ; Build the RSLREG stub at HOOK_READ_SLOT_REG: `in a,(0A8h)` / `ret`
        ; (0A8h = primary-slot register port).
        ld      a,Z80_IN_A_N                                   ;#57DB: 3E DB
        ; operand+ret image of "in a,(0A8h); ret"
        ld      hl,pair(Z80_RET,0A8h)                          ;#57DD: 21 A8 C9
        ld      (HOOK_READ_SLOT_REG),a                         ;#57E0: 32 65 F3
        ld      (HOOK_READ_SLOT_REG+1),hl                      ;#57E3: 22 66 F3
        ld      a,6                                            ;#57E6: 3E 06
        ; SNSMAT row 6, and 2 = CTRL (active low): 0 = CTRL held -> limit to one
        ; drive (no phantom B:); saved to CURRENT_DRIVE (.mac TARGET, "saved CTRL key
        ; status for phantom drive").
        call    BIOS_SNSMAT                                    ;#57E8: CD 41 01
        and     2                                              ;#57EB: E6 02
        ld      (CURRENT_DRIVE),a                              ;#57ED: 32 3F F3
        ld      a,CHAR_BELL                                    ;#57F0: 3E 07
        rst     BIOS_OUTDO                                     ;#57F2: DF
        ld      hl,RUNC_HOOK_STUB                              ;#57F3: 21 07 58
        ld      de,BIOS_HRUNC                                  ;#57F6: 11 CB FE
        ld      bc,5                                           ;#57F9: 01 05 00
        ldir                                                   ;#57FC: ED B0
        call    GET_INTERFACE_CONFIG                           ;#57FE: CD 2D 40
        ; CALLF slot byte of the hook stub
        ld      (BIOS_HRUNC+1),a                               ;#5801: 32 CC FE
        pop     de                                             ;#5804: D1
        jr      INIT_STORE_WORKBLOCK                           ;#5805: 18 1E

RUNC_HOOK_STUB:
        ; 5-byte CALLF stub (->RUN_CLEAR_HANDLER) copied to the HRUNC hook FECBh at 57F3h
        rst     BIOS_CALLF                                     ;#5807: F7
        db      0                 ; CALLF slot byte (patched at install) ;#5808: 00
        dw      RUN_CLEAR_HANDLER ; CALLF target address       ;#5809: 97 58
        ret                                                    ;#580B: C9

INIT_TALLY_DRIVES:
        ; DEVICE!=0 path: sum per-interface BIOS_DRVTBL counts, alloc work area
        ld      hl,BIOS_DRVTBL                                 ;#580C: 21 21 FB
        ld      b,4                                            ;#580F: 06 04
        xor     a                                              ;#5811: AF
INIT_TALLY_LOOP:
        ; Sum the per-interface BIOS_DRVTBL drive counts
        add     a,(hl)                                         ;#5812: 86
        jp      c,FATAL_OUT_OF_MEMORY                          ;#5813: DA C7 5E
        inc     hl                                             ;#5816: 23
        inc     hl                                             ;#5817: 23
        djnz    INIT_TALLY_LOOP                                ;#5818: 10 F8
        cp      8                                              ;#581A: FE 08
        ret     nc                                             ;#581C: D0
        ; Original label: -MYSIZE at 581Eh (overlapping entry)
        ld      hl,0Ah                                         ;#581D: 21 0A 00
        call    MOVE_BASIC_AREAS_DOWN                          ;#5820: CD E3 5E
        ret     c                                              ;#5823: D8
        ex      de,hl                                          ;#5824: EB
INIT_STORE_WORKBLOCK:
        ; Store the allocated work-area pointer
        call    LOCATE_WORKBLOCK_PTR                           ;#5825: CD C8 5F
        ld      (hl),e                                         ;#5828: 73
        inc     hl                                             ;#5829: 23
        ld      (hl),d                                         ;#582A: 72
        ld      hl,(BIOS_AUTLIN)                               ;#582B: 2A AB F6
        ; Original label: -SECLEN at 582Fh (overlapping entry)
        ld      de,SECTOR_SIZE                                 ;#582E: 11 00 02
        rst     BIOS_DCOMPR                                    ;#5831: E7
        jr      nc,INIT_SUM_DRIVES                             ;#5832: 30 04
        ld      (BIOS_AUTLIN),de                               ;#5834: ED 53 AB F6

INIT_SUM_DRIVES:
        ; Scan BIOS_DRVTBL to total the drive count
        ld      de,BIOS_DRVTBL                                 ;#5838: 11 21 FB
        ld      bc,400h                                        ;#583B: 01 00 04
INIT_SUM_LOOP:
        ; Accumulate each interface's drive count
        ld      a,(de)                                         ;#583E: 1A
        and     a                                              ;#583F: A7
        jr      z,INIT_CLAMP_DRIVES                            ;#5840: 28 09
        add     a,c                                            ;#5842: 81
        ld      c,a                                            ;#5843: 4F
        inc     de                                             ;#5844: 13
        inc     de                                             ;#5845: 13
        djnz    INIT_SUM_LOOP                                  ;#5846: 10 F6
        jp      FATAL_OUT_OF_MEMORY                            ;#5848: C3 C7 5E

INIT_CLAMP_DRIVES:
        ; Clamp the total drive count to 8
        ld      a,(CURRENT_DRIVE)                              ;#584B: 3A 3F F3
        and     a                                              ;#584E: A7
        ld      a,c                                            ;#584F: 79
        ; Original label: -DRIVES at 5851h (overlapping entry)
        call    ENTRY_DRIVE_RESTORE                            ;#5850: CD AA 74
        add     a,l                                            ;#5853: 85
        cp      9                                              ;#5854: FE 09
        ld      a,l                                            ;#5856: 7D
        jr      c,INIT_ALLOC_WORKBLOCKS                        ;#5857: 38 03
        ld      a,8                                            ;#5859: 3E 08
        sub     c                                              ;#585B: 91
INIT_ALLOC_WORKBLOCKS:
        ; Allocate per-drive work blocks (15h bytes each)
        push    bc                                             ;#585C: C5
        ld      (de),a                                         ;#585D: 12
        inc     de                                             ;#585E: 13
        call    GET_INTERFACE_CONFIG                           ;#585F: CD 2D 40
        ld      (de),a                                         ;#5862: 12
        pop     bc                                             ;#5863: C1
        ld      b,0                                            ;#5864: 06 00
        ld      hl,DRIVE_WORK_TABLE                            ;#5866: 21 55 F3
        add     hl,bc                                          ;#5869: 09
        add     hl,bc                                          ;#586A: 09
        push    hl                                             ;#586B: E5
        dec     de                                             ;#586C: 1B
        ld      a,(de)                                         ;#586D: 1A
        push    af                                             ;#586E: F5
        ld      c,a                                            ;#586F: 4F
        ld      de,15h                                         ;#5870: 11 15 00
        call    MUL16                                          ;#5873: CD 16 49
        ld      l,c                                            ;#5876: 69
        ld      h,b                                            ;#5877: 60
        call    ALLOC_BASIC_MEMORY                             ;#5878: CD C3 5E
        ex      de,hl                                          ;#587B: EB
        pop     af                                             ;#587C: F1
        pop     hl                                             ;#587D: E1
INIT_WORKBLOCK_LOOP:
        ; Store the work-block ptr and copy the 21-byte DPB template
        ld      (hl),e                                         ;#587E: 73
        inc     hl                                             ;#587F: 23
        ld      (hl),d                                         ;#5880: 72
        inc     hl                                             ;#5881: 23
        push    hl                                             ;#5882: E5
        ; drive byte + the default F9h DPB record (21 bytes)
        ld      hl,DPB_TABLE+11h                               ;#5883: 21 16 74
        ld      bc,15h                                         ;#5886: 01 15 00
        ldir                                                   ;#5889: ED B0
        pop     hl                                             ;#588B: E1
        dec     a                                              ;#588C: 3D
        jr      nz,INIT_WORKBLOCK_LOOP                         ;#588D: 20 EF
        ; Original label: -INIENV at 5890h (overlapping entry)
        call    ENTRY_DRIVE_TIMER                              ;#588F: CD AD 74
        ld      hl,BIOS_DEVICE                                 ;#5892: 21 99 FD
        inc     (hl)                                           ;#5895: 34
        ret                                                    ;#5896: C9

RUN_CLEAR_HANDLER:
        ; HRUNC hook: clear hook, reset DEVICE, install LOPD hook, relocate print routine
        ld      hl,BIOS_HRUNC                                  ;#5897: 21 CB FE
        ld      b,5                                            ;#589A: 06 05
RUNC_CLEAR_HRUNC:
        ; Seed the HRUNC hook bytes with RET (C9h)
        ld      (hl),Z80_RET                                   ;#589C: 36 C9
        inc     hl                                             ;#589E: 23
        djnz    RUNC_CLEAR_HRUNC                               ;#589F: 10 FB
        ld      hl,BIOS_DEVICE                                 ;#58A1: 21 99 FD
        xor     a                                              ;#58A4: AF
        cp      (hl)                                           ;#58A5: BE
        ld      (hl),a                                         ;#58A6: 77
        ret     p                                              ;#58A7: F0
        call    INSTALL_LOPD_HOOK                              ;#58A8: CD 34 62
        ld      (BASIC_CALL_MODE),a                            ;#58AB: 32 48 F3
        ld      hl,PRINT_BANKED_STRING                         ;#58AE: 21 97 73
        ld      de,PRINT_BANKED_RAM                            ;#58B1: 11 C9 F1
        ld      bc,6Eh                                         ;#58B4: 01 6E 00
        ldir                                                   ;#58B7: ED B0
        ; main-BIOS double-byte char ranges -> BIOS_KANJTABLE
        ld      hl,BIOS_CHAR_16                                ;#58B9: 21 34 00
        ld      de,BIOS_KANJTABLE                              ;#58BC: 11 0F F3
        ld      bc,4                                           ;#58BF: 01 04 00
        ldir                                                   ;#58C2: ED B0
        ld      a,(BIOS_IDBYT0)                                ;#58C4: 3A 2B 00
        rrca                                                   ;#58C7: 0F
        rrca                                                   ;#58C8: 0F
        rrca                                                   ;#58C9: 0F
        rrca                                                   ;#58CA: 0F
        and     7                                              ;#58CB: E6 07
        ld      (DATE_FORMAT_CODE),a                           ;#58CD: 32 0E F3
        ld      a,0FFh                                         ;#58D0: 3E FF
        ld      (BUFFER_DRIVE),a                               ;#58D2: 32 41 F2
        ld      (CACHED_DIR_DRIVE),a                           ;#58D5: 32 46 F2
        ; day count FF00h = impossible, forces clock refresh
        ld      (DATE_SERIAL+1),a                              ;#58D8: 32 4D F2
        ld      a,CHAR_CR                                      ;#58DB: 3E 0D
        ; CR end-marker past the 127+2 CON record area
        ld      (CONSOLE_BUFFER+82h),a                         ;#58DD: 32 5B F5
        ld      a,7                                            ;#58E0: 3E 07
        ld      (MAX_FILES),a                                  ;#58E2: 32 45 F3
        ; 902h = serial day 2306 = 25-Apr-1986 (a Friday), the default
        ; CURRENT_DATE_SERIAL when no clock chip is found — presumably the firmware's
        ; build date ("Microsol Tecnologia 1986").
        ld      hl,902h                                        ;#58E5: 21 02 09
        ld      (CURRENT_DATE_SERIAL),hl                       ;#58E8: 22 3B F3
        ld      b,8                                            ;#58EB: 06 08
        ld      hl,DOS_ON_VECTOR                               ;#58ED: 21 68 F3
RUNC_FILL_JP_VEC:
        ; Fill DOS_ON_VECTOR with JP-stub opcodes (C3h)
        ld      (hl),Z80_JP                                    ;#58F0: 36 C3
        inc     hl                                             ;#58F2: 23
        inc     hl                                             ;#58F3: 23
        inc     hl                                             ;#58F4: 23
        djnz    RUNC_FILL_JP_VEC                               ;#58F5: 10 F9
        ld      hl,(BIOS_AUTLIN)                               ;#58F7: 2A AB F6
        push    hl                                             ;#58FA: E5
        call    ALLOC_BASIC_MEMORY                             ;#58FB: CD C3 5E
        ld      (SECTOR_BUFFER),hl                             ;#58FE: 22 4D F3
        pop     hl                                             ;#5901: E1
        push    hl                                             ;#5902: E5
        call    ALLOC_BASIC_MEMORY                             ;#5903: CD C3 5E
        ld      (SECTOR_BUFFER_PTR),hl                         ;#5906: 22 4F F3
        pop     hl                                             ;#5909: E1
        call    ALLOC_BASIC_MEMORY                             ;#590A: CD C3 5E
        ld      (DIR_BUFFER_PTR),hl                            ;#590D: 22 51 F3
        ld      hl,BIOS_DRVTBL                                 ;#5910: 21 21 FB
        ld      b,4                                            ;#5913: 06 04
        xor     a                                              ;#5915: AF
RUNC_SUM_DRIVES:
        ; Sum the BIOS_DRVTBL drive counts for the final DRIVE_COUNT
        add     a,(hl)                                         ;#5916: 86
        jp      c,FATAL_OUT_OF_MEMORY                          ;#5917: DA C7 5E
        inc     hl                                             ;#591A: 23
        inc     hl                                             ;#591B: 23
        djnz    RUNC_SUM_DRIVES                                ;#591C: 10 F8
        cp      9                                              ;#591E: FE 09
        jp      nc,FATAL_OUT_OF_MEMORY                         ;#5920: D2 C7 5E
        ld      (DRIVE_COUNT),a                                ;#5923: 32 47 F3
        ld      b,a                                            ;#5926: 47
        ld      c,0                                            ;#5927: 0E 00
        ld      hl,DRIVE_WORK_TABLE                            ;#5929: 21 55 F3
RUNC_BUILD_DPB_LOOP:
        ; Build each drive's DPB and allocate its FAT+dir buffers
        ld      e,(hl)                                         ;#592C: 5E
        inc     hl                                             ;#592D: 23
        ld      d,(hl)                                         ;#592E: 56
        inc     hl                                             ;#592F: 23
        push    hl                                             ;#5930: E5
        push    de                                             ;#5931: D5
        pop     ix                                             ;#5932: DD E1
        ld      (ix),c                                         ;#5934: DD 71 00
        inc     c                                              ;#5937: 0C
        push    bc                                             ;#5938: C5
        ld      c,(ix+DPB_OFFSET_SECTOR_SIZE)                  ;#5939: DD 4E 02
        ld      b,(ix+DPB_OFFSET_SECTOR_SIZE+1)                ;#593C: DD 46 03
        ld      e,(ix+DPB_OFFSET_FAT_SIZE)                     ;#593F: DD 5E 10
        ld      d,0                                            ;#5942: 16 00
        call    MUL16                                          ;#5944: CD 16 49
        inc     bc                                             ;#5947: 03
        ld      l,c                                            ;#5948: 69
        ld      h,b                                            ;#5949: 60
        call    ALLOC_BASIC_MEMORY                             ;#594A: CD C3 5E
        ld      (HIMEM_SAVE),hl                                ;#594D: 22 49 F3
        ld      (hl),0FFh                                      ;#5950: 36 FF
        inc     hl                                             ;#5952: 23
        ld      (ix+DPB_OFFSET_FAT_BUFFER),l                   ;#5953: DD 75 13
        ld      (ix+DPB_OFFSET_FAT_BUFFER+1),h                 ;#5956: DD 74 14
        pop     bc                                             ;#5959: C1
        pop     hl                                             ;#595A: E1
        djnz    RUNC_BUILD_DPB_LOOP                            ;#595B: 10 CF
        ld      hl,AUXIN_HOOK                                  ;#595D: 21 27 F3
        ld      (hl),Z80_LD_A                                  ;#5960: 36 3E
        inc     hl                                             ;#5962: 23
        ld      (hl),1Ah                                       ;#5963: 36 1A
        ld      b,8                                            ;#5965: 06 08
RUNC_FILL_DOS_VEC:
        ; Fill the default device vector with RET stubs (after ld a,1Ah)
        inc     hl                                             ;#5967: 23
        ld      (hl),Z80_RET                                   ;#5968: 36 C9
        djnz    RUNC_FILL_DOS_VEC                              ;#596A: 10 FB
        ld      hl,AUXIN_HOOK                                  ;#596C: 21 27 F3
        ld      (AUXIN_VECTOR+1),hl                            ;#596F: 22 72 F3
        ld      hl,AUXOUT_HOOK                                 ;#5972: 21 2C F3
        ld      (AUXOUT_VECTOR+1),hl                           ;#5975: 22 75 F3
        ld      hl,BDOS_HOOK                                   ;#5978: 21 31 F3
        ld      (BDOS+1),hl                                    ;#597B: 22 7E F3
        ; word read from the main slot via RDSLT
        ld      hl,BASIC_INITSCREEN_PTR                        ;#597E: 21 2F 7D
        ld      a,(BIOS_EXPTBL)                                ;#5981: 3A C1 FC
        call    BIOS_RDSLT                                     ;#5984: CD 0C 00
        push    af                                             ;#5987: F5
        inc     hl                                             ;#5988: 23
        ld      a,(BIOS_EXPTBL)                                ;#5989: 3A C1 FC
        call    BIOS_RDSLT                                     ;#598C: CD 0C 00
        pop     de                                             ;#598F: D1
        ld      h,a                                            ;#5990: 67
        ld      l,d                                            ;#5991: 6A
        push    hl                                             ;#5992: E5
        pop     ix                                             ;#5993: DD E1
        ld      iy,(BIOS_EXPTBL-1)                             ;#5995: FD 2A C0 FC
        call    BIOS_CALSLT                                    ;#5999: CD 1C 00
        call    CHECK_CLOCK                                    ;#599C: CD B8 40
        call    INSTALL_BASIC_HOOKS                            ;#599F: CD 69 5C
        ld      a,(BIOS_EXPTBL)                                ;#59A2: 3A C1 FC
        ld      (RAM_SLOT_0),a                                 ;#59A5: 32 41 F3
        ld      (RAM_SLOT_1),a                                 ;#59A8: 32 42 F3
        call    GET_PAGE2_SLOT                                 ;#59AB: CD 93 5F
        ld      (RAM_SLOT_2),a                                 ;#59AE: 32 43 F3
        call    GET_PAGE3_SLOT                                 ;#59B1: CD 90 5F
        ld      (RAM_SLOT_3),a                                 ;#59B4: 32 44 F3
        ld      c,0                                            ;#59B7: 0E 00
        call    SCAN_SLOTS_INIT                                ;#59B9: CD 4D 5E
        jr      c,RUNC_SCAN_RAM_1                              ;#59BC: 38 03
        ld      (RAM_SLOT_0),a                                 ;#59BE: 32 41 F3
RUNC_SCAN_RAM_1:
        ; Scan for the page-1 RAM slot (RAM_SLOT_1)
        ld      c,40h                                          ;#59C1: 0E 40
        call    SCAN_SLOTS_INIT                                ;#59C3: CD 4D 5E
        jr      c,RUNC_CHECK_HSTKE                             ;#59C6: 38 03
        ld      (RAM_SLOT_1),a                                 ;#59C8: 32 42 F3
RUNC_CHECK_HSTKE:
        ; Set the stack, then choose the boot path via the HSTKE hook
        ld      sp,INIT_STACK_TOP                              ;#59CB: 31 00 C2
        ld      a,(BIOS_HSTKE)                                 ;#59CE: 3A DA FE
        cp      Z80_RET                                        ;#59D1: FE C9
        jr      z,RUNC_FIND_BASIC_SLOT                         ;#59D3: 28 06
        ; a cartridge hooked H.STKE
        ld      ix,BASIC_START_SKIP_ROMPRG                     ;#59D5: DD 21 17 7D
        jr      RUNC_ENTER_BASIC                               ;#59D9: 18 12

RUNC_FIND_BASIC_SLOT:
        ; Scan SLTATR for a cartridge BASIC ROM
        ld      hl,BIOS_SLTATR                                 ;#59DB: 21 C9 FC
        ld      b,40h                                          ;#59DE: 06 40
RUNC_SLTATR_LOOP:
        ; Scan-loop over the SLTATR slot-attribute entries
        ld      a,(hl)                                         ;#59E0: 7E
        add     a,a                                            ;#59E1: 87
        jr      c,RUNC_CART_BASIC                              ;#59E2: 38 05
        inc     hl                                             ;#59E4: 23
        djnz    RUNC_SLTATR_LOOP                               ;#59E5: 10 F9
        jr      RUNC_BOOT_DISK                                 ;#59E7: 18 0A

RUNC_CART_BASIC:
        ; Found a cartridge: select its 7E14h entry
        ld      ix,BASIC_START_ROM_PROGRAM                     ;#59E9: DD 21 14 7E
RUNC_ENTER_BASIC:
        ; Init the disk-BASIC env and CALBAS into the interpreter
        call    INIT_DISK_BASIC_ENV                            ;#59ED: CD 11 5C
        jp      BIOS_CALBAS                                    ;#59F0: C3 59 01

RUNC_BOOT_DISK:
        ; No cartridge BASIC: build the default DPB and boot from disk
        ld      hl,START_BASIC                                 ;#59F3: 21 35 5B
        push    hl                                             ;#59F6: E5
        call    BUILD_DPB_DEFAULT                              ;#59F7: CD E2 5A
        ret     c                                              ;#59FA: D8
        call    ENTER_DOS_LOADER                               ;#59FB: CD D6 5A
        ld      hl,(BIOS_BOTTOM)                               ;#59FE: 2A 48 FC
        ld      de,8000h                                       ;#5A01: 11 00 80
        rst     BIOS_DCOMPR                                    ;#5A04: E7
        ret     nz                                             ;#5A05: C0
        ld      hl,RAM_SLOT_0                                  ;#5A06: 21 41 F3
        ld      a,(BIOS_EXPTBL)                                ;#5A09: 3A C1 FC
        cp      (hl)                                           ;#5A0C: BE
        ret     z                                              ;#5A0D: C8
        inc     hl                                             ;#5A0E: 23
        cp      (hl)                                           ;#5A0F: BE
        ret     z                                              ;#5A10: C8

DOS_REBOOT:
        ; REBOOT: warm-boot MSX-DOS, rebuild the drive work area and set DOSFLG (F346h)
        ; Original label: REBOOT
        xor     a                                              ;#5A11: AF
        call    LOOKUP_DRIVE_ENTRY                             ;#5A12: CD 95 60
        ld      hl,(HIMEM_SAVE)                                ;#5A15: 2A 49 F3
        ld      (WORK_ALLOC_PTR),hl                            ;#5A18: 22 4B F3
        call    BUILD_DPB_DEFAULT                              ;#5A1B: CD E2 5A
        jp      c,START_BASIC                                  ;#5A1E: DA 35 5B
        ld      a,0FFh                                         ;#5A21: 3E FF
        ld      (DOS_FLAG),a                                   ;#5A23: 32 46 F3
        ld      a,(RAM_SLOT_0)                                 ;#5A26: 3A 41 F3
        ld      h,0                                            ;#5A29: 26 00
        call    SET_PRIMARY_SLOT                               ;#5A2B: CD A0 64
        xor     a                                              ;#5A2E: AF
        ld      l,a                                            ;#5A2F: 6F
        ld      h,a                                            ;#5A30: 67
REBOOT_ZERO_PAGE:
        ; Zero the relocated RAM page (256 bytes)
        ld      (hl),a                                         ;#5A31: 77
        inc     l                                              ;#5A32: 2C
        jr      nz,REBOOT_ZERO_PAGE                            ;#5A33: 20 FC
        ld      bc,23h                                         ;#5A35: 01 23 00
        call    ALLOC_WORK                                     ;#5A38: CD A8 5E
        ld      (XFER_VECTOR+1),hl                             ;#5A3B: 22 6F F3
        ex      de,hl                                          ;#5A3E: EB
        ld      hl,DOS_XFER_STUB                               ;#5A3F: 21 82 63
        ldir                                                   ;#5A42: ED B0
        ld      bc,19h                                         ;#5A44: 01 19 00
        call    ALLOC_WORK                                     ;#5A47: CD A8 5E
        ld      e,l                                            ;#5A4A: 5D
        ld      d,h                                            ;#5A4B: 54
        ld      (DOS_ON_VECTOR+1),hl                           ;#5A4C: 22 69 F3
        inc     hl                                             ;#5A4F: 23
        inc     hl                                             ;#5A50: 23
        ld      (DOS_OFF_VECTOR+1),hl                          ;#5A51: 22 6C F3
        ld      hl,DOS_SLOT_STUB                               ;#5A54: 21 A5 63
        ldir                                                   ;#5A57: ED B0
        ld      bc,164h                                        ;#5A59: 01 64 01
        call    ALLOC_WORK                                     ;#5A5C: CD A8 5E
        push    hl                                             ;#5A5F: E5
        ex      de,hl                                          ;#5A60: EB
        ld      hl,READ_SLOT                                   ;#5A61: 21 F8 63
        push    hl                                             ;#5A64: E5
        ldir                                                   ;#5A65: ED B0
        pop     bc                                             ;#5A67: C1
        pop     de                                             ;#5A68: D1
        push    de                                             ;#5A69: D5
        ld      hl,117h                                        ;#5A6A: 21 17 01
        add     hl,de                                          ;#5A6D: 19
        ld      (hl),PAGE0_SLOT_STUB                           ;#5A6E: 36 3B
        inc     hl                                             ;#5A70: 23
        ld      (hl),0                                         ;#5A71: 36 00
        ld      hl,RELOC_TABLE_READ_SLOT                       ;#5A73: 21 BE 63
        call    COMPUTE_BACK_PTR                               ;#5A76: CD 0D 63
        ld      hl,REBOOT_PAGE0_VECTORS                        ;#5A79: 21 0A 5B
        xor     a                                              ;#5A7C: AF
        ld      b,a                                            ;#5A7D: 47
        ld      d,a                                            ;#5A7E: 57
REBOOT_VECTOR_LOOP:
        ; Write `jp <RAM routine>` at page-0 00xxh; running target += delta
        ld      e,(hl)                                         ;#5A7F: 5E
        cp      e                                              ;#5A80: BB
        jr      z,REBOOT_COPY_PAGEIN                           ;#5A81: 28 10
        inc     hl                                             ;#5A83: 23
        ld      c,(hl)                                         ;#5A84: 4E
        inc     hl                                             ;#5A85: 23
        ex      (sp),hl                                        ;#5A86: E3
        add     hl,bc                                          ;#5A87: 09
        ex      de,hl                                          ;#5A88: EB
        ld      (hl),Z80_JP                                    ;#5A89: 36 C3
        inc     hl                                             ;#5A8B: 23
        ld      (hl),e                                         ;#5A8C: 73
        inc     hl                                             ;#5A8D: 23
        ld      (hl),d                                         ;#5A8E: 72
        ex      de,hl                                          ;#5A8F: EB
        ex      (sp),hl                                        ;#5A90: E3
        jr      REBOOT_VECTOR_LOOP                             ;#5A91: 18 EC

REBOOT_COPY_PAGEIN:
        ; Copy PAGE_IN_SLOT to page-0 (003Bh); hook RST 38h to the forwarder
        pop     hl                                             ;#5A93: E1
        ld      hl,PAGE_IN_SLOT                                ;#5A94: 21 5C 65
        ld      de,PAGE0_SLOT_STUB                             ;#5A97: 11 3B 00
        ld      bc,1Ah                                         ;#5A9A: 01 1A 00
        ldir                                                   ;#5A9D: ED B0
        ld      bc,45h                                         ;#5A9F: 01 45 00
        call    ALLOC_WORK                                     ;#5AA2: CD A8 5E
        push    hl                                             ;#5AA5: E5
        ex      de,hl                                          ;#5AA6: EB
        ld      hl,RST38_FORWARD_STUB                          ;#5AA7: 21 3D 63
        push    hl                                             ;#5AAA: E5
        ldir                                                   ;#5AAB: ED B0
        pop     bc                                             ;#5AAD: C1
        pop     de                                             ;#5AAE: D1
        push    de                                             ;#5AAF: D5
        ld      hl,RELOC_TABLE_DOS_STUB                        ;#5AB0: 21 35 63
        call    COMPUTE_BACK_PTR                               ;#5AB3: CD 0D 63
        pop     hl                                             ;#5AB6: E1
        ld      a,Z80_JP                                       ;#5AB7: 3E C3
        ld      (PAGE0_IRQ_VECTOR),a                           ;#5AB9: 32 38 00
        ld      (PAGE0_IRQ_VECTOR+1),hl                        ;#5ABC: 22 39 00
        ld      de,22h                                         ;#5ABF: 11 22 00
        add     hl,de                                          ;#5AC2: 19
        ld      de,(WORK_ALLOC_PTR)                            ;#5AC3: ED 5B 4B F3
        ld      (hl),e                                         ;#5AC7: 73
        inc     hl                                             ;#5AC8: 23
        ld      (hl),d                                         ;#5AC9: 72
        ld      bc,0A0h                                        ;#5ACA: 01 A0 00
        call    ALLOC_WORK                                     ;#5ACD: CD A8 5E
        ld      a,Z80_JP                                       ;#5AD0: 3E C3
        call    STORE_DOS_VECTORS                              ;#5AD2: CD 5D 5C
        scf                                                    ;#5AD5: 37
ENTER_DOS_LOADER:
        ; HL=DISKVE, DE=$DOSON, A=NOTFIR; enter the boot-sector code (DISK_BOOT)
        ld      hl,DISK_ERR_VECTOR_PTR                         ;#5AD6: 21 23 F3
        ld      de,DOS_ON_VECTOR                               ;#5AD9: 11 68 F3
        ld      a,(NOT_FIRST_INIT)                             ;#5ADC: 3A 40 F3
        jp      DISK_BOOT                                      ;#5ADF: C3 1E C0

BUILD_DPB_DEFAULT:
        ; Build the default DPB: media from DPB_TABLE+12h, fall into DEFDPB (5AE8h)
        ; Media byte of the default DPB template (the .mac's DEFDPB+1 read).
        ld      a,(DPB_TABLE+12h)                              ;#5AE2: 3A 17 74
        ld      c,a                                            ;#5AE5: 4F
        ld      b,1                                            ;#5AE6: 06 01
        ; Original label: -DEFDPB
        ld      hl,(DIR_BUFFER_PTR)                            ;#5AE8: 2A 51 F3
        push    hl                                             ;#5AEB: E5
        xor     a                                              ;#5AEC: AF
        ld      e,a                                            ;#5AED: 5F
        ld      d,a                                            ;#5AEE: 57
        call    BIOS_PHYDIO                                    ;#5AEF: CD 44 01
        ld      a,0FFh                                         ;#5AF2: 3E FF
        ld      (CACHED_DIR_DRIVE),a                           ;#5AF4: 32 46 F2
        pop     hl                                             ;#5AF7: E1
        ret     c                                              ;#5AF8: D8
        ld      a,(hl)                                         ;#5AF9: 7E
        ld      de,0C000h                                      ;#5AFA: 11 00 C0
        ld      bc,100h                                        ;#5AFD: 01 00 01
        ldir                                                   ;#5B00: ED B0
        cp      0EBh                                           ;#5B02: FE EB
        ret     z                                              ;#5B04: C8
        cp      0E9h                                           ;#5B05: FE E9
        ret     z                                              ;#5B07: C8
        scf                                                    ;#5B08: 37
        ret                                                    ;#5B09: C9

REBOOT_PAGE0_VECTORS:
        ; {page-0 vector low byte, delta to next routine}; 00h-terminated (I5B0A)
        ; Consumed by REBOOT_VECTOR_LOOP with a running pointer to the RAM copy of
        ; the slot-call routines: each record names a page-0 vector (low byte, high
        ; always 00h) and the delta from the previous routine's start, so the loop
        ; installs jp RDSLT/WRSLT/CALLF/CALSLT/ENASLT at 000Ch/14h/30h/1Ch/24h.
        ; Matches the .mac's I5B0A `DEFB LOW RDSLT,C63F8-C63F8, ...` exactly.
        db      low(BIOS_RDSLT),0    ; RDSLT copy sits at the block base ;#5B0A: 0C 00
        db      low(BIOS_WRSLT),21h  ; WRSLT follows 21h bytes later ;#5B0C: 14 21
        db      low(BIOS_CALLF),2Eh  ; CALLF                   ;#5B0E: 30 2E
        db      low(BIOS_CALSLT),12h ; CALSLT                  ;#5B10: 1C 12
        db      low(BIOS_ENASLT),47h ; ENASLT                  ;#5B12: 24 47
        db      0                   ; end of vector records    ;#5B14: 00

AUTOEXEC_FCB:
        ; FCB template for AUTOEXEC.BAS (drive byte + 8.3 name), copied to F579h
        db      0, "AUTOEXECBAS", 0                            ;#5B15: 00 41 55 54 4F 45 58 45 43 42 41 53 00

CMD_RUN_AUTOEXEC:
        ; "RUN\"AUTOEXEC.BAS" command string copied to WORK_FCB by the BASIC entry
        db      "RUN", 22h, "AUTOEXEC.BAS", 0                  ;#5B22: 52 55 4E 22 41 55 54 4F 45 58 45 43 2E 42 41 53 00

DISKVE_VECTOR:
        ; dw DISK_ERROR_HANDLER; DISK_ERR_VECTOR_PTR (F323h) is pointed here
        dw      DISK_ERROR_HANDLER                             ;#5B33: 8D 5B

START_BASIC:
        ; Boot into MSX-BASIC: INIT_DOS_VECTORS then set up and enter the interpreter
        call    INIT_DOS_VECTORS                               ;#5B35: CD 5B 5C
        ; Original label: BASIC at 5B3Ah (overlapping entry)
        ld      hl,CMD_RUN_AUTOEXEC                            ;#5B38: 21 22 5B
        ld      de,WORK_FCB                                    ;#5B3B: 11 68 F5
        ld      bc,11h                                         ;#5B3E: 01 11 00
        ldir                                                   ;#5B41: ED B0
        ld      hl,NOT_FIRST_INIT                              ;#5B43: 21 40 F3
        ld      a,(hl)                                         ;#5B46: 7E
        and     a                                              ;#5B47: A7
        ld      (hl),h                                         ;#5B48: 74
        jr      nz,BASIC_WARM_BOOT                             ;#5B49: 20 1E
        ld      (DOS_FLAG),a                                   ;#5B4B: 32 46 F3
        ld      hl,DISKVE_VECTOR                               ;#5B4E: 21 33 5B
        ld      (DISK_ERR_VECTOR_PTR),hl                       ;#5B51: 22 23 F3
        ld      hl,AUTOEXEC_FCB                                ;#5B54: 21 15 5B
        ld      de,SECOND_FCB                                  ;#5B57: 11 79 F5
        ld      bc,25h                                         ;#5B5A: 01 25 00
        push    de                                             ;#5B5D: D5
        ldir                                                   ;#5B5E: ED B0
        pop     de                                             ;#5B60: D1
        call    BDOS_OPEN                                      ;#5B61: CD 62 44
        inc     a                                              ;#5B64: 3C
        jr      z,DISK_ERROR_HANDLER                           ;#5B65: 28 26
        jr      RESET_STACK_AND_SLOT                           ;#5B67: 18 32

BASIC_WARM_BOOT:
        ; Warm boot: check page 0 for a pending command-line (JP at 0)
        ld      a,(0)                                          ;#5B69: 3A 00 00
        cp      Z80_JP                                         ;#5B6C: FE C3
        jr      nz,BASIC_NO_CMDLINE                            ;#5B6E: 20 27
        ld      hl,80h                                         ;#5B70: 21 80 00
        ld      b,(hl)                                         ;#5B73: 46
        inc     b                                              ;#5B74: 04
        dec     b                                              ;#5B75: 05
        jr      z,BASIC_NO_CMDLINE                             ;#5B76: 28 1F
BASIC_SKIP_SPACES:
        ; Skip leading spaces in the command-line buffer (80h)
        inc     hl                                             ;#5B78: 23
        ld      a,(hl)                                         ;#5B79: 7E
        cp      CHAR_SPACE                                     ;#5B7A: FE 20
        jr      nz,BASIC_COPY_CMDLINE                          ;#5B7C: 20 04
        djnz    BASIC_SKIP_SPACES                              ;#5B7E: 10 F8
        jr      BASIC_NO_CMDLINE                               ;#5B80: 18 15

BASIC_COPY_CMDLINE:
        ; Copy the command-line tail to the BASIC buffer (F56Ch)
        xor     a                                              ;#5B82: AF
        ld      c,b                                            ;#5B83: 48
        ld      b,a                                            ;#5B84: 47
        ; filename slot after the staged RUN" prefix
        ld      de,WORK_FCB+4                                  ;#5B85: 11 6C F5
        ldir                                                   ;#5B88: ED B0
        ld      (de),a                                         ;#5B8A: 12
        jr      RESET_STACK_AND_SLOT                           ;#5B8B: 18 0E

DISK_ERROR_HANDLER:
        ; Disk-boot error recovery: reset SP to C200h and retry/restart
        ld      sp,INIT_STACK_TOP                              ;#5B8D: 31 00 C2
        ld      a,(CLOCK_PRESENT)                              ;#5B90: 3A 38 F3
        and     a                                              ;#5B93: A7
        call    z,ENTER_DATE                                   ;#5B94: CC 3A 5D
BASIC_NO_CMDLINE:
        ; No command-line: clear the buffer length and continue
        xor     a                                              ;#5B97: AF
        ; zero the quote: plain RUN of the loaded program
        ld      (WORK_FCB+3),a                                 ;#5B98: 32 6B F5
RESET_STACK_AND_SLOT:
        ; Reset SP=C200h and page RAM_SLOT_2 into page 2 via BIOS_ENASLT
        ld      sp,INIT_STACK_TOP                              ;#5B9B: 31 00 C2
        ld      a,(RAM_SLOT_2)                                 ;#5B9E: 3A 43 F3
        ld      h,80h                                          ;#5BA1: 26 80
        call    BIOS_ENASLT                                    ;#5BA3: CD 24 00
        ld      a,(BIOS_EXPTBL)                                ;#5BA6: 3A C1 FC
        ld      h,0                                            ;#5BA9: 26 00
        call    BIOS_ENASLT                                    ;#5BAB: CD 24 00
        ld      hl,(BIOS_BOTTOM)                               ;#5BAE: 2A 48 FC
        xor     a                                              ;#5BB1: AF
        ld      (hl),a                                         ;#5BB2: 77
        inc     hl                                             ;#5BB3: 23
        ld      (BIOS_TXTTAB),hl                               ;#5BB4: 22 76 F6
        ld      (hl),a                                         ;#5BB7: 77
        inc     hl                                             ;#5BB8: 23
        ld      (hl),a                                         ;#5BB9: 77
        inc     hl                                             ;#5BBA: 23
        ld      (BIOS_VARTAB),hl                               ;#5BBB: 22 C2 F6
        ld      hl,SUBSLOT_SELECT                              ;#5BBE: 21 FF FF
        ld      (BIOS_CURLIN),hl                               ;#5BC1: 22 1C F4
        call    INIT_DISK_BASIC_ENV                            ;#5BC4: CD 11 5C
        ld      sp,(BIOS_STKTOP)                               ;#5BC7: ED 7B 74 F6
        ld      a,0FFh                                         ;#5BCB: 3E FF
        ld      (BIOS_CNSDFG),a                                ;#5BCD: 32 DE F3
        ld      a,CHAR_FF                                      ;#5BD0: 3E 0C
        rst     BIOS_OUTDO                                     ;#5BD2: DF
        ld      ix,BASIC_INIT_SCREEN                           ;#5BD3: DD 21 31 7D
        call    BIOS_CALBAS                                    ;#5BD7: CD 59 01
        call    PRINT_INLINE_STRING                            ;#5BDA: CD 81 5F
        db      0Dh, 0Ah, "Basic de Disco V1.0   ", 0Dh, 0Ah, 0  ;#5BDD: 0D 0A 42 61 73 69 63 20 64 65 20 44 69 73 63 6F 20 56 31 2E 30 20 20 20 0D 0A 00
        ld      hl,BASIC_EXEC_STATEMENT                        ;#5BF8: 21 73 41
        push    hl                                             ;#5BFB: E5
        ; BASIC text ptr (pre-incremented) to the staged command
        ld      hl,WORK_FCB-1                                  ;#5BFC: 21 67 F5
        push    hl                                             ;#5BFF: E5
        ld      hl,BASIC_RET_STUB                              ;#5C00: 21 9E F5
        push    hl                                             ;#5C03: E5
        ld      (hl),Z80_POP_HL                                ;#5C04: 36 E1
        inc     hl                                             ;#5C06: 23
        ld      (hl),Z80_RET                                   ;#5C07: 36 C9
        ld      a,(BIOS_EXPTBL)                                ;#5C09: 3A C1 FC
        ld      h,40h                                          ;#5C0C: 26 40
        jp      BIOS_ENASLT                                    ;#5C0E: C3 24 00

INIT_DISK_BASIC_ENV:
        ; Set up disk-BASIC env: install DISKVE/BREAKV, alloc work area, install hooks
        ld      hl,DISK_ERROR_VECTOR                           ;#5C11: 21 AE 72
        ld      (DISK_ERR_VECTOR_PTR),hl                       ;#5C14: 22 23 F3
        ld      hl,BREAK_INIT_REHOOK                           ;#5C17: 21 67 5C
        ld      (BREAK_VECTOR),hl                              ;#5C1A: 22 25 F3
        ld      hl,(HIMEM_SAVE)                                ;#5C1D: 2A 49 F3
        ld      (BIOS_HIMEM),hl                                ;#5C20: 22 4A FC
        ld      a,(MAX_FILES)                                  ;#5C23: 3A 45 F3
        ld      c,a                                            ;#5C26: 4F
        ld      b,0                                            ;#5C27: 06 00
        ld      de,25h                                         ;#5C29: 11 25 00
        call    MUL16                                          ;#5C2C: CD 16 49
        call    ALLOC_HIMEM                                    ;#5C2F: CD B3 5E
        ld      (FCB_BASE_PTR),hl                              ;#5C32: 22 53 F3
        ld      bc,19h                                         ;#5C35: 01 19 00
        call    ALLOC_HIMEM                                    ;#5C38: CD B3 5E
        ld      (BLOAD_VECTOR+1),hl                            ;#5C3B: 22 78 F3
        ex      de,hl                                          ;#5C3E: EB
        ld      hl,RBLOAD_STUB_SRC                             ;#5C3F: 21 F4 62
        ldir                                                   ;#5C42: ED B0
        ; BSAVE entry sits 0Bh before the copied stub's end
        ld      hl,-0Bh                                        ;#5C44: 21 F5 FF
        add     hl,de                                          ;#5C47: 19
        ld      (BSAVE_VECTOR+1),hl                            ;#5C48: 22 7B F3
        ld      a,(BASIC_CALL_MODE)                            ;#5C4B: 3A 48 F3
        ld      de,-7                                          ;#5C4E: 11 F9 FF
        add     hl,de                                          ;#5C51: 19
        ld      (hl),a                                         ;#5C52: 77
        ld      de,0Eh                                         ;#5C53: 11 0E 00
        add     hl,de                                          ;#5C56: 19
        ld      (hl),a                                         ;#5C57: 77
        call    SETUP_DISK_BUFFER                              ;#5C58: CD 5A 5F
INIT_DOS_VECTORS:
        ; Set the DOS trampolines $DOSON/$DOSOF/XFER (F368h/F36Bh/F36Eh) to RET
        ld      a,Z80_RET                                      ;#5C5B: 3E C9
STORE_DOS_VECTORS:
        ; Store A into the DOS trampolines F368h/F36Bh/F36Eh
        ld      (DOS_ON_VECTOR),a                              ;#5C5D: 32 68 F3
        ld      (DOS_OFF_VECTOR),a                             ;#5C60: 32 6B F3
        ld      (XFER_VECTOR),a                                ;#5C63: 32 6E F3
        ret                                                    ;#5C66: C9

BREAK_INIT_REHOOK:
        ; Ctrl-C handler during init: (and a/nop) re-run INSTALL_BASIC_HOOKS
        and     a                                              ;#5C67: A7
        ld      b,b                                            ;#5C68: 40
INSTALL_BASIC_HOOKS:
        ; Copy HPOSD_STUB to BIOS_HPOSD, then install the 5C91h hook table
        ld      hl,HPOSD_STUB                                  ;#5C69: 21 EF 62
        ld      de,BIOS_HPOSD                                  ;#5C6C: 11 BC FE
        ld      bc,5                                           ;#5C6F: 01 05 00
        ldir                                                   ;#5C72: ED B0
        ld      hl,BASIC_HOOK_TABLE                            ;#5C74: 21 91 5C
INSTALL_HOOK_LOOP:
        ; Install each {hook,handler} pair as a CALLF stub
        ld      e,(hl)                                         ;#5C77: 5E
        inc     hl                                             ;#5C78: 23
        ld      d,(hl)                                         ;#5C79: 56
        inc     hl                                             ;#5C7A: 23
        ld      a,e                                            ;#5C7B: 7B
        or      d                                              ;#5C7C: B2
        ret     z                                              ;#5C7D: C8
        ex      de,hl                                          ;#5C7E: EB
        ld      (hl),Z80_RST_30                                ;#5C7F: 36 F7
        inc     hl                                             ;#5C81: 23
        ld      a,(BASIC_CALL_MODE)                            ;#5C82: 3A 48 F3
        ld      (hl),a                                         ;#5C85: 77
        inc     hl                                             ;#5C86: 23
        ex      de,hl                                          ;#5C87: EB
        ldi                                                    ;#5C88: ED A0
        ldi                                                    ;#5C8A: ED A0
        ld      a,Z80_RET                                      ;#5C8C: 3E C9
        ld      (de),a                                         ;#5C8E: 12
        jr      INSTALL_HOOK_LOOP                              ;#5C8F: 18 E6

BASIC_HOOK_TABLE:
        ; {hook, handler} install pairs (00-terminated) applied by INSTALL_BASIC_HOOKS
        ; Disk-BASIC expansion-hook install table (installer at 5C74h): 35 {dw hook,
        ; dw handler} pairs, 0000-terminated. Each is poked as a CALLF stub (rst 30h /
        ; slot / dw handler / ret) at hook_addr in the BASIC expansion area (FDEFh-FFACh).
        ; The final entry points the BDOS vector F331h. One-line hook notes follow.
        ; H.DSKO -- DSKO$ statement (write a sector)
        dw      BIOS_HDSKO                                     ;#5C91: EF FD
        dw      BASIC_DSKO                                     ;#5C93: 96 6B
        ; H.DSKI -- DSKI$ function (read a sector)
        dw      BIOS_HDSKI                                     ;#5C95: 17 FE
        dw      BASIC_DSKI                                     ;#5C97: 75 6B
        ; H.NAME -- NAME statement (rename a file)
        dw      BIOS_HNAME                                     ;#5C99: F9 FD
        dw      BASIC_OPEN_FILE                                ;#5C9B: F5 71
        ; H.KILL -- KILL statement (delete a file)
        dw      BIOS_HKILL                                     ;#5C9D: FE FD
        dw      BASIC_KILL                                     ;#5C9F: 00 6F
        ; H.COPY -- COPY statement (copy a file)
        dw      BIOS_HCOPY                                     ;#5CA1: 08 FE
        dw      BASIC_COPY                                     ;#5CA3: 7B 70
        ; H.DSKF -- DSKF function (free clusters on a drive)
        dw      BIOS_HDSKF                                     ;#5CA5: 12 FE
        dw      BASIC_DSKF                                     ;#5CA7: 61 70
        ; H.LSET -- LSET statement (left-justify a string into a FIELD)
        dw      BIOS_HLSET                                     ;#5CA9: 21 FE
        dw      BASIC_LSET                                     ;#5CAB: D7 6C
        ; H.RSET -- RSET statement (right-justify a string into a FIELD)
        dw      BIOS_HRSET                                     ;#5CAD: 26 FE
        dw      BASIC_RSET                                     ;#5CAF: D6 6C
        ; H.FIEL -- FIELD statement (map variables onto a record buffer)
        dw      BIOS_HFIEL                                     ;#5CB1: 2B FE
        dw      BASIC_FIELD                                    ;#5CB3: 49 6C
        ; H.MKI$ -- MKI$ function (pack an integer into a string)
        dw      BIOS_HMKI                                      ;#5CB5: 30 FE
        dw      BASIC_MKI                                      ;#5CB7: AF 6D
        ; H.MKS$ -- MKS$ function (pack a single-precision value)
        dw      BIOS_HMKS                                      ;#5CB9: 35 FE
        dw      BASIC_MKS                                      ;#5CBB: B2 6D
        ; H.MKD$ -- MKD$ function (pack a double-precision value)
        dw      BIOS_HMKD                                      ;#5CBD: 3A FE
        dw      BASIC_MKD                                      ;#5CBF: B5 6D
        ; H.CVI -- CVI function (unpack an integer)
        dw      BIOS_HCVI                                      ;#5CC1: 3F FE
        dw      BASIC_CVI                                      ;#5CC3: D7 6D
        ; H.CVS -- CVS function (unpack a single-precision value)
        dw      BIOS_HCVS                                      ;#5CC5: 44 FE
        dw      BASIC_CVS                                      ;#5CC7: DA 6D
        ; H.CVD -- CVD function (unpack a double-precision value)
        dw      BIOS_HCVD                                      ;#5CC9: 49 FE
        dw      BASIC_CVD                                      ;#5CCB: DD 6D
        ; H.GETP -- GET/PUT pointer setup (interpreter callback)
        dw      BIOS_HGETP                                     ;#5CCD: 4E FE
        dw      BASIC_GETPTR                                   ;#5CCF: A4 66
        ; H.NOFO -- OPEN statement (NOFOR path)
        dw      BIOS_HNOFO                                     ;#5CD1: 58 FE
        dw      BASIC_NOFOR                                    ;#5CD3: B3 66
        ; H.NULO -- OPEN: allocate the I/O buffer (NULOPN)
        dw      BIOS_HNULO                                     ;#5CD5: 5D FE
        dw      BASIC_NULOPN                                   ;#5CD7: FC 66
        ; H.NTFL -- close / flush I/O buffer 0 (NTFL0)
        dw      BIOS_HNTFL                                     ;#5CD9: 62 FE
        dw      BASIC_NTFL0                                    ;#5CDB: D0 68
        ; H.BINS -- BSAVE statement
        dw      BIOS_HBINS                                     ;#5CDD: 71 FE
        dw      BASIC_BSAVE_CORE                               ;#5CDF: 0E 69
        ; H.BINL -- BLOAD statement
        dw      BIOS_HBINL                                     ;#5CE1: 76 FE
        dw      BASIC_BLOAD_CORE                               ;#5CE3: 39 69
        ; H.FILE -- FILES statement (list the directory)
        dw      BIOS_HFILE                                     ;#5CE5: 7B FE
        dw      BASIC_FILES                                    ;#5CE7: 88 6E
        ; H.DGET -- GET statement (read a random record)
        dw      BIOS_HDGET                                     ;#5CE9: 80 FE
        dw      BASIC_GET                                      ;#5CEB: DA 6B
        ; H.FILO -- sequential file output char (FILOU1)
        dw      BIOS_HFILO                                     ;#5CED: 85 FE
        dw      WRITE_FILE_CHAR                                ;#5CEF: 8E 68
        ; H.INDS -- sequential file input char (INDSKC)
        dw      BIOS_HINDS                                     ;#5CF1: 8A FE
        dw      DEVICE_READ_CHAR                               ;#5CF3: 19 68
        ; H.LOC -- LOC function (current record number)
        dw      BIOS_HLOC                                      ;#5CF5: 99 FE
        dw      BASIC_LOC                                      ;#5CF7: 0D 70
        ; H.LOF -- LOF function (file length in records)
        dw      BIOS_HLOF                                      ;#5CF9: 9E FE
        dw      BASIC_LOF                                      ;#5CFB: 09 70
        ; H.EOF -- EOF function (end-of-file test)
        dw      BIOS_HEOF                                      ;#5CFD: A3 FE
        dw      BASIC_EOF_FN                                   ;#5CFF: 45 72
        ; H.BAKU -- LINE INPUT# (BAKUPT backup pointer)
        dw      BIOS_HBAKU                                     ;#5D01: AD FE
        dw      BASIC_BAKUPT                                   ;#5D03: 75 68
        ; H.PARD -- parse a device name in a filespec (PARDEV)
        dw      BIOS_HPARD                                     ;#5D05: B2 FE
        dw      READ_BASIC_FRAME_DE                            ;#5D07: 23 73
        ; H.NODE -- no-device fallback (NODEV)
        dw      BIOS_HNODE                                     ;#5D09: B7 FE
        dw      DEVICE_NAME_STUB                               ;#5D0B: 7C 73
        ; H.ERRP -- print a disk error message (ERRPRT)
        dw      BIOS_HERRP                                     ;#5D0D: FD FE
        dw      FIND_ERROR_MSG                                 ;#5D0F: D3 71
        ; H.PHYD -- physical disk sector I/O (PHYDIO)
        dw      BIOS_HPHYD                                     ;#5D11: A7 FF
        dw      DISK_DEVICE_READ                               ;#5D13: 50 60
        ; H.FORM -- FORMAT (CALL FORMAT)
        dw      BIOS_HFORM                                     ;#5D15: AC FF
        dw      FORMAT_ENTRY_NC                                ;#5D17: AB 60
        dw      BDOS_HOOK                                      ;#5D19: 31 F3
        dw      BDOS_CALL_FUNCTION                             ;#5D1B: D3 56
        dw      0                                              ;#5D1D: 00 00

DATE_FMT_0:
        ; Japanese date template 年-月-日 (Y-M-D), F30Eh=0; 01h-prefixed kanji
        ; Japanese year-month-day date template. The bytes use the MSX 01h GRAPH
        ; prefix to embed calendar kanji from the Japanese character ROM's 0x40-0x4F
        ; GRAPH set (01h 48h=年 year, 01h 41h=月 month, 01h 47h=日 day): so
        ; "01 48 2D 01 41 2D 01 47 29 3A" renders as 年-月-日): . F30Eh selects the
        ; locale template: 0 = Japanese 年月日 (Y-M-D), 1 = "M-D-A" (US, M-D-Y),
        ; >=2 = "D-M-A" (Brazilian/European, D-M-Y). The disk BASIC was adapted from
        ; a Japanese MSX disk ROM, hence the retained kanji template. See
        ; documents/msx/msx_character_set.md.
        db      1, "H-", 1, "A-", 1, "G):", 0                  ;#5D1F: 01 48 2D 01 41 2D 01 47 29 3A 00

DATE_FMT_MDY:
        ; Date template "M-D-A):" (month-day-year), F30Eh=1
        db      "M-D-A):", 0                                   ;#5D2A: 4D 2D 44 2D 41 29 3A 00

DATE_FMT_DMY:
        ; Date template "D-M-A):" (day-month-year), F30Eh>=2
        db      "D-M-A):", 0                                   ;#5D32: 44 2D 4D 2D 41 29 3A 00

ENTER_DATE:
        ; Prompt "Entre a data", print the locale template, read date
        ld      (SAVED_CMD_SP),sp                              ;#5D3A: ED 73 C0 F5
        ld      a,14h                                          ;#5D3E: 3E 14
        ld      (DATE_INPUT_BUF),a                             ;#5D40: 32 C2 F5
PRINT_ENTER_DATE:
        ; Print the MSG_ENTER_DATE prompt via PRINT_INLINE_STRING
        call    PRINT_INLINE_STRING                            ;#5D43: CD 81 5F
        db      0Dh, 0Ah, "Entre a data (", 0                  ;#5D46: 0D 0A 45 6E 74 72 65 20 61 20 64 61 74 61 20 28 00
        nop                                                    ;#5D57: 00
        nop                                                    ;#5D58: 00
        nop                                                    ;#5D59: 00
        ld      a,(DATE_FORMAT_CODE)                           ;#5D5A: 3A 0E F3
        cp      1                                              ;#5D5D: FE 01
        ld      hl,DATE_FMT_0                                  ;#5D5F: 21 1F 5D
        jr      c,DATE_PROMPT_INPUT                            ;#5D62: 38 08
        ld      hl,DATE_FMT_MDY                                ;#5D64: 21 2A 5D
        jr      z,DATE_PROMPT_INPUT                            ;#5D67: 28 03
        ld      hl,DATE_FMT_DMY                                ;#5D69: 21 32 5D

DATE_PROMPT_INPUT:
        ; Print the chosen date template, arm Ctrl-C abort (BREAK_VECTOR), read input
        call    PRINT_STRING_HL                                ;#5D6C: CD 87 5F
        ld      hl,BREAK_ABORT                                 ;#5D6F: 21 46 5E
        ld      (BREAK_VECTOR),hl                              ;#5D72: 22 25 F3
        ld      de,DATE_INPUT_BUF                              ;#5D75: 11 C2 F5
        call    BDOS_BUFIN                                     ;#5D78: CD E0 50
        ; first typed char
        ld      hl,DATE_INPUT_BUF+2                            ;#5D7B: 21 C4 F5
        ld      a,(hl)                                         ;#5D7E: 7E
        cp      CHAR_CR                                        ;#5D7F: FE 0D
        ret     z                                              ;#5D81: C8
        ld      a,(DATE_FORMAT_CODE)                           ;#5D82: 3A 0E F3
        and     a                                              ;#5D85: A7
        jr      nz,DATE_PARSE_DMY                              ;#5D86: 20 12
        call    PARSE_DATE_NUMBER                              ;#5D88: CD 08 5E
        call    PARSE_DATE_FIELD                               ;#5D8B: CD E4 5D
        ld      d,c                                            ;#5D8E: 51
        ld      a,(hl)                                         ;#5D8F: 7E
        inc     hl                                             ;#5D90: 23
        cp      b                                              ;#5D91: B8
        jr      nz,DATE_INPUT_ERROR                            ;#5D92: 20 32
        call    PARSE_2DIGITS                                  ;#5D94: CD F3 5D
        ld      e,c                                            ;#5D97: 59
        jr      DATE_FORMAT_DISPATCH                           ;#5D98: 18 1A

DATE_PARSE_DMY:
        ; Parse the entered date in D-M-Y order (non-Japanese locale)
        call    PARSE_2DIGITS                                  ;#5D9A: CD F3 5D
        ld      d,c                                            ;#5D9D: 51
        call    PARSE_DATE_FIELD                               ;#5D9E: CD E4 5D
        ld      e,c                                            ;#5DA1: 59
        ld      a,(hl)                                         ;#5DA2: 7E
        inc     hl                                             ;#5DA3: 23
        cp      b                                              ;#5DA4: B8
        jr      nz,DATE_DEFAULT_YEAR                           ;#5DA5: 20 05
        call    PARSE_DATE_NUMBER                              ;#5DA7: CD 08 5E
        jr      DATE_FORMAT_DISPATCH                           ;#5DAA: 18 08

DATE_DEFAULT_YEAR:
        ; Only day/month typed: use the current year (BDOS_GET_DATE)
        push    de                                             ;#5DAC: D5
        call    BDOS_GET_DATE                                  ;#5DAD: CD 3C 55
        push    hl                                             ;#5DB0: E5
        pop     ix                                             ;#5DB1: DD E1
        pop     de                                             ;#5DB3: D1
DATE_FORMAT_DISPATCH:
        ; Branch on DATE_FORMAT_CODE to emit the date fields in locale order
        ld      a,(DATE_FORMAT_CODE)                           ;#5DB4: 3A 0E F3
        cp      2                                              ;#5DB7: FE 02
        jr      c,DATE_COMMIT                                  ;#5DB9: 38 03
        ld      a,e                                            ;#5DBB: 7B
        ld      e,d                                            ;#5DBC: 5A
        ld      d,a                                            ;#5DBD: 57
DATE_COMMIT:
        ; Set the parsed date (BDOS_SET_DATE)
        push    ix                                             ;#5DBE: DD E5
        pop     hl                                             ;#5DC0: E1
        call    BDOS_SET_DATE                                  ;#5DC1: CD 52 55
        or      a                                              ;#5DC4: B7
        ret     z                                              ;#5DC5: C8
DATE_INPUT_ERROR:
        ; Bad entered date: restore SP (SAVED_CMD_SP) and print "Data invalida"
        ld      sp,(SAVED_CMD_SP)                              ;#5DC6: ED 7B C0 F5
        call    PRINT_INLINE_STRING                            ;#5DCA: CD 81 5F
        db      0Dh, 0Ah, "Data invalida", 0                   ;#5DCD: 0D 0A 44 61 74 61 20 69 6E 76 61 6C 69 64 61 00
        nop                                                    ;#5DDD: 00
        nop                                                    ;#5DDE: 00
        nop                                                    ;#5DDF: 00
        nop                                                    ;#5DE0: 00
        jp      PRINT_ENTER_DATE                               ;#5DE1: C3 43 5D

PARSE_DATE_FIELD:
        ; Read a date field: accept '/' or '.' separator then PARSE_2DIGITS
        ld      a,(hl)                                         ;#5DE4: 7E
        inc     hl                                             ;#5DE5: 23
        ld      b,a                                            ;#5DE6: 47
        cp      2Fh                                            ;#5DE7: FE 2F
        jr      z,PARSE_2DIGITS                                ;#5DE9: 28 08
        cp      2Eh                                            ;#5DEB: FE 2E
        jr      z,PARSE_2DIGITS                                ;#5DED: 28 04
        cp      2Dh                                            ;#5DEF: FE 2D
        jr      nz,DATE_INPUT_ERROR                            ;#5DF1: 20 D3
PARSE_2DIGITS:
        ; Read two decimal digits at (HL) -> C = first*10 + second
        call    GET_DIGIT                                      ;#5DF3: CD 3C 5E
        jr      c,DATE_INPUT_ERROR                             ;#5DF6: 38 CE
        ld      c,a                                            ;#5DF8: 4F
        call    GET_DIGIT                                      ;#5DF9: CD 3C 5E
        ret     c                                              ;#5DFC: D8
        push    af                                             ;#5DFD: F5
        ld      a,c                                            ;#5DFE: 79
        add     a,a                                            ;#5DFF: 87
        add     a,a                                            ;#5E00: 87
        add     a,c                                            ;#5E01: 81
        add     a,a                                            ;#5E02: 87
        ld      c,a                                            ;#5E03: 4F
        pop     af                                             ;#5E04: F1
        add     a,c                                            ;#5E05: 81
        ld      c,a                                            ;#5E06: 4F
        ret                                                    ;#5E07: C9

PARSE_DATE_NUMBER:
        ; Parse a date number field: two digits with an optional extra (PARSE_2DIGITS)
        call    PARSE_2DIGITS                                  ;#5E08: CD F3 5D
        ld      b,c                                            ;#5E0B: 41
        call    GET_DIGIT                                      ;#5E0C: CD 3C 5E
        jr      c,DATE_2DIGIT_YEAR                             ;#5E0F: 38 16
        dec     hl                                             ;#5E11: 2B
        call    PARSE_2DIGITS                                  ;#5E12: CD F3 5D
        push    hl                                             ;#5E15: E5
        push    bc                                             ;#5E16: C5
        ld      c,b                                            ;#5E17: 48
        ld      b,0                                            ;#5E18: 06 00
        push    de                                             ;#5E1A: D5
        ld      de,64h                                         ;#5E1B: 11 64 00
        call    MUL16                                          ;#5E1E: CD 16 49
        pop     de                                             ;#5E21: D1
        pop     hl                                             ;#5E22: E1
        ld      h,0                                            ;#5E23: 26 00
        jr      DATE_YEAR_TO_IX                                ;#5E25: 18 0F

DATE_2DIGIT_YEAR:
        ; Expand a 2-digit year (00-49 -> 2000s, 50-99 -> 1900s)
        push    hl                                             ;#5E27: E5
        ld      c,b                                            ;#5E28: 48
        ld      b,0                                            ;#5E29: 06 00
        ld      hl,76Ch                                        ;#5E2B: 21 6C 07
        ld      a,c                                            ;#5E2E: 79
        cp      50h                                            ;#5E2F: FE 50
        jr      nc,DATE_YEAR_TO_IX                             ;#5E31: 30 03
        ld      hl,7D0h                                        ;#5E33: 21 D0 07
DATE_YEAR_TO_IX:
        ; Form the absolute year value in IX
        add     hl,bc                                          ;#5E36: 09
        push    hl                                             ;#5E37: E5
        pop     ix                                             ;#5E38: DD E1
        pop     hl                                             ;#5E3A: E1
        ret                                                    ;#5E3B: C9

GET_DIGIT:
        ; Read one ASCII decimal digit at (HL); A=0-9, CY if non-digit, HL++
        ld      a,(hl)                                         ;#5E3C: 7E
        sub     30h                                            ;#5E3D: D6 30
        ret     c                                              ;#5E3F: D8
        cp      0Ah                                            ;#5E40: FE 0A
        ccf                                                    ;#5E42: 3F
        ret     c                                              ;#5E43: D8
        inc     hl                                             ;#5E44: 23
        ret                                                    ;#5E45: C9

BREAK_ABORT:
        ; Ctrl-C break handler: restore SP from SAVED_CMD_SP and return (abort)
        ld      c,b                                            ;#5E46: 48
        ld      e,(hl)                                         ;#5E47: 5E
        ld      sp,(SAVED_CMD_SP)                              ;#5E48: ED 7B C0 F5
        ret                                                    ;#5E4C: C9

SCAN_SLOTS_INIT:
        ; INIT slot scan: read each of the 4 slots (EXPTBL FCC1h) via RDSLT (000Ch)
        ld      hl,BIOS_EXPTBL                                 ;#5E4D: 21 C1 FC
        ld      b,4                                            ;#5E50: 06 04
        xor     a                                              ;#5E52: AF
SCAN_SLOT_LOOP:
        ; Outer loop over the 4 primary slots (EXPTBL)
        and     3                                              ;#5E53: E6 03
        or      (hl)                                           ;#5E55: B6
SCAN_SLOT_TEST:
        ; Begin testing a (sub)slot for RAM (16-byte probe)
        push    bc                                             ;#5E56: C5
        push    hl                                             ;#5E57: E5
        ld      h,c                                            ;#5E58: 61
SCAN_SUBSLOT_TEST:
        ; Begin the next subslot's byte-test (reset count)
        ld      l,10h                                          ;#5E59: 2E 10
SCAN_RAM_BYTE:
        ; Test one byte: write its complement and read it back
        push    af                                             ;#5E5B: F5
        call    BIOS_RDSLT                                     ;#5E5C: CD 0C 00
        cpl                                                    ;#5E5F: 2F
        ld      e,a                                            ;#5E60: 5F
        pop     af                                             ;#5E61: F1
        push    de                                             ;#5E62: D5
        push    af                                             ;#5E63: F5
        call    BIOS_WRSLT                                     ;#5E64: CD 14 00
        pop     af                                             ;#5E67: F1
        pop     de                                             ;#5E68: D1
        push    af                                             ;#5E69: F5
        push    de                                             ;#5E6A: D5
        call    BIOS_RDSLT                                     ;#5E6B: CD 0C 00
        pop     bc                                             ;#5E6E: C1
        ld      b,a                                            ;#5E6F: 47
        ld      a,c                                            ;#5E70: 79
        cpl                                                    ;#5E71: 2F
        ld      e,a                                            ;#5E72: 5F
        pop     af                                             ;#5E73: F1
        push    af                                             ;#5E74: F5
        push    bc                                             ;#5E75: C5
        call    BIOS_WRSLT                                     ;#5E76: CD 14 00
        pop     bc                                             ;#5E79: C1
        ld      a,c                                            ;#5E7A: 79
        cp      b                                              ;#5E7B: B8
        jr      nz,SCAN_RAM_FAIL                               ;#5E7C: 20 17
        pop     af                                             ;#5E7E: F1
        dec     l                                              ;#5E7F: 2D
        jr      nz,SCAN_RAM_BYTE                               ;#5E80: 20 D9
        inc     h                                              ;#5E82: 24
        inc     h                                              ;#5E83: 24
        inc     h                                              ;#5E84: 24
        inc     h                                              ;#5E85: 24
        ld      c,a                                            ;#5E86: 4F
        ld      a,h                                            ;#5E87: 7C
        cp      40h                                            ;#5E88: FE 40
        jr      z,SCAN_SLOT_FOUND                              ;#5E8A: 28 05
        cp      80h                                            ;#5E8C: FE 80
        ld      a,c                                            ;#5E8E: 79
        jr      nz,SCAN_SUBSLOT_TEST                           ;#5E8F: 20 C8
SCAN_SLOT_FOUND:
        ; RAM found: return the slot id in A
        ld      a,c                                            ;#5E91: 79
        pop     hl                                             ;#5E92: E1
        pop     hl                                             ;#5E93: E1
        ret                                                    ;#5E94: C9

SCAN_RAM_FAIL:
        ; Byte mismatch (not RAM): clean up and advance
        pop     af                                             ;#5E95: F1
        pop     hl                                             ;#5E96: E1
        pop     bc                                             ;#5E97: C1
        and     a                                              ;#5E98: A7
        jp      p,SCAN_NEXT_SLOT                               ;#5E99: F2 A2 5E
        add     a,4                                            ;#5E9C: C6 04
        cp      90h                                            ;#5E9E: FE 90
        jr      c,SCAN_SLOT_TEST                               ;#5EA0: 38 B4
SCAN_NEXT_SLOT:
        ; Advance to the next primary slot and loop
        inc     hl                                             ;#5EA2: 23
        inc     a                                              ;#5EA3: 3C
        djnz    SCAN_SLOT_LOOP                                 ;#5EA4: 10 AD
        scf                                                    ;#5EA6: 37
        ret                                                    ;#5EA7: C9

ALLOC_WORK:
        ; Lower the work pointer (WORK_ALLOC_PTR) by BC; verify above C200h
        ld      hl,(WORK_ALLOC_PTR)                            ;#5EA8: 2A 4B F3
        and     a                                              ;#5EAB: A7
        sbc     hl,bc                                          ;#5EAC: ED 42
        ld      (WORK_ALLOC_PTR),hl                            ;#5EAE: 22 4B F3
        jr      ALLOC_CHECK_ROOM                               ;#5EB1: 18 09

ALLOC_HIMEM:
        ; Lower HIMEM (FC4Ah) by BC; verify above C200h
        ld      hl,(BIOS_HIMEM)                                ;#5EB3: 2A 4A FC
        and     a                                              ;#5EB6: A7
        sbc     hl,bc                                          ;#5EB7: ED 42
        ld      (BIOS_HIMEM),hl                                ;#5EB9: 22 4A FC
ALLOC_CHECK_ROOM:
        ; Verify the lowered pointer stays above C200h
        jr      c,FATAL_OUT_OF_MEMORY                          ;#5EBC: 38 09
        ld      a,h                                            ;#5EBE: 7C
        cp      0C2h                                           ;#5EBF: FE C2
        jr      ALLOC_ROOM_OK                                  ;#5EC1: 18 03

ALLOC_BASIC_MEMORY:
        ; Allocate HL bytes off BASIC (.mac C5EC3): HL = block; halt if no memory
        call    MOVE_BASIC_AREAS_DOWN                          ;#5EC3: CD E3 5E
ALLOC_ROOM_OK:
        ; Return if room is OK, else fall into FATAL_OUT_OF_MEMORY
        ret     nc                                             ;#5EC6: D0
FATAL_OUT_OF_MEMORY:
        ; Print "Memoria insuficiente", disable interrupts and halt
        call    PRINT_INLINE_STRING                            ;#5EC7: CD 81 5F
MSG_OUT_OF_MEMORY:
        ; "Memoria insuficiente" (leading 0Ch clears screen)
        db      0Ch, "Memoria insuficiente", 0                 ;#5ECA: 0C 4D 65 6D 6F 72 69 61 20 69 6E 73 75 66 69 63 69 65 6E 74 65 00
        nop                                                    ;#5EE0: 00
        di                                                     ;#5EE1: F3
        halt                                                   ;#5EE2: 76

MOVE_BASIC_AREAS_DOWN:
        ; Move the live stack + HIMEM/MEMSIZ/STKTOP/NULBUF down HL bytes; CY=no room
        ld      a,l                                            ;#5EE3: 7D
        or      h                                              ;#5EE4: B4
        ret     z                                              ;#5EE5: C8
        xor     a                                              ;#5EE6: AF
        sub     l                                              ;#5EE7: 95
        ld      l,a                                            ;#5EE8: 6F
        ld      a,0                                            ;#5EE9: 3E 00
        sbc     a,h                                            ;#5EEB: 9C
        ld      h,a                                            ;#5EEC: 67
        ld      c,l                                            ;#5EED: 4D
        ld      b,h                                            ;#5EEE: 44
        add     hl,sp                                          ;#5EEF: 39
        ccf                                                    ;#5EF0: 3F
        ret     c                                              ;#5EF1: D8
        ld      de,(BIOS_BOTTOM)                               ;#5EF2: ED 5B 48 FC
        sbc     hl,de                                          ;#5EF6: ED 52
        ret     c                                              ;#5EF8: D8
        ld      a,h                                            ;#5EF9: 7C
        cp      2                                              ;#5EFA: FE 02
        ret     c                                              ;#5EFC: D8
        push    bc                                             ;#5EFD: C5
        ld      hl,0                                           ;#5EFE: 21 00 00
        add     hl,sp                                          ;#5F01: 39
        ld      e,l                                            ;#5F02: 5D
        ld      d,h                                            ;#5F03: 54
        add     hl,bc                                          ;#5F04: 09
        push    hl                                             ;#5F05: E5
        ld      hl,(BIOS_STKTOP)                               ;#5F06: 2A 74 F6
        and     a                                              ;#5F09: A7
        sbc     hl,de                                          ;#5F0A: ED 52
        ld      c,l                                            ;#5F0C: 4D
        ld      b,h                                            ;#5F0D: 44
        inc     bc                                             ;#5F0E: 03
        pop     hl                                             ;#5F0F: E1
        ld      sp,hl                                          ;#5F10: F9
        ex      de,hl                                          ;#5F11: EB
        ldir                                                   ;#5F12: ED B0
        pop     bc                                             ;#5F14: C1
        ld      hl,(BIOS_HIMEM)                                ;#5F15: 2A 4A FC
        add     hl,bc                                          ;#5F18: 09
        ld      (BIOS_HIMEM),hl                                ;#5F19: 22 4A FC
        ld      de,-216h                                       ;#5F1C: 11 EA FD
        add     hl,de                                          ;#5F1F: 19
        ld      (BIOS_FILTAB),hl                               ;#5F20: 22 60 F8
        ex      de,hl                                          ;#5F23: EB
        ld      hl,(BIOS_MEMSIZ)                               ;#5F24: 2A 72 F6
        add     hl,bc                                          ;#5F27: 09
        ld      (BIOS_MEMSIZ),hl                               ;#5F28: 22 72 F6
        ld      hl,(BIOS_NULBUF)                               ;#5F2B: 2A 62 F8
        add     hl,bc                                          ;#5F2E: 09
        ld      (BIOS_NULBUF),hl                               ;#5F2F: 22 62 F8
        ld      hl,(BIOS_STKTOP)                               ;#5F32: 2A 74 F6
        add     hl,bc                                          ;#5F35: 09
RELOCATE_STKTOP:
        ; Relocate STKTOP/SAVSTK and rebuild the file-buffer chain
        ld      (BIOS_STKTOP),hl                               ;#5F36: 22 74 F6
        dec     hl                                             ;#5F39: 2B
        dec     hl                                             ;#5F3A: 2B
        ld      (BIOS_SAVSTK),hl                               ;#5F3B: 22 B1 F6
        ld      l,e                                            ;#5F3E: 6B
        ld      h,d                                            ;#5F3F: 62
        inc     hl                                             ;#5F40: 23
        inc     hl                                             ;#5F41: 23
        inc     hl                                             ;#5F42: 23
        inc     hl                                             ;#5F43: 23
        ld      a,2                                            ;#5F44: 3E 02
INIT_FILE_BUFFERS:
        ; Link the FCB/file buffer records (2 of them)
        ex      de,hl                                          ;#5F46: EB
        ld      (hl),e                                         ;#5F47: 73
        inc     hl                                             ;#5F48: 23
        ld      (hl),d                                         ;#5F49: 72
        inc     hl                                             ;#5F4A: 23
        ex      de,hl                                          ;#5F4B: EB
        ld      bc,7                                           ;#5F4C: 01 07 00
        ld      (hl),b                                         ;#5F4F: 70
        add     hl,bc                                          ;#5F50: 09
        ld      (hl),b                                         ;#5F51: 70
        ld      bc,102h                                        ;#5F52: 01 02 01
        add     hl,bc                                          ;#5F55: 09
        dec     a                                              ;#5F56: 3D
        jr      nz,INIT_FILE_BUFFERS                           ;#5F57: 20 ED
        ret                                                    ;#5F59: C9

SETUP_DISK_BUFFER:
        ; Set BIOS_MAXFIL=1 and reserve the disk buffer below HIMEM (BIOS_FILTAB)
        ld      a,1                                            ;#5F5A: 3E 01
        ld      (BIOS_MAXFIL),a                                ;#5F5C: 32 5F F8
        ld      hl,(BIOS_HIMEM)                                ;#5F5F: 2A 4A FC
        ld      de,-216h                                       ;#5F62: 11 EA FD
        add     hl,de                                          ;#5F65: 19
        ld      (BIOS_FILTAB),hl                               ;#5F66: 22 60 F8
        ld      e,l                                            ;#5F69: 5D
        ld      d,h                                            ;#5F6A: 54
        dec     hl                                             ;#5F6B: 2B
        dec     hl                                             ;#5F6C: 2B
        ld      (BIOS_MEMSIZ),hl                               ;#5F6D: 22 72 F6
        ld      bc,0C8h                                        ;#5F70: 01 C8 00
        and     a                                              ;#5F73: A7
        sbc     hl,bc                                          ;#5F74: ED 42
        push    hl                                             ;#5F76: E5
        ld      hl,0Dh                                         ;#5F77: 21 0D 00
        add     hl,de                                          ;#5F7A: 19
        ld      (BIOS_NULBUF),hl                               ;#5F7B: 22 62 F8
        pop     hl                                             ;#5F7E: E1
        jr      RELOCATE_STKTOP                                ;#5F7F: 18 B5

PRINT_INLINE_STRING:
        ; Print NUL-term string following the CALL; return past it
        ex      (sp),hl                                        ;#5F81: E3
        call    PRINT_STRING_HL                                ;#5F82: CD 87 5F
        ex      (sp),hl                                        ;#5F85: E3
        ret                                                    ;#5F86: C9

PRINT_STRING_HL:
        ; Print NUL-term string at HL one char at a time
        ld      a,(hl)                                         ;#5F87: 7E
        inc     hl                                             ;#5F88: 23
        and     a                                              ;#5F89: A7
        ret     z                                              ;#5F8A: C8
        call    CALL_CHPUT                                     ;#5F8B: CD 8F 40
        jr      PRINT_STRING_HL                                ;#5F8E: 18 F7

GET_PAGE3_SLOT:
        ; Build page-3's full slot ID: A8h bits 6-7 (primary) + EXPTBL subslot
        ld      b,6                                            ;#5F90: 06 06
        db      Z80_LD_HL     ; overlap byte; ld b,4 (GET_PAGE2_SLOT) entry at 5F93h ;#5F92: 21

GET_PAGE2_SLOT:
        ; Build page-2's slot ID (rotate 4); overlapped alt entry into GET_PAGE3_SLOT
        ld      b,4                                            ;#5F93: 06 04
        call    HOOK_READ_SLOT_REG                             ;#5F95: CD 65 F3
        push    bc                                             ;#5F98: C5
PAGE_SLOT_SHIFT:
        ; Rotate A right to align the page's primary-slot bits
        rrca                                                   ;#5F99: 0F
        djnz    PAGE_SLOT_SHIFT                                ;#5F9A: 10 FD
        call    EXPTBL_ENTRY_FOR_SLOT                          ;#5F9C: CD E7 5F
        pop     bc                                             ;#5F9F: C1
        or      (hl)                                           ;#5FA0: B6
        ld      c,a                                            ;#5FA1: 4F
        inc     hl                                             ;#5FA2: 23
        inc     hl                                             ;#5FA3: 23
        inc     hl                                             ;#5FA4: 23
        inc     hl                                             ;#5FA5: 23
        ld      a,(hl)                                         ;#5FA6: 7E
        dec     b                                              ;#5FA7: 05
        dec     b                                              ;#5FA8: 05
PAGE_SUBSLOT_SHIFT:
        ; Rotate A right to align the page's subslot bits
        rrca                                                   ;#5FA9: 0F
        djnz    PAGE_SUBSLOT_SHIFT                             ;#5FAA: 10 FD
        jr      SLOT_ID_COMBINE                                ;#5FAC: 18 0B

GET_INTERFACE_CONFIG_BODY:
        ; Read this slot's disk-interface config flags (via READ_SLOT_CONFIG)
        call    READ_SLOT_CONFIG                               ;#5FAE: CD E2 5F
        or      (hl)                                           ;#5FB1: B6
        ret     p                                              ;#5FB2: F0
        ; Original label: GSLOT_
        ld      c,a                                            ;#5FB3: 4F
        inc     hl                                             ;#5FB4: 23
        inc     hl                                             ;#5FB5: 23
        inc     hl                                             ;#5FB6: 23
        inc     hl                                             ;#5FB7: 23
        ld      a,(hl)                                         ;#5FB8: 7E
SLOT_ID_COMBINE:
        ; Combine the subslot bits (and 0Ch) with the primary slot in C
        and     0Ch                                            ;#5FB9: E6 0C
        or      c                                              ;#5FBB: B1
        ret                                                    ;#5FBC: C9

GET_DRIVE_WORKBLOCK:
        ; Load IX with the work block for the current slot/drive
        ; Locate the per-slot/per-drive work block. Reads which primary slot is
        ; currently paged (HOOK_READ_SLOT_REG, an INIT-installed in a,(0A8h)/ret
        ; stub at F365h), indexes the work-pointer table, and loads IX with the
        ; work-block base — so the disk ROM finds its own RAM no matter which slot
        ; it lives in. The (ix+N) fields used across the FDC/DSKIO routines live in
        ; this block. INIT installs the F365h stub at 57DBh.
        call    LOCATE_WORKBLOCK_PTR                           ;#5FBD: CD C8 5F
        ld      a,(hl)                                         ;#5FC0: 7E
        inc     hl                                             ;#5FC1: 23
        ; Original label: GETWRK
        ld      h,(hl)                                         ;#5FC2: 66
        ld      l,a                                            ;#5FC3: 6F
        push    hl                                             ;#5FC4: E5
        pop     ix                                             ;#5FC5: DD E1
        ret                                                    ;#5FC7: C9

LOCATE_WORKBLOCK_PTR:
        ; Compute address of the work-block pointer from slot config
        call    READ_SLOT_CONFIG                               ;#5FC8: CD E2 5F
        add     a,a                                            ;#5FCB: 87
        add     a,a                                            ;#5FCC: 87
        add     a,a                                            ;#5FCD: 87
        scf                                                    ;#5FCE: 37
        adc     a,a                                            ;#5FCF: 8F
        ld      c,a                                            ;#5FD0: 4F
        ld      a,(hl)                                         ;#5FD1: 7E
        add     a,a                                            ;#5FD2: 87
        sbc     a,a                                            ;#5FD3: 9F
        and     0Ch                                            ;#5FD4: E6 0C
        inc     hl                                             ;#5FD6: 23
        inc     hl                                             ;#5FD7: 23
        inc     hl                                             ;#5FD8: 23
        inc     hl                                             ;#5FD9: 23
        and     (hl)                                           ;#5FDA: A6
        or      c                                              ;#5FDB: B1
        add     a,a                                            ;#5FDC: 87
        ld      hl,BIOS_SLTWRK                                 ;#5FDD: 21 09 FD
        jr      ADD_A_TO_HL_B0                                 ;#5FE0: 18 0C

READ_SLOT_CONFIG:
        ; Read current primary-slot config via HOOK_READ_SLOT_REG
        call    HOOK_READ_SLOT_REG                             ;#5FE2: CD 65 F3
        rrca                                                   ;#5FE5: 0F
        rrca                                                   ;#5FE6: 0F
EXPTBL_ENTRY_FOR_SLOT:
        ; Index EXPTBL (FCC1h) by the primary slot in A (A&3); HL = &EXPTBL[slot]
        and     3                                              ;#5FE7: E6 03
        ld      hl,BIOS_EXPTBL                                 ;#5FE9: 21 C1 FC
ADD_A_TO_HL:
        ; Add the unsigned byte A to HL (B=0,C=A,add hl,bc)
        ld      b,0                                            ;#5FEC: 06 00
ADD_A_TO_HL_B0:
        ; Alt entry into ADD_A_TO_HL when B is already zero
        ld      c,a                                            ;#5FEE: 4F
        add     hl,bc                                          ;#5FEF: 09
        ret                                                    ;#5FF0: C9

INSTALL_TIMER_HOOK:
        ; SETINT: install the H.TIMI timer-int hook unless BIOS_HTIMI is already C9h (RET)
        ld      a,(BIOS_HTIMI)                                 ;#5FF1: 3A 9F FD
        cp      Z80_RET                                        ;#5FF4: FE C9
        jr      z,INSTALL_TIMI_RST                             ;#5FF6: 28 15
        push    hl                                             ;#5FF8: E5
        ld      a,(BIOS_DEVICE)                                ;#5FF9: 3A 99 FD
        ld      hl,BIOS_HOOKSA                                 ;#5FFC: 21 29 FB
        call    ADD_A_TO_HL                                    ;#5FFF: CD EC 5F
        add     hl,bc                                          ;#6002: 09
        add     hl,bc                                          ;#6003: 09
        ex      de,hl                                          ;#6004: EB
        ld      hl,BIOS_HTIMI+1                                ;#6005: 21 A0 FD
        ld      c,3                                            ;#6008: 0E 03
        ldir                                                   ;#600A: ED B0
        pop     hl                                             ;#600C: E1
INSTALL_TIMI_RST:
        ; Install the RST 30h (CALLF) stub at the H.TIMI timer hook
        di                                                     ;#600D: F3
        ld      a,Z80_RST_30                                   ;#600E: 3E F7
        ld      (BIOS_HTIMI),a                                 ;#6010: 32 9F FD
        ld      (BIOS_HTIMI+2),hl                              ;#6013: 22 A1 FD
        ld      a,Z80_RET                                      ;#6016: 3E C9
        ld      (BIOS_HTIMI+4),a                               ;#6018: 32 A3 FD
        call    GET_INTERFACE_CONFIG                           ;#601B: CD 2D 40
        ld      (BIOS_HTIMI+1),a                               ;#601E: 32 A0 FD
        ret                                                    ;#6021: C9

CHAIN_PREV_TIMI:
        ; H.TIMI chain tail: CALSLT this interface's saved prior hook (PRVINT at 6027h)
        push    af                                             ;#6022: F5
        call    GET_INTERFACE_CONFIG                           ;#6023: CD 2D 40
        ; Original label: PRVINT at 6027h (overlapping entry)
        ld      b,4                                            ;#6026: 06 04
        ld      de,BIOS_HOOKSA                                 ;#6028: 11 29 FB
        ld      hl,INTERFACE_CONFIG                            ;#602B: 21 22 FB
CHAIN_TIMI_SCAN:
        ; Scan INTERFACE_CONFIG for this interface's slot
        cp      (hl)                                           ;#602E: BE
        jr      z,CHAIN_TIMI_CALL                              ;#602F: 28 09
        inc     de                                             ;#6031: 13
        inc     de                                             ;#6032: 13
        inc     de                                             ;#6033: 13
        inc     hl                                             ;#6034: 23
        inc     hl                                             ;#6035: 23
        djnz    CHAIN_TIMI_SCAN                                ;#6036: 10 F6
CHAIN_TIMI_RET:
        ; Done / not found: restore AF and return
        pop     af                                             ;#6038: F1
        ret                                                    ;#6039: C9

CHAIN_TIMI_CALL:
        ; Found: CALSLT the saved prior H.TIMI hook
        ex      de,hl                                          ;#603A: EB
        ld      a,(hl)                                         ;#603B: 7E
        and     a                                              ;#603C: A7
        jr      z,CHAIN_TIMI_RET                               ;#603D: 28 F9
        push    af                                             ;#603F: F5
        pop     iy                                             ;#6040: FD E1
        inc     hl                                             ;#6042: 23
        ld      c,(hl)                                         ;#6043: 4E
        inc     hl                                             ;#6044: 23
        ld      b,(hl)                                         ;#6045: 46
        push    bc                                             ;#6046: C5
        pop     ix                                             ;#6047: DD E1
        pop     af                                             ;#6049: F1
        jp      BIOS_CALSLT                                    ;#604A: C3 1C 00

DISK_READ:
        ; File-system gateway: inter-slot call DSKIO (4010h) in read mode (NC)
        ; The file-system code runs in the BASIC slot, so to do real disk I/O it
        ; calls the standard DSKIO hook (header entry 4010h) in the disk-ROM slot via
        ; an inter-slot call (RESOLVE_DRIVE then CALSLT with IX=4010h). DISK_READ
        ; enters with carry clear (read), DISK_WRITE with carry set (write).
        and     a                                              ;#604D: A7
        db      Z80_JR_C          ; overlap: DISK_READ skips DISK_WRITE's scf at 604Fh ;#604E: 38

DISK_WRITE:
        ; Same as DISK_READ but write mode (scf); resolve drive, CALSLT DSKIO
        scf                                                    ;#604F: 37
DISK_DEVICE_READ:
        ; $READ: resolve drive and read disk sectors (BASIC hook FFA7h; $WRITE at 6054h)
        push    ix                                             ;#6050: DD E5
        ; Original label: $READ
        push    iy                                             ;#6052: FD E5
        ; Original label: $WRITE
        push    hl                                             ;#6054: E5
        push    af                                             ;#6055: F5
        call    RESOLVE_DRIVE                                  ;#6056: CD 81 60
        ld      l,a                                            ;#6059: 6F
        pop     af                                             ;#605A: F1
        ld      a,l                                            ;#605B: 7D
        ld      ix,ENTRY_DSKIO                                 ;#605C: DD 21 10 40
        jr      DISK_CALSLT_RET                                ;#6060: 18 14

DISK_CHANGED:
        ; Inter-slot DSKCHG (ENTRY_DSKCHG) to test whether the disk changed
        push    ix                                             ;#6062: DD E5
        ; Original label: $DSKCH at 6067h (overlapping entry)
        ld      ix,ENTRY_DSKCHG                                ;#6064: DD 21 13 40
        jr      DISK_RESOLVE_AND_CALL                          ;#6068: 18 06

DISK_GET_DPB:
        ; Inter-slot GETDPB (ENTRY_GETDPB) to build the Drive Parameter Block
        push    ix                                             ;#606A: DD E5
        ; Original label: $GETDP at 606Fh (overlapping entry)
        ld      ix,ENTRY_GETDPB                                ;#606C: DD 21 16 40
DISK_RESOLVE_AND_CALL:
        ; Push regs, resolve the drive, then CALSLT the disk-ROM entry
        push    iy                                             ;#6070: FD E5
        push    hl                                             ;#6072: E5
        call    RESOLVE_DRIVE                                  ;#6073: CD 81 60
DISK_CALSLT_RET:
        ; CALSLT the disk-ROM entry (IX) and restore regs (RESTORE_REGS_RETURN)
        pop     hl                                             ;#6076: E1
        push    hl                                             ;#6077: E5
        call    BIOS_CALSLT                                    ;#6078: CD 1C 00
        jp      RESTORE_REGS_RETURN                            ;#607B: C3 75 63
        nop                                                    ;#607E: 00
        nop                                                    ;#607F: 00
        nop                                                    ;#6080: 00

RESOLVE_DRIVE:
        ; Map drive number (A) to its interface via the BIOS_DRVTBL table
        ld      (CURRENT_DRIVE),a                              ;#6081: 32 3F F3
        ld      hl,BIOS_DRVTBL                                 ;#6084: 21 21 FB
RESOLVE_DRIVE_LOOP:
        ; Subtract each interface's drive count until the drive falls in range
        sub     (hl)                                           ;#6087: 96
        jr      c,RESOLVE_DRIVE_FOUND                          ;#6088: 38 04
        inc     hl                                             ;#608A: 23
        inc     hl                                             ;#608B: 23
        jr      RESOLVE_DRIVE_LOOP                             ;#608C: 18 F9

RESOLVE_DRIVE_FOUND:
        ; Drive in range: load its interface work-block pointer (IY)
        add     a,(hl)                                         ;#608E: 86
        inc     hl                                             ;#608F: 23
        ld      h,(hl)                                         ;#6090: 66
        push    hl                                             ;#6091: E5
        pop     iy                                             ;#6092: FD E1
        ret                                                    ;#6094: C9

LOOKUP_DRIVE_ENTRY:
        ; Fetch the F355h per-drive table entry (DE) for drive index
        ld      hl,DRIVE_WORK_TABLE                            ;#6095: 21 55 F3
        call    ADD_A_TO_HL                                    ;#6098: CD EC 5F
        add     hl,bc                                          ;#609B: 09
        ld      e,(hl)                                         ;#609C: 5E
        inc     hl                                             ;#609D: 23
        ld      d,(hl)                                         ;#609E: 56
        ld      hl,13h                                         ;#609F: 21 13 00
        add     hl,de                                          ;#60A2: 19
        ld      e,(hl)                                         ;#60A3: 5E
        inc     hl                                             ;#60A4: 23
        ld      d,(hl)                                         ;#60A5: 56
        dec     de                                             ;#60A6: 1B
        ex      de,hl                                          ;#60A7: EB
        ld      (hl),0FFh                                      ;#60A8: 36 FF
        ret                                                    ;#60AA: C9

FORMAT_ENTRY_NC:
        ; Carry-clear alt entry into FORMAT_COMMAND (and a, then fall through)
        and     a                                              ;#60AB: A7
FORMAT_COMMAND:
        ; CALL FORMAT UI: prompt for drive, show CHOICE options, format
        ; CALL FORMAT user interface. Saves SP (SAVED_SP) so READ_KEY_CHECK_ABORT
        ; can unwind on Ctrl-C. With more than one drive it prints "Nome do drive
        ; ?(A,B..)" and reads the selection (validated against DRIVE_COUNT); then
        ; FORMAT_RUN resolves the drive and calls the CHOICE hook (IX=4019h via
        ; CALSLT) to present the four track/face format options.
        ld      (SAVED_SP),sp                                  ;#60AC: ED 73 39 F3
        ; Original label: $FORMA at 60B1h (overlapping entry)
        call    nc,CHECK_STACK_SPACE                           ;#60B0: D4 DD 62
        push    hl                                             ;#60B3: E5
        push    bc                                             ;#60B4: C5
        ld      a,(DRIVE_COUNT)                                ;#60B5: 3A 47 F3
        dec     a                                              ;#60B8: 3D
        jr      z,FORMAT_RUN                                   ;#60B9: 28 41
FORMAT_PROMPT_DRIVE:
        ; Print "Nome do drive ?(A,B..)" and read the drive selection
        call    PRINT_INLINE_STRING                            ;#60BB: CD 81 5F
        db      "Nome do drive ?(", 0                          ;#60BE: 4E 6F 6D 65 20 64 6F 20 64 72 69 76 65 20 3F 28 00
        nop                                                    ;#60CF: 00
        nop                                                    ;#60D0: 00
        ld      a,(DRIVE_COUNT)                                ;#60D1: 3A 47 F3
        ld      b,a                                            ;#60D4: 47
        ld      a,41h                                          ;#60D5: 3E 41
        jr      FORMAT_PRINT_LETTER                            ;#60D7: 18 07

FORMAT_PRINT_LETTERS:
        ; Emit the available drive letters A,B,.. comma-separated
        push    af                                             ;#60D9: F5
        ld      a,2Ch                                          ;#60DA: 3E 2C
        call    CALL_CHPUT                                     ;#60DC: CD 8F 40
        pop     af                                             ;#60DF: F1
FORMAT_PRINT_LETTER:
        ; Print one drive letter (first one has no leading comma)
        call    CALL_CHPUT                                     ;#60E0: CD 8F 40
        inc     a                                              ;#60E3: 3C
        djnz    FORMAT_PRINT_LETTERS                           ;#60E4: 10 F3
        call    PRINT_INLINE_STRING                            ;#60E6: CD 81 5F
        db      ") ", 0                                        ;#60E9: 29 20 00
        call    READ_KEY_CHECK_ABORT                           ;#60EC: CD 90 61
        call    PRINT_CHAR_CRLF                                ;#60EF: CD CD 62
        and     0DFh                                           ;#60F2: E6 DF
        sub     41h                                            ;#60F4: D6 41
        ld      hl,DRIVE_COUNT                                 ;#60F6: 21 47 F3
        cp      (hl)                                           ;#60F9: BE
        jr      nc,FORMAT_PROMPT_DRIVE                         ;#60FA: 30 BF

FORMAT_RUN:
        ; Drive chosen: resolve it and invoke the CHOICE hook (4019h)
        call    LOOKUP_DRIVE_ENTRY                             ;#60FC: CD 95 60
        call    RESOLVE_DRIVE                                  ;#60FF: CD 81 60
        push    iy                                             ;#6102: FD E5
        push    af                                             ;#6104: F5
        push    iy                                             ;#6105: FD E5
        ld      ix,ENTRY_CHOICE                                ;#6107: DD 21 19 40
        call    BIOS_CALSLT                                    ;#610B: CD 1C 00
        ld      a,l                                            ;#610E: 7D
        or      h                                              ;#610F: B4
        jr      z,FORMAT_DO_FORMAT                             ;#6110: 28 27
        pop     af                                             ;#6112: F1
FORMAT_PRINT_CHOICE:
        ; Print the CHOICE option string returned by the hook
        push    af                                             ;#6113: F5
        call    BIOS_RDSLT                                     ;#6114: CD 0C 00
        and     a                                              ;#6117: A7
        jr      z,FORMAT_READ_CHOICE                           ;#6118: 28 07
        call    CALL_CHPUT                                     ;#611A: CD 8F 40
        inc     hl                                             ;#611D: 23
        pop     af                                             ;#611E: F1
        jr      FORMAT_PRINT_CHOICE                            ;#611F: 18 F2

FORMAT_READ_CHOICE:
        ; Prompt "? " and read the format-option number
        pop     af                                             ;#6121: F1
        call    PRINT_INLINE_STRING                            ;#6122: CD 81 5F
        db      "? ", 0                                        ;#6125: 3F 20 00

FORMAT_CHOICE_KEY:
        ; Read/validate a digit key (1-9) for the option
        call    READ_KEY_CHECK_ABORT                           ;#6128: CD 90 61
        sub     31h                                            ;#612B: D6 31
        cp      9                                              ;#612D: FE 09
        jr      nc,FORMAT_CHOICE_KEY                           ;#612F: 30 F7
        add     a,31h                                          ;#6131: C6 31
        call    PRINT_CHAR_CRLF                                ;#6133: CD CD 62
        sub     30h                                            ;#6136: D6 30
        push    af                                             ;#6138: F5
FORMAT_DO_FORMAT:
        ; Prompt "press a key", then CALSLT the DSKFMT entry
        call    PRINT_PRESS_KEY                                ;#6139: CD 6F 61
        pop     af                                             ;#613C: F1
        pop     de                                             ;#613D: D1
        pop     iy                                             ;#613E: FD E1
        pop     bc                                             ;#6140: C1
        pop     hl                                             ;#6141: E1
        ld      ix,ENTRY_DSKFMT                                ;#6142: DD 21 1C 40
        call    BIOS_CALSLT                                    ;#6146: CD 1C 00
        ld      hl,MSG_FORMATTED                               ;#6149: 21 E5 61
        jr      nc,FORMAT_PRINT_RESULT                         ;#614C: 30 0A
        ld      hl,FORMAT_ERROR_MSG_TABLE                      ;#614E: 21 4F 62
        call    ADD_A_TO_HL                                    ;#6151: CD EC 5F
        ld      a,(hl)                                         ;#6154: 7E
        inc     hl                                             ;#6155: 23
        ld      h,(hl)                                         ;#6156: 66
        ld      l,a                                            ;#6157: 6F
FORMAT_PRINT_RESULT:
        ; Print the result/error message (CRLF-wrapped)
        call    PRINT_CRLF_BIOS                                ;#6158: CD D0 62
        call    PRINT_STRING_HL                                ;#615B: CD 87 5F
        jp      PRINT_CRLF_BIOS                                ;#615E: C3 D0 62

READ_KEY_FRESH:
        ; Flush the keyboard buffer (KILBUF), then wait for a fresh key
        xor     a                                              ;#6161: AF
        ld      (KEY_PENDING_FLAG),a                           ;#6162: 32 36 F3
        ld      ix,BIOS_KILBUF                                 ;#6165: DD 21 56 01
        call    CALL_ROM_SLOT                                  ;#6169: CD AB 40
        jp      CALL_CHGET                                     ;#616C: C3 78 40

PRINT_PRESS_KEY:
        ; Print the MSG_PRESS_KEY prompt via PRINT_INLINE_STRING
        call    PRINT_INLINE_STRING                            ;#616F: CD 81 5F
        db      "Tecle algo quando pronto", 0                  ;#6172: 54 65 63 6C 65 20 61 6C 67 6F 20 71 75 61 6E 64 6F 20 70 72 6F 6E 74 6F 00
        nop                                                    ;#618B: 00
        nop                                                    ;#618C: 00
        nop                                                    ;#618D: 00
        nop                                                    ;#618E: 00
        nop                                                    ;#618F: 00

READ_KEY_CHECK_ABORT:
        ; Read a key; if Ctrl-C (03h) restore SP and print "Abortado"
        call    READ_KEY_FRESH                                 ;#6190: CD 61 61
        cp      CHAR_CONTROL_C                                 ;#6193: FE 03
        ret     nz                                             ;#6195: C0
        ld      sp,(SAVED_SP)                                  ;#6196: ED 7B 39 F3
        call    PRINT_INLINE_STRING                            ;#619A: CD 81 5F
        db      0Dh, 0Ah, "Abortado", 0                        ;#619D: 0D 0A 41 62 6F 72 74 61 64 6F 00
        ret                                                    ;#61A8: C9

MSG_DISK_WRITE_PROTECTED:
        ; "Disco protegido" (FORMAT/disk status message pool)
        db      "Disco protegido", 0                           ;#61A9: 44 69 73 63 6F 20 70 72 6F 74 65 67 69 64 6F 00

MSG_DRIVE_NOT_READY:
        ; "Nao pronto"
        db      "Nao pronto", 0                                ;#61B9: 4E 61 6F 20 70 72 6F 6E 74 6F 00

MSG_DISK_IO_ERROR:
        ; "Erro de disco"
        db      "Erro de disco", 0                             ;#61C4: 45 72 72 6F 20 64 65 20 64 69 73 63 6F 00

MSG_BAD_PARAMETER:
        ; "Parametro invalido"
        db      "Parametro invalido", 0                        ;#61D2: 50 61 72 61 6D 65 74 72 6F 20 69 6E 76 61 6C 69 64 6F 00

MSG_FORMATTED:
        ; "Formatado"
        db      "Formatado", 0                                 ;#61E5: 46 6F 72 6D 61 74 61 64 6F 00
        ds      9,0

ALLOC_TEMP_DESC:
        ; Allocate a temp string descriptor (advance BIOS_TEMPPT); error 16 on overflow
        ld      de,BIOS_DSCTMP                                 ;#61F8: 11 98 F6
        ld      hl,(BIOS_TEMPPT)                               ;#61FB: 2A 78 F6
        ld      (BIOS_DAC_INT),hl                              ;#61FE: 22 F8 F7
        ld      a,VALTYP_STRING                                ;#6201: 3E 03
        ld      (BIOS_VALTYP),a                                ;#6203: 32 63 F6
        call    BASIC_MOVE_TO_VAR                              ;#6206: CD F3 2E
        ld      de,BIOS_FRETOP                                 ;#6209: 11 9B F6
        rst     BIOS_DCOMPR                                    ;#620C: E7
        ld      (BIOS_TEMPPT),hl                               ;#620D: 22 78 F6
        ret     nz                                             ;#6210: C0
        jp      RAISE_ERR_STRING_FORMULA_TOO_COMPLEX           ;#6211: C3 F7 72

STOP_ALL_DRIVES:
        ; CALSLT each interface's DRVOFF entry (401Fh) — no counting happens here
        ld      hl,BIOS_DRVTBL                                 ;#6214: 21 21 FB
        ld      b,4                                            ;#6217: 06 04
STOP_DRIVES_LOOP:
        ; Probe 401Fh via RDSLT (00 = not implemented), then call it in that slot
        inc     hl                                             ;#6219: 23
        ld      a,(hl)                                         ;#621A: 7E
        push    af                                             ;#621B: F5
        pop     iy                                             ;#621C: FD E1
        inc     hl                                             ;#621E: 23
        push    hl                                             ;#621F: E5
        push    bc                                             ;#6220: C5
        ld      hl,ENTRY_DRVOFF                                ;#6221: 21 1F 40
        push    hl                                             ;#6224: E5
        pop     ix                                             ;#6225: DD E1
        and     a                                              ;#6227: A7
        call    nz,BIOS_RDSLT                                  ;#6228: C4 0C 00
        and     a                                              ;#622B: A7
        call    nz,BIOS_CALSLT                                 ;#622C: C4 1C 00
        pop     bc                                             ;#622F: C1
        pop     hl                                             ;#6230: E1
        djnz    STOP_DRIVES_LOOP                               ;#6231: 10 E6
        ret                                                    ;#6233: C9

INSTALL_LOPD_HOOK:
        ; Install the H.LOPD hook (LOPD_HOOK_STUB -> FED5h) unless already present
        ld      a,(BIOS_HCLEA)                                 ;#6234: 3A D0 FE
        cp      Z80_RET                                        ;#6237: FE C9
        jr      z,LOPD_HOOK_DONE                               ;#6239: 28 11
        ld      hl,LOPD_HOOK_STUB                              ;#623B: 21 F2 72
        ld      de,BIOS_HLOPD                                  ;#623E: 11 D5 FE
        ld      bc,5                                           ;#6241: 01 05 00
        ldir                                                   ;#6244: ED B0
        call    GET_INTERFACE_CONFIG                           ;#6246: CD 2D 40
        ld      (BIOS_HLOPD+1),a                               ;#6249: 32 D6 FE
LOPD_HOOK_DONE:
        ; Hook already present / done: return the interface config
        jp      GET_INTERFACE_CONFIG                           ;#624C: C3 2D 40

FORMAT_ERROR_MSG_TABLE:
        ; dw message pointers indexed by format error code (read at 614Eh)
        ; FORMAT_ERROR_MSG_TABLE — message pointers consumed at 614Eh, which adds the
        ; error code to the table base directly (ADD_A_TO_HL), so the code is a *byte*
        ; offset (already x2), then prints the word at that slot. Two slots are special:
        ; the MSG_OUT_OF_MEMORY slot points to 5ECBh (the bare text, skipping the 0Ch
        ; clear-screen prefix at MSG_OUT_OF_MEMORY 5ECAh); the MSG_BAD_PARAMETER slot
        ; points to 61D3h = MSG_BAD_PARAMETER+1, an off-by-one that prints "arametro
        ; invalido" (the leading 'P' is dropped) — a ROM bug. Both are rendered via [code]
        ; as dw MSG_*+1 to make the one-past-the-label pointers explicit.
        dw      MSG_DISK_WRITE_PROTECTED                       ;#624F: A9 61
        dw      MSG_DRIVE_NOT_READY                            ;#6251: B9 61
        dw      MSG_DISK_IO_ERROR                              ;#6253: C4 61
        dw      MSG_DISK_IO_ERROR                              ;#6255: C4 61
        dw      MSG_DISK_IO_ERROR                              ;#6257: C4 61
        dw      MSG_DISK_IO_ERROR                              ;#6259: C4 61
        dw      MSG_BAD_PARAMETER+1                            ;#625B: D3 61
        dw      MSG_OUT_OF_MEMORY+1                            ;#625D: CB 5E
        dw      MSG_DISK_IO_ERROR                              ;#625F: C4 61

PROMPT_SWAP_DISK:
        ; "Insira disquete como drive X: e tecle algo", wait for a key
        ld      a,(CURRENT_DRIVE)                              ;#6261: 3A 3F F3
        add     a,41h                                          ;#6264: C6 41
        call    HOOK_PROMPT_DISK                               ;#6266: CD 4F F2
        push    af                                             ;#6269: F5
        call    PRINT_INLINE_STRING                            ;#626A: CD 81 5F
        db      0Dh, 0Ah, "Insira disquete como drive ", 0     ;#626D: 0D 0A 49 6E 73 69 72 61 20 64 69 73 71 75 65 74 65 20 63 6F 6D 6F 20 64 72 69 76 65 20 00
        ds      9,0
        pop     af                                             ;#6294: F1
        call    CALL_CHPUT                                     ;#6295: CD 8F 40
        call    PRINT_INLINE_STRING                            ;#6298: CD 81 5F
        db      ":", 0Dh, 0Ah, "e tecle algo quando pronto", 0  ;#629B: 3A 0D 0A 65 20 74 65 63 6C 65 20 61 6C 67 6F 20 71 75 61 6E 64 6F 20 70 72 6F 6E 74 6F 00
        ds      11,0

SWAP_WAIT_KEY:
        ; Wait for a key, ignoring Ctrl-C, before continuing the swap
        call    READ_KEY_FRESH                                 ;#62C4: CD 61 61
        cp      CHAR_CONTROL_C                                 ;#62C7: FE 03
        jr      z,SWAP_WAIT_KEY                                ;#62C9: 28 F9
        jr      PRINT_CRLF_BIOS                                ;#62CB: 18 03

PRINT_CHAR_CRLF:
        ; Output char in A then CR,LF
        call    CALL_CHPUT                                     ;#62CD: CD 8F 40
PRINT_CRLF_BIOS:
        ; Output CR+LF via the BIOS CHPUT path (CALL_CHPUT), preserving A
        push    af                                             ;#62D0: F5
        ld      a,CHAR_CR                                      ;#62D1: 3E 0D
        call    CALL_CHPUT                                     ;#62D3: CD 8F 40
        ld      a,CHAR_LF                                      ;#62D6: 3E 0A
        call    CALL_CHPUT                                     ;#62D8: CD 8F 40
        pop     af                                             ;#62DB: F1
        ret                                                    ;#62DC: C9

CHECK_STACK_SPACE:
        ; BC = free bytes between (STREND) and SP-100h, HL = STREND; CY+BC=0 if none
        ; SP - 100h headroom probe
        ld      hl,-100h                                       ;#62DD: 21 00 FF
        add     hl,sp                                          ;#62E0: 39
        ld      de,(BIOS_STREND)                               ;#62E1: ED 5B C6 F6
        xor     a                                              ;#62E5: AF
        sbc     hl,de                                          ;#62E6: ED 52
        ld      c,l                                            ;#62E8: 4D
        ld      b,h                                            ;#62E9: 44
        ex      de,hl                                          ;#62EA: EB
        ret     nc                                             ;#62EB: D0
        ld      c,a                                            ;#62EC: 4F
        ld      b,a                                            ;#62ED: 47
        ret                                                    ;#62EE: C9

HPOSD_STUB:
        ; H.POSD hook stub (inc sp x2 / jp 6F1Dh); copied to BIOS_HPOSD at init
        inc     sp                                             ;#62EF: 33
        inc     sp                                             ;#62F0: 33
        jp      HPOSD_OVERLAP_TAIL                             ;#62F1: C3 1D 6F

RBLOAD_STUB_SRC:
        ; ROM master of the RAM-copied BLOAD vector stubs (copied 5C3Fh)
        ld      a,d                                            ;#62F4: 7A
        cp      9                                              ;#62F5: FE 09
        jp      nc,FILES_COLUMN_CHECK                          ;#62F7: D2 C9 6E
        rst     BIOS_CALLF                                     ;#62FA: F7
        db      0                                              ;#62FB: 00
        dw      BLOAD_HANDLER                                  ;#62FC: A7 6A
        push    hl                                             ;#62FE: E5
        jp      RBLOAD_EXIT_BASIC                              ;#62FF: C3 F4 6E
        ld      a,d                                            ;#6302: 7A
        cp      9                                              ;#6303: FE 09
        jp      nc,PREP_WILD_FILE_OP                           ;#6305: D2 95 6E
        rst     BIOS_CALLF                                     ;#6308: F7
        db      0                                              ;#6309: 00
        dw      BSAVE_HANDLER                                  ;#630A: E7 69
        ret                                                    ;#630C: C9

COMPUTE_BACK_PTR:
        ; Relocate a RAM-copied routine (IX=ram_dest-rom_src delta); see DLINK.md
        push    de                                             ;#630D: D5
        ex      de,hl                                          ;#630E: EB
        and     a                                              ;#630F: A7
        sbc     hl,bc                                          ;#6310: ED 42
        push    hl                                             ;#6312: E5
        pop     ix                                             ;#6313: DD E1
        ex      de,hl                                          ;#6315: EB
        pop     de                                             ;#6316: D1
RELOC_FIXUP_LOOP:
        ; Apply each fixup-offset word until the FFFFh terminator
        ld      c,(hl)                                         ;#6317: 4E
        inc     hl                                             ;#6318: 23
        ld      b,(hl)                                         ;#6319: 46
        inc     hl                                             ;#631A: 23
        ld      a,c                                            ;#631B: 79
        and     b                                              ;#631C: A0
        inc     a                                              ;#631D: 3C
        ret     z                                              ;#631E: C8
        push    de                                             ;#631F: D5
        ex      de,hl                                          ;#6320: EB
        add     hl,bc                                          ;#6321: 09
        inc     hl                                             ;#6322: 23
        ld      c,(hl)                                         ;#6323: 4E
        inc     hl                                             ;#6324: 23
        ld      b,(hl)                                         ;#6325: 46
        push    hl                                             ;#6326: E5
        push    ix                                             ;#6327: DD E5
        pop     hl                                             ;#6329: E1
        add     hl,bc                                          ;#632A: 09
        ld      c,l                                            ;#632B: 4D
        ld      b,h                                            ;#632C: 44
        pop     hl                                             ;#632D: E1
        ld      (hl),b                                         ;#632E: 70
        dec     hl                                             ;#632F: 2B
        ld      (hl),c                                         ;#6330: 71
        ex      de,hl                                          ;#6331: EB
        pop     de                                             ;#6332: D1
        jr      RELOC_FIXUP_LOOP                               ;#6333: 18 E2

RELOC_TABLE_DOS_STUB:
        ; Fixup-offset words (FFFF-term) COMPUTE_BACK_PTR applies to the 633Dh RAM stub
        dw      0Ch                                            ;#6335 0C 00
        dw      1Eh                                            ;#6337 1E 00
        dw      2Fh                                            ;#6339 2F 00
        dw      0FFFFh                                         ;#633B FF FF

RST38_FORWARD_STUB:
        ; RST 38h forwarder copied to RAM: CALSLT the main-BIOS 0038h handler
        push    ix                                             ;#633D: DD E5
        push    iy                                             ;#633F: FD E5
        push    hl                                             ;#6341: E5
        push    de                                             ;#6342: D5
        push    bc                                             ;#6343: C5
        push    af                                             ;#6344: F5
        exx                                                    ;#6345: D9
        ex      af,af'                                         ;#6346: 08
        push    af                                             ;#6347: F5
        push    hl                                             ;#6348: E5
        ld      hl,(RST38_SAVED_SP)                            ;#6349: 2A 66 63
        ld      a,l                                            ;#634C: 7D
        or      h                                              ;#634D: B4
        pop     hl                                             ;#634E: E1
        ld      ix,PAGE0_IRQ_VECTOR                            ;#634F: DD 21 38 00
        ld      iy,(BIOS_EXPTBL-1)                             ;#6353: FD 2A C0 FC
        jr      nz,RST38_NESTED                                ;#6357: 20 23
        pop     af                                             ;#6359: F1
        ld      (RST38_SAVED_SP),sp                            ;#635A: ED 73 66 63
        ld      sp,0                                           ;#635E: 31 00 00
        call    BIOS_CALSLT                                    ;#6361: CD 1C 00
        di                                                     ;#6364: F3
        ld      sp,0                                           ;#6365: 31 00 00
        push    hl                                             ;#6368: E5
        ld      hl,0                                           ;#6369: 21 00 00
        ld      (RST38_SAVED_SP),hl                            ;#636C: 22 66 63
        pop     hl                                             ;#636F: E1
RST38_RESTORE_ALT:
        ; Restore the alternate register set, then RESTORE_REGS_RETURN
        ex      af,af'                                         ;#6370: 08
        exx                                                    ;#6371: D9
        pop     af                                             ;#6372: F1
        pop     bc                                             ;#6373: C1
        pop     de                                             ;#6374: D1
RESTORE_REGS_RETURN:
        ; Restore HL/IY/IX, enable interrupts, and return (handler epilogue)
        pop     hl                                             ;#6375: E1
        pop     iy                                             ;#6376: FD E1
        pop     ix                                             ;#6378: DD E1
        ei                                                     ;#637A: FB
        ret                                                    ;#637B: C9

RST38_NESTED:
        ; Re-entrant RST38 (saved SP nonzero): CALSLT without re-saving
        pop     af                                             ;#637C: F1
        call    BIOS_CALSLT                                    ;#637D: CD 1C 00
        jr      RST38_RESTORE_ALT                              ;#6380: 18 EE

DOS_XFER_STUB:
        ; XFER copied to RAM: ENASLT RAM_SLOT_1 page 1, LDIR, restore slot
        push    af                                             ;#6382: F5
        push    hl                                             ;#6383: E5
        push    de                                             ;#6384: D5
        push    bc                                             ;#6385: C5
        call    GET_INTERFACE_CONFIG                           ;#6386: CD 2D 40
        push    af                                             ;#6389: F5
        ld      h,40h                                          ;#638A: 26 40
        ld      a,(RAM_SLOT_1)                                 ;#638C: 3A 42 F3
        call    BIOS_ENASLT                                    ;#638F: CD 24 00
        pop     af                                             ;#6392: F1
        pop     bc                                             ;#6393: C1
        pop     de                                             ;#6394: D1
        pop     hl                                             ;#6395: E1
        ldir                                                   ;#6396: ED B0
        push    hl                                             ;#6398: E5
        push    de                                             ;#6399: D5
        push    bc                                             ;#639A: C5
        ld      h,40h                                          ;#639B: 26 40
        call    BIOS_ENASLT                                    ;#639D: CD 24 00
        pop     bc                                             ;#63A0: C1
        pop     de                                             ;#63A1: D1
        pop     hl                                             ;#63A2: E1
        pop     af                                             ;#63A3: F1
        ret                                                    ;#63A4: C9

DOS_SLOT_STUB:
        ; DOSON/DOSOF copied to RAM: ENASLT page 1 -> RAM_SLOT_1 or BASIC_CALL_MODE
        jr      DOSON_SELECT                                   ;#63A5: 18 06
        push    af                                             ;#63A7: F5
        ld      a,(RAM_SLOT_1)                                 ;#63A8: 3A 42 F3
        jr      DOS_SLOT_ENASLT                                ;#63AB: 18 04

DOSON_SELECT:
        ; DOSON: page in via BASIC_CALL_MODE
        push    af                                             ;#63AD: F5
        ld      a,(BASIC_CALL_MODE)                            ;#63AE: 3A 48 F3
DOS_SLOT_ENASLT:
        ; Shared ENASLT-page-1 then restore-regs tail
        push    hl                                             ;#63B1: E5
        push    de                                             ;#63B2: D5
        push    bc                                             ;#63B3: C5
        ld      h,40h                                          ;#63B4: 26 40
        call    BIOS_ENASLT                                    ;#63B6: CD 24 00
        pop     bc                                             ;#63B9: C1
        pop     de                                             ;#63BA: D1
        pop     hl                                             ;#63BB: E1
        pop     af                                             ;#63BC: F1
        ret                                                    ;#63BD: C9

RELOC_TABLE_READ_SLOT:
        ; Fixup-offset words (FFFF-term) for the READ_SLOT RAM copy (COMPUTE_BACK_PTR)
        dw      0                                              ;#63BE 00 00
        dw      3                                              ;#63C0 03 00
        dw      17h                                            ;#63C2 17 00
        dw      1Ch                                            ;#63C4 1C 00
        dw      22h                                            ;#63C6 22 00
        dw      25h                                            ;#63C8 25 00
        dw      39h                                            ;#63CA 39 00
        dw      3Fh                                            ;#63CC 3F 00
        dw      69h                                            ;#63CE 69 00
        dw      6Ch                                            ;#63D0 6C 00
        dw      7Eh                                            ;#63D2 7E 00
        dw      94h                                            ;#63D4 94 00
        dw      0A8h                                           ;#63D6 A8 00
        dw      0ABh                                           ;#63D8 AB 00
        dw      0BCh                                           ;#63DA BC 00
        dw      10h                                            ;#63DC 10 00
        dw      13h                                            ;#63DE 13 00
        dw      31h                                            ;#63E0 31 00
        dw      34h                                            ;#63E2 34 00
        dw      78h                                            ;#63E4 78 00
        dw      7Bh                                            ;#63E6 7B 00
        dw      0B5h                                           ;#63E8 B5 00
        dw      0B8h                                           ;#63EA B8 00
        dw      126h                                           ;#63EC 26 01
        dw      12Dh                                           ;#63EE 2D 01
        dw      134h                                           ;#63F0 34 01
        dw      141h                                           ;#63F2 41 01
        dw      149h                                           ;#63F4 49 01
        dw      0FFFFh                                         ;#63F6 FF FF

READ_SLOT:
        ; Read byte at (HL) from slot A; primary via F380h trampoline, else subslot
        call    SLOT_DECODE_MASKS                              ;#63F8: CD C6 64
        jp      m,READ_SLOT_EXPANDED                           ;#63FB: FA 08 64
        in      a,(0A8h)                                       ;#63FE: DB A8
        ld      d,a                                            ;#6400: 57
        and     c                                              ;#6401: A1
        or      b                                              ;#6402: B0
        call    BIOS_RDPRIM                                    ;#6403: CD 80 F3
        ld      a,e                                            ;#6406: 7B
        ret                                                    ;#6407: C9

READ_SLOT_EXPANDED:
        ; Expanded-slot read: SELECT_SLOT then READ_SLOT (else READ_SLOT_BYTE shortcut)
        call    CHECK_SLOT_SHORTCUT                            ;#6408: CD 15 65
        jp      z,READ_SLOT_BYTE                               ;#640B: CA 1E 65
        push    hl                                             ;#640E: E5
        call    SELECT_SLOT                                    ;#640F: CD EB 64
        ex      (sp),hl                                        ;#6412: E3
        push    bc                                             ;#6413: C5
        call    READ_SLOT                                      ;#6414: CD F8 63
        jr      SLOT_RESTORE_AND_RET                           ;#6417: 18 21

WRITE_SLOT:
        ; Write E to (HL) in slot A; primary via F385h trampoline, else subslot
        push    de                                             ;#6419: D5
        call    SLOT_DECODE_MASKS                              ;#641A: CD C6 64
        jp      m,WRITE_SLOT_EXPANDED                          ;#641D: FA 29 64
        pop     de                                             ;#6420: D1
        in      a,(0A8h)                                       ;#6421: DB A8
        ld      d,a                                            ;#6423: 57
        and     c                                              ;#6424: A1
        or      b                                              ;#6425: B0
        jp      BIOS_WRPRIM                                    ;#6426: C3 85 F3

WRITE_SLOT_EXPANDED:
        ; Expanded-slot write: SELECT_SLOT then WRITE_SLOT (else WRITE_SLOT_BYTE shortcut)
        call    CHECK_SLOT_SHORTCUT                            ;#6429: CD 15 65
        jp      z,WRITE_SLOT_BYTE                              ;#642C: CA 24 65
        ex      (sp),hl                                        ;#642F: E3
        push    hl                                             ;#6430: E5
        call    SELECT_SLOT                                    ;#6431: CD EB 64
        pop     de                                             ;#6434: D1
        ex      (sp),hl                                        ;#6435: E3
        push    bc                                             ;#6436: C5
        call    WRITE_SLOT                                     ;#6437: CD 19 64
SLOT_RESTORE_AND_RET:
        ; Restore the original subslot via PAGE0_SLOT_STUB_L (SSLOTL) and return
        pop     bc                                             ;#643A: C1
        ex      (sp),hl                                        ;#643B: E3
        push    af                                             ;#643C: F5
        ld      a,b                                            ;#643D: 78
        and     3Fh                                            ;#643E: E6 3F
        or      c                                              ;#6440: B1
        call    PAGE0_SLOT_STUB_L                              ;#6441: CD 46 00
        pop     af                                             ;#6444: F1
        pop     hl                                             ;#6445: E1
        ret                                                    ;#6446: C9
        ex      (sp),hl                                        ;#6447: E3
        push    af                                             ;#6448: F5
        push    de                                             ;#6449: D5
        ld      a,(hl)                                         ;#644A: 7E
        push    af                                             ;#644B: F5
        pop     iy                                             ;#644C: FD E1
        inc     hl                                             ;#644E: 23
        ld      e,(hl)                                         ;#644F: 5E
        inc     hl                                             ;#6450: 23
        ld      d,(hl)                                         ;#6451: 56
        inc     hl                                             ;#6452: 23
        push    de                                             ;#6453: D5
        pop     ix                                             ;#6454: DD E1
        pop     de                                             ;#6456: D1
        pop     af                                             ;#6457: F1
        ex      (sp),hl                                        ;#6458: E3

INTERSLOT_PROLOGUE:
        ; Save regs (EXX/EX AF), AF=IY HL=IX, decode target slot (SLOT_DECODE_MASKS)
        exx                                                    ;#6459: D9
        ex      af,af'                                         ;#645A: 08
        push    iy                                             ;#645B: FD E5
        pop     af                                             ;#645D: F1
        push    ix                                             ;#645E: DD E5
        pop     hl                                             ;#6460: E1
        call    SLOT_DECODE_MASKS                              ;#6461: CD C6 64
        jp      m,CALL_SLOT_EXPANDED                           ;#6464: FA 70 64
        in      a,(0A8h)                                       ;#6467: DB A8
        push    af                                             ;#6469: F5
        and     c                                              ;#646A: A1
        or      b                                              ;#646B: B0
        exx                                                    ;#646C: D9
        jp      BIOS_CLPRIM                                    ;#646D: C3 8C F3

CALL_SLOT_EXPANDED:
        ; Expanded-slot call: SELECT_SLOT then proceed (else CALL_SLOT shortcut)
        call    CHECK_SLOT_SHORTCUT                            ;#6470: CD 15 65
        jp      z,CALL_SLOT                                    ;#6473: CA 2C 65
        call    SELECT_SLOT                                    ;#6476: CD EB 64
        push    af                                             ;#6479: F5
        pop     iy                                             ;#647A: FD E1
        push    hl                                             ;#647C: E5
        push    bc                                             ;#647D: C5
        ld      c,a                                            ;#647E: 4F
        ld      b,0                                            ;#647F: 06 00
        ld      a,l                                            ;#6481: 7D
        and     h                                              ;#6482: A4
        or      d                                              ;#6483: B2
        ld      hl,BIOS_SLTTBL                                 ;#6484: 21 C5 FC
        add     hl,bc                                          ;#6487: 09
        ld      (hl),a                                         ;#6488: 77
        push    hl                                             ;#6489: E5
        ex      af,af'                                         ;#648A: 08
        exx                                                    ;#648B: D9
        call    INTERSLOT_PROLOGUE                             ;#648C: CD 59 64
        exx                                                    ;#648F: D9
        ex      af,af'                                         ;#6490: 08
        pop     hl                                             ;#6491: E1
        pop     bc                                             ;#6492: C1
        pop     de                                             ;#6493: D1
        ld      a,b                                            ;#6494: 78
        and     3Fh                                            ;#6495: E6 3F
        or      c                                              ;#6497: B1
        di                                                     ;#6498: F3
        call    PAGE0_SLOT_STUB_E                              ;#6499: CD 4B 00
        ld      (hl),e                                         ;#649C: 73
        ex      af,af'                                         ;#649D: 08
        exx                                                    ;#649E: D9
        ret                                                    ;#649F: C9

SET_PRIMARY_SLOT:
        ; Set the primary-slot register (A8h) for a page (masks from SLOT_DECODE_MASKS)
        call    SLOT_DECODE_MASKS                              ;#64A0: CD C6 64
        jp      m,SLTTBL_EXPANDED                              ;#64A3: FA AD 64
        in      a,(0A8h)                                       ;#64A6: DB A8
        and     c                                              ;#64A8: A1
        or      b                                              ;#64A9: B0
        out     (0A8h),a                                       ;#64AA: D3 A8
        ret                                                    ;#64AC: C9

SLTTBL_EXPANDED:
        ; Expanded-slot SLTTBL update: SELECT_SLOT first (else UPDATE_SLTTBL shortcut)
        call    CHECK_SLOT_SHORTCUT                            ;#64AD: CD 15 65
        jp      z,UPDATE_SLTTBL                                ;#64B0: CA 41 65
        push    hl                                             ;#64B3: E5
        call    SELECT_SLOT                                    ;#64B4: CD EB 64
        ld      c,a                                            ;#64B7: 4F
        ld      b,0                                            ;#64B8: 06 00
        ld      a,l                                            ;#64BA: 7D
        and     h                                              ;#64BB: A4
        or      d                                              ;#64BC: B2
        ld      hl,BIOS_SLTTBL                                 ;#64BD: 21 C5 FC
        add     hl,bc                                          ;#64C0: 09
        ld      (hl),a                                         ;#64C1: 77
        pop     hl                                             ;#64C2: E1
        ld      a,c                                            ;#64C3: 79
        jr      SET_PRIMARY_SLOT                               ;#64C4: 18 DA

SLOT_DECODE_MASKS:
        ; Build primary/secondary slot bit-masks for an address page (H) and slot id
        di                                                     ;#64C6: F3
        push    af                                             ;#64C7: F5
        ld      a,h                                            ;#64C8: 7C
        rlca                                                   ;#64C9: 07
        rlca                                                   ;#64CA: 07
        and     3                                              ;#64CB: E6 03
        ld      e,a                                            ;#64CD: 5F
        inc     e                                              ;#64CE: 1C
        ld      a,0C0h                                         ;#64CF: 3E C0
SLOT_MASK_ROTATE:
        ; Rotate the C0h mask to the page's primary-slot position
        rlca                                                   ;#64D1: 07
        rlca                                                   ;#64D2: 07
        dec     e                                              ;#64D3: 1D
        jr      nz,SLOT_MASK_ROTATE                            ;#64D4: 20 FB
        ld      e,a                                            ;#64D6: 5F
        cpl                                                    ;#64D7: 2F
        ld      c,a                                            ;#64D8: 4F
        pop     af                                             ;#64D9: F1
        push    af                                             ;#64DA: F5
        and     3                                              ;#64DB: E6 03
        ld      b,a                                            ;#64DD: 47
        inc     b                                              ;#64DE: 04
        ld      a,0ABh                                         ;#64DF: 3E AB
SLOT_MASK_VALUE:
        ; Build the primary-slot select value (0ABh + 55h per slot)
        add     a,55h                                          ;#64E1: C6 55
        djnz    SLOT_MASK_VALUE                                ;#64E3: 10 FC
        ld      d,a                                            ;#64E5: 57
        and     e                                              ;#64E6: A3
        ld      b,a                                            ;#64E7: 47
        pop     af                                             ;#64E8: F1
        and     a                                              ;#64E9: A7
        ret                                                    ;#64EA: C9

SELECT_SLOT:
        ; Map slot id (A) into address page (D): set primary (A8h) + secondary (FFFFh)
        push    af                                             ;#64EB: F5
        ld      a,d                                            ;#64EC: 7A
        and     0C0h                                           ;#64ED: E6 C0
        ld      c,a                                            ;#64EF: 4F
        pop     af                                             ;#64F0: F1
        push    af                                             ;#64F1: F5
        ld      d,a                                            ;#64F2: 57
        in      a,(0A8h)                                       ;#64F3: DB A8
        ld      b,a                                            ;#64F5: 47
        and     3Fh                                            ;#64F6: E6 3F
        or      c                                              ;#64F8: B1
        push    af                                             ;#64F9: F5
        ld      a,d                                            ;#64FA: 7A
        rrca                                                   ;#64FB: 0F
        rrca                                                   ;#64FC: 0F
        and     3                                              ;#64FD: E6 03
        ld      d,a                                            ;#64FF: 57
        inc     d                                              ;#6500: 14
        ld      a,0ABh                                         ;#6501: 3E AB
SLOT_SEC_VALUE:
        ; Build the secondary-slot select value (0ABh + 55h per slot)
        add     a,55h                                          ;#6503: C6 55
        dec     d                                              ;#6505: 15
        jr      nz,SLOT_SEC_VALUE                              ;#6506: 20 FB
        and     e                                              ;#6508: A3
        ld      d,a                                            ;#6509: 57
        ld      a,e                                            ;#650A: 7B
        cpl                                                    ;#650B: 2F
        ld      h,a                                            ;#650C: 67
        pop     af                                             ;#650D: F1
        call    PAGE_IN_SLOT                                   ;#650E: CD 5C 65
        pop     af                                             ;#6511: F1
        and     3                                              ;#6512: E6 03
        ret                                                    ;#6514: C9

CHECK_SLOT_SHORTCUT:
        ; Z if a direct slot read (READ_SLOT_BYTE) suffices: D=0 and page E=3
        inc     d                                              ;#6515: 14
        dec     d                                              ;#6516: 15
        ret     nz                                             ;#6517: C0
        ld      b,a                                            ;#6518: 47
        ld      a,e                                            ;#6519: 7B
        cp      3                                              ;#651A: FE 03
        ld      a,b                                            ;#651C: 78
        ret                                                    ;#651D: C9

READ_SLOT_BYTE:
        ; Expanded-slot read: SELECT_SUBSLOT, ld e,(hl), then restore slot
        call    SELECT_SUBSLOT                                 ;#651E: CD 49 65
        ld      e,(hl)                                         ;#6521: 5E
        jr      CALL_SLOT_AB                                   ;#6522: 18 05

WRITE_SLOT_BYTE:
        ; Expanded-slot write: pop E, SELECT_SUBSLOT, ld (hl),e, then restore slot
        pop     de                                             ;#6524: D1
        call    SELECT_SUBSLOT                                 ;#6525: CD 49 65
        ld      (hl),e                                         ;#6528: 73
CALL_SLOT_AB:
        ; CALL_SLOT entry preset with A=B
        ld      a,b                                            ;#6529: 78
        jr      RESTORE_SUBSLOT                                ;#652A: 18 2B

CALL_SLOT:
        ; Inter-slot call: select target slot, call via F398h trampoline, restore slot
        call    UPDATE_SLTTBL                                  ;#652C: CD 41 65
        push    hl                                             ;#652F: E5
        push    bc                                             ;#6530: C5
        ex      af,af'                                         ;#6531: 08
        exx                                                    ;#6532: D9
        call    BIOS_CLPRM1                                    ;#6533: CD 98 F3
        exx                                                    ;#6536: D9
        ex      af,af'                                         ;#6537: 08
        pop     bc                                             ;#6538: C1
        call    CALL_SLOT_AB                                   ;#6539: CD 29 65
        pop     hl                                             ;#653C: E1
        ld      (hl),b                                         ;#653D: 70
        ex      af,af'                                         ;#653E: 08
        exx                                                    ;#653F: D9
        ret                                                    ;#6540: C9

UPDATE_SLTTBL:
        ; Select the subslot (SELECT_SUBSLOT) and mirror it into SLTTBL (FCC5h)
        call    SELECT_SUBSLOT                                 ;#6541: CD 49 65
        ld      hl,BIOS_SLTTBL                                 ;#6544: 21 C5 FC
        ld      (hl),d                                         ;#6547: 72
        ret                                                    ;#6548: C9

SELECT_SUBSLOT:
        ; Update the secondary-slot register (FFFFh) bits for the target page
        rrca                                                   ;#6549: 0F
        rrca                                                   ;#654A: 0F
        and     3                                              ;#654B: E6 03
        ld      d,a                                            ;#654D: 57
        ld      a,(SUBSLOT_SELECT)                             ;#654E: 3A FF FF
        cpl                                                    ;#6551: 2F
        ld      b,a                                            ;#6552: 47
        and     0FCh                                           ;#6553: E6 FC
        or      d                                              ;#6555: B2
        ld      d,a                                            ;#6556: 57
RESTORE_SUBSLOT:
        ; Restore the subslot register (SUBSLOT_SELECT) and return E
        ld      (SUBSLOT_SELECT),a                             ;#6557: 32 FF FF
        ld      a,e                                            ;#655A: 7B
        ret                                                    ;#655B: C9

PAGE_IN_SLOT:
        ; SSLOT/SSLOTL/SSLOTE slot-switch helpers (003Bh/0046h/004Bh); A8h + FFFFh regs
        out     (0A8h),a                                       ;#655C: D3 A8
        ld      a,(SUBSLOT_SELECT)                             ;#655E: 3A FF FF
        cpl                                                    ;#6561: 2F
        ld      l,a                                            ;#6562: 6F
        and     h                                              ;#6563: A4
        or      d                                              ;#6564: B2
        jr      RESTORE_SLOT_REGS                              ;#6565: 18 08
        out     (0A8h),a                                       ;#6567: D3 A8
        ld      a,l                                            ;#6569: 7D
        jr      RESTORE_SLOT_REGS                              ;#656A: 18 03
        out     (0A8h),a                                       ;#656C: D3 A8
        ld      a,e                                            ;#656E: 7B

RESTORE_SLOT_REGS:
        ; Restore SUBSLOT_SELECT and the primary-slot register (port A8h), then return
        ld      (SUBSLOT_SELECT),a                             ;#656F: 32 FF FF
        ld      a,b                                            ;#6572: 78
        out     (0A8h),a                                       ;#6573: D3 A8
        ret                                                    ;#6575: C9

STATEMENT_HANDLER:
        ; Expansion-BASIC statement handler (disk BASIC CALLs)
        ; Original label: $$BASI, STATEM
        ld      a,(BIOS_HGETP)                                 ;#6576: 3A 4E FE
        cp      0C9h                                           ;#6579: FE C9
        scf                                                    ;#657B: 37
        ret     z                                              ;#657C: C8
        push    hl                                             ;#657D: E5
        call    GET_INTERFACE_CONFIG                           ;#657E: CD 2D 40
        ld      hl,BASIC_CALL_MODE                             ;#6581: 21 48 F3
        cp      (hl)                                           ;#6584: BE
        jr      nz,STMT_NOT_OURS                               ;#6585: 20 26
        ld      hl,STATEMENT_TABLE                             ;#6587: 21 B1 65
STMT_MATCH_ENTRY:
        ; Compare PROCNM against the next CALL-table entry name
        ld      de,BIOS_PROCNM                                 ;#658A: 11 89 FD
STMT_MATCH_LOOP:
        ; Compare the statement name char by char
        ld      a,(de)                                         ;#658D: 1A
        cp      (hl)                                           ;#658E: BE
        inc     de                                             ;#658F: 13
        inc     hl                                             ;#6590: 23
        jr      nz,STMT_SKIP_NAME_TEST                         ;#6591: 20 10
        and     a                                              ;#6593: A7
        jr      nz,STMT_MATCH_LOOP                             ;#6594: 20 F7
        ld      a,(hl)                                         ;#6596: 7E
        inc     hl                                             ;#6597: 23
        ld      h,(hl)                                         ;#6598: 66
        ld      l,a                                            ;#6599: 6F
        ex      (sp),hl                                        ;#659A: E3
        call    READ_CUR_CHAR                                  ;#659B: CD DA 72
        scf                                                    ;#659E: 37
        ccf                                                    ;#659F: 3F
        ret                                                    ;#65A0: C9

STMT_SKIP_NAME_LOOP:
        ; Advance to the next byte of the mismatched name
        inc     hl                                             ;#65A1: 23
        ld      a,(hl)                                         ;#65A2: 7E
STMT_SKIP_NAME_TEST:
        ; Test for the name terminator (entry on mismatch)
        and     a                                              ;#65A3: A7
        jr      nz,STMT_SKIP_NAME_LOOP                         ;#65A4: 20 FB
        inc     hl                                             ;#65A6: 23
        inc     hl                                             ;#65A7: 23
        inc     hl                                             ;#65A8: 23
        ld      a,(hl)                                         ;#65A9: 7E
        and     a                                              ;#65AA: A7
        jr      nz,STMT_MATCH_ENTRY                            ;#65AB: 20 DD
STMT_NOT_OURS:
        ; No match: chain to the next CALL handler (ENTRY_CALL_VERIFY)
        pop     hl                                             ;#65AD: E1
        ; Original label: -OEMSTA at 65AFh (overlapping entry)
        jp      ENTRY_CALL_VERIFY                              ;#65AE: C3 B0 74

STATEMENT_TABLE:
        ; CALL-dispatch table: "SYSTEM" name + dw handler
        ; Disk-BASIC CALL dispatch table, walked by STATEMENT_HANDLER against
        ; PROCNM (the parsed statement name). Each record is a NUL-terminated name
        ; followed by a 2-byte handler address; an empty name (00h) ends the table.
        ; Entries: "SYSTEM" -> CALL_SYSTEM (65C4h), "FORMAT" -> CALL_FORMAT (65DCh).
        db      "SYSTEM", 0                                    ;#65B1: 53 59 53 54 45 4D 00
        dw      CALL_SYSTEM                                    ;#65B8: C4 65
        db      "FORMAT", 0                                    ;#65BA: 46 4F 52 4D 41 54 00
        dw      CALL_FORMAT                                    ;#65C1: DC 65
        db      0                                              ;#65C3: 00

CALL_SYSTEM:
        ; CALL SYSTEM handler — leave BASIC, hand off to the system
        ret     nz                                             ;#65C4: C0
        ld      a,(DOS_FLAG)                                   ;#65C5: 3A 46 F3
        and     a                                              ;#65C8: A7
        jp      z,RAISE_ERR_ILLEGAL_FUNCTION_CALL              ;#65C9: CA 15 73
        ld      ix,BASIC_CLOSE_BUFFERS                         ;#65CC: DD 21 1C 6C
        call    CALL_BASIC                                     ;#65D0: CD 1E 73
        call    BIOS_TOTEXT                                    ;#65D3: CD D2 00
        call    BIOS_ERAFNK                                    ;#65D6: CD CC 00
        jp      DOS_REBOOT                                     ;#65D9: C3 11 5A

CALL_FORMAT:
        ; CALL FORMAT handler — invoke the disk formatter (60ACh)
        push    hl                                             ;#65DC: E5
        call    z,FORMAT_COMMAND                               ;#65DD: CC AC 60
        pop     hl                                             ;#65E0: E1
        and     a                                              ;#65E1: A7
        ret                                                    ;#65E2: C9

RESOLVE_DRIVE_ARG:
        ; Return drive number (D-1), or DEFAULT_DRIVE when D=0
        ld      a,d                                            ;#65E3: 7A
RESOLVE_DRIVE_A:
        ; Drive in A: return A-1 if set, else DEFAULT_DRIVE (F247h)
        dec     a                                              ;#65E4: 3D
        ret     p                                              ;#65E5: F0
        ld      a,(DEFAULT_DRIVE)                              ;#65E6: 3A 47 F2
        ret                                                    ;#65E9: C9

SCAN_FILE_TABLE:
        ; Walk the disk-BASIC file/buffer table (BIOS_FILTAB) for the drive's entry
        push    hl                                             ;#65EA: E5
        push    de                                             ;#65EB: D5
        push    bc                                             ;#65EC: C5
        call    RESOLVE_DRIVE_ARG                              ;#65ED: CD E3 65
        ld      c,a                                            ;#65F0: 4F
        ld      hl,(BIOS_FILTAB)                               ;#65F1: 2A 60 F8
        ld      a,(BIOS_MAXFIL)                                ;#65F4: 3A 5F F8
SCAN_FILE_LOOP:
        ; Loop over each file/buffer-table entry
        push    af                                             ;#65F7: F5
        ld      e,(hl)                                         ;#65F8: 5E
        inc     hl                                             ;#65F9: 23
        ld      d,(hl)                                         ;#65FA: 56
        inc     hl                                             ;#65FB: 23
        push    hl                                             ;#65FC: E5
        ex      de,hl                                          ;#65FD: EB
        ld      a,(hl)                                         ;#65FE: 7E
        and     a                                              ;#65FF: A7
        jr      z,DRIVE_WALK_NEXT                              ;#6600: 28 2C
        inc     hl                                             ;#6602: 23
        inc     hl                                             ;#6603: 23
        inc     hl                                             ;#6604: 23
        inc     hl                                             ;#6605: 23
        ld      a,(hl)                                         ;#6606: 7E
        cp      9                                              ;#6607: FE 09
        jr      nc,DRIVE_WALK_NEXT                             ;#6609: 30 23
        dec     hl                                             ;#660B: 2B
        dec     hl                                             ;#660C: 2B
        ld      d,(hl)                                         ;#660D: 56
        dec     hl                                             ;#660E: 2B
        ld      e,(hl)                                         ;#660F: 5E
        ld      a,(de)                                         ;#6610: 1A
        call    RESOLVE_DRIVE_A                                ;#6611: CD E4 65
        cp      c                                              ;#6614: B9
        jr      nz,DRIVE_WALK_NEXT                             ;#6615: 20 17
        inc     de                                             ;#6617: 13
        ex      de,hl                                          ;#6618: EB
        ld      de,BIOS_FILNAM                                 ;#6619: 11 66 F8
        ld      b,0Bh                                          ;#661C: 06 0B
SCAN_FILE_NAME_LOOP:
        ; Compare the filename, honoring '?' wildcard bytes (3Fh)
        ld      a,(de)                                         ;#661E: 1A
        cp      3Fh                                            ;#661F: FE 3F
        jr      z,SCAN_FILE_NAME_NEXT                          ;#6621: 28 03
        cp      (hl)                                           ;#6623: BE
        jr      nz,DRIVE_WALK_NEXT                             ;#6624: 20 08
SCAN_FILE_NAME_NEXT:
        ; Advance to the next filename char
        inc     de                                             ;#6626: 13
        inc     hl                                             ;#6627: 23
        djnz    SCAN_FILE_NAME_LOOP                            ;#6628: 10 F4
        pop     hl                                             ;#662A: E1
        pop     hl                                             ;#662B: E1
        jr      CALLBACK_EPILOGUE_KEEP_A                       ;#662C: 18 72

DRIVE_WALK_NEXT:
        ; Restore regs and continue the file/buffer-table walk (SCAN_FILE_TABLE loop)
        pop     hl                                             ;#662E: E1
        pop     af                                             ;#662F: F1
        dec     a                                              ;#6630: 3D
        jp      p,SCAN_FILE_LOOP                               ;#6631: F2 F7 65
        jr      CALLBACK_EPILOGUE_KEEP_A                       ;#6634: 18 6A

FIND_FILE_ENTRY:
        ; Set WORK_FCB (drive=D, name via SET_FCB_NAME) and SEARCH_FILE for it
        push    hl                                             ;#6636: E5
        push    de                                             ;#6637: D5
        push    bc                                             ;#6638: C5
        ld      a,d                                            ;#6639: 7A
        ld      (WORK_FCB),a                                   ;#663A: 32 68 F5
        call    SET_FCB_NAME                                   ;#663D: CD 57 66
        call    SEARCH_FILE                                    ;#6640: CD 45 66
        jr      CALLBACK_EPILOGUE_KEEP_A                       ;#6643: 18 5B

SEARCH_FILE:
        ; Search for the WORK_FCB file via BDOS_SEARCH_FIRST (DTA at F5B2h)
        ld      hl,DIR_SEARCH_DTA                              ;#6645: 21 B2 F5
        ld      (DTA_POINTER),hl                               ;#6648: 22 3D F2
        ld      de,WORK_FCB                                    ;#664B: 11 68 F5
        xor     a                                              ;#664E: AF
        ld      (WORK_FCB_EXTENT),a                            ;#664F: 32 74 F5
        call    BDOS_SEARCH_FIRST                              ;#6652: CD B8 4F
        inc     a                                              ;#6655: 3C
        ret                                                    ;#6656: C9

SET_FCB_NAME:
        ; Copy the 11-byte filename (F866h) into the WORK_FCB name field
        ld      de,WORK_FCB_NAME                               ;#6657: 11 69 F5
COPY_FILENAME_TO:
        ; Copy the 11-byte BIOS_FILNAM (F866h) into the FCB name field at DE
        ld      hl,BIOS_FILNAM                                 ;#665A: 21 66 F8
        ld      bc,0Bh                                         ;#665D: 01 0B 00
        ldir                                                   ;#6660: ED B0
        ret                                                    ;#6662: C9

WRITE_IX_TO_FRAME:
        ; Store IX into the BASIC caller's saved-register slot in the call frame
        ; When MSX-BASIC invokes the disk ROM's STATEMENT/DEVICE handler via an
        ; inter-slot call, the caller's registers and return address sit on the
        ; stack. `BASIC_CALL_MODE` (F348h) records which handler path was taken, so
        ; these routines pick the right frame offset (SP+10h vs SP+18h) to read the
        ; saved text pointer (READ_BASIC_FRAME_DE), hand a result back
        ; (WRITE_IX_TO_FRAME), or redirect the return (PATCH_FRAME_RETURN).
        ei                                                     ;#6663: FB
        push    hl                                             ;#6664: E5
        push    de                                             ;#6665: D5
        push    bc                                             ;#6666: C5
        push    af                                             ;#6667: F5
        ld      a,(BASIC_CALL_MODE)                            ;#6668: 3A 48 F3
        add     a,a                                            ;#666B: 87
        ld      hl,10h                                         ;#666C: 21 10 00
        jr      nc,FRAME_IX_SLOT                               ;#666F: 30 02
        ld      l,18h                                          ;#6671: 2E 18
FRAME_IX_SLOT:
        ; SP-relative frame slot for the IX store (mode-dependent +10h/+18h)
        add     hl,sp                                          ;#6673: 39
        push    ix                                             ;#6674: DD E5
        pop     bc                                             ;#6676: C1
        ld      (hl),c                                         ;#6677: 71
        inc     hl                                             ;#6678: 23
        ld      (hl),b                                         ;#6679: 70
        ld      hl,0Ah                                         ;#667A: 21 0A 00
        add     hl,sp                                          ;#667D: 39
        ex      de,hl                                          ;#667E: EB
        jr      FRAME_SWAP_CHECK                               ;#667F: 18 0C

FRAME_SWAP_SETUP:
        ; Load the swap count (from IY) for the text-ptr move
        push    iy                                             ;#6681: FD E5
        pop     bc                                             ;#6683: C1
FRAME_SWAP_LOOP:
        ; Swap B bytes between the frame text-ptr and (DE)
        ld      c,(hl)                                         ;#6684: 4E
        ld      a,(de)                                         ;#6685: 1A
        ld      (hl),a                                         ;#6686: 77
        ld      a,c                                            ;#6687: 79
        ld      (de),a                                         ;#6688: 12
        inc     hl                                             ;#6689: 23
        inc     de                                             ;#668A: 13
        djnz    FRAME_SWAP_LOOP                                ;#668B: 10 F7
FRAME_SWAP_CHECK:
        ; Recompute the frame bound; loop if more bytes remain
        ld      a,(BASIC_CALL_MODE)                            ;#668D: 3A 48 F3
        add     a,a                                            ;#6690: 87
        ld      hl,12h                                         ;#6691: 21 12 00
        jr      nc,FRAME_BOUND_ADDR                            ;#6694: 30 02
        ld      l,1Ah                                          ;#6696: 2E 1A
FRAME_BOUND_ADDR:
        ; Form the frame text-ptr bound address (+12h/+1Ah)
        add     hl,sp                                          ;#6698: 39
        ld      a,e                                            ;#6699: 7B
        sub     l                                              ;#669A: 95
        ld      a,d                                            ;#669B: 7A
        sbc     a,h                                            ;#669C: 9C
        jr      c,FRAME_SWAP_SETUP                             ;#669D: 38 E2
CALLBACK_EPILOGUE:
        ; Restore AF/BC/DE/HL and return (device-callback epilogue)
        pop     af                                             ;#669F: F1
CALLBACK_EPILOGUE_KEEP_A:
        ; Restore BC/DE/HL and return, keeping AF (entry skipping the pop af)
        pop     bc                                             ;#66A0: C1
        pop     de                                             ;#66A1: D1
        pop     hl                                             ;#66A2: E1
        ret                                                    ;#66A3: C9

BASIC_GETPTR:
        ; H.GETP hook handler (GETPTR): locate the FCB for GET/PUT
        ld      ix,RESUME_TO_BASIC                             ;#66A4: DD 21 8B F3
        ld      iy,200h                                        ;#66A8: FD 21 00 02
        call    WRITE_IX_TO_FRAME                              ;#66AC: CD 63 66
        pop     hl                                             ;#66AF: E1
        ld      a,(hl)                                         ;#66B0: 7E
        and     a                                              ;#66B1: A7
        ret                                                    ;#66B2: C9

BASIC_NOFOR:
        ; H.NOFO hook handler (NOFOR): OPEN statement
        ei                                                     ;#66B3: FB
        ld      bc,100h                                        ;#66B4: 01 00 01
        ld      (RECORD_SIZE),bc                               ;#66B7: ED 43 3D F3
        call    READ_CUR_CHAR                                  ;#66BB: CD DA 72
        ld      a,e                                            ;#66BE: 7B
        ret     z                                              ;#66BF: C8
        push    af                                             ;#66C0: F5
        push    hl                                             ;#66C1: E5
        ld      a,(BASIC_CALL_MODE)                            ;#66C2: 3A 48 F3
        add     a,a                                            ;#66C5: 87
        ld      hl,0Ch                                         ;#66C6: 21 0C 00
        jr      nc,NOFOR_FRAME_SLOT                            ;#66C9: 30 02
        ld      l,14h                                          ;#66CB: 2E 14
NOFOR_FRAME_SLOT:
        ; SP-relative frame slot for the OPEN file-mode byte (+0Ch/+14h)
        add     hl,sp                                          ;#66CD: 39
        ld      a,(hl)                                         ;#66CE: 7E
        cp      4                                              ;#66CF: FE 04
        jp      nz,RAISE_ERR_SYNTAX_ERROR                      ;#66D1: C2 18 73
        inc     hl                                             ;#66D4: 23
        ld      a,(hl)                                         ;#66D5: 7E
        cp      9                                              ;#66D6: FE 09
        jp      nc,RAISE_ERR_SYNTAX_ERROR                      ;#66D8: D2 18 73
        pop     hl                                             ;#66DB: E1
        call    REQUIRE_DELIM                                  ;#66DC: CD D0 72
        db      TOKEN_BASIC_FN_PREFIX ; REQUIRE_DELIM inline token ;#66DF: FF
        call    REQUIRE_DELIM                                  ;#66E0: CD D0 72
        db      TOKEN_BASIC_CLEAR ; REQUIRE_DELIM inline token ;#66E3: 92
        call    REQUIRE_DELIM                                  ;#66E4: CD D0 72
        db      TOKEN_BASIC_EQ ; REQUIRE_DELIM inline token    ;#66E7: EF
        ld      ix,BASIC_EVAL_INT_ARG                          ;#66E8: DD 21 56 47
        call    CALL_BASIC                                     ;#66EC: CD 1E 73
        dec     de                                             ;#66EF: 1B
        inc     d                                              ;#66F0: 14
        dec     d                                              ;#66F1: 15
        jp      nz,RAISE_ERR_ILLEGAL_FUNCTION_CALL             ;#66F2: C2 15 73
        inc     de                                             ;#66F5: 13
        ld      (RECORD_SIZE),de                               ;#66F6: ED 53 3D F3
        pop     af                                             ;#66FA: F1
        ret                                                    ;#66FB: C9

BASIC_NULOPN:
        ; H.NULO hook handler (NULOPN): OPEN statement (null device)
        ei                                                     ;#66FC: FB
        ret     nc                                             ;#66FD: D0
        ld      ix,RESUME_TO_BASIC                             ;#66FE: DD 21 8B F3
        ld      iy,400h                                        ;#6702: FD 21 00 04
        call    WRITE_IX_TO_FRAME                              ;#6706: CD 63 66
        call    VALIDATE_NAME_NO_WILD                          ;#6709: CD A9 6F
        call    SCAN_FILE_TABLE                                ;#670C: CD EA 65
        jp      z,RAISE_ERR_FILE_ALREADY_OPEN                  ;#670F: CA 09 73
        ld      (BIOS_PTRFIL),hl                               ;#6712: 22 64 F8
        ld      a,e                                            ;#6715: 7B
        cp      4                                              ;#6716: FE 04
        jr      z,OPEN_ALLOC_FCB                               ;#6718: 28 07
        ld      bc,1                                           ;#671A: 01 01 00
        ld      (RECORD_SIZE),bc                               ;#671D: ED 43 3D F3
OPEN_ALLOC_FCB:
        ; Allocate the file's FCB block (bounds-check against MAX_FILES)
        pop     af                                             ;#6721: F1
        push    af                                             ;#6722: F5
        push    hl                                             ;#6723: E5
        push    de                                             ;#6724: D5
        ld      hl,MAX_FILES                                   ;#6725: 21 45 F3
        cp      (hl)                                           ;#6728: BE
        jp      nc,RAISE_ERR_BAD_FILE_NUMBER                   ;#6729: D2 0C 73
        ld      bc,25h                                         ;#672C: 01 25 00
        ld      e,a                                            ;#672F: 5F
        ld      d,b                                            ;#6730: 50
        ld      hl,(FCB_BASE_PTR)                              ;#6731: 2A 53 F3
        call    MUL16_ADD                                      ;#6734: CD 1C 49
        xor     a                                              ;#6737: AF
        ld      hl,0Ch                                         ;#6738: 21 0C 00
        add     hl,bc                                          ;#673B: 09
        ld      (hl),a                                         ;#673C: 77
        pop     de                                             ;#673D: D1
        pop     hl                                             ;#673E: E1
        inc     hl                                             ;#673F: 23
        ld      (hl),c                                         ;#6740: 71
        inc     hl                                             ;#6741: 23
        ld      (hl),b                                         ;#6742: 70
        inc     hl                                             ;#6743: 23
        ld      (hl),a                                         ;#6744: 77
        inc     hl                                             ;#6745: 23
        ld      (hl),d                                         ;#6746: 72
        inc     hl                                             ;#6747: 23
        inc     hl                                             ;#6748: 23
        ld      (hl),a                                         ;#6749: 77
        call    FIND_FILE_ENTRY                                ;#674A: CD 36 66
        push    bc                                             ;#674D: C5
        push    de                                             ;#674E: D5
        ld      a,d                                            ;#674F: 7A
        ld      (bc),a                                         ;#6750: 02
        ld      e,c                                            ;#6751: 59
        ld      d,b                                            ;#6752: 50
        inc     de                                             ;#6753: 13
        call    COPY_FILENAME_TO                               ;#6754: CD 5A 66
        pop     de                                             ;#6757: D1
        pop     bc                                             ;#6758: C1
        ld      a,e                                            ;#6759: 7B
        jr      nz,OPEN_DISPATCH_MODE                          ;#675A: 20 1C
        and     86h                                            ;#675C: E6 86
        jp      z,RAISE_ERR_FILE_NOT_FOUND                     ;#675E: CA 12 73
OPEN_CREATE_FILE:
        ; Create the file (OUTPUT/APPEND modes) via BDOS_CREATE
        push    de                                             ;#6761: D5
        push    bc                                             ;#6762: C5
        ld      e,c                                            ;#6763: 59
        ld      d,b                                            ;#6764: 50
        call    BDOS_CREATE                                    ;#6765: CD 1D 46
        and     a                                              ;#6768: A7
        jp      nz,RAISE_ERR_TOO_MANY_FILES                    ;#6769: C2 AB 71
        pop     hl                                             ;#676C: E1
        call    INIT_FILE_FCB                                  ;#676D: CD FE 67
        pop     de                                             ;#6770: D1
        ld      hl,(BIOS_PTRFIL)                               ;#6771: 2A 64 F8
        ld      (hl),e                                         ;#6774: 73
OPEN_DONE:
        ; OPEN finished: restore regs and return
        pop     af                                             ;#6775: F1
        pop     hl                                             ;#6776: E1
        ret                                                    ;#6777: C9

OPEN_DISPATCH_MODE:
        ; Dispatch by open mode (INPUT/OUTPUT/APPEND/RANDOM)
        cp      8                                              ;#6778: FE 08
        jr      z,OPEN_APPEND                                  ;#677A: 28 45
        cp      2                                              ;#677C: FE 02
        jr      z,OPEN_CREATE_FILE                             ;#677E: 28 E1
        cp      80h                                            ;#6780: FE 80
        jr      z,OPEN_CREATE_FILE                             ;#6782: 28 DD
        push    de                                             ;#6784: D5
        push    bc                                             ;#6785: C5
        ld      e,c                                            ;#6786: 59
        ld      d,b                                            ;#6787: 50
        call    BDOS_OPEN                                      ;#6788: CD 62 44
        pop     hl                                             ;#678B: E1
        call    INIT_FILE_FCB                                  ;#678C: CD FE 67
        pop     de                                             ;#678F: D1
        ld      hl,(BIOS_PTRFIL)                               ;#6790: 2A 64 F8
        ld      (hl),e                                         ;#6793: 73
        ld      a,e                                            ;#6794: 7B
        cp      4                                              ;#6795: FE 04
        jr      z,OPEN_DONE                                    ;#6797: 28 DC
        push    hl                                             ;#6799: E5
        ld      hl,BIOS_FLBMEM                                 ;#679A: 21 AE FC
        xor     a                                              ;#679D: AF
        cp      (hl)                                           ;#679E: BE
        ld      (hl),a                                         ;#679F: 77
        pop     hl                                             ;#67A0: E1
        jr      nz,OPEN_DONE                                   ;#67A1: 20 D2
        ld      bc,6                                           ;#67A3: 01 06 00
        add     hl,bc                                          ;#67A6: 09
        push    hl                                             ;#67A7: E5
        ld      (hl),0FFh                                      ;#67A8: 36 FF
        ld      hl,(BIOS_PTRFIL)                               ;#67AA: 2A 64 F8
        call    READ_FILE_CHAR                                 ;#67AD: CD 2A 68
        pop     hl                                             ;#67B0: E1
        dec     hl                                             ;#67B1: 2B
        dec     hl                                             ;#67B2: 2B
        dec     hl                                             ;#67B3: 2B
        ld      (hl),a                                         ;#67B4: 77
        cp      0FFh                                           ;#67B5: FE FF
        jr      nz,OPEN_DONE                                   ;#67B7: 20 BC
        inc     hl                                             ;#67B9: 23
        inc     hl                                             ;#67BA: 23
        inc     hl                                             ;#67BB: 23
        inc     hl                                             ;#67BC: 23
        ld      (hl),80h                                       ;#67BD: 36 80
OPEN_FINISH:
        ; Relay to OPEN_DONE after RANDOM-mode setup
        jr      OPEN_DONE                                      ;#67BF: 18 B4

OPEN_APPEND:
        ; APPEND mode: open then seek to end-of-file
        push    bc                                             ;#67C1: C5
        ld      e,c                                            ;#67C2: 59
        ld      d,b                                            ;#67C3: 50
        call    BDOS_OPEN                                      ;#67C4: CD 62 44
        pop     hl                                             ;#67C7: E1
        push    hl                                             ;#67C8: E5
        call    INIT_FILE_FCB                                  ;#67C9: CD FE 67
        ld      hl,(BIOS_PTRFIL)                               ;#67CC: 2A 64 F8
        ld      (hl),1                                         ;#67CF: 36 01
        ld      bc,6                                           ;#67D1: 01 06 00
        add     hl,bc                                          ;#67D4: 09
        ld      (hl),0FFh                                      ;#67D5: 36 FF
        ld      hl,(BIOS_PTRFIL)                               ;#67D7: 2A 64 F8
OPEN_APPEND_SCAN:
        ; Read to end-of-file for append positioning
        push    hl                                             ;#67DA: E5
        call    READ_FILE_CHAR                                 ;#67DB: CD 2A 68
        pop     hl                                             ;#67DE: E1
        jr      nc,OPEN_APPEND_SCAN                            ;#67DF: 30 F9
        ld      (hl),2                                         ;#67E1: 36 02
        pop     hl                                             ;#67E3: E1
        ld      bc,21h                                         ;#67E4: 01 21 00
        add     hl,bc                                          ;#67E7: 09
        ld      c,4                                            ;#67E8: 0E 04
        push    hl                                             ;#67EA: E5
        scf                                                    ;#67EB: 37
OPEN_APPEND_FIXUP:
        ; Adjust the 4-byte file position after the EOF scan
        ld      a,(hl)                                         ;#67EC: 7E
        sbc     a,b                                            ;#67ED: 98
        ld      (hl),a                                         ;#67EE: 77
        inc     hl                                             ;#67EF: 23
        dec     c                                              ;#67F0: 0D
        jr      nz,OPEN_APPEND_FIXUP                           ;#67F1: 20 F9
        pop     hl                                             ;#67F3: E1
        inc     c                                              ;#67F4: 0C
        jr      nc,OPEN_APPEND_PAD                             ;#67F5: 30 02
        ld      c,4                                            ;#67F7: 0E 04
OPEN_APPEND_PAD:
        ; Fill the record buffer and finish
        call    FILL_HL_BYTES                                  ;#67F9: CD 13 68
        jr      OPEN_FINISH                                    ;#67FC: 18 C1

INIT_FILE_FCB:
        ; Init the freshly opened FCB block/record fields (record size from F33D)
        ld      bc,0Ch                                         ;#67FE: 01 0C 00
        add     hl,bc                                          ;#6801: 09
        ld      (hl),b                                         ;#6802: 70
        inc     hl                                             ;#6803: 23
        ld      (hl),b                                         ;#6804: 70
        inc     hl                                             ;#6805: 23
        ld      bc,(RECORD_SIZE)                               ;#6806: ED 4B 3D F3
        ld      (hl),c                                         ;#680A: 71
        inc     hl                                             ;#680B: 23
        ld      (hl),b                                         ;#680C: 70
        ld      bc,11h                                         ;#680D: 01 11 00
        add     hl,bc                                          ;#6810: 09
        ld      c,5                                            ;#6811: 0E 05
FILL_HL_BYTES:
        ; Fill C bytes at (HL) with the byte in B
        ld      (hl),b                                         ;#6813: 70
        inc     hl                                             ;#6814: 23
        dec     c                                              ;#6815: 0D
        jr      nz,FILL_HL_BYTES                               ;#6816: 20 FB
        ret                                                    ;#6818: C9

DEVICE_READ_CHAR:
        ; Sequential input: read one char from the open file via READ_FILE_CHAR (INDSKC)
        ; Original label: INDSKC
        ld      ix,RESUME_TO_BASIC                             ;#6819: DD 21 8B F3
        ld      iy,600h                                        ;#681D: FD 21 00 06
        call    WRITE_IX_TO_FRAME                              ;#6821: CD 63 66
        call    READ_FILE_CHAR                                 ;#6824: CD 2A 68
        jp      CALLBACK_EPILOGUE_KEEP_A                       ;#6827: C3 A0 66

READ_FILE_CHAR:
        ; Next byte of an open seq. file; refill 256-byte buffer via BDOS read; 1Ah=EOF
        push    hl                                             ;#682A: E5
        ld      a,(hl)                                         ;#682B: 7E
        cp      1                                              ;#682C: FE 01
        jp      nz,RAISE_ERR_BAD_FILE_MODE                     ;#682E: C2 99 71
        ld      e,l                                            ;#6831: 5D
        ld      d,h                                            ;#6832: 54
        inc     hl                                             ;#6833: 23
        inc     hl                                             ;#6834: 23
        inc     hl                                             ;#6835: 23
        ld      a,(hl)                                         ;#6836: 7E
        and     a                                              ;#6837: A7
        jr      nz,READ_FILE_CHECK_EOF                         ;#6838: 20 2C
        inc     hl                                             ;#683A: 23
        inc     hl                                             ;#683B: 23
        inc     hl                                             ;#683C: 23
        inc     (hl)                                           ;#683D: 34
        ld      a,(hl)                                         ;#683E: 7E
        inc     hl                                             ;#683F: 23
        inc     hl                                             ;#6840: 23
        inc     hl                                             ;#6841: 23
        jr      nz,READ_FILE_GETBYTE                           ;#6842: 20 1D
        push    hl                                             ;#6844: E5
        ld      (DTA_POINTER),hl                               ;#6845: 22 3D F2
        ex      de,hl                                          ;#6848: EB
        inc     hl                                             ;#6849: 23
        ld      e,(hl)                                         ;#684A: 5E
        inc     hl                                             ;#684B: 23
        ld      d,(hl)                                         ;#684C: 56
        ld      hl,100h                                        ;#684D: 21 00 01
        call    BDOS_READ_RANDOM_BLOCK                         ;#6850: CD B2 47
        ld      e,l                                            ;#6853: 5D
        ld      d,h                                            ;#6854: 54
        dec     h                                              ;#6855: 25
        ld      a,l                                            ;#6856: 7D
        or      h                                              ;#6857: B4
        pop     hl                                             ;#6858: E1
        jr      z,READ_FILE_GETBYTE                            ;#6859: 28 06
        push    hl                                             ;#685B: E5
        add     hl,de                                          ;#685C: 19
        ld      (hl),1Ah                                       ;#685D: 36 1A
        pop     hl                                             ;#685F: E1
        xor     a                                              ;#6860: AF
READ_FILE_GETBYTE:
        ; Fetch the next byte from the buffer at the current position
        ld      c,a                                            ;#6861: 4F
        ld      b,0                                            ;#6862: 06 00
        add     hl,bc                                          ;#6864: 09
        ld      a,(hl)                                         ;#6865: 7E
READ_FILE_CHECK_EOF:
        ; Test the byte for EOF (1Ah) and update the buffer position
        ld      b,a                                            ;#6866: 47
        sub     1Ah                                            ;#6867: D6 1A
        sub     1                                              ;#6869: D6 01
        ld      a,b                                            ;#686B: 78
        pop     hl                                             ;#686C: E1
        inc     hl                                             ;#686D: 23
        inc     hl                                             ;#686E: 23
        inc     hl                                             ;#686F: 23
        ld      (hl),0                                         ;#6870: 36 00
        ret     nc                                             ;#6872: D0
        ld      (hl),a                                         ;#6873: 77
        ret                                                    ;#6874: C9

BASIC_BAKUPT:
        ; H.BAKU hook handler (BAKUPT): LINE INPUT#
        ei                                                     ;#6875: FB
        push    hl                                             ;#6876: E5
        ld      a,(BASIC_CALL_MODE)                            ;#6877: 3A 48 F3
        add     a,a                                            ;#687A: 87
        ld      hl,8                                           ;#687B: 21 08 00
        jr      nc,BAKUPT_FRAME_SLOT                           ;#687E: 30 02
        ld      l,10h                                          ;#6880: 2E 10
BAKUPT_FRAME_SLOT:
        ; Compute the frame slot and patch the return for LINE INPUT#
        add     hl,sp                                          ;#6882: 39
        ld      (hl),low(EVAL_ADDR_FP_RESUME)                  ;#6883: 36 41
        inc     hl                                             ;#6885: 23
        ld      (hl),high(EVAL_ADDR_FP_RESUME)                 ;#6886: 36 6E
        pop     hl                                             ;#6888: E1
        inc     hl                                             ;#6889: 23
        inc     hl                                             ;#688A: 23
        inc     hl                                             ;#688B: 23
        ld      (hl),c                                         ;#688C: 71
        ret                                                    ;#688D: C9

WRITE_FILE_CHAR:
        ; Append a byte to an open sequential file (mode 2) via BUFFER_FILE_CHAR
        ; Original label: FILOU1
        ld      ix,RESUME_TO_BASIC                             ;#688E: DD 21 8B F3
        ld      iy,800h                                        ;#6892: FD 21 00 08
        call    WRITE_IX_TO_FRAME                              ;#6896: CD 63 66
        ld      a,(hl)                                         ;#6899: 7E
        cp      2                                              ;#689A: FE 02
        jp      nz,RAISE_ERR_BAD_FILE_MODE                     ;#689C: C2 99 71
        pop     af                                             ;#689F: F1
        push    af                                             ;#68A0: F5
        call    BUFFER_FILE_CHAR                               ;#68A1: CD A7 68
        jp      CALLBACK_EPILOGUE                              ;#68A4: C3 9F 66

BUFFER_FILE_CHAR:
        ; Store byte A in the file output buffer (block+9+pos), bump pos; flush when full
        push    hl                                             ;#68A7: E5
        ld      bc,6                                           ;#68A8: 01 06 00
        add     hl,bc                                          ;#68AB: 09
        ld      c,(hl)                                         ;#68AC: 4E
        inc     (hl)                                           ;#68AD: 34
        inc     hl                                             ;#68AE: 23
        inc     hl                                             ;#68AF: 23
        inc     hl                                             ;#68B0: 23
        add     hl,bc                                          ;#68B1: 09
        ld      (hl),a                                         ;#68B2: 77
        pop     hl                                             ;#68B3: E1
        ret     nz                                             ;#68B4: C0
FLUSH_FILE_BUFFER:
        ; Write the file output buffer to disk via BDOS write-block (718F); sets DTA
        push    hl                                             ;#68B5: E5
        inc     hl                                             ;#68B6: 23
        ld      e,(hl)                                         ;#68B7: 5E
        inc     hl                                             ;#68B8: 23
        ld      d,(hl)                                         ;#68B9: 56
        ld      bc,4                                           ;#68BA: 01 04 00
        add     hl,bc                                          ;#68BD: 09
        ld      a,(hl)                                         ;#68BE: 7E
        inc     hl                                             ;#68BF: 23
        inc     hl                                             ;#68C0: 23
        inc     hl                                             ;#68C1: 23
        ld      (DTA_POINTER),hl                               ;#68C2: 22 3D F2
        and     a                                              ;#68C5: A7
        ld      l,a                                            ;#68C6: 6F
        ld      h,b                                            ;#68C7: 60
        jr      nz,FLUSH_WRITE_BLOCK                           ;#68C8: 20 01
        inc     h                                              ;#68CA: 24
FLUSH_WRITE_BLOCK:
        ; Write the buffered block to disk (WRITE_BLOCK_CHECKED)
        call    WRITE_BLOCK_CHECKED                            ;#68CB: CD 8F 71
        pop     hl                                             ;#68CE: E1
        ret                                                    ;#68CF: C9

BASIC_NTFL0:
        ; H.NTFL hook handler (NTFL0): close I/O buffer 0
        ld      ix,RESUME_TO_BASIC                             ;#68D0: DD 21 8B F3
        ld      iy,400h                                        ;#68D4: FD 21 00 04
        call    WRITE_IX_TO_FRAME                              ;#68D8: CD 63 66
        pop     hl                                             ;#68DB: E1
        ld      a,(hl)                                         ;#68DC: 7E
        sub     2                                              ;#68DD: D6 02
        jr      nz,NTFL0_CLOSE                                 ;#68DF: 20 13
        push    hl                                             ;#68E1: E5
        ld      hl,BIOS_FLBMEM                                 ;#68E2: 21 AE FC
        cp      (hl)                                           ;#68E5: BE
        ld      (hl),a                                         ;#68E6: 77
        pop     hl                                             ;#68E7: E1
        jr      nz,NTFL0_CLOSE                                 ;#68E8: 20 0A
        ld      (hl),4                                         ;#68EA: 36 04
        ld      a,CHAR_EOF                                     ;#68EC: 3E 1A
        call    BUFFER_FILE_CHAR                               ;#68EE: CD A7 68
        call    nz,FLUSH_FILE_BUFFER                           ;#68F1: C4 B5 68
NTFL0_CLOSE:
        ; Close the file's FCB (BDOS_CLOSE) and clear its block
        push    hl                                             ;#68F4: E5
        inc     hl                                             ;#68F5: 23
        ld      e,(hl)                                         ;#68F6: 5E
        inc     hl                                             ;#68F7: 23
        ld      d,(hl)                                         ;#68F8: 56
        call    BDOS_CLOSE                                     ;#68F9: CD 6F 45
        pop     hl                                             ;#68FC: E1
        push    hl                                             ;#68FD: E5
        ld      de,7                                           ;#68FE: 11 07 00
        add     hl,de                                          ;#6901: 19
        ld      (hl),d                                         ;#6902: 72
        ld      l,d                                            ;#6903: 6A
        ld      h,d                                            ;#6904: 62
        ld      (BIOS_PTRFIL),hl                               ;#6905: 22 64 F8
        pop     hl                                             ;#6908: E1
        inc     (hl)                                           ;#6909: 34
        dec     (hl)                                           ;#690A: 35
        ld      (hl),d                                         ;#690B: 72
        pop     hl                                             ;#690C: E1
        ret                                                    ;#690D: C9

BASIC_BSAVE_CORE:
        ; BINSAV: binary-save worker behind the BSAVE statement
        ; Original label: BINSAV
        call    PATCH_FRAME_RETURN                             ;#690E: CD 80 73
        push    hl                                             ;#6911: E5
        ld      ix,BASIC_UNLINK                                ;#6912: DD 21 F7 54
        call    CALL_BASIC                                     ;#6916: CD 1E 73
        ld      a,0FFh                                         ;#6919: 3E FF
        call    WRITE_FILE_BYTE_FCB                            ;#691B: CD C7 69
        ld      hl,(BIOS_TXTTAB)                               ;#691E: 2A 76 F6
        ld      (DTA_POINTER),hl                               ;#6921: 22 3D F2
        ex      de,hl                                          ;#6924: EB
        ld      hl,(BIOS_VARTAB)                               ;#6925: 2A C2 F6
        and     a                                              ;#6928: A7
        sbc     hl,de                                          ;#6929: ED 52
        call    WRITE_DTA_BLOCK                                ;#692B: CD 8B 71
        ld      (BIOS_NLONLY),a                                ;#692E: 32 7C F8
        pop     hl                                             ;#6931: E1
        ld      ix,BASIC_CLOSE_BUF                             ;#6932: DD 21 24 6B
        jp      CALL_BASIC                                     ;#6936: C3 1E 73

BASIC_BLOAD_CORE:
        ; BINLOD: binary-load worker behind the BLOAD statement
        ; Original label: BINLOD
        ld      ix,BASIC_RUN_LOADED                            ;#6939: DD 21 9A 73
        ld      iy,200h                                        ;#693D: FD 21 00 02
        call    WRITE_IX_TO_FRAME                              ;#6941: CD 63 66
        pop     af                                             ;#6944: F1
        jp      z,RAISE_ERR_BAD_FILE_MODE                      ;#6945: CA 99 71
        ld      ix,BASIC_CLOSE_BUFFERS                         ;#6948: DD 21 1C 6C
        call    CALL_BASIC                                     ;#694C: CD 1E 73
        ld      hl,(FCB_BASE_PTR)                              ;#694F: 2A 53 F3
        push    hl                                             ;#6952: E5
        call    INIT_FILE_FCB                                  ;#6953: CD FE 67
        pop     hl                                             ;#6956: E1
        push    hl                                             ;#6957: E5
        ld      bc,13h                                         ;#6958: 01 13 00
        add     hl,bc                                          ;#695B: 09
        ld      a,(hl)                                         ;#695C: 7E
        and     a                                              ;#695D: A7
        jp      nz,RAISE_ERR_OUT_OF_MEMORY                     ;#695E: C2 FD 72
        dec     hl                                             ;#6961: 2B
        or      (hl)                                           ;#6962: B6
        jp      nz,RAISE_ERR_OUT_OF_MEMORY                     ;#6963: C2 FD 72
        dec     hl                                             ;#6966: 2B
        ld      d,(hl)                                         ;#6967: 56
        dec     hl                                             ;#6968: 2B
        ld      e,(hl)                                         ;#6969: 5E
        ld      hl,(BIOS_TXTTAB)                               ;#696A: 2A 76 F6
        add     hl,de                                          ;#696D: 19
        jp      c,RAISE_ERR_OUT_OF_MEMORY                      ;#696E: DA FD 72
        ld      bc,93h                                         ;#6971: 01 93 00
        add     hl,bc                                          ;#6974: 09
        jp      c,RAISE_ERR_OUT_OF_MEMORY                      ;#6975: DA FD 72
        sbc     hl,sp                                          ;#6978: ED 72
        jp      nc,RAISE_ERR_OUT_OF_MEMORY                     ;#697A: D2 FD 72
        ex      de,hl                                          ;#697D: EB
        ex      (sp),hl                                        ;#697E: E3
        ex      de,hl                                          ;#697F: EB
        call    READ_FILE_BYTE                                 ;#6980: CD D0 69
        ld      hl,(BIOS_TXTTAB)                               ;#6983: 2A 76 F6
        ld      (DTA_POINTER),hl                               ;#6986: 22 3D F2
        pop     hl                                             ;#6989: E1
        dec     hl                                             ;#698A: 2B
        call    BDOS_READ_RANDOM_BLOCK                         ;#698B: CD B2 47
        ld      de,(BIOS_TXTTAB)                               ;#698E: ED 5B 76 F6
        add     hl,de                                          ;#6992: 19
        ld      (BIOS_VARTAB),hl                               ;#6993: 22 C2 F6
        ld      ix,BASIC_RELINK                                ;#6996: DD 21 53 42
        call    CALL_BASIC                                     ;#699A: CD 1E 73
        ld      a,(BIOS_FILNAM)                                ;#699D: 3A 66 F8
        and     a                                              ;#69A0: A7
        ret     nz                                             ;#69A1: C0
        ld      (BIOS_NLONLY),a                                ;#69A2: 32 7C F8
        ld      hl,TOKENIZED_CLEAR_STMT                        ;#69A5: 21 B9 69
        ld      de,WORK_FCB                                    ;#69A8: 11 68 F5
        ld      bc,5                                           ;#69AB: 01 05 00
        push    de                                             ;#69AE: D5
        ldir                                                   ;#69AF: ED B0
        pop     hl                                             ;#69B1: E1
        ld      ix,BASIC_NEWSTT                                ;#69B2: DD 21 01 46
        jp      CALL_BASIC                                     ;#69B6: C3 1E 73

TOKENIZED_CLEAR_STMT:
        ; Tokenized ":CLEAR" line; staged in WORK_FCB and run via BASIC_NEWSTT
        db      ":",92h,0,0,0    ; ":CLEAR" (token 92h), EOL, end-of-program ;#69B9: 3A 92 00 00 00

WRITE_FILE_WORD:
        ; Write a little-endian 16-bit word in HL to the open file (two byte writes)
        push    hl                                             ;#69BE: E5
        ld      a,l                                            ;#69BF: 7D
        call    WRITE_FILE_BYTE                                ;#69C0: CD CB 69
        pop     hl                                             ;#69C3: E1
        ld      a,h                                            ;#69C4: 7C
        jr      WRITE_FILE_BYTE                                ;#69C5: 18 04

WRITE_FILE_BYTE_FCB:
        ; Set DE=FCBBAS (F353h) then write the byte in A to the open file
        ld      de,(FCB_BASE_PTR)                              ;#69C7: ED 5B 53 F3
WRITE_FILE_BYTE:
        ; Write the byte in A to the open file (stack DTA + BDOS random-block write)
        ld      bc,BDOS_WRITE_RANDOM_BLOCK                     ;#69CB: 01 BE 47
        jr      FILE_BYTE_IO                                   ;#69CE: 18 03

READ_FILE_BYTE:
        ; Read one byte from the open file: stack DTA, BDOS random-block read 1 (69E2h)
        ld      bc,BDOS_READ_RANDOM_BLOCK                      ;#69D0: 01 B2 47
FILE_BYTE_IO:
        ; Shared single-byte file I/O: DTA on the stack, BDOS routine in BC
        push    af                                             ;#69D3: F5
        ld      hl,1                                           ;#69D4: 21 01 00
        add     hl,sp                                          ;#69D7: 39
        ld      (DTA_POINTER),hl                               ;#69D8: 22 3D F2
        push    de                                             ;#69DB: D5
        call    BDOS_ONE_RECORD                                ;#69DC: CD E2 69
        pop     de                                             ;#69DF: D1
        pop     af                                             ;#69E0: F1
        ret                                                    ;#69E1: C9

BDOS_ONE_RECORD:
        ; Set HL=1 (one record) and tail-call the BDOS routine addressed by BC
        ld      hl,1                                           ;#69E2: 21 01 00
        push    bc                                             ;#69E5: C5
        ret                                                    ;#69E6: C9

BSAVE_HANDLER:
        ; BSAVE: parse start/end into BIOS_SAVENT/BIOS_SAVEND, write the binary file
        ; Original label: BSAVE
        push    de                                             ;#69E7: D5
        call    PARSE_ARG_AND_EVAL                             ;#69E8: CD 6A 6B
        ld      (BIOS_SAVENT),de                               ;#69EB: ED 53 BF FC
        push    de                                             ;#69EF: D5
        call    PARSE_ARG_AND_EVAL                             ;#69F0: CD 6A 6B
        ld      (BIOS_SAVEND),de                               ;#69F3: ED 53 7D F8
        ex      (sp),hl                                        ;#69F7: E3
        ex      de,hl                                          ;#69F8: EB
        rst     BIOS_DCOMPR                                    ;#69F9: E7
        jp      c,RAISE_ERR_ILLEGAL_FUNCTION_CALL              ;#69FA: DA 15 73
        ex      de,hl                                          ;#69FD: EB
        ex      (sp),hl                                        ;#69FE: E3
        call    READ_CUR_CHAR                                  ;#69FF: CD DA 72
        scf                                                    ;#6A02: 37
        jr      z,BSAVE_CHECK_ENTRY                            ;#6A03: 28 16
        call    REQUIRE_DELIM                                  ;#6A05: CD D0 72
        db      ","           ; REQUIRE_DELIM inline delimiter ;#6A08: 2C
        cp      "S"                                            ;#6A09: FE 53
        jr      nz,BSAVE_PARSE_ENTRY                           ;#6A0B: 20 06
        call    READ_NEXT_CHAR                                 ;#6A0D: CD DB 72
        and     a                                              ;#6A10: A7
        jr      BSAVE_CHECK_ENTRY                              ;#6A11: 18 08

BSAVE_PARSE_ENTRY:
        ; Parse the optional entry-point argument (,offset/,S)
        call    EVAL_BASIC_ARG                                 ;#6A13: CD 6E 6B
        ld      (BIOS_SAVENT),de                               ;#6A16: ED 53 BF FC
        scf                                                    ;#6A1A: 37
BSAVE_CHECK_ENTRY:
        ; Validate the entry-point argument
        pop     bc                                             ;#6A1B: C1
        jr      nc,BSAVE_OPEN_WRITE                            ;#6A1C: 30 05
        inc     b                                              ;#6A1E: 04
        dec     b                                              ;#6A1F: 05
        jp      p,RAISE_ERR_ILLEGAL_FUNCTION_CALL              ;#6A20: F2 15 73
BSAVE_OPEN_WRITE:
        ; Open buffer 0 and write the 7-byte BSAVE header
        pop     de                                             ;#6A23: D1
        push    hl                                             ;#6A24: E5
        push    bc                                             ;#6A25: C5
        push    af                                             ;#6A26: F5
        xor     a                                              ;#6A27: AF
        ld      e,2                                            ;#6A28: 1E 02
        ld      ix,BASIC_OPEN_BUF0                             ;#6A2A: DD 21 FA 6A
        call    CALL_BASIC                                     ;#6A2E: CD 1E 73
        ld      a,0FEh                                         ;#6A31: 3E FE
        call    WRITE_FILE_BYTE_FCB                            ;#6A33: CD C7 69
        pop     af                                             ;#6A36: F1
        pop     hl                                             ;#6A37: E1
        push    hl                                             ;#6A38: E5
        push    af                                             ;#6A39: F5
        call    WRITE_FILE_WORD                                ;#6A3A: CD BE 69
        ld      hl,(BIOS_SAVEND)                               ;#6A3D: 2A 7D F8
        call    WRITE_FILE_WORD                                ;#6A40: CD BE 69
        ld      hl,(BIOS_SAVENT)                               ;#6A43: 2A BF FC
        call    WRITE_FILE_WORD                                ;#6A46: CD BE 69
        pop     af                                             ;#6A49: F1
        pop     bc                                             ;#6A4A: C1
        push    af                                             ;#6A4B: F5
        ld      (DTA_POINTER),bc                               ;#6A4C: ED 43 3D F2
        ld      hl,(BIOS_SAVEND)                               ;#6A50: 2A 7D F8
        and     a                                              ;#6A53: A7
        sbc     hl,bc                                          ;#6A54: ED 42
        inc     hl                                             ;#6A56: 23
        pop     af                                             ;#6A57: F1
        jr      nc,BSAVE_CHUNKED                               ;#6A58: 30 13
        call    WRITE_DTA_BLOCK                                ;#6A5A: CD 8B 71
BSAVE_CLOSE:
        ; Close the buffer and exit BASIC
        ld      a,0FFh                                         ;#6A5D: 3E FF
        ld      (BIOS_FLBMEM),a                                ;#6A5F: 32 AE FC
        xor     a                                              ;#6A62: AF
        ld      ix,BASIC_CLOSE_BUF                             ;#6A63: DD 21 24 6B
        call    CALL_BASIC                                     ;#6A67: CD 1E 73
        jp      RBLOAD_EXIT_BASIC_POP                          ;#6A6A: C3 F8 6E

BSAVE_CHUNKED:
        ; Chunked path: check memory, copy from VRAM via LDIRMV
        call    CHECK_LOAD_MEMORY                              ;#6A6D: CD 65 71
BSAVE_CHUNK_LOOP:
        ; Copy one VRAM chunk to RAM and write it to the file
        push    hl                                             ;#6A70: E5
        ld      de,(BIOS_SAVENT)                               ;#6A71: ED 5B BF FC
        rst     BIOS_DCOMPR                                    ;#6A75: E7
        push    af                                             ;#6A76: F5
        ld      c,l                                            ;#6A77: 4D
        ld      b,h                                            ;#6A78: 44
        ld      hl,(BIOS_SAVEND)                               ;#6A79: 2A 7D F8
        push    hl                                             ;#6A7C: E5
        add     hl,bc                                          ;#6A7D: 09
        ld      (BIOS_SAVEND),hl                               ;#6A7E: 22 7D F8
        pop     hl                                             ;#6A81: E1
        ld      de,(DTA_POINTER)                               ;#6A82: ED 5B 3D F2
        call    BIOS_LDIRMV                                    ;#6A86: CD 59 00
        pop     af                                             ;#6A89: F1
        jr      nc,BSAVE_CHUNK_LAST                            ;#6A8A: 30 12
        pop     hl                                             ;#6A8C: E1
        push    hl                                             ;#6A8D: E5
        call    WRITE_DTA_BLOCK                                ;#6A8E: CD 8B 71
        ld      hl,(BIOS_SAVENT)                               ;#6A91: 2A BF FC
        pop     de                                             ;#6A94: D1
        and     a                                              ;#6A95: A7
        sbc     hl,de                                          ;#6A96: ED 52
        ld      (BIOS_SAVENT),hl                               ;#6A98: 22 BF FC
        ex      de,hl                                          ;#6A9B: EB
        jr      BSAVE_CHUNK_LOOP                               ;#6A9C: 18 D2

BSAVE_CHUNK_LAST:
        ; Write the final chunk, then close
        pop     hl                                             ;#6A9E: E1
        ld      hl,(BIOS_SAVENT)                               ;#6A9F: 2A BF FC
        call    WRITE_DTA_BLOCK                                ;#6AA2: CD 8B 71
        jr      BSAVE_CLOSE                                    ;#6AA5: 18 B6

BLOAD_HANDLER:
        ; BLOAD: parse R/S option, read the binary file (to RAM or VRAM)
        ; Original label: BLOAD
        push    de                                             ;#6AA7: D5
        xor     a                                              ;#6AA8: AF
        ld      (BIOS_RUNBNF),a                                ;#6AA9: 32 BE FC
        ld      c,a                                            ;#6AAC: 4F
        ld      b,a                                            ;#6AAD: 47
        call    READ_CUR_CHAR                                  ;#6AAE: CD DA 72
        jr      z,BLOAD_OPEN_READ                              ;#6AB1: 28 1D
        call    REQUIRE_DELIM                                  ;#6AB3: CD D0 72
        db      ","           ; REQUIRE_DELIM inline delimiter ;#6AB6: 2C
        cp      "R"                                            ;#6AB7: FE 52
        jr      z,BLOAD_OPT_R                                  ;#6AB9: 28 04
        cp      "S"                                            ;#6ABB: FE 53
        jr      nz,BLOAD_PARSE_OFFSET                          ;#6ABD: 20 0C

BLOAD_OPT_R:
        ; Handle the ,R option (run after load): set BIOS_RUNBNF
        ld      (BIOS_RUNBNF),a                                ;#6ABF: 32 BE FC
        call    READ_NEXT_CHAR                                 ;#6AC2: CD DB 72
        jr      z,BLOAD_OPEN_READ                              ;#6AC5: 28 09
        call    REQUIRE_DELIM                                  ;#6AC7: CD D0 72
        db      ","           ; REQUIRE_DELIM inline delimiter ;#6ACA: 2C

BLOAD_PARSE_OFFSET:
        ; Evaluate the load-offset argument into BC
        call    EVAL_BASIC_ARG                                 ;#6ACB: CD 6E 6B
        ld      b,d                                            ;#6ACE: 42
        ld      c,e                                            ;#6ACF: 4B
BLOAD_OPEN_READ:
        ; Open buffer 0 and read+validate the BSAVE header (FEh)
        pop     de                                             ;#6AD0: D1
        push    hl                                             ;#6AD1: E5
        push    bc                                             ;#6AD2: C5
        ld      a,0FFh                                         ;#6AD3: 3E FF
        ld      (BIOS_FLBMEM),a                                ;#6AD5: 32 AE FC
        xor     a                                              ;#6AD8: AF
        ld      e,1                                            ;#6AD9: 1E 01
        ld      ix,BASIC_OPEN_BUF0                             ;#6ADB: DD 21 FA 6A
        call    CALL_BASIC                                     ;#6ADF: CD 1E 73
        ld      de,(FCB_BASE_PTR)                              ;#6AE2: ED 5B 53 F3
        call    READ_FILE_BYTE                                 ;#6AE6: CD D0 69
        cp      0FEh                                           ;#6AE9: FE FE
        jp      nz,RAISE_ERR_BAD_FILE_MODE                     ;#6AEB: C2 99 71
        pop     bc                                             ;#6AEE: C1
        call    READ_FILE_WORD                                 ;#6AEF: CD 5C 6B
        push    hl                                             ;#6AF2: E5
        call    READ_FILE_WORD                                 ;#6AF3: CD 5C 6B
        push    hl                                             ;#6AF6: E5
        call    READ_FILE_WORD                                 ;#6AF7: CD 5C 6B
        ld      (BIOS_SAVENT),hl                               ;#6AFA: 22 BF FC
        pop     hl                                             ;#6AFD: E1
        pop     bc                                             ;#6AFE: C1
        and     a                                              ;#6AFF: A7
        sbc     hl,bc                                          ;#6B00: ED 42
        inc     hl                                             ;#6B02: 23
        ld      (DTA_POINTER),bc                               ;#6B03: ED 43 3D F2
        ld      a,(BIOS_RUNBNF)                                ;#6B07: 3A BE FC
        cp      "S"                                            ;#6B0A: FE 53
        jr      z,BLOAD_VRAM                                   ;#6B0C: 28 0C
        call    BDOS_READ_RANDOM_BLOCK                         ;#6B0E: CD B2 47
BLOAD_FINISH:
        ; Finish: call the BASIC finalizer (FINPRT) and return
        ld      ix,BASIC_FINPRT                                ;#6B11: DD 21 FF 4A
        call    CALL_BASIC                                     ;#6B15: CD 1E 73
        pop     hl                                             ;#6B18: E1
        ret                                                    ;#6B19: C9

BLOAD_VRAM:
        ; VRAM-target path (,S option): check memory, then chunk
        call    CHECK_LOAD_MEMORY                              ;#6B1A: CD 65 71
BLOAD_VRAM_CHUNK:
        ; Read one chunk and LDIRVM it into VRAM
        push    hl                                             ;#6B1D: E5
        ld      de,(BIOS_SAVENT)                               ;#6B1E: ED 5B BF FC
        rst     BIOS_DCOMPR                                    ;#6B22: E7
        push    af                                             ;#6B23: F5
        ld      de,(FCB_BASE_PTR)                              ;#6B24: ED 5B 53 F3
        call    BDOS_READ_RANDOM_BLOCK                         ;#6B28: CD B2 47
        pop     af                                             ;#6B2B: F1
        pop     bc                                             ;#6B2C: C1
        push    bc                                             ;#6B2D: C5
        push    af                                             ;#6B2E: F5
        ld      hl,(BIOS_SAVEND)                               ;#6B2F: 2A 7D F8
        push    hl                                             ;#6B32: E5
        add     hl,bc                                          ;#6B33: 09
        ld      (BIOS_SAVEND),hl                               ;#6B34: 22 7D F8
        pop     de                                             ;#6B37: D1
        ld      hl,(DTA_POINTER)                               ;#6B38: 2A 3D F2
        pop     af                                             ;#6B3B: F1
        jr      nc,BLOAD_VRAM_LAST                             ;#6B3C: 30 10
        call    BIOS_LDIRVM                                    ;#6B3E: CD 5C 00
        ld      hl,(BIOS_SAVENT)                               ;#6B41: 2A BF FC
        pop     de                                             ;#6B44: D1
        and     a                                              ;#6B45: A7
        sbc     hl,de                                          ;#6B46: ED 52
        ld      (BIOS_SAVENT),hl                               ;#6B48: 22 BF FC
        ex      de,hl                                          ;#6B4B: EB
        jr      BLOAD_VRAM_CHUNK                               ;#6B4C: 18 CF

BLOAD_VRAM_LAST:
        ; Write the final chunk to VRAM, then finish
        pop     bc                                             ;#6B4E: C1
        ld      bc,(BIOS_SAVENT)                               ;#6B4F: ED 4B BF FC
        call    BIOS_LDIRVM                                    ;#6B53: CD 5C 00
        xor     a                                              ;#6B56: AF
        ld      (BIOS_RUNBNF),a                                ;#6B57: 32 BE FC
        jr      BLOAD_FINISH                                   ;#6B5A: 18 B5

READ_FILE_WORD:
        ; Read a little-endian 16-bit word from the file (2x READ_FILE_BYTE), then add BC
        push    bc                                             ;#6B5C: C5
        call    READ_FILE_BYTE                                 ;#6B5D: CD D0 69
        push    af                                             ;#6B60: F5
        call    READ_FILE_BYTE                                 ;#6B61: CD D0 69
        ld      h,a                                            ;#6B64: 67
        pop     af                                             ;#6B65: F1
        ld      l,a                                            ;#6B66: 6F
        pop     bc                                             ;#6B67: C1
        add     hl,bc                                          ;#6B68: 09
        ret                                                    ;#6B69: C9

PARSE_ARG_AND_EVAL:
        ; Skip a delimiter then evaluate the next BASIC arg via CALBAS (6F0Bh)
        call    REQUIRE_DELIM                                  ;#6B6A: CD D0 72
        db      ","           ; REQUIRE_DELIM inline delimiter ;#6B6D: 2C

EVAL_BASIC_ARG:
        ; Evaluate the next BASIC argument via CALBAS (6F0Bh)
        ld      ix,BASIC_EVAL_ADDR                             ;#6B6E: DD 21 0B 6F
        jp      CALL_BASIC                                     ;#6B72: C3 1E 73

BASIC_DSKI:
        ; DSKI$ function: read one disk sector into a 512-byte string buffer
        ; Original label: DSKI$
        call    PATCH_FRAME_RETURN                             ;#6B75: CD 80 73
        call    READ_NEXT_CHAR                                 ;#6B78: CD DB 72
        call    REQUIRE_DELIM                                  ;#6B7B: CD D0 72
        db      "("           ; REQUIRE_DELIM inline delimiter ;#6B7E: 28
        call    PARSE_SECTOR_ARGS                              ;#6B7F: CD C5 6B
        call    REQUIRE_DELIM                                  ;#6B82: CD D0 72
        db      ")"           ; REQUIRE_DELIM inline delimiter ;#6B85: 29
        push    hl                                             ;#6B86: E5
        ld      hl,3FD6h                                       ;#6B87: 21 D6 3F
        ld      (BIOS_DAC_INT),hl                              ;#6B8A: 22 F8 F7
        pop     hl                                             ;#6B8D: E1
        ld      a,VALTYP_STRING                                ;#6B8E: 3E 03
        ld      (BIOS_VALTYP),a                                ;#6B90: 32 63 F6
        and     a                                              ;#6B93: A7
        jr      DSK_SECTOR_IO                                  ;#6B94: 18 0B

BASIC_DSKO:
        ; DSKO$ statement: write a 512-byte string back to a disk sector
        ; Original label: DSKO$
        call    PATCH_FRAME_RETURN                             ;#6B96: CD 80 73
        call    PARSE_SECTOR_ARGS                              ;#6B99: CD C5 6B
        call    READ_CUR_CHAR                                  ;#6B9C: CD DA 72
        ret     nz                                             ;#6B9F: C0
        scf                                                    ;#6BA0: 37
DSK_SECTOR_IO:
        ; Shared raw-sector I/O for DSKI$/DSKO$ (validate drive, PHYDIO)
        push    af                                             ;#6BA1: F5
        push    hl                                             ;#6BA2: E5
        push    de                                             ;#6BA3: D5
        ld      e,c                                            ;#6BA4: 59
        call    BDOS_ALLOC_INFO                                ;#6BA5: CD 5D 50
        inc     a                                              ;#6BA8: 3C
        jp      z,RAISE_ERR_BAD_DRIVE_NAME                     ;#6BA9: CA 9C 71
        pop     de                                             ;#6BAC: D1
        pop     hl                                             ;#6BAD: E1
        pop     af                                             ;#6BAE: F1
        push    hl                                             ;#6BAF: E5
        ld      a,0FFh                                         ;#6BB0: 3E FF
        ld      (CACHED_DIR_DRIVE),a                           ;#6BB2: 32 46 F2
        ld      a,(ix)                                         ;#6BB5: DD 7E 00
        ld      b,1                                            ;#6BB8: 06 01
        ld      c,(ix+DPB_OFFSET_MEDIA)                        ;#6BBA: DD 4E 01
        ld      hl,(DIR_BUFFER_PTR)                            ;#6BBD: 2A 51 F3
        call    BIOS_PHYDIO                                    ;#6BC0: CD 44 01
        pop     hl                                             ;#6BC3: E1
        ret                                                    ;#6BC4: C9

PARSE_SECTOR_ARGS:
        ; Parse sector arguments via CALBAS calls to 521Ch and 542Fh
        ld      ix,BASIC_GETBYT                                ;#6BC5: DD 21 1C 52
        call    CALL_BASIC                                     ;#6BC9: CD 1E 73
        push    de                                             ;#6BCC: D5
        call    REQUIRE_DELIM                                  ;#6BCD: CD D0 72
        db      ","           ; REQUIRE_DELIM inline delimiter ;#6BD0: 2C
        ld      ix,BASIC_GETINT                                ;#6BD1: DD 21 2F 54
        call    CALL_BASIC                                     ;#6BD5: CD 1E 73
        pop     bc                                             ;#6BD8: C1
        ret                                                    ;#6BD9: C9

BASIC_GET:
        ; GET statement: read a random-file record into the FIELD buffer
        ; Original label: DGET
        ld      ix,RESUME_TO_BASIC                             ;#6BDA: DD 21 8B F3
        ld      iy,400h                                        ;#6BDE: FD 21 00 04
        call    WRITE_IX_TO_FRAME                              ;#6BE2: CD 63 66
        ld      a,(hl)                                         ;#6BE5: 7E
        cp      4                                              ;#6BE6: FE 04
        jp      nz,RAISE_ERR_BAD_FILE_MODE                     ;#6BE8: C2 99 71
        inc     hl                                             ;#6BEB: 23
        ld      e,(hl)                                         ;#6BEC: 5E
        inc     hl                                             ;#6BED: 23
        ld      d,(hl)                                         ;#6BEE: 56
        ld      bc,7                                           ;#6BEF: 01 07 00
        add     hl,bc                                          ;#6BF2: 09
        ex      (sp),hl                                        ;#6BF3: E3
        call    READ_CUR_CHAR                                  ;#6BF4: CD DA 72
        jr      z,GET_PUT_IO                                   ;#6BF7: 28 30
        push    de                                             ;#6BF9: D5
        call    REQUIRE_DELIM                                  ;#6BFA: CD D0 72
        db      ","           ; REQUIRE_DELIM inline delimiter ;#6BFD: 2C
        ld      ix,BASIC_FRMEVL                                ;#6BFE: DD 21 64 4C
        call    CALL_BASIC                                     ;#6C02: CD 1E 73
        push    hl                                             ;#6C05: E5
        call    EVAL_ADDRESS_OPERAND                           ;#6C06: CD FB 6D
        ld      a,c                                            ;#6C09: 79
        or      b                                              ;#6C0A: B0
        or      l                                              ;#6C0B: B5
        or      h                                              ;#6C0C: B4
        jp      z,RAISE_ERR_ILLEGAL_FUNCTION_CALL              ;#6C0D: CA 15 73
        ld      a,c                                            ;#6C10: 79
        or      b                                              ;#6C11: B0
        dec     bc                                             ;#6C12: 0B
        jr      nz,GET_ADJUST_REC                              ;#6C13: 20 01
        dec     hl                                             ;#6C15: 2B

GET_ADJUST_REC:
        ; Join after the 32-bit record-pointer decrement
        ex      de,hl                                          ;#6C16: EB
        pop     hl                                             ;#6C17: E1
        ex      (sp),hl                                        ;#6C18: E3
        push    hl                                             ;#6C19: E5
        push    de                                             ;#6C1A: D5
        ld      de,21h                                         ;#6C1B: 11 21 00
        add     hl,de                                          ;#6C1E: 19
        pop     de                                             ;#6C1F: D1
        ld      (hl),c                                         ;#6C20: 71
        inc     hl                                             ;#6C21: 23
        ld      (hl),b                                         ;#6C22: 70
        inc     hl                                             ;#6C23: 23
        ld      (hl),e                                         ;#6C24: 73
        inc     hl                                             ;#6C25: 23
        ld      (hl),d                                         ;#6C26: 72
        pop     de                                             ;#6C27: D1
        pop     hl                                             ;#6C28: E1
GET_PUT_IO:
        ; GET/PUT: set DTA and select the read vs write BDOS call
        ex      (sp),hl                                        ;#6C29: E3
        ld      (DTA_POINTER),hl                               ;#6C2A: 22 3D F2
        pop     hl                                             ;#6C2D: E1
        pop     af                                             ;#6C2E: F1
        push    hl                                             ;#6C2F: E5
        and     a                                              ;#6C30: A7
        ld      hl,RAISE_ERR_INPUT_PAST_END                    ;#6C31: 21 03 73
        ld      bc,BDOS_READ_RANDOM_BLOCK                      ;#6C34: 01 B2 47
        jr      z,GET_PUT_DO_IO                                ;#6C37: 28 06
        ld      hl,RAISE_ERR_DISK_FULL                         ;#6C39: 21 A8 71
        ld      bc,BDOS_WRITE_RANDOM_BLOCK                     ;#6C3C: 01 BE 47
GET_PUT_DO_IO:
        ; Execute the record read/write and check for error
        push    hl                                             ;#6C3F: E5
        call    BDOS_ONE_RECORD                                ;#6C40: CD E2 69
        and     a                                              ;#6C43: A7
        ret     nz                                             ;#6C44: C0
        pop     hl                                             ;#6C45: E1
        jp      RBLOAD_EXIT_BASIC_POP                          ;#6C46: C3 F8 6E

BASIC_FIELD:
        ; FIELD statement: map variables onto byte ranges of a random-file buffer
        ; Original label: FIELD
        call    PATCH_FRAME_RETURN                             ;#6C49: CD 80 73
        cp      "#"                                            ;#6C4C: FE 23
        call    z,READ_NEXT_CHAR                               ;#6C4E: CC DB 72
        ld      ix,BASIC_GETBYT                                ;#6C51: DD 21 1C 52
        call    CALL_BASIC                                     ;#6C55: CD 1E 73
        jp      z,RAISE_ERR_SYNTAX_ERROR                       ;#6C58: CA 18 73
        push    hl                                             ;#6C5B: E5
        ld      ix,BASIC_GET_FCB                               ;#6C5C: DD 21 6D 6A
        call    CALL_BASIC                                     ;#6C60: CD 1E 73
        ld      e,l                                            ;#6C63: 5D
        ld      d,h                                            ;#6C64: 54
        jp      z,RAISE_ERR_FILE_NOT_OPEN                      ;#6C65: CA 00 73
        jp      c,RAISE_ERR_ILLEGAL_FUNCTION_CALL              ;#6C68: DA 15 73
        ld      a,(hl)                                         ;#6C6B: 7E
        cp      4                                              ;#6C6C: FE 04
        jp      nz,RAISE_ERR_BAD_FILE_MODE                     ;#6C6E: C2 99 71
        inc     hl                                             ;#6C71: 23
        ld      a,(hl)                                         ;#6C72: 7E
        inc     hl                                             ;#6C73: 23
        ld      h,(hl)                                         ;#6C74: 66
        ld      l,a                                            ;#6C75: 6F
        ld      bc,0Eh                                         ;#6C76: 01 0E 00
        add     hl,bc                                          ;#6C79: 09
        ld      c,(hl)                                         ;#6C7A: 4E
        inc     hl                                             ;#6C7B: 23
        ld      b,(hl)                                         ;#6C7C: 46
        ld      (WORK_FCB),bc                                  ;#6C7D: ED 43 68 F5
        ld      hl,0                                           ;#6C81: 21 00 00
        ld      (FIELD_OFFSET),hl                              ;#6C84: 22 6A F5
        ld      bc,9                                           ;#6C87: 01 09 00
        pop     hl                                             ;#6C8A: E1
FIELD_NEXT_CLAUSE:
        ; Parse the next FIELD clause (width AS var$)
        ex      de,hl                                          ;#6C8B: EB
        add     hl,bc                                          ;#6C8C: 09
        ex      de,hl                                          ;#6C8D: EB
        ld      a,(hl)                                         ;#6C8E: 7E
        cp      ","                                            ;#6C8F: FE 2C
        ret     nz                                             ;#6C91: C0
        push    de                                             ;#6C92: D5
        ld      ix,BASIC_EVAL_OPERAND                          ;#6C93: DD 21 1B 52
        call    CALL_BASIC                                     ;#6C97: CD 1E 73
        push    af                                             ;#6C9A: F5
        call    REQUIRE_DELIM                                  ;#6C9B: CD D0 72
        db      "A"           ; REQUIRE_DELIM inline delimiter ;#6C9E: 41
        call    REQUIRE_DELIM                                  ;#6C9F: CD D0 72
        db      "S"           ; REQUIRE_DELIM inline delimiter ;#6CA2: 53
        ld      ix,BASIC_PTRGET                                ;#6CA3: DD 21 A4 5E
        call    CALL_BASIC                                     ;#6CA7: CD 1E 73
        ld      ix,BASIC_GETYPR                                ;#6CAA: DD 21 97 55
        call    CALL_BASIC                                     ;#6CAE: CD 1E 73
        jp      nz,RAISE_ERR_TYPE_MISMATCH                     ;#6CB1: C2 FA 72
        pop     af                                             ;#6CB4: F1
        ex      (sp),hl                                        ;#6CB5: E3
        push    de                                             ;#6CB6: D5
        push    hl                                             ;#6CB7: E5
        ld      hl,(FIELD_OFFSET)                              ;#6CB8: 2A 6A F5
        ld      c,a                                            ;#6CBB: 4F
        ld      b,0                                            ;#6CBC: 06 00
        add     hl,bc                                          ;#6CBE: 09
        ld      (FIELD_OFFSET),hl                              ;#6CBF: 22 6A F5
        ex      de,hl                                          ;#6CC2: EB
        ld      hl,(WORK_FCB)                                  ;#6CC3: 2A 68 F5
        rst     BIOS_DCOMPR                                    ;#6CC6: E7
        jp      c,RAISE_ERR_FIELD_OVERFLOW                     ;#6CC7: DA 06 73
        pop     de                                             ;#6CCA: D1
        pop     hl                                             ;#6CCB: E1
        ld      (hl),c                                         ;#6CCC: 71
        inc     hl                                             ;#6CCD: 23
        ld      (hl),e                                         ;#6CCE: 73
        inc     hl                                             ;#6CCF: 23
        ld      (hl),d                                         ;#6CD0: 72
        ld      b,0                                            ;#6CD1: 06 00
        pop     hl                                             ;#6CD3: E1
        jr      FIELD_NEXT_CLAUSE                              ;#6CD4: 18 B5

BASIC_RSET:
        ; RSET statement: right-justify a string into its FIELD buffer slot
        ; Original label: RSET; LSET at 6CD7h (overlapping entry)
        db      Z80_OR            ; overlap byte; scf (LSET) entry at 6CD7h ;#6CD6: F6

BASIC_LSET:
        ; LSET statement: left-justify a string into its FIELD slot (RSET +1 entry)
        scf                                                    ;#6CD7: 37
        call    PATCH_FRAME_RETURN                             ;#6CD8: CD 80 73
        push    af                                             ;#6CDB: F5
        ld      ix,BASIC_PTRGET                                ;#6CDC: DD 21 A4 5E
        call    CALL_BASIC                                     ;#6CE0: CD 1E 73
        ld      ix,BASIC_GETYPR                                ;#6CE3: DD 21 97 55
        call    CALL_BASIC                                     ;#6CE7: CD 1E 73
        jp      nz,RAISE_ERR_TYPE_MISMATCH                     ;#6CEA: C2 FA 72
        push    de                                             ;#6CED: D5
        ld      ix,BASIC_EVAL_STRING                           ;#6CEE: DD 21 5F 4C
        call    CALL_BASIC                                     ;#6CF2: CD 1E 73
        pop     bc                                             ;#6CF5: C1
        ex      (sp),hl                                        ;#6CF6: E3
        push    hl                                             ;#6CF7: E5
        push    bc                                             ;#6CF8: C5
        ld      ix,BASIC_FRESTR                                ;#6CF9: DD 21 D0 67
        call    CALL_BASIC                                     ;#6CFD: CD 1E 73
        ld      b,(hl)                                         ;#6D00: 46
        ex      (sp),hl                                        ;#6D01: E3
        ld      a,(hl)                                         ;#6D02: 7E
        ld      c,a                                            ;#6D03: 4F
        push    bc                                             ;#6D04: C5
        push    hl                                             ;#6D05: E5
        push    af                                             ;#6D06: F5
        inc     hl                                             ;#6D07: 23
        ld      e,(hl)                                         ;#6D08: 5E
        inc     hl                                             ;#6D09: 23
        ld      d,(hl)                                         ;#6D0A: 56
        or      a                                              ;#6D0B: B7
        jr      z,LSET_EMPTY_STRING                            ;#6D0C: 28 5C
        ld      hl,(BIOS_NULBUF)                               ;#6D0E: 2A 62 F8
        dec     hl                                             ;#6D11: 2B
        rst     BIOS_DCOMPR                                    ;#6D12: E7
        jr      c,LSET_SETUP_DEST                              ;#6D13: 38 33
        ld      hl,(BIOS_VARTAB)                               ;#6D15: 2A C2 F6
        rst     BIOS_DCOMPR                                    ;#6D18: E7
        jr      c,LSET_SETUP_DEST                              ;#6D19: 38 2D
        ld      e,c                                            ;#6D1B: 59
        ld      d,0                                            ;#6D1C: 16 00
        ld      hl,(BIOS_STKTOP)                               ;#6D1E: 2A 74 F6
        add     hl,de                                          ;#6D21: 19
        ex      de,hl                                          ;#6D22: EB
        ld      hl,(BIOS_FRETOP)                               ;#6D23: 2A 9B F6
        rst     BIOS_DCOMPR                                    ;#6D26: E7
        jr      c,LSET_ALLOC_STRING                            ;#6D27: 38 54
        pop     af                                             ;#6D29: F1

LSET_COPY_STRING:
        ; Copy the source string to the temp (STRCPY)
        ld      a,c                                            ;#6D2A: 79
        ld      ix,BASIC_STRCPY                                ;#6D2B: DD 21 8E 66
        call    CALL_BASIC                                     ;#6D2F: CD 1E 73
        pop     hl                                             ;#6D32: E1
        pop     bc                                             ;#6D33: C1
        ex      (sp),hl                                        ;#6D34: E3
        push    de                                             ;#6D35: D5
        push    bc                                             ;#6D36: C5
        ld      ix,BASIC_FRESTR                                ;#6D37: DD 21 D0 67
        call    CALL_BASIC                                     ;#6D3B: CD 1E 73
        pop     bc                                             ;#6D3E: C1
        pop     de                                             ;#6D3F: D1
        ex      (sp),hl                                        ;#6D40: E3
        push    bc                                             ;#6D41: C5
        push    hl                                             ;#6D42: E5
        inc     hl                                             ;#6D43: 23
        push    af                                             ;#6D44: F5
        ld      (hl),e                                         ;#6D45: 73
        inc     hl                                             ;#6D46: 23
        ld      (hl),d                                         ;#6D47: 72
LSET_SETUP_DEST:
        ; Set up the destination FIELD slot pointers
        pop     af                                             ;#6D48: F1
        pop     hl                                             ;#6D49: E1
        inc     hl                                             ;#6D4A: 23
        ld      e,(hl)                                         ;#6D4B: 5E
        inc     hl                                             ;#6D4C: 23
        ld      d,(hl)                                         ;#6D4D: 56
        pop     bc                                             ;#6D4E: C1
        pop     hl                                             ;#6D4F: E1
        inc     hl                                             ;#6D50: 23
        ld      a,(hl)                                         ;#6D51: 7E
        inc     hl                                             ;#6D52: 23
        ld      h,(hl)                                         ;#6D53: 66
        ld      l,a                                            ;#6D54: 6F
        ld      a,c                                            ;#6D55: 79
        cp      b                                              ;#6D56: B8
        jr      nc,LSET_COMPUTE_PAD                            ;#6D57: 30 01
        ld      b,a                                            ;#6D59: 47
LSET_COMPUTE_PAD:
        ; Compute the copy/pad length vs the field width
        sub     b                                              ;#6D5A: 90
        ld      c,a                                            ;#6D5B: 4F
        pop     af                                             ;#6D5C: F1
        call    nc,FILL_SPACES                                 ;#6D5D: D4 74 6D
        inc     b                                              ;#6D60: 04
LSET_COPY_LOOP:
        ; Copy the string bytes into the field slot
        dec     b                                              ;#6D61: 05
        jr      z,LSET_PAD_DONE                                ;#6D62: 28 0B
        ld      a,(hl)                                         ;#6D64: 7E
        ld      (de),a                                         ;#6D65: 12
        inc     hl                                             ;#6D66: 23
        inc     de                                             ;#6D67: 13
        jr      LSET_COPY_LOOP                                 ;#6D68: 18 F7

LSET_EMPTY_STRING:
        ; Empty source string: unwind and space-fill the slot
        pop     bc                                             ;#6D6A: C1
        pop     bc                                             ;#6D6B: C1
        pop     bc                                             ;#6D6C: C1
        pop     bc                                             ;#6D6D: C1
        pop     bc                                             ;#6D6E: C1
LSET_PAD_DONE:
        ; Space-fill the remaining slot (RSET) and return
        call    c,FILL_SPACES                                  ;#6D6F: DC 74 6D
        pop     hl                                             ;#6D72: E1
        ret                                                    ;#6D73: C9

FILL_SPACES:
        ; Fill C bytes at (DE) with the space character (20h)
        ld      a,CHAR_SPACE                                   ;#6D74: 3E 20
        inc     c                                              ;#6D76: 0C
FILL_SPACES_LOOP:
        ; Fill-loop body of FILL_SPACES
        dec     c                                              ;#6D77: 0D
        ret     z                                              ;#6D78: C8
        ld      (de),a                                         ;#6D79: 12
        inc     de                                             ;#6D7A: 13
        jr      FILL_SPACES_LOOP                               ;#6D7B: 18 FA

LSET_ALLOC_STRING:
        ; Allocate a fresh temp string (STRINI) for the value
        pop     af                                             ;#6D7D: F1
        pop     hl                                             ;#6D7E: E1
        pop     bc                                             ;#6D7F: C1
        ex      (sp),hl                                        ;#6D80: E3
        ex      de,hl                                          ;#6D81: EB
        jr      nz,LSET_STORE_TEMP                             ;#6D82: 20 25
        push    bc                                             ;#6D84: C5
        ld      a,b                                            ;#6D85: 78
        ld      ix,BASIC_STRINI                                ;#6D86: DD 21 27 66
        call    CALL_BASIC                                     ;#6D8A: CD 1E 73
        ld      de,BIOS_DSCTMP                                 ;#6D8D: 11 98 F6
        ld      hl,(BIOS_TEMPPT)                               ;#6D90: 2A 78 F6
        ld      (BIOS_DAC_INT),hl                              ;#6D93: 22 F8 F7
        ld      a,VALTYP_STRING                                ;#6D96: 3E 03
        ld      (BIOS_VALTYP),a                                ;#6D98: 32 63 F6
        call    BASIC_MOVE_TO_VAR                              ;#6D9B: CD F3 2E
        ld      de,BIOS_FRETOP                                 ;#6D9E: 11 9B F6
        rst     BIOS_DCOMPR                                    ;#6DA1: E7
        ld      (BIOS_TEMPPT),hl                               ;#6DA2: 22 78 F6
        jp      z,RAISE_ERR_STRING_FORMULA_TOO_COMPLEX         ;#6DA5: CA F7 72
        pop     bc                                             ;#6DA8: C1

LSET_STORE_TEMP:
        ; Store the temp descriptor, then jump to the copy
        ex      (sp),hl                                        ;#6DA9: E3
        push    bc                                             ;#6DAA: C5
        push    hl                                             ;#6DAB: E5
        jp      LSET_COPY_STRING                               ;#6DAC: C3 2A 6D

BASIC_MKI:
        ; MKI$ function: pack a 16-bit integer into a 2-char string for random files
        ; Original label: MKI$
        ld      a,2                                            ;#6DAF: 3E 02
        ; Original label: MKS$ at 6DB2h (overlapping entry)
        db      Z80_LD_BC         ; overlap byte; ld a,4 (BASIC_MKS) entry at 6DB2h ;#6DB1: 01

BASIC_MKS:
        ; MKS$ function: pack a single-precision value into a 4-char string
        ld      a,4                                            ;#6DB2: 3E 04
        ; Original label: MKD$ at 6DB5h (overlapping entry)
        db      Z80_LD_BC         ; overlap byte; ld a,8 (BASIC_MKD) entry at 6DB5h ;#6DB4: 01

BASIC_MKD:
        ; MKD$ function: pack a double-precision value into an 8-char string
        ld      a,8                                            ;#6DB5: 3E 08
        call    PATCH_FRAME_RETURN                             ;#6DB7: CD 80 73
        push    af                                             ;#6DBA: F5
        ld      ix,BASIC_CONV_TYPE                             ;#6DBB: DD 21 7A 51
        call    CALL_BASIC                                     ;#6DBF: CD 1E 73
        pop     af                                             ;#6DC2: F1
        ld      ix,BASIC_STRINI                                ;#6DC3: DD 21 27 66
        call    CALL_BASIC                                     ;#6DC7: CD 1E 73
        ; string text pointer
        ld      hl,(BIOS_DSCTMP+1)                             ;#6DCA: 2A 99 F6
        call    BASIC_VMOVMA                                   ;#6DCD: CD 10 2F
        jp      ALLOC_TEMP_DESC                                ;#6DD0: C3 F8 61
        nop                                                    ;#6DD3: 00
        nop                                                    ;#6DD4: 00
        nop                                                    ;#6DD5: 00
        nop                                                    ;#6DD6: 00

BASIC_CVI:
        ; CVI function: unpack a 2-char string into a 16-bit integer
        ; Original label: CVI
        ld      a,1                                            ;#6DD7: 3E 01
        ; Original label: CVS at 6DDAh (overlapping entry)
        db      Z80_LD_BC         ; overlap byte; ld a,3 (BASIC_CVS) entry at 6DDAh ;#6DD9: 01

BASIC_CVS:
        ; CVS function: unpack a 4-char string into a single-precision value
        ld      a,3                                            ;#6DDA: 3E 03
        ; Original label: CVD at 6DDDh (overlapping entry)
        db      Z80_LD_BC         ; overlap byte; ld a,7 (BASIC_CVD) entry at 6DDDh ;#6DDC: 01

BASIC_CVD:
        ; CVD function: unpack an 8-char string into a double-precision value
        ld      a,7                                            ;#6DDD: 3E 07
        call    PATCH_FRAME_RETURN                             ;#6DDF: CD 80 73
        push    af                                             ;#6DE2: F5
        ld      ix,BASIC_FRESTR                                ;#6DE3: DD 21 D0 67
        call    CALL_BASIC                                     ;#6DE7: CD 1E 73
        pop     af                                             ;#6DEA: F1
        cp      (hl)                                           ;#6DEB: BE
        jp      nc,RAISE_ERR_ILLEGAL_FUNCTION_CALL             ;#6DEC: D2 15 73
        inc     a                                              ;#6DEF: 3C
        inc     hl                                             ;#6DF0: 23
        ld      c,(hl)                                         ;#6DF1: 4E
        inc     hl                                             ;#6DF2: 23
        ld      h,(hl)                                         ;#6DF3: 66
        ld      l,c                                            ;#6DF4: 69
        ld      (BIOS_VALTYP),a                                ;#6DF5: 32 63 F6
        jp      BASIC_VMOVAD                                   ;#6DF8: C3 08 2F

EVAL_ADDRESS_OPERAND:
        ; Evaluate a BASIC address operand (CALBAS 5597h); raise error 13 if invalid
        ld      ix,BASIC_GETYPR                                ;#6DFB: DD 21 97 55
        call    CALL_BASIC                                     ;#6DFF: CD 1E 73
        ld      bc,(BIOS_DAC_INT)                              ;#6E02: ED 4B F8 F7
        ld      hl,0                                           ;#6E06: 21 00 00
        ret     m                                              ;#6E09: F8
        jp      z,RAISE_ERR_TYPE_MISMATCH                      ;#6E0A: CA FA 72
        ld      hl,BIOS_DAC                                    ;#6E0D: 21 F6 F7
        ld      de,DAC_SAVE                                    ;#6E10: 11 FC F5
        ld      bc,8                                           ;#6E13: 01 08 00
        ldir                                                   ;#6E16: ED B0
        ld      hl,FP_CONST_65536                              ;#6E18: 21 68 6E
        ld      de,BIOS_ARG                                    ;#6E1B: 11 47 F8
        ld      c,8                                            ;#6E1E: 0E 08
        ldir                                                   ;#6E20: ED B0
        call    BASIC_DDIV                                     ;#6E22: CD 9F 28
        and     a                                              ;#6E25: A7
        call    BASIC_INT                                      ;#6E26: CD D1 30
        ld      ix,BASIC_GETUINT                               ;#6E29: DD 21 32 54
        call    CALL_BASIC                                     ;#6E2D: CD 1E 73
        push    de                                             ;#6E30: D5
        ex      de,hl                                          ;#6E31: EB
        ld      ix,BASIC_FLOAT_UHL                             ;#6E32: DD 21 FF 46
        call    CALL_BASIC                                     ;#6E36: CD 1E 73
        call    BASIC_FRCDBL                                   ;#6E39: CD 42 30
        ld      bc,6545h                                       ;#6E3C: 01 45 65
        ld      de,6053h                                       ;#6E3F: 11 53 60
        call    BASIC_FMULS                                    ;#6E42: CD 5C 32
        ld      hl,BIOS_DAC                                    ;#6E45: 21 F6 F7
        ld      de,BIOS_ARG                                    ;#6E48: 11 47 F8
        ld      bc,8                                           ;#6E4B: 01 08 00
        ldir                                                   ;#6E4E: ED B0
        ld      hl,DAC_SAVE                                    ;#6E50: 21 FC F5
        ld      de,BIOS_DAC                                    ;#6E53: 11 F6 F7
        ld      c,8                                            ;#6E56: 0E 08
        ldir                                                   ;#6E58: ED B0
        call    BASIC_DSUB                                     ;#6E5A: CD 8C 26
        ld      ix,BASIC_GETUINT                               ;#6E5D: DD 21 32 54
        call    CALL_BASIC                                     ;#6E61: CD 1E 73
        ld      c,e                                            ;#6E64: 4B
        ld      b,d                                            ;#6E65: 42
        pop     hl                                             ;#6E66: E1
        ret                                                    ;#6E67: C9

FP_CONST_65536:
        ; Double-precision constant 65536.0 (BCD); loaded into BIOS_ARG at 6E18h
        dh      "4565536000000000"                             ;#6E68: 45 65 53 60 00 00 00 00

ERR_MAP_TABLE:
        ; 23-byte table scanned by MAP_DISK_TO_BASIC_ERROR (7260h); was mis-decoded code
        dh      "790649095C5523E56F2241652A66F3C9"             ;#6E70: 79 06 49 09 5C 55 23 E5 6F 22 41 65 2A 66 F3 C9
        dh      "48214561224FF3"                               ;#6E80: 48 21 45 61 22 4F F3
        ret                                                    ;#6E87: C9

BASIC_FILES:
        ; FILES statement: list directory filenames to the screen
        ; Original label: FILES
        call    PATCH_FRAME_RETURN                             ;#6E88: CD 80 73
        ld      d,0                                            ;#6E8B: 16 00
        jr      z,PREP_WILD_FILE_OP                            ;#6E8D: 28 06
        call    PARSE_VALID_FILENAME                           ;#6E8F: CD 80 6F
        ; Original label: RBSAVE
        push    hl                                             ;#6E92: E5
        jr      FILES_BUILD_SEARCH                             ;#6E93: 18 04

PREP_WILD_FILE_OP:
        ; Expand filename wildcards (FILL_NAME_WILD) and build WORK_FCB for a file op
        push    hl                                             ;#6E95: E5
        call    FILL_NAME_WILD                                 ;#6E96: CD FE 6F
FILES_BUILD_SEARCH:
        ; Build WORK_FCB and search (alt entry skipping wildcard fill)
        call    BUILD_WORK_FCB                                 ;#6E99: CD 63 6F
        ld      a,(BIOS_PRTFLG)                                ;#6E9C: 3A 16 F4
        and     a                                              ;#6E9F: A7
        push    af                                             ;#6EA0: F5
        call    SEARCH_FILE                                    ;#6EA1: CD 45 66
        jp      z,RAISE_ERR_FILE_NOT_FOUND                     ;#6EA4: CA 12 73
        ld      ix,BASIC_CRLF                                  ;#6EA7: DD 21 23 73
        call    CALL_BASIC                                     ;#6EAB: CD 1E 73
FILES_PRINT_ENTRY:
        ; Print one matching directory entry's name
        ld      hl,DIR_SEARCH_DTA+FCB_OFFSET_FILENAME          ;#6EAE: 21 B3 F5
        ld      b,0Bh                                          ;#6EB1: 06 0B
FILES_PRINT_CHAR:
        ; Print each filename char (insert '.' before the extension)
        ld      a,(hl)                                         ;#6EB3: 7E
        inc     hl                                             ;#6EB4: 23
        rst     BIOS_OUTDO                                     ;#6EB5: DF
        ld      a,b                                            ;#6EB6: 78
        cp      4                                              ;#6EB7: FE 04
        jr      nz,FILES_NEXT_CHAR                             ;#6EB9: 20 08
        ld      a,(hl)                                         ;#6EBB: 7E
        cp      CHAR_SPACE                                     ;#6EBC: FE 20
        jr      z,FILES_PRINT_SEP                              ;#6EBE: 28 02
        ld      a,2Eh                                          ;#6EC0: 3E 2E

FILES_PRINT_SEP:
        ; Print the name/extension separator char
        rst     BIOS_OUTDO                                     ;#6EC2: DF

FILES_NEXT_CHAR:
        ; Loop to the next filename char
        djnz    FILES_PRINT_CHAR                               ;#6EC3: 10 EE
        ; Original label: RBLOAD at 6EC6h (overlapping entry)
        call    BIOS_CKCNTC                                    ;#6EC5: CD BD 00
        pop     af                                             ;#6EC8: F1
FILES_COLUMN_CHECK:
        ; Check the cursor position for column wrapping
        push    af                                             ;#6EC9: F5
        ld      a,(BIOS_LINLEN)                                ;#6ECA: 3A B0 F3
        ld      b,a                                            ;#6ECD: 47
        ld      a,(BIOS_TTYPOS)                                ;#6ECE: 3A 61 F6
        jr      z,FILES_CHECK_WIDTH                            ;#6ED1: 28 05
        ld      b,50h                                          ;#6ED3: 06 50
        ld      a,(BIOS_LPTPOS)                                ;#6ED5: 3A 15 F4
FILES_CHECK_WIDTH:
        ; Compare the cursor position against the line width
        and     a                                              ;#6ED8: A7
        jr      z,FILES_SEARCH_NEXT                            ;#6ED9: 28 0F
        add     a,0Ch                                          ;#6EDB: C6 0C
        cp      b                                              ;#6EDD: B8
        jr      nc,FILES_NEWLINE                               ;#6EDE: 30 03
        ld      a,CHAR_SPACE                                   ;#6EE0: 3E 20
        rst     BIOS_OUTDO                                     ;#6EE2: DF

FILES_NEWLINE:
        ; Emit a CRLF between directory columns
        ld      ix,BASIC_CRDO                                  ;#6EE3: DD 21 28 73
        call    nc,CALL_BASIC                                  ;#6EE7: D4 1E 73
FILES_SEARCH_NEXT:
        ; Search for the next matching directory entry
        ld      de,WORK_FCB                                    ;#6EEA: 11 68 F5
        xor     a                                              ;#6EED: AF
        ld      (WORK_FCB_EXTENT),a                            ;#6EEE: 32 74 F5
        call    BDOS_SEARCH_NEXT                               ;#6EF1: CD 06 50
RBLOAD_EXIT_BASIC:
        ; RBLOAD loop exit: pop the frame and call BASIC ROM 4AFFh (CALBAS)
        inc     a                                              ;#6EF4: 3C
        jr      nz,FILES_PRINT_ENTRY                           ;#6EF5: 20 B7
        pop     af                                             ;#6EF7: F1
RBLOAD_EXIT_BASIC_POP:
        ; Entry popping HL only (skips the status check), then CALBAS 4AFFh
        pop     hl                                             ;#6EF8: E1
        ld      ix,BASIC_FINPRT                                ;#6EF9: DD 21 FF 4A
        jp      CALL_BASIC                                     ;#6EFD: C3 1E 73

BASIC_KILL:
        ; KILL statement: delete a disk file (drives BDOS_DELETE)
        ; Original label: KILL
        call    PATCH_FRAME_RETURN                             ;#6F00: CD 80 73
        call    PARSE_WILD_FILENAME                            ;#6F03: CD 96 6F
        call    READ_CUR_CHAR                                  ;#6F06: CD DA 72
        ret     nz                                             ;#6F09: C0
        call    SCAN_FILE_TABLE                                ;#6F0A: CD EA 65
        jp      z,RAISE_ERR_FILE_STILL_OPEN                    ;#6F0D: CA A2 71
        call    BUILD_WORK_FCB                                 ;#6F10: CD 63 6F
        push    hl                                             ;#6F13: E5
        ld      de,WORK_FCB                                    ;#6F14: 11 68 F5
        call    BDOS_DELETE                                    ;#6F17: CD 6C 43
        and     a                                              ;#6F1A: A7
        ; 6F1Dh = H.POSD entry (HPOSD_STUB jp target): ld (hl),e/pop hl/ret
        jp      nz,RAISE_ERR_FILE_NOT_FOUND                    ;#6F1B: C2 12 73
        pop     hl                                             ;#6F1E: E1
        ret                                                    ;#6F1F: C9

OPEN_BANNER_CHECK:
        ; Anti-tamper: checksum the "Microsol" banner on every OPEN; ABI is just BC=1Ch
        ; Original label: NAME
        push    af                                             ;#6F20: F5
        push    bc                                             ;#6F21: C5
        push    de                                             ;#6F22: D5
        push    hl                                             ;#6F23: E5
        push    ix                                             ;#6F24: DD E5
        push    iy                                             ;#6F26: FD E5
        ld      hl,DOS_ON_VECTOR                               ;#6F28: 21 68 F3
        ld      bc,138Eh                                       ;#6F2B: 01 8E 13
        add     hl,bc                                          ;#6F2E: 09
        add     hl,bc                                          ;#6F2F: 09
        add     hl,bc                                          ;#6F30: 09
        add     hl,bc                                          ;#6F31: 09
        ld      bc,26h                                         ;#6F32: 01 26 00
        add     hl,bc                                          ;#6F35: 09
        call    BANNER_CHECKSUM                                ;#6F36: CD 80 72
        xor     a                                              ;#6F39: AF
        sbc     hl,de                                          ;#6F3A: ED 52
        call    GET_DRIVE_WORKBLOCK                            ;#6F3C: CD BD 5F
        pop     iy                                             ;#6F3F: FD E1
        pop     ix                                             ;#6F41: DD E1
        pop     hl                                             ;#6F43: E1
        pop     de                                             ;#6F44: D1
        pop     bc                                             ;#6F45: C1
        pop     af                                             ;#6F46: F1
        ld      bc,1Ch                                         ;#6F47: 01 1C 00
        ret                                                    ;#6F4A: C9

CHGET_VIA_SLOT:
        ; Unused: CHGET through the ROM slot (BIOS_CHGET via CALL_ROM_SLOT)
        push    ix                                             ;#6F4B: DD E5
        ld      ix,BIOS_CHGET                                  ;#6F4D: DD 21 9F 00
        call    CALL_ROM_SLOT                                  ;#6F51: CD AB 40
        pop     ix                                             ;#6F54: DD E1
        ret                                                    ;#6F56: C9

CHPUT_VIA_SLOT:
        ; Unused: CHPUT through the ROM slot (BIOS_CHPUT via CALL_ROM_SLOT)
        push    ix                                             ;#6F57: DD E5
        ld      ix,BIOS_CHPUT                                  ;#6F59: DD 21 A2 00
        call    CALL_ROM_SLOT                                  ;#6F5D: CD AB 40
        pop     ix                                             ;#6F60: DD E1
        ret                                                    ;#6F62: C9

BUILD_WORK_FCB:
        ; Build WORK_FCB: resolve drive (RESOLVE_DRIVE_ARG), copy name (SET_FCB_NAME)
        call    RESOLVE_DRIVE_ARG                              ;#6F63: CD E3 65
        inc     a                                              ;#6F66: 3C
        ld      (WORK_FCB),a                                   ;#6F67: 32 68 F5
        push    hl                                             ;#6F6A: E5
        push    de                                             ;#6F6B: D5
        call    SET_FCB_NAME                                   ;#6F6C: CD 57 66
        pop     de                                             ;#6F6F: D1
        pop     hl                                             ;#6F70: E1
        ret                                                    ;#6F71: C9

GET_DRIVE_NUM_BASIC:
        ; Eval drive arg via BASIC (6A0Eh); require D<9 else RAISE_ERR_BAD_DRIVE_NAME
        ld      ix,BASIC_GET_FILESPEC                          ;#6F72: DD 21 0E 6A
        call    CALL_BASIC                                     ;#6F76: CD 1E 73
        ld      a,d                                            ;#6F79: 7A
        cp      9                                              ;#6F7A: FE 09
        ret     c                                              ;#6F7C: D8
        jp      RAISE_ERR_BAD_DRIVE_NAME                       ;#6F7D: C3 9C 71

PARSE_VALID_FILENAME:
        ; Parse name, expand wildcards, reject ILLEGAL_NAME_CHARS (else bad filename)
        call    GET_DRIVE_NUM_BASIC                            ;#6F80: CD 72 6F
        push    hl                                             ;#6F83: E5
        ld      hl,BIOS_FILNAM                                 ;#6F84: 21 66 F8
        ld      b,0Bh                                          ;#6F87: 06 0B
PVF_SCAN_NAME:
        ; Scan for a non-space char (all-space name -> fill wildcards)
        ld      a,(hl)                                         ;#6F89: 7E
        inc     hl                                             ;#6F8A: 23
        cp      ASCII_SPACE                                    ;#6F8B: FE 20
        jr      nz,EXPAND_NAME_AND_EXT                         ;#6F8D: 20 0B
        djnz    PVF_SCAN_NAME                                  ;#6F8F: 10 F8
        call    FILL_NAME_WILD                                 ;#6F91: CD FE 6F
        jr      EXPAND_NAME_AND_EXT                            ;#6F94: 18 04

PARSE_WILD_FILENAME:
        ; Parse a filename: get drive, expand '*'->'?' over the 8-char name and 3-char ext
        call    GET_DRIVE_NUM_BASIC                            ;#6F96: CD 72 6F
        push    hl                                             ;#6F99: E5
EXPAND_NAME_AND_EXT:
        ; Expand '*' wildcards over the 8-char name and 3-char ext
        ld      hl,BIOS_FILNAM                                 ;#6F9A: 21 66 F8
        ld      b,8                                            ;#6F9D: 06 08
        call    EXPAND_STAR_WILD                               ;#6F9F: CD F5 6F
        ld      b,3                                            ;#6FA2: 06 03
        call    EXPAND_STAR_WILD                               ;#6FA4: CD F5 6F
        pop     hl                                             ;#6FA7: E1
        db      Z80_OR        ; overlap byte; scf (strict-name) entry at 6FA9h ;#6FA8: F6

VALIDATE_NAME_NO_WILD:
        ; Strict name-validate entry (scf): rejects '?' too; 6FA8h fall-through allows '?'
        scf                                                    ;#6FA9: 37
        push    de                                             ;#6FAA: D5
        push    hl                                             ;#6FAB: E5
        ld      de,BIOS_FILNAM                                 ;#6FAC: 11 66 F8
        push    de                                             ;#6FAF: D5
        ld      b,0Bh                                          ;#6FB0: 06 0B
VALIDATE_CHAR_LOOP:
        ; Check each name char against ILLEGAL_NAME_CHARS
        push    bc                                             ;#6FB2: C5
        ld      a,(de)                                         ;#6FB3: 1A
        ld      hl,ILLEGAL_NAME_CHARS                          ;#6FB4: 21 CC 6F
        ld      bc,0Dh                                         ;#6FB7: 01 0D 00
        jr      c,VALIDATE_CPIR                                ;#6FBA: 38 01
        dec     bc                                             ;#6FBC: 0B
VALIDATE_CPIR:
        ; cpir-search the illegal-char list for the current char
        cpir                                                   ;#6FBD: ED B1
        jr      z,NAME_INVALID                                 ;#6FBF: 28 31
        pop     bc                                             ;#6FC1: C1
        inc     de                                             ;#6FC2: 13
        djnz    VALIDATE_CHAR_LOOP                             ;#6FC3: 10 ED
        pop     hl                                             ;#6FC5: E1
        call    FIND_NAME_SPACE                                ;#6FC6: CD D9 6F
        pop     hl                                             ;#6FC9: E1
        pop     de                                             ;#6FCA: D1
        ret                                                    ;#6FCB: C9

ILLEGAL_NAME_CHARS:
        ; Chars rejected in a filename: . " / \ [ ] : + = ; , * ? (cpir-searched)
        db      ".", 22h, "/", 5Ch, "[]:+=;,*?"                ;#6FCC: 2E 22 2F 5C 5B 5D 3A 2B 3D 3B 2C 2A 3F

FIND_NAME_SPACE:
        ; Search the 8.3 filename for a space via SCAN_FOR_CHAR (name then ext)
        ld      a,ASCII_SPACE                                  ;#6FD9: 3E 20
        cp      (hl)                                           ;#6FDB: BE
        jr      z,NAME_INVALID                                 ;#6FDC: 28 14
        ld      b,7                                            ;#6FDE: 06 07
        call    SCAN_FOR_CHAR                                  ;#6FE0: CD E5 6F
        ld      b,3                                            ;#6FE3: 06 03
SCAN_FOR_CHAR:
        ; Scan B bytes from (HL+1) for the byte in A; Z if found
        inc     hl                                             ;#6FE5: 23
        cp      (hl)                                           ;#6FE6: BE
        jr      z,SCAN_EXT_SPACES                              ;#6FE7: 28 03
        djnz    SCAN_FOR_CHAR                                  ;#6FE9: 10 FA
        ret                                                    ;#6FEB: C9

SCAN_EXT_SPACES:
        ; Verify the rest of the name/ext is spaces (embedded space -> error)
        dec     b                                              ;#6FEC: 05
        ret     z                                              ;#6FED: C8
        inc     hl                                             ;#6FEE: 23
        cp      (hl)                                           ;#6FEF: BE
        jr      z,SCAN_EXT_SPACES                              ;#6FF0: 28 FA
NAME_INVALID:
        ; Trampoline to RAISE_ERR_BAD_FILE_NAME (bad filename, out of jr range)
        jp      RAISE_ERR_BAD_FILE_NAME                        ;#6FF2: C3 0F 73

EXPAND_STAR_WILD:
        ; Scan B name chars; on first '*' (2Ah) fill rest with '?' (DOS wildcard)
        ld      a,(hl)                                         ;#6FF5: 7E
        cp      "*"                                            ;#6FF6: FE 2A
        jr      z,FILL_WILD_LOOP                               ;#6FF8: 28 09
        inc     hl                                             ;#6FFA: 23
        djnz    EXPAND_STAR_WILD                               ;#6FFB: 10 F8
        ret                                                    ;#6FFD: C9

FILL_NAME_WILD:
        ; Fill all 11 BIOS_FILNAM bytes with '?' (3Fh); 7003h continues fill from HL
        ld      hl,BIOS_FILNAM                                 ;#6FFE: 21 66 F8
        ld      b,0Bh                                          ;#7001: 06 0B
FILL_WILD_LOOP:
        ; Fill loop writing '?' (3Fh) bytes
        ld      (hl),"?"                                       ;#7003: 36 3F
        inc     hl                                             ;#7005: 23
        djnz    FILL_WILD_LOOP                                 ;#7006: 10 FB
        ret                                                    ;#7008: C9

BASIC_LOF:
        ; LOF function: return the length in records of an open file
        ; Original label: LOF
        ld      bc,10h                                         ;#7009: 01 10 00
        ; Original label: LOC at 700Dh (overlapping entry)
        db      Z80_LD_DE        ; overlap byte; ld bc,21h (BASIC_LOC) entry at 700Dh ;#700C: 11

BASIC_LOC:
        ; LOC function: return the current record position of an open file
        ld      bc,21h                                         ;#700D: 01 21 00
        call    PATCH_FRAME_RETURN                             ;#7010: CD 80 73
        push    bc                                             ;#7013: C5
        ld      ix,BASIC_FRCBYTE                               ;#7014: DD 21 1F 52
        call    CALL_BASIC                                     ;#7018: CD 1E 73
        ld      ix,BASIC_GET_FCB                               ;#701B: DD 21 6D 6A
        call    CALL_BASIC                                     ;#701F: CD 1E 73
        jp      c,RAISE_ERR_ILLEGAL_FUNCTION_CALL              ;#7022: DA 15 73
        jp      z,RAISE_ERR_FILE_NOT_OPEN                      ;#7025: CA 00 73
        pop     bc                                             ;#7028: C1
        inc     hl                                             ;#7029: 23
        ld      e,(hl)                                         ;#702A: 5E
        inc     hl                                             ;#702B: 23
        ld      d,(hl)                                         ;#702C: 56
        ex      de,hl                                          ;#702D: EB
        add     hl,bc                                          ;#702E: 09
        ld      c,(hl)                                         ;#702F: 4E
        inc     hl                                             ;#7030: 23
        ld      b,(hl)                                         ;#7031: 46
        inc     hl                                             ;#7032: 23
        ld      e,(hl)                                         ;#7033: 5E
        inc     hl                                             ;#7034: 23
        ld      d,(hl)                                         ;#7035: 56
        ex      de,hl                                          ;#7036: EB
        push    bc                                             ;#7037: C5
        ld      ix,BASIC_FLOAT_UHL                             ;#7038: DD 21 FF 46
        call    CALL_BASIC                                     ;#703C: CD 1E 73
        ; BC:DE = 65536.0 as an MSX single real: the high word floated by
        ; BASIC_FLOAT_UHL is scaled, the low word added (FRCDBL + DADD) to build the
        ; 32-bit FCB field as a double.
        ld      bc,6545h                                       ;#703F: 01 45 65
        ld      de,6053h                                       ;#7042: 11 53 60
        call    BASIC_FMULS                                    ;#7045: CD 5C 32
        ld      hl,BIOS_DAC                                    ;#7048: 21 F6 F7
        ld      de,BIOS_ARG                                    ;#704B: 11 47 F8
        ld      bc,8                                           ;#704E: 01 08 00
        ldir                                                   ;#7051: ED B0
        pop     hl                                             ;#7053: E1
        ld      ix,BASIC_FLOAT_UHL                             ;#7054: DD 21 FF 46
        call    CALL_BASIC                                     ;#7058: CD 1E 73
        call    BASIC_FRCDBL                                   ;#705B: CD 42 30
        jp      BASIC_DADD                                     ;#705E: C3 9A 26

BASIC_DSKF:
        ; DSKF function: return the number of free clusters on a drive
        ; Original label: DSKF
        call    PATCH_FRAME_RETURN                             ;#7061: CD 80 73
        ld      ix,BASIC_FRCBYTE                               ;#7064: DD 21 1F 52
        call    CALL_BASIC                                     ;#7068: CD 1E 73
        ld      hl,DRIVE_COUNT                                 ;#706B: 21 47 F3
        cp      (hl)                                           ;#706E: BE
        jr      z,DSKF_QUERY                                   ;#706F: 28 03
        jp      nc,RAISE_ERR_BAD_DRIVE_NAME                    ;#7071: D2 9C 71
DSKF_QUERY:
        ; Query free clusters for the drive (BDOS_ALLOC_INFO)
        ld      e,a                                            ;#7074: 5F
        call    BDOS_ALLOC_INFO                                ;#7075: CD 5D 50
        jp      BASIC_MAKINT                                   ;#7078: C3 99 2F

BASIC_COPY:
        ; COPY statement: duplicate a file via the DKCOPY worker
        ; Original label: DKCOPY
        call    PATCH_FRAME_RETURN                             ;#707B: CD 80 73
        call    PARSE_VALID_FILENAME                           ;#707E: CD 80 6F
        call    SCAN_FILE_TABLE                                ;#7081: CD EA 65
        jp      z,RAISE_ERR_FILE_STILL_OPEN                    ;#7084: CA A2 71
        call    BUILD_WORK_FCB                                 ;#7087: CD 63 6F
        push    hl                                             ;#708A: E5
        ld      a,(DEFAULT_DRIVE)                              ;#708B: 3A 47 F2
        inc     a                                              ;#708E: 3C
        ld      (COPY_DEST_SPEC),a                             ;#708F: 32 8D F5
        ld      hl,WORK_FCB_NAME                               ;#7092: 21 69 F5
        ld      de,COPY_DEST_NAME                              ;#7095: 11 8E F5
        ld      bc,24h                                         ;#7098: 01 24 00
        ldir                                                   ;#709B: ED B0
        pop     hl                                             ;#709D: E1
        call    READ_CUR_CHAR                                  ;#709E: CD DA 72
        jr      z,COPY_START                                   ;#70A1: 28 20
        call    REQUIRE_DELIM                                  ;#70A3: CD D0 72
        db      TOKEN_BASIC_TO ; REQUIRE_DELIM inline token    ;#70A6: D9
        call    PARSE_VALID_FILENAME                           ;#70A7: CD 80 6F
        call    SCAN_FILE_TABLE                                ;#70AA: CD EA 65
        jp      z,RAISE_ERR_FILE_STILL_OPEN                    ;#70AD: CA A2 71
        call    RESOLVE_DRIVE_ARG                              ;#70B0: CD E3 65
        inc     a                                              ;#70B3: 3C
        ld      (COPY_DEST_SPEC),a                             ;#70B4: 32 8D F5
        push    hl                                             ;#70B7: E5
        ld      de,COPY_DEST_NAME                              ;#70B8: 11 8E F5
        call    COPY_FILENAME_TO                               ;#70BB: CD 5A 66
        pop     hl                                             ;#70BE: E1
        call    READ_CUR_CHAR                                  ;#70BF: CD DA 72
        ret     nz                                             ;#70C2: C0

COPY_START:
        ; Search the source file, then fall into the per-file copy
        push    hl                                             ;#70C3: E5
        call    SEARCH_FILE                                    ;#70C4: CD 45 66
        jp      z,RAISE_ERR_FILE_NOT_FOUND                     ;#70C7: CA 12 73
COPY_ONE_FILE:
        ; Set up and copy one matched file (loops for wildcards)
        call    BIOS_CKCNTC                                    ;#70CA: CD BD 00
        ld      bc,COPY_DEST_SPEC                              ;#70CD: 01 8D F5
        ld      de,COPY_DEST_FCB                               ;#70D0: 11 D7 F5
        ld      hl,DIR_SEARCH_DTA                              ;#70D3: 21 B2 F5
        ld      a,0Ch                                          ;#70D6: 3E 0C
COPY_MERGE_NAME:
        ; Merge the dest name (source char where the dest spec is '?')
        push    af                                             ;#70D8: F5
        ld      a,(bc)                                         ;#70D9: 0A
        cp      "?"                                            ;#70DA: FE 3F
        jr      nz,COPY_MERGE_STORE                            ;#70DC: 20 01
        ld      a,(hl)                                         ;#70DE: 7E
COPY_MERGE_STORE:
        ; Store the resolved destination-name char
        ld      (de),a                                         ;#70DF: 12
        inc     bc                                             ;#70E0: 03
        inc     de                                             ;#70E1: 13
        inc     hl                                             ;#70E2: 23
        pop     af                                             ;#70E3: F1
        dec     a                                              ;#70E4: 3D
        jr      nz,COPY_MERGE_NAME                             ;#70E5: 20 F1
        ld      hl,DIR_SEARCH_DTA                              ;#70E7: 21 B2 F5
        ld      de,COPY_DEST_FCB                               ;#70EA: 11 D7 F5
        ld      b,0Ch                                          ;#70ED: 06 0C
COPY_CHECK_SAME:
        ; Verify the source and destination aren't the same file
        ld      a,(de)                                         ;#70EF: 1A
        cp      (hl)                                           ;#70F0: BE
        jr      nz,COPY_OPEN_FILES                             ;#70F1: 20 07
        inc     hl                                             ;#70F3: 23
        inc     de                                             ;#70F4: 13
        djnz    COPY_CHECK_SAME                                ;#70F5: 10 F8
        jp      RAISE_ERR_ILLEGAL_FUNCTION_CALL                ;#70F7: C3 15 73

COPY_OPEN_FILES:
        ; Check memory, open the source, create the destination
        call    CHECK_LOAD_MEMORY_ROOM                         ;#70FA: CD 6C 71
        push    hl                                             ;#70FD: E5
        xor     a                                              ;#70FE: AF
        ld      (DIR_SEARCH_DTA+FCB_OFFSET_EXTENT),a           ;#70FF: 32 BE F5
        ld      de,DIR_SEARCH_DTA                              ;#7102: 11 B2 F5
        call    BDOS_OPEN                                      ;#7105: CD 62 44
        ld      de,COPY_DEST_FCB                               ;#7108: 11 D7 F5
        call    BDOS_CREATE                                    ;#710B: CD 1D 46
        and     a                                              ;#710E: A7
        jp      nz,RAISE_ERR_TOO_MANY_FILES                    ;#710F: C2 AB 71
        ld      l,a                                            ;#7112: 6F
        ld      h,a                                            ;#7113: 67
        ld      (DIR_SEARCH_DTA+FCB_OFFSET_RANDOM_RECORD),hl   ;#7114: 22 D3 F5
        ld      (DIR_SEARCH_DTA+FCB_OFFSET_RANDOM_RECORD+2),hl ;#7117: 22 D5 F5
        ld      (COPY_DEST_FCB+FCB_OFFSET_RANDOM_RECORD),hl    ;#711A: 22 F8 F5
        ld      (COPY_DEST_FCB+FCB_OFFSET_RANDOM_RECORD+2),hl  ;#711D: 22 FA F5
        inc     hl                                             ;#7120: 23
        ; record size 1; reuses F5C0h
        ld      (DIR_SEARCH_DTA+FCB_OFFSET_EXTENT_HIGH),hl     ;#7121: 22 C0 F5
        ; record size = 1
        ld      (COPY_DEST_FCB+FCB_OFFSET_EXTENT_HIGH),hl      ;#7124: 22 E5 F5
        pop     hl                                             ;#7127: E1
COPY_BLOCK_LOOP:
        ; COPY loop: read a source block (BDOS_READ_RANDOM_BLOCK) then write it
        push    hl                                             ;#7128: E5
        ld      de,DIR_SEARCH_DTA                              ;#7129: 11 B2 F5
        call    BDOS_READ_RANDOM_BLOCK                         ;#712C: CD B2 47
        ld      a,l                                            ;#712F: 7D
        or      h                                              ;#7130: B4
        jr      z,COPY_FILE_DONE                               ;#7131: 28 09
        ld      de,COPY_DEST_FCB                               ;#7133: 11 D7 F5
        call    WRITE_BLOCK_CHECKED                            ;#7136: CD 8F 71
        pop     hl                                             ;#7139: E1
        jr      COPY_BLOCK_LOOP                                ;#713A: 18 EC

COPY_FILE_DONE:
        ; Copy the timestamp, close the dest, search the next source
        pop     hl                                             ;#713C: E1
        ld      hl,(COPY_FILE_DATE)                            ;#713D: 2A C6 F5
        ld      (COPY_DEST_DATE),hl                            ;#7140: 22 EB F5
        ld      hl,(COPY_FILE_TIME)                            ;#7143: 2A C8 F5
        ld      (COPY_DEST_TIME),hl                            ;#7146: 22 ED F5
        ld      de,COPY_DEST_FCB                               ;#7149: 11 D7 F5
        call    BDOS_CLOSE                                     ;#714C: CD 6F 45
        ld      hl,DIR_SEARCH_DTA                              ;#714F: 21 B2 F5
        ld      (DTA_POINTER),hl                               ;#7152: 22 3D F2
        ld      de,WORK_FCB                                    ;#7155: 11 68 F5
        xor     a                                              ;#7158: AF
        ld      (WORK_FCB_EXTENT),a                            ;#7159: 32 74 F5
        call    BDOS_SEARCH_NEXT                               ;#715C: CD 06 50
        inc     a                                              ;#715F: 3C
        jp      nz,COPY_ONE_FILE                               ;#7160: C2 CA 70
        pop     hl                                             ;#7163: E1
        ret                                                    ;#7164: C9

CHECK_LOAD_MEMORY:
        ; Save BLOAD addr (FCBFh)/count (F87Dh); verify room down to STREND (F6C6h)
        ld      (BIOS_SAVENT),hl                               ;#7165: 22 BF FC
        ld      (BIOS_SAVEND),bc                               ;#7168: ED 43 7D F8
CHECK_LOAD_MEMORY_ROOM:
        ; Entry skipping the arg save; only verify room down to STREND
        ld      hl,-200h                                       ;#716C: 21 00 FE
        add     hl,sp                                          ;#716F: 39
        jr      nc,SET_DTA_NULBUF                              ;#7170: 30 0D
        ld      de,(BIOS_STREND)                               ;#7172: ED 5B C6 F6
        and     a                                              ;#7176: A7
        sbc     hl,de                                          ;#7177: ED 52
        jr      c,SET_DTA_NULBUF                               ;#7179: 38 04
        ld      a,h                                            ;#717B: 7C
        and     a                                              ;#717C: A7
        jr      nz,SET_DTA_AND_RET                             ;#717D: 20 07
SET_DTA_NULBUF:
        ; Point the DTA (DTA_POINTER) at BIOS_NULBUF for a 100h-byte transfer
        ld      de,(BIOS_NULBUF)                               ;#717F: ED 5B 62 F8
        ld      hl,100h                                        ;#7183: 21 00 01
SET_DTA_AND_RET:
        ; Store the DTA pointer (DE) and return
        ld      (DTA_POINTER),de                               ;#7186: ED 53 3D F2
        ret                                                    ;#718A: C9

WRITE_DTA_BLOCK:
        ; Write the disk buffer (F353h) via random-block write; "Disco cheio" on full
        ld      de,(FCB_BASE_PTR)                              ;#718B: ED 5B 53 F3
WRITE_BLOCK_CHECKED:
        ; Write a block via BDOS_WRITE_RANDOM_BLOCK; raise disk-full error on failure
        call    BDOS_WRITE_RANDOM_BLOCK                        ;#718F: CD BE 47
        and     a                                              ;#7192: A7
        ret     z                                              ;#7193: C8
        jr      RAISE_ERR_DISK_FULL                            ;#7194: 18 12

RAISE_ERR_BAD_FAT:
        ; Raise disk error 60 (E=3Ch, "Bad FAT"); CDX-2 "Erro na FAT"
        ; Original label: DERBAT
        ld      e,ERROR_BAD_FAT                                ;#7196: 1E 3C
        db      Z80_LD_BC                                      ;#7198: 01

RAISE_ERR_BAD_FILE_MODE:
        ; Raise disk error 61 (E=3Dh, "Bad file mode"); CDX-2 "Acesso incorreto"
        ; Original label: DERBFM
        ld      e,ERROR_BAD_FILE_MODE                          ;#7199: 1E 3D
        db      Z80_LD_BC                                      ;#719B: 01

RAISE_ERR_BAD_DRIVE_NAME:
        ; Raise disk error 62 (E=3Eh, "Bad drive name"); CDX-2 "Drive invalido"
        ; Original label: DERBDN
        ld      e,ERROR_BAD_DRIVE_NAME                         ;#719C: 1E 3E
        db      Z80_LD_BC                                      ;#719E: 01

RAISE_ERR_BAD_SECTOR_NUMBER:
        ; Raise disk error 63 (E=3Fh, "Bad sector number"); CDX-2 "Setor invalido"
        ; Original label: DERBTS
        ld      e,ERROR_BAD_SECTOR_NUMBER                      ;#719F: 1E 3F
        db      Z80_LD_BC                                      ;#71A1: 01

RAISE_ERR_FILE_STILL_OPEN:
        ; Raise disk error 64 (E=40h, "File still open"); CDX-2 "Arquivo ja aberto"
        ; Original label: DERFSO
        ld      e,ERROR_FILE_STILL_OPEN                        ;#71A2: 1E 40
        db      Z80_LD_BC                                      ;#71A4: 01

RAISE_ERR_FILE_ALREADY_EXISTS:
        ; Raise disk error 65 (E=41h, "File already exists"); CDX-2 "Arquivo existente"
        ; Original label: DERFAE
        ld      e,ERROR_FILE_ALREADY_EXISTS                    ;#71A5: 1E 41
        db      Z80_LD_BC                                      ;#71A7: 01

RAISE_ERR_DISK_FULL:
        ; Raise disk error 66 (E=42h, "Disk full"); CDX-2 "Disco cheio"
        ; Original label: DERFUL
        ld      e,ERROR_DISK_FULL                              ;#71A8: 1E 42
        db      Z80_LD_BC                                      ;#71AA: 01

RAISE_ERR_TOO_MANY_FILES:
        ; Raise disk error 67 (E=43h, "Too many files"); CDX-2 "Diretorio cheio"
        ; Original label: DERTMF
        ld      e,ERROR_TOO_MANY_FILES                         ;#71AB: 1E 43
        db      Z80_LD_BC                                      ;#71AD: 01

RAISE_ERR_DISK_WRITE_PROTECTED:
        ; Raise disk error 68 (E=44h, "Disk write protected"); CDX-2 "Disco protegido"
        ; Original label: DERFWP
        ld      e,ERROR_DISK_WRITE_PROTECTED                   ;#71AE: 1E 44
        db      Z80_LD_BC                                      ;#71B0: 01

RAISE_ERR_DISK_IO_ERROR:
        ; Raise disk error 69 (E=45h, "Disk I/O error"); CDX-2 "Erro de E/S"
        ; Original label: DERIOE
        ld      e,ERROR_DISK_IO_ERROR                          ;#71B1: 1E 45
        db      Z80_LD_BC                                      ;#71B3: 01

RAISE_ERR_DISK_OFFLINE:
        ; Raise disk error 70 (E=46h, "Disk offline"); CDX-2 "Disco desconectado"
        ; Original label: DEROFF
        ld      e,ERROR_DISK_OFFLINE                           ;#71B4: 1E 46
        db      Z80_LD_BC                                      ;#71B6: 01

RAISE_ERR_RENAME_ACROSS_DISK:
        ; Raise disk error 71 (E=47h, "Rename across disk"); CDX-2 "Erro ao renomear"
        ; Original label: DERRAD
        ld      e,ERROR_RENAME_ACROSS_DISK                     ;#71B7: 1E 47
        ld      bc,0                                           ;#71B9: 01 00 00
RAISE_DISK_ERROR:
        ; Funnel for errors 60-71: stash code, call 6B24h, raise via BASIC
        xor     a                                              ;#71BC: AF
        ld      (BIOS_NLONLY),a                                ;#71BD: 32 7C F8
        ld      (BIOS_FLBMEM),a                                ;#71C0: 32 AE FC
        push    de                                             ;#71C3: D5
        ld      ix,BASIC_CLOSE_BUF                             ;#71C4: DD 21 24 6B
        call    CALL_BASIC                                     ;#71C8: CD 1E 73
        pop     de                                             ;#71CB: D1
        ld      ix,BASIC_ERROR                                 ;#71CC: DD 21 6F 40
        jp      CALL_BASIC                                     ;#71D0: C3 1E 73

FIND_ERROR_MSG:
        ; Map disk error code in E (60-71) to its ERROR_MSG_* string (ERRPRT)
        ; Original label: ERRPRT
        ld      a,e                                            ;#71D3: 7B
        cp      3Ch                                            ;#71D4: FE 3C
        ret     c                                              ;#71D6: D8
        cp      48h                                            ;#71D7: FE 48
        ret     nc                                             ;#71D9: D0
        ; 3Bh = the number 59: disk-error codes 3Ch-47h become 1-based indexes into
        ; the 7F00h message pool (entry 0 is the empty ERROR_MSG_NONE).
        sub     3Bh                                            ;#71DA: D6 3B
        ld      b,a                                            ;#71DC: 47
        ld      hl,ERROR_MSG_NONE                              ;#71DD: 21 00 7F
ERRMSG_SKIP_LOOP:
        ; Skip to the B'th NUL-terminated error message
        ld      a,(hl)                                         ;#71E0: 7E
        and     a                                              ;#71E1: A7
        inc     hl                                             ;#71E2: 23
        jr      nz,ERRMSG_SKIP_LOOP                            ;#71E3: 20 FB
        djnz    ERRMSG_SKIP_LOOP                               ;#71E5: 10 F9
        dec     hl                                             ;#71E7: 2B
        ld      de,ERRMSG_STAGED                               ;#71E8: 11 04 F6
        push    de                                             ;#71EB: D5
        ld      bc,16h                                         ;#71EC: 01 16 00
        ldir                                                   ;#71EF: ED B0
        ld      e,1                                            ;#71F1: 1E 01
        pop     hl                                             ;#71F3: E1
        ret                                                    ;#71F4: C9

BASIC_OPEN_FILE:
        ; OPEN a file channel: scan the file table/directory; raise file-open errors
        call    PATCH_FRAME_RETURN                             ;#71F5: CD 80 73
        call    PARSE_WILD_FILENAME                            ;#71F8: CD 96 6F
        call    SCAN_FILE_TABLE                                ;#71FB: CD EA 65
        jp      z,RAISE_ERR_FILE_STILL_OPEN                    ;#71FE: CA A2 71
        call    BUILD_WORK_FCB                                 ;#7201: CD 63 6F
        push    hl                                             ;#7204: E5
        call    SEARCH_FILE                                    ;#7205: CD 45 66
        jp      z,RAISE_ERR_FILE_NOT_FOUND                     ;#7208: CA 12 73
        pop     hl                                             ;#720B: E1
        call    REQUIRE_DELIM                                  ;#720C: CD D0 72
        db      "A"           ; REQUIRE_DELIM inline delimiter ;#720F: 41
        call    REQUIRE_DELIM                                  ;#7210: CD D0 72
        db      "S"           ; REQUIRE_DELIM inline delimiter ;#7213: 53
        call    PARSE_WILD_FILENAME                            ;#7214: CD 96 6F
        ld      a,d                                            ;#7217: 7A
        ; NAME: drive byte of the new name
        ld      (WORK_FCB+10h),a                               ;#7218: 32 78 F5
        push    hl                                             ;#721B: E5
        ld      hl,(WORK_FCB)                                  ;#721C: 2A 68 F5
        and     a                                              ;#721F: A7
        jr      z,NAME_DO_RENAME                               ;#7220: 28 04
        cp      l                                              ;#7222: BD
        jp      nz,RAISE_ERR_RENAME_ACROSS_DISK                ;#7223: C2 B7 71

NAME_DO_RENAME:
        ; Copy the new name and perform the rename (BDOS_RENAME)
        ld      de,SECOND_FCB                                  ;#7226: 11 79 F5
        call    COPY_FILENAME_TO                               ;#7229: CD 5A 66
        ld      de,WORK_FCB                                    ;#722C: 11 68 F5
        call    BDOS_RENAME                                    ;#722F: CD 92 43
        and     a                                              ;#7232: A7
        jp      nz,RAISE_ERR_FILE_ALREADY_EXISTS               ;#7233: C2 A5 71
        pop     hl                                             ;#7236: E1
        ret                                                    ;#7237: C9
        dh      "2A53F8BEC82268F97F56E1F1C9"                   ;#7238: 2A 53 F8 BE C8 22 68 F9 7F 56 E1 F1 C9

BASIC_EOF_FN:
        ; EOF function: peek next file char (READ_FILE_CHAR); return HL=-1 at EOF else 0
        call    PATCH_FRAME_RETURN                             ;#7245: CD 80 73
        push    hl                                             ;#7248: E5
        call    READ_FILE_CHAR                                 ;#7249: CD 2A 68
        ld      hl,0                                           ;#724C: 21 00 00
        jr      nc,EOF_RETURN                                  ;#724F: 30 01
        dec     hl                                             ;#7251: 2B
EOF_RETURN:
        ; Return the EOF result (0 or -1) and stash the peeked char
        push    af                                             ;#7252: F5
        call    BASIC_MAKINT                                   ;#7253: CD 99 2F
        pop     af                                             ;#7256: F1
        pop     hl                                             ;#7257: E1
        inc     hl                                             ;#7258: 23
        inc     hl                                             ;#7259: 23
        inc     hl                                             ;#725A: 23
        ld      (hl),a                                         ;#725B: 77
        ret                                                    ;#725C: C9
        nop                                                    ;#725D: 00
        nop                                                    ;#725E: 00
        nop                                                    ;#725F: 00

MAP_DISK_TO_BASIC_ERROR:
        ; Banner gate: ret z (A=DBh) iff rlc(A)+1==DBh; else map error via 6E70h
        ld      c,a                                            ;#7260: 4F
        call    GET_DISK_ERROR                                 ;#7261: CD AE 47
        ld      b,a                                            ;#7264: 47
        ld      a,0DBh                                         ;#7265: 3E DB
        rlc     c                                              ;#7267: CB 01
        inc     c                                              ;#7269: 0C
        cp      c                                              ;#726A: B9
        ret     z                                              ;#726B: C8
        ld      hl,ERR_MAP_TABLE                               ;#726C: 21 70 6E
        ld      de,83h                                         ;#726F: 11 83 00
        ld      b,17h                                          ;#7272: 06 17
ERRMAP_SCAN:
        ; Scan ERR_MAP_TABLE for the byte matching the one at 0083h
        ld      a,(de)                                         ;#7274: 1A
        cp      (hl)                                           ;#7275: BE
        inc     hl                                             ;#7276: 23
        jr      z,ERRMAP_FOUND                                 ;#7277: 28 04
        djnz    ERRMAP_SCAN                                    ;#7279: 10 F9
        xor     a                                              ;#727B: AF
        ret                                                    ;#727C: C9

ERRMAP_FOUND:
        ; Table match found: return NZ
        or      a                                              ;#727D: B7
        ret                                                    ;#727E: C9
        nop                                                    ;#727F: 00

BANNER_CHECKSUM:
        ; 8-bit sum of C/2 bytes at (HL); pass/fail via the rlc+1==DBh test, ret z on pass
        ; The checksum is never stored: it is an 8-bit sum of C/2 = 13h = 19 bytes
        ; ("Microsol Tecnologia") computed live each OPEN, = 6Dh for the genuine
        ; banner. There is no stored reference either — the expected value is hidden as
        ; the constant DBh at 7265h, compared against rlc(sum)+1: rlc(6Dh)+1 = DBh, so
        ; the genuine banner matches and MAP_DISK_TO_BASIC_ERROR takes its `ret z`
        ; early-out (A=DBh), and BANNER_CHECKSUM then also `ret z` at 729Ah doing
        ; nothing. A tampered banner gives sum<>6Dh, fails the DBh test (NZ), and falls
        ; through to BANNER_CHECK_R_BRANCH which writes the R refresh register to a
        ; workblock-derived address (72AAh) — silent semi-random memory corruption, not
        ; a clean error. (The intervening LOOKUP_DRIVE_WORK/DIV16 calls are dead
        ; obfuscation; the DISK_ERROR_CODE read at 7261h is discarded by ld a,DBh.)
        push    hl                                             ;#7280: E5
        call    GET_DRIVE_WORK_IX                              ;#7281: CD 55 45
        ex      (sp),hl                                        ;#7284: E3
        ld      b,c                                            ;#7285: 41
        rr      b                                              ;#7286: CB 18
        xor     a                                              ;#7288: AF
CHECKSUM_LOOP:
        ; Byte-sum loop of BANNER_CHECKSUM
        ld      c,(hl)                                         ;#7289: 4E
        add     a,c                                            ;#728A: 81
        inc     hl                                             ;#728B: 23
        djnz    CHECKSUM_LOOP                                  ;#728C: 10 FB
        call    MAP_DISK_TO_BASIC_ERROR                        ;#728E: CD 60 72
        push    af                                             ;#7291: F5
        call    LOOKUP_DRIVE_WORK                              ;#7292: CD 63 45
        call    DIV16                                          ;#7295: CD 2F 49
        pop     af                                             ;#7298: F1
        pop     hl                                             ;#7299: E1
        ret     z                                              ;#729A: C8
        ld      bc,13h                                         ;#729B: 01 13 00
        add     hl,bc                                          ;#729E: 09
        ld      a,(hl)                                         ;#729F: 7E
        inc     hl                                             ;#72A0: 23
        ld      h,(hl)                                         ;#72A1: 66
        ld      l,a                                            ;#72A2: 6F
        jr      nz,BANNER_CHECK_R_BRANCH                       ;#72A3: 20 01
        db      Z80_LD_BC         ; overlap byte; ld a,r (BANNER_CHECK_R_BRANCH) at 72A6h ;#72A5: 01

BANNER_CHECK_R_BRANCH:
        ; Tamper payload: write the R refresh reg to a workblock-derived address
        ld      a,r                                            ;#72A6: ED 5F
        ld      c,a                                            ;#72A8: 4F
        add     hl,bc                                          ;#72A9: 09
        ld      (hl),a                                         ;#72AA: 77
        ret                                                    ;#72AB: C9
        nop                                                    ;#72AC: 00
        nop                                                    ;#72AD: 00

DISK_ERROR_VECTOR:
        ; Disk-error vector (DISKVE F323h): map disk error C to a BASIC error via 72C2h
        ; Original label: DBERR
        or      b                                              ;#72AE: B0
        ld      (hl),d                                         ;#72AF: 72
        bit     7,c                                            ;#72B0: CB 79
        jp      nz,RAISE_ERR_BAD_FAT                           ;#72B2: C2 96 71
        res     0,c                                            ;#72B5: CB 81
        ld      b,0                                            ;#72B7: 06 00
        ld      hl,DISK_ERROR_JUMP_TABLE                       ;#72B9: 21 C2 72
        add     hl,bc                                          ;#72BC: 09
        ld      a,(hl)                                         ;#72BD: 7E
        inc     hl                                             ;#72BE: 23
        ld      h,(hl)                                         ;#72BF: 66
        ld      l,a                                            ;#72C0: 6F
        jp      (hl)                                           ;#72C1: E9

DISK_ERROR_JUMP_TABLE:
        ; Disk error code -> RAISE_ERR_* handler word (jp (hl) by DISK_ERROR_VECTOR)
        dw      RAISE_ERR_DISK_WRITE_PROTECTED                 ;#72C2: AE 71
        dw      RAISE_ERR_DISK_OFFLINE                         ;#72C4: B4 71
        dw      RAISE_ERR_DISK_IO_ERROR                        ;#72C6: B1 71
        dw      RAISE_ERR_DISK_IO_ERROR                        ;#72C8: B1 71
        dw      RAISE_ERR_DISK_IO_ERROR                        ;#72CA: B1 71
        dw      RAISE_ERR_DISK_IO_ERROR                        ;#72CC: B1 71
        dw      RAISE_ERR_DISK_IO_ERROR                        ;#72CE: B1 71

REQUIRE_DELIM:
        ; READ_CUR_CHAR, then require it = the inline delimiter byte (else syntax err)
        call    READ_CUR_CHAR                                  ;#72D0: CD DA 72
        ex      (sp),hl                                        ;#72D3: E3
        cp      (hl)                                           ;#72D4: BE
        jr      nz,RAISE_ERR_SYNTAX_ERROR                      ;#72D5: 20 41
        inc     hl                                             ;#72D7: 23
        ex      (sp),hl                                        ;#72D8: E3
        inc     hl                                             ;#72D9: 23
READ_CUR_CHAR:
        ; Re-read the current BASIC text char: dec hl then CALBAS CHRGTR (4666h)
        dec     hl                                             ;#72DA: 2B
READ_NEXT_CHAR:
        ; Advance and read the next BASIC text char (CALBAS CHRGTR); skips the dec hl
        ld      ix,BASIC_CHRGTR                                ;#72DB: DD 21 66 46
        jr      CALL_BASIC                                     ;#72DF: 18 3D
        nop                                                    ;#72E1: 00
        nop                                                    ;#72E2: 00
        nop                                                    ;#72E3: 00

LOPD_HANDLER:
        ; H.LOPD hook: disarm BIOS_HLOPD (store C9h RET), snapshot HIMEM -> HIMEM_SAVE
        ld      a,Z80_RET                                      ;#72E4: 3E C9
        ld      (BIOS_HLOPD),a                                 ;#72E6: 32 D5 FE
        ld      de,(BIOS_HIMEM)                                ;#72E9: ED 5B 4A FC
        ld      (HIMEM_SAVE),de                                ;#72ED: ED 53 49 F3
        ret                                                    ;#72F1: C9

LOPD_HOOK_STUB:
        ; 5-byte CALLF stub (->LOPD_HANDLER) copied to the H.LOPD hook FED5h at 623Bh
        ; Original label: PBHOOK
        rst     BIOS_CALLF                                     ;#72F2: F7
        db      0                 ; CALLF slot byte (patched at install) ;#72F3: 00
        dw      LOPD_HANDLER      ; CALLF target address       ;#72F4: E4 72
        ret                                                    ;#72F6: C9

RAISE_ERR_STRING_FORMULA_TOO_COMPLEX:
        ; Raise BASIC error 16 (E=10h)
        ; Original label: JSTERR
        ld      e,ERROR_STRING_FORMULA_TOO_COMPLEX             ;#72F7: 1E 10
        db      Z80_LD_BC                                      ;#72F9: 01

RAISE_ERR_TYPE_MISMATCH:
        ; Raise BASIC error 13 (E=0Dh, "Type mismatch")
        ld      e,ERROR_TYPE_MISMATCH                          ;#72FA: 1E 0D
        db      Z80_LD_BC                                      ;#72FC: 01

RAISE_ERR_OUT_OF_MEMORY:
        ; Raise BASIC error 7 (E=07h, "Out of memory")
        ld      e,ERROR_OUT_OF_MEMORY                          ;#72FD: 1E 07
        db      Z80_LD_BC                                      ;#72FF: 01

RAISE_ERR_FILE_NOT_OPEN:
        ; Raise BASIC error 59 (E=3Bh, "File not OPEN"); fall into RAISE_BASIC_ERROR
        ld      e,ERROR_FILE_NOT_OPEN                          ;#7300: 1E 3B
        db      Z80_LD_BC                                      ;#7302: 01

RAISE_ERR_INPUT_PAST_END:
        ; Raise BASIC error 55 (E=37h, "Input past end")
        ld      e,ERROR_INPUT_PAST_END                         ;#7303: 1E 37
        db      Z80_LD_BC                                      ;#7305: 01

RAISE_ERR_FIELD_OVERFLOW:
        ; Raise BASIC error 50 (E=32h, "FIELD overflow")
        ld      e,ERROR_FIELD_OVERFLOW                         ;#7306: 1E 32
        db      Z80_LD_BC                                      ;#7308: 01

RAISE_ERR_FILE_ALREADY_OPEN:
        ; Raise BASIC error 54 (E=36h, "File already open")
        ld      e,ERROR_FILE_ALREADY_OPEN                      ;#7309: 1E 36
        db      Z80_LD_BC                                      ;#730B: 01

RAISE_ERR_BAD_FILE_NUMBER:
        ; Raise BASIC error 52 (E=34h, "Bad file number")
        ld      e,ERROR_BAD_FILE_NUMBER                        ;#730C: 1E 34
        db      Z80_LD_BC                                      ;#730E: 01

RAISE_ERR_BAD_FILE_NAME:
        ; Raise BASIC error 56 (E=38h, "Bad file name")
        ld      e,ERROR_BAD_FILE_NAME                          ;#730F: 1E 38
        db      Z80_LD_BC                                      ;#7311: 01

RAISE_ERR_FILE_NOT_FOUND:
        ; Raise BASIC error 53 (E=35h, "File not found")
        ld      e,ERROR_FILE_NOT_FOUND                         ;#7312: 1E 35
        db      Z80_LD_BC                                      ;#7314: 01

RAISE_ERR_ILLEGAL_FUNCTION_CALL:
        ; Raise "Illegal function call" (error 5)
        ld      e,ERROR_ILLEGAL_FUNCTION_CALL                  ;#7315: 1E 05
        db      Z80_LD_BC                                      ;#7317: 01

RAISE_ERR_SYNTAX_ERROR:
        ; Raise "Syntax error" (error 2)
        ld      e,ERROR_SYNTAX_ERROR                           ;#7318: 1E 02
RAISE_BASIC_ERROR:
        ; Call MSX-BASIC's ERROR routine (406Fh) with the error code in E
        ; RAISE_BASIC_ERROR is the tail of an overlapped chain of `ld e,<code>`
        ; entries at 7302h-7318h (disk errors 50-56 = 32h-38h, plus 05h illegal
        ; function and 02h syntax). Each entry is reached by a `jr`, sets E, and
        ; falls through to here, which invokes the BASIC ERROR handler at 406Fh via
        ; CALBAS. REQUIRE_DELIM's `jr nz,7318h` raises a Syntax error.
        ld      ix,BASIC_ERROR                                 ;#731A: DD 21 6F 40
CALL_BASIC:
        ; Inter-slot call of the BASIC-ROM routine in IX (CALBAS), then EI
        call    BIOS_CALBAS                                    ;#731E: CD 59 01
        ei                                                     ;#7321: FB
        ret                                                    ;#7322: C9

READ_BASIC_FRAME_DE:
        ; Read the caller's saved text pointer from the frame; classify the BASIC token
        ; Original label: PARDEV
        ei                                                     ;#7323: FB
        push    hl                                             ;#7324: E5
        push    de                                             ;#7325: D5
        ld      a,(BASIC_CALL_MODE)                            ;#7326: 3A 48 F3
        add     a,a                                            ;#7329: 87
        ld      hl,10h                                         ;#732A: 21 10 00
        jr      nc,PARDEV_FRAME_ADDR                           ;#732D: 30 02
        ld      l,18h                                          ;#732F: 2E 18
PARDEV_FRAME_ADDR:
        ; Compute the frame slot and load the saved text pointer
        add     hl,sp                                          ;#7331: 39
        ld      e,(hl)                                         ;#7332: 5E
        inc     hl                                             ;#7333: 23
        ld      d,(hl)                                         ;#7334: 56
        push    hl                                             ;#7335: E5
        ld      hl,PREP_WILD_FILE_OP                           ;#7336: 21 95 6E
        rst     BIOS_DCOMPR                                    ;#7339: E7
        pop     hl                                             ;#733A: E1
        jr      z,PARDEV_VEC_BSAVE                             ;#733B: 28 0D
        push    hl                                             ;#733D: E5
        ld      hl,FILES_COLUMN_CHECK                          ;#733E: 21 C9 6E
        rst     BIOS_DCOMPR                                    ;#7341: E7
        pop     hl                                             ;#7342: E1
        jr      nz,PARDEV_CHECK_PREFIX                         ;#7343: 20 0B
        ld      de,BLOAD_VECTOR                                ;#7345: 11 77 F3
        jr      PARDEV_STORE_VEC                               ;#7348: 18 03

PARDEV_VEC_BSAVE:
        ; Select BSAVE_VECTOR (BSVCHK) as the device vector
        ld      de,BSAVE_VECTOR                                ;#734A: 11 7A F3
PARDEV_STORE_VEC:
        ; Store the selected device vector into the frame
        ld      (hl),d                                         ;#734D: 72
        dec     hl                                             ;#734E: 2B
        ld      (hl),e                                         ;#734F: 73
PARDEV_CHECK_PREFIX:
        ; Check the text for a "X:" drive-letter prefix
        pop     de                                             ;#7350: D1
        pop     hl                                             ;#7351: E1
        ld      a,e                                            ;#7352: 7B
        cp      2                                              ;#7353: FE 02
        ret     c                                              ;#7355: D8
        ld      a,(hl)                                         ;#7356: 7E
        cp      ":"                                            ;#7357: FE 3A
        jr      z,RAISE_ERR_BAD_FILE_NAME                      ;#7359: 28 B4
        inc     hl                                             ;#735B: 23
        ld      a,(hl)                                         ;#735C: 7E
        cp      ":"                                            ;#735D: FE 3A
        dec     hl                                             ;#735F: 2B
        ret     nz                                             ;#7360: C0
        call    PATCH_FRAME_RETURN                             ;#7361: CD 80 73
        ld      a,(hl)                                         ;#7364: 7E
        and     0DFh                                           ;#7365: E6 DF
        sub     40h                                            ;#7367: D6 40
        push    hl                                             ;#7369: E5
        ld      hl,DRIVE_COUNT                                 ;#736A: 21 47 F3
        cp      (hl)                                           ;#736D: BE
        pop     hl                                             ;#736E: E1
        jr      z,PARDEV_DRIVE_OK                              ;#736F: 28 03
        jp      nc,RAISE_ERR_BAD_DRIVE_NAME                    ;#7371: D2 9C 71
PARDEV_DRIVE_OK:
        ; Valid drive: consume the "X:" prefix
        inc     hl                                             ;#7374: 23
        inc     hl                                             ;#7375: 23
        dec     e                                              ;#7376: 1D
        dec     e                                              ;#7377: 1D
        push    de                                             ;#7378: D5
        inc     e                                              ;#7379: 1C
        pop     de                                             ;#737A: D1
        ret                                                    ;#737B: C9

DEVICE_NAME_STUB:
        ; Disk device-name hook: return A=0 so BASIC handles the device itself (NODEV)
        ; Original label: NODEV
        ei                                                     ;#737C: FB
        ld      a,0                                            ;#737D: 3E 00
        ret                                                    ;#737F: C9

PATCH_FRAME_RETURN:
        ; Overwrite the call frame's return address to resume at RESUME_TO_BASIC
        ei                                                     ;#7380: FB
        push    hl                                             ;#7381: E5
        push    af                                             ;#7382: F5
        ld      a,(BASIC_CALL_MODE)                            ;#7383: 3A 48 F3
        add     a,a                                            ;#7386: 87
        ld      hl,0Ch                                         ;#7387: 21 0C 00
        jr      nc,PATCH_FRAME_SLOT                            ;#738A: 30 02
        ld      l,14h                                          ;#738C: 2E 14
PATCH_FRAME_SLOT:
        ; Compute the frame slot and write the RESUME_TO_BASIC return address
        add     hl,sp                                          ;#738E: 39
        ld      (hl),low(RESUME_TO_BASIC)                      ;#738F: 36 8B
        inc     hl                                             ;#7391: 23
        ld      (hl),high(RESUME_TO_BASIC)                     ;#7392: 36 F3
        pop     af                                             ;#7394: F1
        pop     hl                                             ;#7395: E1
        ret                                                    ;#7396: C9

PRINT_BANKED_STRING:
        ; Print a $-string via $DOSOF/$DOSON slot paging (F36Bh/F368h); relocated to F1C9h
        ; Original label: DATSTR
        call    DOS_OFF_VECTOR                                 ;#7397: CD 6B F3
        ld      a,(de)                                         ;#739A: 1A
        call    DOS_ON_VECTOR                                  ;#739B: CD 68 F3
        inc     de                                             ;#739E: 13
        cp      "$"                                            ;#739F: FE 24
        ret     z                                              ;#73A1: C8
        call    PUT_TTY_CHAR                                   ;#73A2: CD A8 53
        jr      PRINT_BANKED_STRING                            ;#73A5: 18 F0

BANKED_BLKMOV_SRC:
        ; ROM source of BANKED_BLKMOV (relocated to F1D9h)
        call    DOS_OFF_VECTOR                                 ;#73A7: CD 6B F3
        ldir                                                   ;#73AA: ED B0
        call    DOS_ON_VECTOR                                  ;#73AC: CD 68 F3
        ret                                                    ;#73AF: C9

BANKED_FAR_JUMP_SRC:
        ; ROM source of BANKED_FAR_JUMP (relocated to F1E2h)
        call    DOS_OFF_VECTOR                                 ;#73B0: CD 6B F3
        jp      0                                              ;#73B3: C3 00 00

CALL_VECTOR_BANKED_SRC:
        ; ROM source of CALL_VECTOR_BANKED (relocated to F1E8h)
        ld      de,BANKED_CALL_RETURN                          ;#73B6: 11 DE F1
        push    de                                             ;#73B9: D5
        ld      e,(hl)                                         ;#73BA: 5E
        inc     hl                                             ;#73BB: 23
        ld      d,(hl)                                         ;#73BC: 56
        ex      de,hl                                          ;#73BD: EB
        call    DOS_OFF_VECTOR                                 ;#73BE: CD 6B F3
        jp      (hl)                                           ;#73C1: E9

SET_LOAD_NAME_SRC:
        ; ROM source of SET_LOAD_NAME_RAM (relocated to F1F4h)
        jp      SET_LOAD_NAME                                  ;#73C2: C3 04 56

DEVICE_NAME_TABLE:
        ; "PRN LST NUL AUX CON"; relocated to DEVICE_NAME_RAM (F1F7h) and scanned there
        db      "PRN LST NUL AUX CON            "              ;#73C5: 50 52 4E 20 4C 53 54 20 4E 55 4C 20 41 55 58 20 43 4F 4E 20 20 20 20 20 20 20 20 20 20 20 20
        db      80h                                            ;#73E4: 80
        dh      "00000000000000000000000000000000"             ;#73E5: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000"                                     ;#73F5: 00 00 00 00

MONTH_DAYS_TABLE:
        ; Days per month Jan..Dec (31,28,31,30,...) source for the RAM MONTH_LENGTH_TABLE
        db      31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31  ;#73F9: 1F 1C 1F 1E 1F 1E 1F 1F 1E 1F 1E 1F

DPB_TABLE:
        ; 8 Drive Parameter Block templates (18 bytes each), media F8h-FFh
        ; DPB for 80SS (F8h)
        db      MEDIA_80SS ; media descriptor                  ;#7405: F8
        dw      200h ; sector size                             ;#7406: 00 02
        db      0Fh ; directory mask                           ;#7408: 0F
        db      4 ; directory shift                            ;#7409: 04
        db      1 ; cluster mask                               ;#740A: 01
        db      2 ; cluster shift                              ;#740B: 02
        dw      1 ; first FAT sector                           ;#740C: 01 00
        db      2 ; number of FATs                             ;#740E: 02
        db      70h ; max directory entries                    ;#740F: 70
        dw      0Ch ; first data sector                        ;#7410: 0C 00
        dw      163h ; cluster count                           ;#7412: 63 01
        db      2 ; sectors per FAT                            ;#7414: 02
        dw      5 ; first directory sector                     ;#7415: 05 00
        ; DPB for 80DS (F9h)
        db      MEDIA_80DS ; media descriptor                  ;#7417: F9
        dw      200h ; sector size                             ;#7418: 00 02
        db      0Fh ; directory mask                           ;#741A: 0F
        db      4 ; directory shift                            ;#741B: 04
        db      1 ; cluster mask                               ;#741C: 01
        db      2 ; cluster shift                              ;#741D: 02
        dw      1 ; first FAT sector                           ;#741E: 01 00
        db      2 ; number of FATs                             ;#7420: 02
        db      70h ; max directory entries                    ;#7421: 70
        dw      0Eh ; first data sector                        ;#7422: 0E 00
        dw      2CAh ; cluster count                           ;#7424: CA 02
        db      3 ; sectors per FAT                            ;#7426: 03
        dw      7 ; first directory sector                     ;#7427: 07 00
        ; DPB for 80SS 8-sector (FAh)
        db      MEDIA_80SS_8 ; media descriptor                ;#7429: FA
        dw      200h ; sector size                             ;#742A: 00 02
        db      0Fh ; directory mask                           ;#742C: 0F
        db      4 ; directory shift                            ;#742D: 04
        db      1 ; cluster mask                               ;#742E: 01
        db      2 ; cluster shift                              ;#742F: 02
        dw      1 ; first FAT sector                           ;#7430: 01 00
        db      2 ; number of FATs                             ;#7432: 02
        db      70h ; max directory entries                    ;#7433: 70
        dw      0Ah ; first data sector                        ;#7434: 0A 00
        dw      13Ch ; cluster count                           ;#7436: 3C 01
        db      1 ; sectors per FAT                            ;#7438: 01
        dw      3 ; first directory sector                     ;#7439: 03 00
        ; DPB for 80DS 8-sector (FBh)
        db      MEDIA_80DS_8 ; media descriptor                ;#743B: FB
        dw      200h ; sector size                             ;#743C: 00 02
        db      0Fh ; directory mask                           ;#743E: 0F
        db      4 ; directory shift                            ;#743F: 04
        db      1 ; cluster mask                               ;#7440: 01
        db      2 ; cluster shift                              ;#7441: 02
        dw      1 ; first FAT sector                           ;#7442: 01 00
        db      2 ; number of FATs                             ;#7444: 02
        db      70h ; max directory entries                    ;#7445: 70
        dw      0Ch ; first data sector                        ;#7446: 0C 00
        dw      27Bh ; cluster count                           ;#7448: 7B 02
        db      2 ; sectors per FAT                            ;#744A: 02
        dw      5 ; first directory sector                     ;#744B: 05 00
        ; DPB for 40SS (FCh)
        db      MEDIA_40SS ; media descriptor                  ;#744D: FC
        dw      200h ; sector size                             ;#744E: 00 02
        db      0Fh ; directory mask                           ;#7450: 0F
        db      4 ; directory shift                            ;#7451: 04
        db      0 ; cluster mask                               ;#7452: 00
        db      1 ; cluster shift                              ;#7453: 01
        dw      1 ; first FAT sector                           ;#7454: 01 00
        db      2 ; number of FATs                             ;#7456: 02
        db      40h ; max directory entries                    ;#7457: 40
        dw      9 ; first data sector                          ;#7458: 09 00
        dw      160h ; cluster count                           ;#745A: 60 01
        db      2 ; sectors per FAT                            ;#745C: 02
        dw      5 ; first directory sector                     ;#745D: 05 00
        ; DPB for 40DS (FDh)
        db      MEDIA_40DS ; media descriptor                  ;#745F: FD
        dw      200h ; sector size                             ;#7460: 00 02
        db      0Fh ; directory mask                           ;#7462: 0F
        db      4 ; directory shift                            ;#7463: 04
        db      1 ; cluster mask                               ;#7464: 01
        db      2 ; cluster shift                              ;#7465: 02
        dw      1 ; first FAT sector                           ;#7466: 01 00
        db      2 ; number of FATs                             ;#7468: 02
        db      70h ; max directory entries                    ;#7469: 70
        dw      0Ch ; first data sector                        ;#746A: 0C 00
        dw      163h ; cluster count                           ;#746C: 63 01
        db      2 ; sectors per FAT                            ;#746E: 02
        dw      5 ; first directory sector                     ;#746F: 05 00
        ; DPB for 40SS 8-sector (FEh)
        db      MEDIA_40SS_8 ; media descriptor                ;#7471: FE
        dw      200h ; sector size                             ;#7472: 00 02
        db      0Fh ; directory mask                           ;#7474: 0F
        db      4 ; directory shift                            ;#7475: 04
        db      0 ; cluster mask                               ;#7476: 00
        db      1 ; cluster shift                              ;#7477: 01
        dw      1 ; first FAT sector                           ;#7478: 01 00
        db      2 ; number of FATs                             ;#747A: 02
        db      40h ; max directory entries                    ;#747B: 40
        dw      7 ; first data sector                          ;#747C: 07 00
        dw      13Ah ; cluster count                           ;#747E: 3A 01
        db      1 ; sectors per FAT                            ;#7480: 01
        dw      3 ; first directory sector                     ;#7481: 03 00
        ; DPB for 40DS 8-sector (FFh)
        db      MEDIA_40DS_8 ; media descriptor                ;#7483: FF
        dw      200h ; sector size                             ;#7484: 00 02
        db      0Fh ; directory mask                           ;#7486: 0F
        db      4 ; directory shift                            ;#7487: 04
        db      1 ; cluster mask                               ;#7488: 01
        db      2 ; cluster shift                              ;#7489: 02
        dw      1 ; first FAT sector                           ;#748A: 01 00
        db      2 ; number of FATs                             ;#748C: 02
        db      70h ; max directory entries                    ;#748D: 70
        dw      0Ah ; first data sector                        ;#748E: 0A 00
        dw      13Ch ; cluster count                           ;#7490: 3C 01
        db      1 ; sectors per FAT                            ;#7492: 01
        dw      3 ; first directory sector                     ;#7493: 03 00

DSKIO:
        ; Disk sector read/write (standard disk-ROM hook)
        ; Disk-ROM API jump table. The six standard MSX disk hooks at the
        ; 4010h header (DSKIO, DSKCHG, GETDPB, CHOICE, DSKFMT, DRVOFF) trampoline
        ; here, then JP to the implementation bodies (*_IMPL). Entries 74A7h..74BCh
        ; are this interface's secondary/internal disk entry points, all now named:
        ; FDC_RECAL_DRIVES, DRIVE_RESTORE_CHECK, DRIVE_TIMER_SERVICE, CALL_VERIFY,
        ; then jp FDC_READ_SECTOR/WRITE_SECTOR/SEEK/SELECT_RESTORE.
        ; The controller is a WD179x-family FDC mapped at ports D0h..D3h with a
        ; drive-control latch at D4h. The latch bits are derived from the code
        ; (SDS_DRIVE_ONEHOT/SDS_SET_SIDE): one-hot drive-select, +20h motor, +10h
        ; side — a Microsol datasheet would still confirm the exact bit map (TODO).
        jp      DSKIO_IMPL                                     ;#7495: C3 BF 74

DSKCHG:
        ; Disk-change detect (standard disk-ROM hook)
        jp      DSKCHG_IMPL                                    ;#7498: C3 31 78

GETDPB:
        ; Build Drive Parameter Block (standard disk-ROM hook)
        jp      GETDPB_IMPL                                    ;#749B: C3 71 78

CHOICE:
        ; Return format-choice string (standard disk-ROM hook)
        jp      CHOICE_IMPL                                    ;#749E: C3 8C 78

DSKFMT:
        ; Format a disk (standard disk-ROM hook)
        jp      DSKFMT_IMPL                                    ;#74A1: C3 60 79

DRVOFF:
        ; Drive motors off (standard disk-ROM hook)
        jp      DRVOFF_IMPL                                    ;#74A4: C3 C0 77

ENTRY_RECAL_DRIVES:
        ; Secondary disk entry: recalibrate all drives (FDC_RECAL_DRIVES)
        jp      FDC_RECAL_DRIVES                               ;#74A7: C3 B0 77

ENTRY_DRIVE_RESTORE:
        ; Secondary disk entry: drive restore/recalibrate check (DRIVE_RESTORE_CHECK)
        jp      DRIVE_RESTORE_CHECK                            ;#74AA: C3 DD 77

ENTRY_DRIVE_TIMER:
        ; Secondary disk entry: drive motor-timer service (DRIVE_TIMER_SERVICE)
        jp      DRIVE_TIMER_SERVICE                            ;#74AD: C3 FA 77

ENTRY_CALL_VERIFY:
        ; Secondary disk entry: CALL VERIFY statement handler (CALL_VERIFY)
        jp      CALL_VERIFY                                    ;#74B0: C3 22 79
        jp      FDC_READ_SECTOR                                ;#74B3: C3 0A 76
        jp      FDC_WRITE_SECTOR                               ;#74B6: C3 26 75
        jp      FDC_SEEK                                       ;#74B9: C3 84 77
        jp      FDC_SELECT_RESTORE                             ;#74BC: C3 C4 77

DSKIO_IMPL:
        ; DSKIO body — CY=write/NC=read; A=drive B=#sec DE=sector HL=buf
        ; DSKIO — standard MSX disk-ROM sector transfer. Entry carry selects
        ; the direction (set=write, reset=read); A=drive, B=sector count, C=media
        ; descriptor, DE=start logical sector, HL=transfer buffer. The `jp nc`
        ; here splits to DSKIO_READ; the write path falls through to DSKIO_WRITE.
        push    af                                             ;#74BF: F5
        jp      nc,DSKIO_READ                                  ;#74C0: D2 C5 75
DSKIO_WRITE:
        ; Write path: set up, issue Write Sector, record result
        call    DSKIO_SETUP                                    ;#74C3: CD EA 74
DSKIO_DONE:
        ; C = media-valid countdown reload: 3Ch on success (NC), 0 on error (CY)
        pop     de                                             ;#74C6: D1
        push    af                                             ;#74C7: F5
        ld      c,3Ch                                          ;#74C8: 0E 3C
        jr      nc,DSKIO_FINISH                                ;#74CA: 30 02
        ld      c,0                                            ;#74CC: 0E 00
DSKIO_FINISH:
        ; Force Interrupt, reload the motor countdown (78h) and the drive's timer
        ld      a,FDC_CMD_FORCE_INT                            ;#74CE: 3E D0
        out     (0D0h),a                                       ;#74D0: D3 D0
        ex      (sp),iy                                        ;#74D2: FD E3
        ex      (sp),iy                                        ;#74D4: FD E3
        in      a,(0D0h)                                       ;#74D6: DB D0
        ld      (ix+DRVWB_OFFSET_MOTOR_TIMER),78h              ;#74D8: DD 36 00 78
        ld      a,d                                            ;#74DC: 7A
        and     a                                              ;#74DD: A7
        jr      nz,DSKIO_TIMER_DRIVE1                          ;#74DE: 20 05
        ld      (ix+DRVWB_OFFSET_MEDIA_VALID0),c               ;#74E0: DD 71 01
        pop     af                                             ;#74E3: F1
        ret                                                    ;#74E4: C9

DSKIO_TIMER_DRIVE1:
        ; Drive<>0: media-valid countdown goes to (ix+2) instead of (ix+1)
        ld      (ix+DRVWB_OFFSET_MEDIA_VALID1),c               ;#74E5: DD 71 02
        pop     af                                             ;#74E8: F1
        ret                                                    ;#74E9: C9

DSKIO_SETUP:
        ; Validate drive/sector range, prepare the transfer
        call    SETUP_DRIVE_SECTOR                             ;#74EA: CD 6B 76
        ret     c                                              ;#74ED: D8
        set     0,(ix+DRVWB_OFFSET_IO_FLAGS)                   ;#74EE: DD CB 08 C6
DSKIO_WRITE_NEXT:
        ; Write-loop continuation: more sectors remain -> back to DSKIO_WRITE_LOOP
        ld      a,h                                            ;#74F2: 7C
        and     a                                              ;#74F3: A7
        jp      m,DSKIO_WRITE_LOOP                             ;#74F4: FA 18 75
        ld      a,0FFh                                         ;#74F7: 3E FF
        add     a,l                                            ;#74F9: 85
        ld      a,h                                            ;#74FA: 7C
        adc     a,1                                            ;#74FB: CE 01
        cp      40h                                            ;#74FD: FE 40
        jr      c,DSKIO_WRITE_LOOP                             ;#74FF: 38 17
        push    hl                                             ;#7501: E5
        push    de                                             ;#7502: D5
        push    bc                                             ;#7503: C5
        ld      de,(SECTOR_BUFFER)                             ;#7504: ED 5B 4D F3
        push    de                                             ;#7508: D5
        ld      bc,SECTOR_SIZE                                 ;#7509: 01 00 02
        call    XFER_VECTOR                                    ;#750C: CD 6E F3
        pop     hl                                             ;#750F: E1
        pop     bc                                             ;#7510: C1
        pop     de                                             ;#7511: D1
        call    FDC_WRITE_SECTOR                               ;#7512: CD 26 75
        pop     hl                                             ;#7515: E1
        jr      DSKIO_WRITE_CHECK                              ;#7516: 18 06

DSKIO_WRITE_LOOP:
        ; Write sectors in a loop: FDC_WRITE_SECTOR, verify, ADVANCE_SECTOR until B=0
        call    FDC_WRITE_SECTOR                               ;#7518: CD 26 75
        call    READBACK_SECTOR                                ;#751B: CD A7 75
DSKIO_WRITE_CHECK:
        ; Check the write/readback result; advance to the next sector or finish
        ret     c                                              ;#751E: D8
        dec     b                                              ;#751F: 05
        ret     z                                              ;#7520: C8
        call    ADVANCE_SECTOR                                 ;#7521: CD 42 77
        jr      DSKIO_WRITE_NEXT                               ;#7524: 18 CC

FDC_WRITE_SECTOR:
        ; Issue WD179x Write Sector (A0h+flags), stream data to D3h
        ; Type II Write Sector. Builds the command in A from base A0h, OR-ing
        ; the side-compare flags (bit1=C, bit3=S) from D-register bits 6 and 4,
        ; then writes it to the command register (D0h) and streams the sector to
        ; the data register (D3h). FFCFh is a RAM hook in the FFCAh workspace.
        ld      e,0Bh                                          ;#7526: 1E 0B
FDC_WRITE_RETRY:
        ; Retry the write after a re-seek (keeps the retry counter)
        call    FDC_WAIT_READY                                 ;#7528: CD AA 77
        ld      a,FDC_CMD_WRITE_SECTOR                         ;#752B: 3E A0
        bit     6,d                                            ;#752D: CB 72
        jr      z,FDC_WRITE_ISSUE                              ;#752F: 28 08
        or      2                                              ;#7531: F6 02
        bit     4,d                                            ;#7533: CB 62
        jr      z,FDC_WRITE_ISSUE                              ;#7535: 28 02
        or      8                                              ;#7537: F6 08
FDC_WRITE_ISSUE:
        ; Issue the write command and stream the sector data
        push    hl                                             ;#7539: E5
        push    de                                             ;#753A: D5
        push    bc                                             ;#753B: C5
        ld      de,WR_FINISH_DELAY                             ;#753C: 11 70 75
        push    de                                             ;#753F: D5
        call    BIOS_DISINT                                    ;#7540: CD CF FF
        di                                                     ;#7543: F3
        out     (0D0h),a                                       ;#7544: D3 D0
        ex      (sp),iy                                        ;#7546: FD E3
        ex      (sp),iy                                        ;#7548: FD E3
        ex      (sp),iy                                        ;#754A: FD E3
        ex      (sp),iy                                        ;#754C: FD E3
        ex      (sp),iy                                        ;#754E: FD E3
        ex      (sp),iy                                        ;#7550: FD E3
        ld      c,0D3h                                         ;#7552: 0E D3
WR_TRANSFER_START:
        ; Write the first sector byte (outi) once DRQ is ready
        in      a,(0D0h)                                       ;#7554: DB D0
        rrca                                                   ;#7556: 0F
        ret     nc                                             ;#7557: D0
        rrca                                                   ;#7558: 0F
        jp      nc,WR_TRANSFER_START                           ;#7559: D2 54 75
        outi                                                   ;#755C: ED A3
        ld      a,1Dh                                          ;#755E: 3E 1D
WR_FIRST_DELAY:
        ; Settle delay after writing the first data byte
        dec     a                                              ;#7560: 3D
        jr      nz,WR_FIRST_DELAY                              ;#7561: 20 FD
WR_TRANSFER_LOOP:
        ; Poll status; on DRQ `outi` a byte to the data reg; until done
        in      a,(0D0h)                                       ;#7563: DB D0
        rrca                                                   ;#7565: 0F
        ret     nc                                             ;#7566: D0
        rrca                                                   ;#7567: 0F
        jp      nc,WR_TRANSFER_LOOP                            ;#7568: D2 63 75
        outi                                                   ;#756B: ED A3
        jp      WR_TRANSFER_LOOP                               ;#756D: C3 63 75

WR_FINISH_DELAY:
        ; Spin while the controller writes the trailing CRC
        ld      b,6Ah                                          ;#7570: 06 6A
WR_FINISH_SPIN:
        ; Spin-loop body during the trailing-CRC write
        ex      (sp),hl                                        ;#7572: E3
        ex      (sp),hl                                        ;#7573: E3
        djnz    WR_FINISH_SPIN                                 ;#7574: 10 FC
        pop     bc                                             ;#7576: C1
        pop     de                                             ;#7577: D1
        pop     hl                                             ;#7578: E1
        ei                                                     ;#7579: FB
        call    BIOS_ENAINT                                    ;#757A: CD D4 FF
        in      a,(0D0h)                                       ;#757D: DB D0
        and     0FCh                                           ;#757F: E6 FC
        ret     z                                              ;#7581: C8
        jp      m,ERR_NOT_READY                                ;#7582: FA A3 75
        bit     6,a                                            ;#7585: CB 77
        jr      nz,ERR_WRITE_PROTECTED                         ;#7587: 20 17
        push    af                                             ;#7589: F5
        call    RETRY_RESEEK                                   ;#758A: CD 81 77
        pop     af                                             ;#758D: F1
        dec     e                                              ;#758E: 1D
        jr      nz,FDC_WRITE_RETRY                             ;#758F: 20 97
        scf                                                    ;#7591: 37
        ld      e,a                                            ;#7592: 5F
        bit     4,e                                            ;#7593: CB 63
        ld      a,8                                            ;#7595: 3E 08
        ret     nz                                             ;#7597: C0
        bit     3,e                                            ;#7598: CB 5B
        ld      a,4                                            ;#759A: 3E 04
        ret     nz                                             ;#759C: C0
        ld      a,0Ch                                          ;#759D: 3E 0C
        ret                                                    ;#759F: C9

ERR_WRITE_PROTECTED:
        ; Return error 0 (disk write-protected), CY set
        xor     a                                              ;#75A0: AF
        scf                                                    ;#75A1: 37
        ret                                                    ;#75A2: C9

ERR_NOT_READY:
        ; Return error 2 (drive not ready), CY set
        ld      a,2                                            ;#75A3: 3E 02
        scf                                                    ;#75A5: 37
        ret                                                    ;#75A6: C9

READBACK_SECTOR:
        ; Re-read the just-written sector when WRITE_VERIFY_FLAG (RAWFLG) is set
        ret     c                                              ;#75A7: D8
        ld      a,(WRITE_VERIFY_FLAG)                          ;#75A8: 3A 0D F3
        or      a                                              ;#75AB: B7
        ret     z                                              ;#75AC: C8
        set     0,(ix+DRVWB_OFFSET_MEDIA_FLAGS)                ;#75AD: DD CB 07 C6
        call    FDC_READ_SECTOR                                ;#75B1: CD 0A 76
        res     0,(ix+DRVWB_OFFSET_MEDIA_FLAGS)                ;#75B4: DD CB 07 86
        ret                                                    ;#75B8: C9

FDC_FLUSH_DATA:
        ; Drain the FDC data reg while BUSY: read+discard each DRQ byte until done
        in      a,(0D0h)                                       ;#75B9: DB D0
        rrca                                                   ;#75BB: 0F
        ret     nc                                             ;#75BC: D0
        rrca                                                   ;#75BD: 0F
        jr      nc,FDC_FLUSH_DATA                              ;#75BE: 30 F9
        in      a,(c)                                          ;#75C0: ED 78
        jp      FDC_FLUSH_DATA                                 ;#75C2: C3 B9 75

DSKIO_READ:
        ; Read path: set up, issue Read Sector, record result
        call    PREP_READ_TRANSFER                             ;#75C5: CD CB 75
        jp      DSKIO_DONE                                     ;#75C8: C3 C6 74

PREP_READ_TRANSFER:
        ; Set up and range-check the sector for a DSKIO read (SETUP_DRIVE_SECTOR)
        call    SETUP_DRIVE_SECTOR                             ;#75CB: CD 6B 76
        ret     c                                              ;#75CE: D8
        res     0,(ix+DRVWB_OFFSET_IO_FLAGS)                   ;#75CF: DD CB 08 86
DSKIO_READ_CONT:
        ; Read continuation: full-sector vs partial-buffer transfer check
        ld      a,h                                            ;#75D3: 7C
        and     a                                              ;#75D4: A7
        jp      m,DSKIO_READ_LOOP                              ;#75D5: FA FF 75
        ld      a,0FFh                                         ;#75D8: 3E FF
        add     a,l                                            ;#75DA: 85
        ld      a,h                                            ;#75DB: 7C
        adc     a,1                                            ;#75DC: CE 01
        cp      40h                                            ;#75DE: FE 40
        jr      c,DSKIO_READ_LOOP                              ;#75E0: 38 1D
        push    hl                                             ;#75E2: E5
        ld      hl,(SECTOR_BUFFER)                             ;#75E3: 2A 4D F3
        call    FDC_READ_SECTOR                                ;#75E6: CD 0A 76
        pop     hl                                             ;#75E9: E1
        ret     c                                              ;#75EA: D8
        push    hl                                             ;#75EB: E5
        push    de                                             ;#75EC: D5
        push    bc                                             ;#75ED: C5
        ld      de,(SECTOR_BUFFER)                             ;#75EE: ED 5B 4D F3
        ex      de,hl                                          ;#75F2: EB
        ld      bc,SECTOR_SIZE                                 ;#75F3: 01 00 02
        call    XFER_VECTOR                                    ;#75F6: CD 6E F3
        pop     bc                                             ;#75F9: C1
        pop     de                                             ;#75FA: D1
        pop     hl                                             ;#75FB: E1
        and     a                                              ;#75FC: A7
        jr      DSKIO_READ_NEXT                                ;#75FD: 18 04

DSKIO_READ_LOOP:
        ; Read sectors in a loop: FDC_READ_SECTOR, ADVANCE_SECTOR until B=0
        call    FDC_READ_SECTOR                                ;#75FF: CD 0A 76
        ret     c                                              ;#7602: D8
DSKIO_READ_NEXT:
        ; Read-loop tail: count down, ADVANCE_SECTOR, continue the read
        dec     b                                              ;#7603: 05
        ret     z                                              ;#7604: C8
        call    ADVANCE_SECTOR                                 ;#7605: CD 42 77
        jr      DSKIO_READ_CONT                                ;#7608: 18 C9

FDC_READ_SECTOR:
        ; Issue WD179x Read Sector (80h+flags), stream data from D3h
        ; Type II Read Sector — same flag build from base 80h, then reads the
        ; sector from the data register (D3h) into memory (C=D3h, B=3 sets up the
        ; block transfer).
        ld      e,0Bh                                          ;#760A: 1E 0B
FDC_READ_RETRY:
        ; Retry the read after a re-seek (keeps the retry counter)
        call    FDC_WAIT_READY                                 ;#760C: CD AA 77
        ld      a,FDC_CMD_READ_SECTOR                          ;#760F: 3E 80
        bit     6,d                                            ;#7611: CB 72
        jr      z,FDC_READ_ISSUE                               ;#7613: 28 08
        or      2                                              ;#7615: F6 02
        bit     4,d                                            ;#7617: CB 62
        jr      z,FDC_READ_ISSUE                               ;#7619: 28 02
        or      8                                              ;#761B: F6 08
FDC_READ_ISSUE:
        ; Issue the read command and stream the sector data
        push    hl                                             ;#761D: E5
        push    de                                             ;#761E: D5
        push    bc                                             ;#761F: C5
        ld      de,RD_TRANSFER_DONE                            ;#7620: 11 45 76
        push    de                                             ;#7623: D5
        call    BIOS_DISINT                                    ;#7624: CD CF FF
        di                                                     ;#7627: F3
        out     (0D0h),a                                       ;#7628: D3 D0
        ld      c,0D3h                                         ;#762A: 0E D3
        ld      b,3                                            ;#762C: 06 03
        ex      (sp),iy                                        ;#762E: FD E3
        ex      (sp),iy                                        ;#7630: FD E3
        bit     0,(ix+DRVWB_OFFSET_MEDIA_FLAGS)                ;#7632: DD CB 07 46
        jp      nz,FDC_FLUSH_DATA                              ;#7636: C2 B9 75
RD_TRANSFER_LOOP:
        ; Poll status; on DRQ `ini` a byte from the data reg; until done
        in      a,(0D0h)                                       ;#7639: DB D0
        rrca                                                   ;#763B: 0F
        ret     nc                                             ;#763C: D0
        rrca                                                   ;#763D: 0F
        jr      nc,RD_TRANSFER_LOOP                            ;#763E: 30 F9
        ini                                                    ;#7640: ED A2
        jp      RD_TRANSFER_LOOP                               ;#7642: C3 39 76

RD_TRANSFER_DONE:
        ; After the read transfer: restore BC/DE/HL, ENAINT, fall into RD_CHECK_RESULT
        pop     bc                                             ;#7645: C1
        pop     de                                             ;#7646: D1
        pop     hl                                             ;#7647: E1
        ei                                                     ;#7648: FB
        call    BIOS_ENAINT                                    ;#7649: CD D4 FF
        in      a,(0D0h)                                       ;#764C: DB D0
        and     9Ch                                            ;#764E: E6 9C
        ret     z                                              ;#7650: C8
        jp      m,ERR_NOT_READY                                ;#7651: FA A3 75
        push    af                                             ;#7654: F5
        call    RETRY_RESEEK                                   ;#7655: CD 81 77
        pop     af                                             ;#7658: F1
        dec     e                                              ;#7659: 1D
        jr      nz,FDC_READ_RETRY                              ;#765A: 20 B0
        scf                                                    ;#765C: 37
        ld      e,a                                            ;#765D: 5F
        bit     4,e                                            ;#765E: CB 63
        ld      a,8                                            ;#7660: 3E 08
        ret     nz                                             ;#7662: C0
        bit     3,e                                            ;#7663: CB 5B
        ld      a,4                                            ;#7665: 3E 04
        ret     nz                                             ;#7667: C0
        ld      a,0Ch                                          ;#7668: 3E 0C
        ret                                                    ;#766A: C9

SETUP_DRIVE_SECTOR:
        ; Validate drive (<2,else err 0Ch), decode media, swap, position sector
        push    af                                             ;#766B: F5
        push    bc                                             ;#766C: C5
        push    hl                                             ;#766D: E5
        call    GET_DRIVE_WORKBLOCK                            ;#766E: CD BD 5F
        pop     hl                                             ;#7671: E1
        pop     bc                                             ;#7672: C1
        pop     af                                             ;#7673: F1
        cp      2                                              ;#7674: FE 02
        jr      c,MEDIA_DESC_DECODE                            ;#7676: 38 04
RET_BAD_DRIVE:
        ; Return with carry set and A=0Ch (bad drive number error)
        scf                                                    ;#7678: 37
        ld      a,0Ch                                          ;#7679: 3E 0C
        ret                                                    ;#767B: C9

MEDIA_DESC_DECODE:
        ; Media C: F8h-FFh (ix+7 bit7=0) or 7Ch/7Dh (bit7=1 = 0-based sectors); else bad
        push    af                                             ;#767C: F5
        ld      a,c                                            ;#767D: 79
        res     7,(ix+DRVWB_OFFSET_MEDIA_FLAGS)                ;#767E: DD CB 07 BE
        cp      0F8h                                           ;#7682: FE F8
        jr      nc,SDS_POSITION                                ;#7684: 30 0F
        cp      7Ch                                            ;#7686: FE 7C
        set     7,(ix+DRVWB_OFFSET_MEDIA_FLAGS)                ;#7688: DD CB 07 FE
        jr      z,SDS_POSITION                                 ;#768C: 28 07
        cp      7Dh                                            ;#768E: FE 7D
        jr      z,SDS_POSITION                                 ;#7690: 28 03
        pop     af                                             ;#7692: F1
        jr      RET_BAD_DRIVE                                  ;#7693: 18 E3

SDS_POSITION:
        ; Single-drive swap check, then set the FDC sector register (D2h)
        pop     af                                             ;#7695: F1
        push    ix                                             ;#7696: DD E5
        push    bc                                             ;#7698: C5
        push    de                                             ;#7699: D5
        push    af                                             ;#769A: F5
        ld      a,(ix+DRVWB_OFFSET_MEDIA_DESC)                 ;#769B: DD 7E 09
        dec     a                                              ;#769E: 3D
        jr      nz,SDS_COMPUTE_SECTOR                          ;#769F: 20 17
        pop     af                                             ;#76A1: F1
        ld      b,0                                            ;#76A2: 06 00
        push    bc                                             ;#76A4: C5
        cp      (ix+DRVWB_OFFSET_CUR_DRIVE)                    ;#76A5: DD BE 06
        jr      z,SDS_COMPUTE_SECTOR                           ;#76A8: 28 0E
        ld      (ix+DRVWB_OFFSET_CUR_DRIVE),a                  ;#76AA: DD 77 06
        xor     a                                              ;#76AD: AF
        out     (0D4h),a                                       ;#76AE: D3 D4
        ld      (ix+DRVWB_OFFSET_MOTOR_TIMER),a                ;#76B0: DD 77 00
        push    hl                                             ;#76B3: E5
        call    PROMPT_SWAP_DISK                               ;#76B4: CD 61 62
        pop     hl                                             ;#76B7: E1
SDS_COMPUTE_SECTOR:
        ; Restore regs and compute the physical sector to access
        pop     af                                             ;#76B8: F1
        pop     de                                             ;#76B9: D1
        pop     bc                                             ;#76BA: C1
        pop     ix                                             ;#76BB: DD E1
        push    hl                                             ;#76BD: E5
        push    af                                             ;#76BE: F5
        push    bc                                             ;#76BF: C5
        call    FDC_WAIT_READY                                 ;#76C0: CD AA 77
        ld      a,c                                            ;#76C3: 79
        ld      c,e                                            ;#76C4: 4B
        ld      b,d                                            ;#76C5: 42
        ld      de,0Ah                                         ;#76C6: 11 0A 00
        bit     7,(ix+DRVWB_OFFSET_MEDIA_FLAGS)                ;#76C9: DD CB 07 7E
        jr      nz,SDS_SET_SECTOR_REG                          ;#76CD: 20 08
        bit     1,a                                            ;#76CF: CB 4F
        ld      de,8                                           ;#76D1: 11 08 00
        jr      nz,SDS_SET_SECTOR_REG                          ;#76D4: 20 01
        inc     de                                             ;#76D6: 13
SDS_SET_SECTOR_REG:
        ; Divide the LBA to sector-in-track; set the FDC sector reg (D2h)
        call    DIV16                                          ;#76D7: CD 2F 49
        ld      a,l                                            ;#76DA: 7D
        inc     a                                              ;#76DB: 3C
        out     (0D2h),a                                       ;#76DC: D3 D2
        ld      l,c                                            ;#76DE: 69
        pop     bc                                             ;#76DF: C1
        pop     af                                             ;#76E0: F1
        ld      h,a                                            ;#76E1: 67
        push    hl                                             ;#76E2: E5
        ld      a,0                                            ;#76E3: 3E 00
        scf                                                    ;#76E5: 37
        inc     h                                              ;#76E6: 24
SDS_DRIVE_ONEHOT:
        ; Build the one-hot drive-select bit for the D4h latch
        rla                                                    ;#76E7: 17
        dec     h                                              ;#76E8: 25
        jr      nz,SDS_DRIVE_ONEHOT                            ;#76E9: 20 FC
        or      20h                                            ;#76EB: F6 20
        pop     hl                                             ;#76ED: E1
        bit     0,c                                            ;#76EE: CB 41
        jr      z,SDS_SET_SIDE                                 ;#76F0: 28 06
        srl     l                                              ;#76F2: CB 3D
        jr      nc,SDS_SET_SIDE                                ;#76F4: 30 02
        or      10h                                            ;#76F6: F6 10
SDS_SET_SIDE:
        ; Fold the side-select bit into the D4h drive-control latch
        ld      d,a                                            ;#76F8: 57
        ld      a,c                                            ;#76F9: 79
        rrca                                                   ;#76FA: 0F
        rrca                                                   ;#76FB: 0F
        and     0C0h                                           ;#76FC: E6 C0
        or      d                                              ;#76FE: B2
        ld      d,a                                            ;#76FF: 57
        di                                                     ;#7700: F3
        out     (0D4h),a                                       ;#7701: D3 D4
        ld      a,(ix+DRVWB_OFFSET_MOTOR_TIMER)                ;#7703: DD 7E 00
        and     a                                              ;#7706: A7
        ld      (ix+DRVWB_OFFSET_MOTOR_TIMER),0FFh             ;#7707: DD 36 00 FF
        ei                                                     ;#770B: FB
        jr      nz,SDS_SEEK                                    ;#770C: 20 0A
        push    hl                                             ;#770E: E5
        ld      hl,0                                           ;#770F: 21 00 00
SDS_MOTOR_DELAY:
        ; Motor spin-up settle delay after a drive change
        dec     hl                                             ;#7712: 2B
        ld      a,l                                            ;#7713: 7D
        or      h                                              ;#7714: B4
        jr      nz,SDS_MOTOR_DELAY                             ;#7715: 20 FB
        pop     hl                                             ;#7717: E1
SDS_SEEK:
        ; On a side change, restore that side's cached track (ix+4/ix+5); seek to C if off
        ; Track is cached per side in the work block: (ix+3) = current head/side
        ; (0/1, toggled via xor 1), (ix+4) = track on side 0, (ix+5) = track on side 1.
        ; C = the target track. On a side change (requested side H != (ix+3)) SDS_SEEK
        ; saves the FDC's current track register into the old side's cache, loads the
        ; new side's cached track and writes it to the track register, then seeks
        ; (FDC_SEEK_NO_RESTORE) only when that readback differs from the target C.
        ld      c,l                                            ;#7718: 4D
        ld      a,(ix+DRVWB_OFFSET_SIDE)                       ;#7719: DD 7E 03
        cp      h                                              ;#771C: BC
        jr      z,SDS_SEEK_VERIFY                              ;#771D: 28 1B
        xor     1                                              ;#771F: EE 01
        ld      (ix+DRVWB_OFFSET_SIDE),a                       ;#7721: DD 77 03
        in      a,(0D1h)                                       ;#7724: DB D1
        jr      z,SDS_TRACK_SWAP_ALT                           ;#7726: 28 08
        ld      (ix+DRVWB_OFFSET_TRACK_SIDE0),a                ;#7728: DD 77 04
        ld      a,(ix+DRVWB_OFFSET_TRACK_SIDE1)                ;#772B: DD 7E 05
        jr      SDS_SEEK_TRACK                                 ;#772E: 18 06

SDS_TRACK_SWAP_ALT:
        ; Swap the track cache for the alternate side
        ld      (ix+DRVWB_OFFSET_TRACK_SIDE1),a                ;#7730: DD 77 05
        ld      a,(ix+DRVWB_OFFSET_TRACK_SIDE0)                ;#7733: DD 7E 04
SDS_SEEK_TRACK:
        ; Write the cached track to the FDC track register
        out     (0D1h),a                                       ;#7736: D3 D1
        ex      (sp),hl                                        ;#7738: E3
        ex      (sp),hl                                        ;#7739: E3
SDS_SEEK_VERIFY:
        ; Read back the track; seek if it differs from the target
        in      a,(0D1h)                                       ;#773A: DB D1
        cp      c                                              ;#773C: B9
        call    nz,FDC_SEEK_NO_RESTORE                         ;#773D: C4 87 77
        pop     hl                                             ;#7740: E1
        ret                                                    ;#7741: C9

ADVANCE_SECTOR:
        ; Bump FDC sector reg + buffer ptr (H+=2=512B); wrap per media sectors/track
        call    FDC_WAIT_READY                                 ;#7742: CD AA 77
        inc     h                                              ;#7745: 24
        inc     h                                              ;#7746: 24
        in      a,(0D2h)                                       ;#7747: DB D2
        inc     a                                              ;#7749: 3C
        out     (0D2h),a                                       ;#774A: D3 D2
        bit     7,d                                            ;#774C: CB 7A
        jr      nz,ADV_CHECK_LAST                              ;#774E: 20 03
        cp      0Ah                                            ;#7750: FE 0A
        ret     c                                              ;#7752: D8
ADV_CHECK_LAST:
        ; 8-sector media (D bit7=media bit1): wrap after sector 8 instead of 9
        cp      9                                              ;#7753: FE 09
        ret     c                                              ;#7755: D8
        ld      a,0                                            ;#7756: 3E 00
        bit     7,(ix+DRVWB_OFFSET_MEDIA_FLAGS)                ;#7758: DD CB 07 7E
        jr      nz,ADV_NEXT_TRACK                              ;#775C: 20 02
        ld      a,1                                            ;#775E: 3E 01
ADV_NEXT_TRACK:
        ; Wrap to sector 1; flip the side or step to the next track
        out     (0D2h),a                                       ;#7760: D3 D2
        bit     6,d                                            ;#7762: CB 72
        jr      z,FDC_SELECT_SIDE0                             ;#7764: 28 0A
        bit     4,d                                            ;#7766: CB 62
        jr      nz,FDC_SELECT_SIDE0                            ;#7768: 20 06
        set     4,d                                            ;#776A: CB E2
        ld      a,d                                            ;#776C: 7A
        out     (0D4h),a                                       ;#776D: D3 D4
        ret                                                    ;#776F: C9

FDC_SELECT_SIDE0:
        ; Clear the side bit (latch bit 4) and write the D4h latch (select side 0)
        res     4,d                                            ;#7770: CB A2
        ld      a,d                                            ;#7772: 7A
        out     (0D4h),a                                       ;#7773: D3 D4
        inc     c                                              ;#7775: 0C
        call    FDC_WAIT_READY                                 ;#7776: CD AA 77
        ld      a,FDC_CMD_STEP_IN                              ;#7779: 3E 51
        out     (0D0h),a                                       ;#777B: D3 D0
        ex      (sp),hl                                        ;#777D: E3
        ex      (sp),hl                                        ;#777E: E3
        jr      FDC_SEEK_SETTLE                                ;#777F: 18 16

RETRY_RESEEK:
        ; Re-seek the track before a retry (unless the controller is busy)
        bit     0,e                                            ;#7781: CB 43
        ret     nz                                             ;#7783: C0
FDC_SEEK:
        ; Load track into data reg, issue WD179x Seek (11h)
        call    FDC_RESTORE                                    ;#7784: CD 8E 77
FDC_SEEK_NO_RESTORE:
        ; Seek to the track in C without a preceding Restore
        ld      a,c                                            ;#7787: 79
        out     (0D3h),a                                       ;#7788: D3 D3
        ld      a,FDC_CMD_SEEK                                 ;#778A: 3E 11
        jr      FDC_ISSUE_CMD                                  ;#778C: 18 05

FDC_RESTORE:
        ; Issue WD179x Restore (01h, seek track 0), then settle
        call    FDC_WAIT_READY                                 ;#778E: CD AA 77
        ld      a,FDC_CMD_RESTORE                              ;#7791: 3E 01
FDC_ISSUE_CMD:
        ; Write the seek/restore command to the FDC status reg (D0h)
        out     (0D0h),a                                       ;#7793: D3 D0
        ex      (sp),hl                                        ;#7795: E3
        ex      (sp),hl                                        ;#7796: E3
FDC_SEEK_SETTLE:
        ; Wait ready, then settle after the seek/step
        call    FDC_WAIT_READY                                 ;#7797: CD AA 77
        bit     0,(ix+DRVWB_OFFSET_IO_FLAGS)                   ;#779A: DD CB 08 46
        ret     z                                              ;#779E: C8
        push    bc                                             ;#779F: C5
        ld      bc,0DFCh                                       ;#77A0: 01 FC 0D
FDC_SETTLE_DELAY:
        ; Settle delay loop after a seek (when the verify flag is set)
        dec     bc                                             ;#77A3: 0B
        ld      a,b                                            ;#77A4: 78
        or      c                                              ;#77A5: B1
        jr      nz,FDC_SETTLE_DELAY                            ;#77A6: 20 FB
        pop     bc                                             ;#77A8: C1
        ret                                                    ;#77A9: C9

FDC_WAIT_READY:
        ; Poll WD179x status (D0h), loop while bit 0 (BUSY) set
        ; WD179x FDC interface. The controller registers are at ports D0h-D3h
        ; (D0h=status/command, D1h=track, D2h=sector, D3h=data); port D4h is an
        ; external drive-control latch (drive-select). Command and status bits
        ; verified against the WD179x datasheet — see
        ; documents/msx/wd179x_cdx2_ports.md. FDC_WAIT_READY polls status bit 0
        ; (BUSY), looping until the controller finishes the current command.
        in      a,(0D0h)                                       ;#77AA: DB D0
        rra                                                    ;#77AC: 1F
        jr      c,FDC_WAIT_READY                               ;#77AD: 38 FB
        ret                                                    ;#77AF: C9

FDC_RECAL_DRIVES:
        ; Power-up: Force Interrupt then Restore drives 2 and 1
        ld      a,FDC_CMD_FORCE_INT                            ;#77B0: 3E D0
        out     (0D0h),a                                       ;#77B2: D3 D0
        ex      (sp),hl                                        ;#77B4: E3
        ex      (sp),hl                                        ;#77B5: E3
        ld      a,2                                            ;#77B6: 3E 02
RECAL_DRIVE_LOOP:
        ; Restore each drive (latch 2 then 1)
        push    af                                             ;#77B8: F5
        call    FDC_SELECT_RESTORE                             ;#77B9: CD C4 77
        pop     af                                             ;#77BC: F1
        dec     a                                              ;#77BD: 3D
        jr      nz,RECAL_DRIVE_LOOP                            ;#77BE: 20 F8
DRVOFF_IMPL:
        ; DRVOFF body — write 0 to drive-control latch D4h (deselect)
        xor     a                                              ;#77C0: AF
        out     (0D4h),a                                       ;#77C1: D3 D4
        ret                                                    ;#77C3: C9

FDC_SELECT_RESTORE:
        ; Set drive-select latch (D4h)=A, Restore, wait not-busy
        out     (0D4h),a                                       ;#77C4: D3 D4
        call    FDC_WAIT_READY                                 ;#77C6: CD AA 77
        ld      a,FDC_CMD_RESTORE                              ;#77C9: 3E 01
        out     (0D0h),a                                       ;#77CB: D3 D0
        ex      (sp),hl                                        ;#77CD: E3
        ex      (sp),hl                                        ;#77CE: E3
        ld      hl,0                                           ;#77CF: 21 00 00
RESTORE_WAIT_TRACK0:
        ; Wait until the Restore reaches track 0 (or times out)
        in      a,(0D0h)                                       ;#77D2: DB D0
        cpl                                                    ;#77D4: 2F
        rra                                                    ;#77D5: 1F
        ret     c                                              ;#77D6: D8
        dec     hl                                             ;#77D7: 2B
        ld      a,l                                            ;#77D8: 7D
        or      h                                              ;#77D9: B4
        jr      nz,RESTORE_WAIT_TRACK0                         ;#77DA: 20 F6
        ret                                                    ;#77DC: C9

DRIVE_RESTORE_CHECK:
        ; Restore drive (latch 2); store 1=ready/2=error in (ix+9), deselect
        push    bc                                             ;#77DD: C5
        push    af                                             ;#77DE: F5
        call    GET_DRIVE_WORKBLOCK                            ;#77DF: CD BD 5F
        ld      a,2                                            ;#77E2: 3E 02
        call    FDC_SELECT_RESTORE                             ;#77E4: CD C4 77
        ld      l,2                                            ;#77E7: 2E 02
        jr      c,RESTORE_STORE_STATUS                         ;#77E9: 38 02
        ld      l,1                                            ;#77EB: 2E 01
RESTORE_STORE_STATUS:
        ; Store the drive-ready status (1/2) in (ix+9) and deselect
        ld      (ix+DRVWB_OFFSET_MEDIA_DESC),l                 ;#77ED: DD 75 09
        xor     a                                              ;#77F0: AF
        out     (0D4h),a                                       ;#77F1: D3 D4
        pop     af                                             ;#77F3: F1
        jr      z,RESTORE_CHECK_RET                            ;#77F4: 28 02
        ld      l,2                                            ;#77F6: 2E 02
RESTORE_CHECK_RET:
        ; Restore BC and return
        pop     bc                                             ;#77F8: C1
        ret                                                    ;#77F9: C9

DRIVE_TIMER_SERVICE:
        ; Default write-verify on, clear the 9-byte timer table, install the tick hook
        ld      a,1                                            ;#77FA: 3E 01
        ld      (WRITE_VERIFY_FLAG),a                          ;#77FC: 32 0D F3
        call    GET_DRIVE_WORKBLOCK                            ;#77FF: CD BD 5F
        xor     a                                              ;#7802: AF
        ld      b,9                                            ;#7803: 06 09
TIMER_CLEAR_LOOP:
        ; Clear the 9-byte motor-timer table
        ld      (hl),a                                         ;#7805: 77
        inc     hl                                             ;#7806: 23
        djnz    TIMER_CLEAR_LOOP                               ;#7807: 10 FC
        ld      hl,DRIVE_MOTOR_TICK                            ;#7809: 21 0F 78
        jp      INSTALL_TIMER_HOOK                             ;#780C: C3 F1 5F

DRIVE_MOTOR_TICK:
        ; Per-drive motor-off countdown; drop D4h latch when it expires
        push    af                                             ;#780F: F5
        call    GET_DRIVE_WORKBLOCK                            ;#7810: CD BD 5F
        ld      a,(hl)                                         ;#7813: 7E
        and     a                                              ;#7814: A7
        jr      z,MOTOR_TICK_NEXT                              ;#7815: 28 0A
        cp      0FFh                                           ;#7817: FE FF
        jr      z,MOTOR_TICK_NEXT                              ;#7819: 28 06
        dec     a                                              ;#781B: 3D
        ld      (hl),a                                         ;#781C: 77
        jr      nz,MOTOR_TICK_NEXT                             ;#781D: 20 02
        out     (0D4h),a                                       ;#781F: D3 D4
MOTOR_TICK_NEXT:
        ; Tick drive 0's media-valid countdown ((ix+1); no output on expiry)
        inc     hl                                             ;#7821: 23
        ld      a,(hl)                                         ;#7822: 7E
        and     a                                              ;#7823: A7
        jr      z,MOTOR_TICK_TIMER2                            ;#7824: 28 01
        dec     (hl)                                           ;#7826: 35
MOTOR_TICK_TIMER2:
        ; Tick drive 1's media-valid countdown ((ix+2))
        inc     hl                                             ;#7827: 23
        ld      a,(hl)                                         ;#7828: 7E
        and     a                                              ;#7829: A7
        jr      z,MOTOR_TICK_DONE                              ;#782A: 28 01
        dec     (hl)                                           ;#782C: 35
MOTOR_TICK_DONE:
        ; Done: chain to the previous H.TIMI handler
        pop     af                                             ;#782D: F1
        jp      CHAIN_PREV_TIMI                                ;#782E: C3 22 60

DSKCHG_IMPL:
        ; DSKCHG body — disk-change detection
        ; DSKCHG returns B = 1 (disk unchanged), 0 (can't tell), or FFh (changed).
        ; If the drive's media-valid countdown ((ix+1)/(ix+2), picked by drive; reloaded
        ; 3Ch by each successful DSKIO, ticked down by DRIVE_MOTOR_TICK) is still
        ; running, it reports "unchanged". Otherwise it reads sector 1 into SECTOR_BUFFER,
        ; takes the FAT media byte, builds that media's DPB (GETDPB_IMPL) and compares
        ; it to the current media: different -> FFh (changed), same -> 0 (unsure, so
        ; MSX-DOS re-reads). Any I/O error unwinds through DSKCHG_ABORT.
        ei                                                     ;#7831: FB
        push    hl                                             ;#7832: E5
        push    bc                                             ;#7833: C5
        push    af                                             ;#7834: F5
        call    GET_DRIVE_WORKBLOCK                            ;#7835: CD BD 5F
        pop     af                                             ;#7838: F1
        pop     bc                                             ;#7839: C1
        pop     hl                                             ;#783A: E1
        and     a                                              ;#783B: A7
        ld      b,(ix+DRVWB_OFFSET_MEDIA_VALID1)               ;#783C: DD 46 02
        jr      nz,DSKCHG_CHECK_FLAG                           ;#783F: 20 03
        ld      b,(ix+DRVWB_OFFSET_MEDIA_VALID0)               ;#7841: DD 46 01
DSKCHG_CHECK_FLAG:
        ; Pick the per-side change flag and test it
        inc     b                                              ;#7844: 04
        dec     b                                              ;#7845: 05
        ld      b,1                                            ;#7846: 06 01
        ret     nz                                             ;#7848: C0
        push    bc                                             ;#7849: C5
        push    hl                                             ;#784A: E5
        ld      de,1                                           ;#784B: 11 01 00
        ld      hl,(SECTOR_BUFFER)                             ;#784E: 2A 4D F3
        and     a                                              ;#7851: A7
        call    DSKIO_IMPL                                     ;#7852: CD BF 74
        jr      c,DSKCHG_ABORT                                 ;#7855: 38 17
        ld      hl,(SECTOR_BUFFER)                             ;#7857: 2A 4D F3
        ld      b,(hl)                                         ;#785A: 46
        pop     hl                                             ;#785B: E1
        push    bc                                             ;#785C: C5
        call    GETDPB_IMPL                                    ;#785D: CD 71 78
        ld      a,0Ch                                          ;#7860: 3E 0C
        jr      c,DSKCHG_ABORT                                 ;#7862: 38 0A
        pop     af                                             ;#7864: F1
        pop     bc                                             ;#7865: C1
        cp      c                                              ;#7866: B9
        scf                                                    ;#7867: 37
        ccf                                                    ;#7868: 3F
        ld      b,0FFh                                         ;#7869: 06 FF
        ret     nz                                             ;#786B: C0
        inc     b                                              ;#786C: 04
        ret                                                    ;#786D: C9

DSKCHG_ABORT:
        ; Restore the stack and return on a sector-read/DPB error
        pop     de                                             ;#786E: D1
        pop     de                                             ;#786F: D1
        ret                                                    ;#7870: C9

GETDPB_IMPL:
        ; GETDPB: copy the DPB_TABLE record for media B into the caller's DPB
        ei                                                     ;#7871: FB
        ex      de,hl                                          ;#7872: EB
        inc     de                                             ;#7873: 13
        ld      a,b                                            ;#7874: 78
        sub     0F8h                                           ;#7875: D6 F8
        ret     c                                              ;#7877: D8
        ld      l,a                                            ;#7878: 6F
        ld      h,0                                            ;#7879: 26 00
        add     hl,hl                                          ;#787B: 29
        ld      c,l                                            ;#787C: 4D
        ld      b,h                                            ;#787D: 44
        add     hl,hl                                          ;#787E: 29
        add     hl,hl                                          ;#787F: 29
        add     hl,hl                                          ;#7880: 29
        add     hl,bc                                          ;#7881: 09
        ld      bc,DPB_TABLE                                   ;#7882: 01 05 74
        add     hl,bc                                          ;#7885: 09
        ld      bc,12h                                         ;#7886: 01 12 00
        ldir                                                   ;#7889: ED B0
        ret                                                    ;#788B: C9

CHOICE_IMPL:
        ; CHOICE body — return ptr (HL) to the format-options menu
        ld      hl,CHOICE_TEXT                                 ;#788C: 21 90 78
        ret                                                    ;#788F: C9

CHOICE_TEXT:
        ; Format menu header: "Escolha uma das alternativas:"
        db      0Dh, 0Ah, "Escolha uma das alternativas:"      ;#7890: 0D 0A 45 73 63 6F 6C 68 61 20 75 6D 61 20 64 61 73 20 61 6C 74 65 72 6E 61 74 69 76 61 73 3A
        db      0Dh, 0Ah, "1 - 40 trilhas simples face"        ;#78AF: 0D 0A 31 20 2D 20 34 30 20 74 72 69 6C 68 61 73 20 73 69 6D 70 6C 65 73 20 66 61 63 65
        db      0Dh, 0Ah, "2 - 40 trilhas dupla face"          ;#78CC: 0D 0A 32 20 2D 20 34 30 20 74 72 69 6C 68 61 73 20 64 75 70 6C 61 20 66 61 63 65
        db      0Dh, 0Ah, "3 - 80 trilhas simples face"        ;#78E7: 0D 0A 33 20 2D 20 38 30 20 74 72 69 6C 68 61 73 20 73 69 6D 70 6C 65 73 20 66 61 63 65
        db      0Dh, 0Ah, "4 - 80 trilhas dupla face"          ;#7904: 0D 0A 34 20 2D 20 38 30 20 74 72 69 6C 68 61 73 20 64 75 70 6C 61 20 66 61 63 65
        db      0Dh, 0Ah, 0                                    ;#791F: 0D 0A 00

CALL_VERIFY:
        ; CALL VERIFY handler: match PROCNM vs 'VERIFY', parse ON/OFF into E; NC=handled
        push    hl                                             ;#7922: E5
        push    bc                                             ;#7923: C5
        ld      de,KEYWORD_VERIFY                              ;#7924: 11 59 79
        ld      hl,BIOS_PROCNM                                 ;#7927: 21 89 FD
VERIFY_KEYWORD_LOOP:
        ; Compare PROCNM against KEYWORD_VERIFY char-by-char (CALL VERIFY name match)
        ld      a,(de)                                         ;#792A: 1A
        or      a                                              ;#792B: B7
        jr      z,VERIFY_PARSE_ARG                             ;#792C: 28 07
        cp      (hl)                                           ;#792E: BE
        jr      nz,VERIFY_PARSE_FAIL                           ;#792F: 20 24
        inc     hl                                             ;#7931: 23
        inc     de                                             ;#7932: 13
        jr      VERIFY_KEYWORD_LOOP                            ;#7933: 18 F5

VERIFY_PARSE_ARG:
        ; VERIFY keyword matched: parse the trailing ON/OFF argument
        ld      a,(hl)                                         ;#7935: 7E
        and     a                                              ;#7936: A7
        jr      z,VERIFY_PARSE_FAIL                            ;#7937: 28 1C
        cp      CHAR_SPACE                                     ;#7939: FE 20
        inc     hl                                             ;#793B: 23
        jr      z,VERIFY_PARSE_ARG                             ;#793C: 28 F7
        ; BC = the two argument chars (B first). The compares test BC against
        ; 4F4Eh ("ON") then 4F46h ("OF" of OFF). No consumer of the returned E was
        ; found in this ROM — the flag itself is set via BDOS fn 2Eh (SETRAW).
        ld      c,(hl)                                         ;#793E: 4E
        dec     hl                                             ;#793F: 2B
        ld      b,(hl)                                         ;#7940: 46
        ; "ON" argument chars, not ALLOC_SEARCH_UP
        ld      hl,"ON"                                        ;#7941: 21 4E 4F
        xor     a                                              ;#7944: AF
        sbc     hl,bc                                          ;#7945: ED 42
        ld      e,1                                            ;#7947: 1E 01
        jr      z,VERIFY_PARSE_DONE                            ;#7949: 28 0B
        ld      hl,4F46h                                       ;#794B: 21 46 4F
        xor     a                                              ;#794E: AF
        sbc     hl,bc                                          ;#794F: ED 42
        ld      e,0                                            ;#7951: 1E 00
        jr      z,VERIFY_PARSE_DONE                            ;#7953: 28 01
VERIFY_PARSE_FAIL:
        ; Keyword/argument mismatch: set carry (statement not handled)
        scf                                                    ;#7955: 37
VERIFY_PARSE_DONE:
        ; Restore BC/HL and return; NC with E=1 (ON) / E=0 (OFF) on success
        pop     bc                                             ;#7956: C1
        pop     hl                                             ;#7957: E1
        ret                                                    ;#7958: C9

KEYWORD_VERIFY:
        ; "VERIFY" keyword string matched by CALL_VERIFY against PROCNM
        db      "VERIFY", 0                                    ;#7959: 56 45 52 49 46 59 00

DSKFMT_IMPL:
        ; DSKFMT: validate, pick FORMAT_PARAM_TABLE record, format track-by-track
        push    hl                                             ;#7960: E5
        pop     iy                                             ;#7961: FD E1
        dec     a                                              ;#7963: 3D
        ld      e,a                                            ;#7964: 5F
        ld      a,3                                            ;#7965: 3E 03
        cp      e                                              ;#7967: BB
        ld      a,0Ch                                          ;#7968: 3E 0C
        ret     c                                              ;#796A: D8
        ld      a,b                                            ;#796B: 78
        cp      18h                                            ;#796C: FE 18
        ld      a,0Eh                                          ;#796E: 3E 0E
        ret     c                                              ;#7970: D8
        ld      a,d                                            ;#7971: 7A
        and     1                                              ;#7972: E6 01
        ld      (iy+FMT_OFFSET_SIDE),a                         ;#7974: FD 77 09
        push    hl                                             ;#7977: E5
        ld      bc,20h                                         ;#7978: 01 20 00
        add     hl,bc                                          ;#797B: 09
        ld      (iy+FMT_OFFSET_TRACK_IMG),l                    ;#797C: FD 75 05
        ld      (iy+FMT_OFFSET_TRACK_IMG_HI),h                 ;#797F: FD 74 06
        ld      d,0                                            ;#7982: 16 00
        ld      b,5                                            ;#7984: 06 05
        ld      hl,FORMAT_PARAM_TABLE                          ;#7986: 21 A2 7B
FMT_INDEX_PARAMS:
        ; Index FORMAT_PARAM_TABLE by the format type (5-byte stride)
        add     hl,de                                          ;#7989: 19
        djnz    FMT_INDEX_PARAMS                               ;#798A: 10 FD
        pop     de                                             ;#798C: D1
        ld      bc,5                                           ;#798D: 01 05 00
        ldir                                                   ;#7990: ED B0
        call    FDC_RECAL_DRIVES                               ;#7992: CD B0 77
        xor     a                                              ;#7995: AF
        ld      (ix+DRVWB_OFFSET_TRACK_SIDE0),a                ;#7996: DD 77 04
        ld      (ix+DRVWB_OFFSET_TRACK_SIDE1),a                ;#7999: DD 77 05
        ld      a,(iy+FMT_OFFSET_SIDE)                         ;#799C: FD 7E 09
        ld      de,0                                           ;#799F: 11 00 00
        ld      bc,0FFh                                        ;#79A2: 01 FF 00
        call    SETUP_DRIVE_SECTOR                             ;#79A5: CD 6B 76
        ret     c                                              ;#79A8: D8
        call    BIOS_DISINT                                    ;#79A9: CD CF FF
        di                                                     ;#79AC: F3
        ld      e,2                                            ;#79AD: 1E 02
        call    FDC_WAIT_DRQ                                   ;#79AF: CD 88 7B
        ret     c                                              ;#79B2: D8
        ld      e,0                                            ;#79B3: 1E 00
        call    FDC_WAIT_DRQ                                   ;#79B5: CD 88 7B
        ret     c                                              ;#79B8: D8
        ld      c,(iy+FMT_OFFSET_MEDIA)                        ;#79B9: FD 4E 02
        ld      b,9                                            ;#79BC: 06 09
        ld      de,0                                           ;#79BE: 11 00 00
FORMAT_TRACK_SETUP:
        ; Set up the drive/sector to format a track (SETUP_DRIVE_SECTOR from iy+9)
        push    de                                             ;#79C1: D5
        push    bc                                             ;#79C2: C5
        ld      a,(iy+FMT_OFFSET_SIDE)                         ;#79C3: FD 7E 09
        call    SETUP_DRIVE_SECTOR                             ;#79C6: CD 6B 76
        ld      a,6                                            ;#79C9: 3E 06
        jr      c,FMT_TRACK_RESULT                             ;#79CB: 38 0E
        ld      (iy+FMT_OFFSET_SECTOR),d                       ;#79CD: FD 72 07
        ld      l,(iy+FMT_OFFSET_TRACK_IMG)                    ;#79D0: FD 6E 05
        ld      h,(iy+FMT_OFFSET_TRACK_IMG_HI)                 ;#79D3: FD 66 06
        push    hl                                             ;#79D6: E5
        call    BUILD_TRACK_IMAGE                              ;#79D7: CD AC 7A
        pop     hl                                             ;#79DA: E1
FMT_TRACK_RESULT:
        ; Handle the per-track format/build result (error vs continue)
        pop     bc                                             ;#79DB: C1
        pop     de                                             ;#79DC: D1
        jr      nc,FMT_WRITE_SYS_AREA                          ;#79DD: 30 08
        push    af                                             ;#79DF: F5
        ld      a,(iy+FMT_OFFSET_SIDE)                         ;#79E0: FD 7E 09
        ld      d,a                                            ;#79E3: 57
        jp      DSKIO_DONE                                     ;#79E4: C3 C6 74

FMT_WRITE_SYS_AREA:
        ; Write the initial filesystem sectors (boot/FAT/dir)
        push    de                                             ;#79E7: D5
        push    bc                                             ;#79E8: C5
        ld      a,d                                            ;#79E9: 7A
        or      e                                              ;#79EA: B3
        jr      z,FMT_WRITE_RUN                                ;#79EB: 28 0B
        push    hl                                             ;#79ED: E5
        ld      hl,1Bh                                         ;#79EE: 21 1B 00
        sbc     hl,de                                          ;#79F1: ED 52
        pop     hl                                             ;#79F3: E1
        jr      c,FMT_WRITE_RUN                                ;#79F4: 38 02
        dec     de                                             ;#79F6: 1B
        inc     b                                              ;#79F7: 04
FMT_WRITE_RUN:
        ; Write a run of cleared sectors via DSKIO_IMPL
        xor     a                                              ;#79F8: AF
        ld      a,(iy+FMT_OFFSET_SIDE)                         ;#79F9: FD 7E 09
        call    DSKIO_IMPL                                     ;#79FC: CD BF 74
        ld      a,4                                            ;#79FF: 3E 04
        pop     bc                                             ;#7A01: C1
        pop     de                                             ;#7A02: D1
        ret     c                                              ;#7A03: D8
        push    hl                                             ;#7A04: E5
        ld      hl,13Bh                                        ;#7A05: 21 3B 01
        bit     0,c                                            ;#7A08: CB 41
        jr      z,FMT_DATA_LIMIT                               ;#7A0A: 28 01
        add     hl,hl                                          ;#7A0C: 29
FMT_DATA_LIMIT:
        ; Compute the data-region cluster limit (315 or 630)
        and     a                                              ;#7A0D: A7
        sbc     hl,de                                          ;#7A0E: ED 52
        pop     hl                                             ;#7A10: E1
        jr      nc,FMT_NEXT_TRACK                              ;#7A11: 30 21
        push    de                                             ;#7A13: D5
        push    bc                                             ;#7A14: C5
        push    hl                                             ;#7A15: E5
        ld      b,1                                            ;#7A16: 06 01
        ld      hl,7                                           ;#7A18: 21 07 00
        bit     0,c                                            ;#7A1B: CB 41
        jr      z,FMT_SYS_COUNT                                ;#7A1D: 28 03
        ld      hl,10h                                         ;#7A1F: 21 10 00
FMT_SYS_COUNT:
        ; Compute the system-area sector count (7 or 16)
        and     a                                              ;#7A22: A7
        ex      de,hl                                          ;#7A23: EB
        sbc     hl,de                                          ;#7A24: ED 52
        ex      de,hl                                          ;#7A26: EB
        pop     hl                                             ;#7A27: E1
        xor     a                                              ;#7A28: AF
        ld      a,(iy+FMT_OFFSET_SIDE)                         ;#7A29: FD 7E 09
        call    DSKIO_IMPL                                     ;#7A2C: CD BF 74
        ld      a,4                                            ;#7A2F: 3E 04
        pop     bc                                             ;#7A31: C1
        pop     de                                             ;#7A32: D1
        ret     c                                              ;#7A33: D8
FMT_NEXT_TRACK:
        ; Advance to the next track and continue formatting
        ld      h,0                                            ;#7A34: 26 00
        ld      l,b                                            ;#7A36: 68
        add     hl,de                                          ;#7A37: 19
        ex      de,hl                                          ;#7A38: EB
        ld      a,(iy+FMT_OFFSET_TOTAL_SEC_HI)                 ;#7A39: FD 7E 04
        sub     d                                              ;#7A3C: 92
        jr      nz,FORMAT_TRACK_SETUP                          ;#7A3D: 20 82
        ld      a,(iy+FMT_OFFSET_TOTAL_SEC)                    ;#7A3F: FD 7E 03
        sub     e                                              ;#7A42: 93
        jp      nz,FORMAT_TRACK_SETUP                          ;#7A43: C2 C1 79
RELOCATE_DOS_LOADER:
        ; FORMAT: build sector 0 (BPB + DOS_LOADER_SRC) + FAT heads, write 0Ch sectors
        ld      l,(iy+FMT_OFFSET_TRACK_IMG)                    ;#7A46: FD 6E 05
        ld      h,(iy+FMT_OFFSET_TRACK_IMG_HI)                 ;#7A49: FD 66 06
        push    hl                                             ;#7A4C: E5
        ld      bc,1800h                                       ;#7A4D: 01 00 18
RELOC_ZERO_LOOP:
        ; Zero the 1800h system-area image buffer
        ld      (hl),0                                         ;#7A50: 36 00
        inc     hl                                             ;#7A52: 23
        dec     bc                                             ;#7A53: 0B
        ld      a,b                                            ;#7A54: 78
        or      c                                              ;#7A55: B1
        jr      nz,RELOC_ZERO_LOOP                             ;#7A56: 20 F8
        ld      l,(iy+FMT_OFFSET_BPB)                          ;#7A58: FD 6E 00
        ld      h,(iy+FMT_OFFSET_BPB_HI)                       ;#7A5B: FD 66 01
        pop     de                                             ;#7A5E: D1
        push    de                                             ;#7A5F: D5
        ld      bc,1Eh                                         ;#7A60: 01 1E 00
        ldir                                                   ;#7A63: ED B0
        ld      hl,DOS_LOADER_SRC                              ;#7A65: 21 45 7C
        ld      bc,0D6h                                        ;#7A68: 01 D6 00
        ldir                                                   ;#7A6B: ED B0
        pop     hl                                             ;#7A6D: E1
        push    hl                                             ;#7A6E: E5
        ld      a,(iy+FMT_OFFSET_MEDIA)                        ;#7A6F: FD 7E 02
        inc     h                                              ;#7A72: 24
        inc     h                                              ;#7A73: 24
        ld      (hl),a                                         ;#7A74: 77
        inc     hl                                             ;#7A75: 23
        dec     (hl)                                           ;#7A76: 35
        inc     hl                                             ;#7A77: 23
        dec     (hl)                                           ;#7A78: 35
        inc     h                                              ;#7A79: 24
        inc     h                                              ;#7A7A: 24
        inc     h                                              ;#7A7B: 24
        inc     h                                              ;#7A7C: 24
        cp      0F9h                                           ;#7A7D: FE F9
        jr      nz,RELOC_PATCH_DPB                             ;#7A7F: 20 02
        inc     h                                              ;#7A81: 24
        inc     h                                              ;#7A82: 24
RELOC_PATCH_DPB:
        ; Patch the boot-sector DPB fields for the formatted media
        dec     (hl)                                           ;#7A83: 35
        dec     hl                                             ;#7A84: 2B
        dec     (hl)                                           ;#7A85: 35
        dec     hl                                             ;#7A86: 2B
        ld      (hl),a                                         ;#7A87: 77
        pop     hl                                             ;#7A88: E1
        push    hl                                             ;#7A89: E5
        ld      b,0Ch                                          ;#7A8A: 06 0C
        ld      c,a                                            ;#7A8C: 4F
        ld      a,(iy+FMT_OFFSET_SIDE)                         ;#7A8D: FD 7E 09
        ld      de,0                                           ;#7A90: 11 00 00
        scf                                                    ;#7A93: 37
        call    DSKIO_IMPL                                     ;#7A94: CD BF 74
        pop     hl                                             ;#7A97: E1
        ret     c                                              ;#7A98: D8
        ld      bc,0E00h                                       ;#7A99: 01 00 0E
        add     hl,bc                                          ;#7A9C: 09
        ld      b,2                                            ;#7A9D: 06 02
        ld      c,(iy+FMT_OFFSET_MEDIA)                        ;#7A9F: FD 4E 02
        ld      de,0Ch                                         ;#7AA2: 11 0C 00
        ld      a,(iy+FMT_OFFSET_SIDE)                         ;#7AA5: FD 7E 09
        scf                                                    ;#7AA8: 37
        jp      DSKIO_IMPL                                     ;#7AA9: C3 BF 74

BUILD_TRACK_IMAGE:
        ; Build the IBM MFM track image (gaps/marks/sector IDs) for Write Track
        ; Builds one track's raw IBM System-34 (MFM) image in RAM, later shipped
        ; to the disk with a WD179x Write Track. Layout: 4Eh post-index gap, 00h
        ; sync, F6h(x3)+FCh index mark, gap, then per sector: 00h sync, F5h(x3)+FEh
        ; ID mark, {track, side, sector, 02h=512B}, F7h CRC, gap, 00h sync,
        ; F5h(x3)+FBh data mark, 512 data bytes, F7h CRC, gap. The F5h/F6h/F7h
        ; bytes are WD179x Write-Track escapes (write A1/C2 with missing clock /
        ; generate CRC); see the WD179x datasheet format section.
        ld      d,1                                            ;#7AAC: 16 01
        ld      a,FMT_GAP                                      ;#7AAE: 3E 4E
        ld      b,50h                                          ;#7AB0: 06 50
        call    FILL_BYTES                                     ;#7AB2: CD 9D 7B
        call    FILL_ZEROS                                     ;#7AB5: CD 9A 7B
        ld      a,FMT_SYNC_C2                                  ;#7AB8: 3E F6
        ld      b,3                                            ;#7ABA: 06 03
        call    FILL_BYTES                                     ;#7ABC: CD 9D 7B
        ld      (hl),FMT_INDEX_MARK                            ;#7ABF: 36 FC
        inc     hl                                             ;#7AC1: 23
        ld      a,FMT_GAP                                      ;#7AC2: 3E 4E
        ld      b,32h                                          ;#7AC4: 06 32
        call    FILL_BYTES                                     ;#7AC6: CD 9D 7B
FMT_BUILD_SECTOR:
        ; Build one sector's ID + data field in the track image (loop)
        call    FILL_ZEROS                                     ;#7AC9: CD 9A 7B
        ld      a,FMT_SYNC_A1                                  ;#7ACC: 3E F5
        ld      b,3                                            ;#7ACE: 06 03
        call    FILL_BYTES                                     ;#7AD0: CD 9D 7B
        ld      (hl),FMT_ID_MARK                               ;#7AD3: 36 FE
        inc     hl                                             ;#7AD5: 23
        call    FDC_WAIT_READY                                 ;#7AD6: CD AA 77
        in      a,(0D1h)                                       ;#7AD9: DB D1
        ld      (hl),a                                         ;#7ADB: 77
        inc     hl                                             ;#7ADC: 23
        ld      a,(iy+FMT_OFFSET_SECTOR)                       ;#7ADD: FD 7E 07
        and     10h                                            ;#7AE0: E6 10
        rrca                                                   ;#7AE2: 0F
        rrca                                                   ;#7AE3: 0F
        rrca                                                   ;#7AE4: 0F
        rrca                                                   ;#7AE5: 0F
        ld      (hl),a                                         ;#7AE6: 77
        inc     hl                                             ;#7AE7: 23
        ld      (hl),d                                         ;#7AE8: 72
        inc     hl                                             ;#7AE9: 23
        ld      (hl),FMT_SECTOR_SIZE_CODE                      ;#7AEA: 36 02
        inc     hl                                             ;#7AEC: 23
        ld      (hl),FMT_WRITE_CRC                             ;#7AED: 36 F7
        inc     hl                                             ;#7AEF: 23
        ld      a,FMT_GAP                                      ;#7AF0: 3E 4E
        ld      b,16h                                          ;#7AF2: 06 16
        call    FILL_BYTES                                     ;#7AF4: CD 9D 7B
        call    FILL_ZEROS                                     ;#7AF7: CD 9A 7B
        ld      a,FMT_SYNC_A1                                  ;#7AFA: 3E F5
        ld      b,3                                            ;#7AFC: 06 03
        call    FILL_BYTES                                     ;#7AFE: CD 9D 7B
        ld      (hl),FMT_DATA_MARK                             ;#7B01: 36 FB
        inc     hl                                             ;#7B03: 23
        ld      bc,SECTOR_SIZE                                 ;#7B04: 01 00 02
FMT_FILL_DATA:
        ; Fill the 512-byte sector data field with the format byte (40h)
        ld      (hl),FMT_FILL_BYTE                             ;#7B07: 36 40
        inc     hl                                             ;#7B09: 23
        dec     bc                                             ;#7B0A: 0B
        ld      a,b                                            ;#7B0B: 78
        or      c                                              ;#7B0C: B1
        jr      nz,FMT_FILL_DATA                               ;#7B0D: 20 F8
        ld      (hl),FMT_WRITE_CRC                             ;#7B0F: 36 F7
        inc     hl                                             ;#7B11: 23
        ld      b,54h                                          ;#7B12: 06 54
        ld      a,FMT_GAP                                      ;#7B14: 3E 4E
        call    FILL_BYTES                                     ;#7B16: CD 9D 7B
        inc     d                                              ;#7B19: 14
        ld      a,9                                            ;#7B1A: 3E 09
        cp      d                                              ;#7B1C: BA
        jr      nc,FMT_BUILD_SECTOR                            ;#7B1D: 30 AA
        ld      (hl),0FFh                                      ;#7B1F: 36 FF
        ld      (iy+FMT_OFFSET_RETRY),5                        ;#7B21: FD 36 08 05
FMT_WRITE_TRACK:
        ; Issue the WD179x Write Track and feed the track image
        call    FDC_WAIT_READY                                 ;#7B25: CD AA 77
        ld      hl,FORMAT_CHECK_STATUS                         ;#7B28: 21 62 7B
        push    hl                                             ;#7B2B: E5
        ld      l,(iy+FMT_OFFSET_TRACK_IMG)                    ;#7B2C: FD 6E 05
        ld      h,(iy+FMT_OFFSET_TRACK_IMG_HI)                 ;#7B2F: FD 66 06
        call    BIOS_DISINT                                    ;#7B32: CD CF FF
        di                                                     ;#7B35: F3
        ; C = data-reg port for the OUTI format-write loop
        ld      c,0D3h                                         ;#7B36: 0E D3
        ld      e,3                                            ;#7B38: 1E 03
        ld      d,FMT_GAP                                      ;#7B3A: 16 4E
        ld      a,FDC_CMD_WRITE_TRACK                          ;#7B3C: 3E F4
        out     (0D0h),a                                       ;#7B3E: D3 D0
        ex      (sp),iy                                        ;#7B40: FD E3
        ex      (sp),iy                                        ;#7B42: FD E3
FORMAT_FEED_BYTE:
        ; Format loop: read the next track-image byte and feed it via FDC_WRITE_TRACK_BYTE
        ld      a,(hl)                                         ;#7B44: 7E
        inc     a                                              ;#7B45: 3C
        jp      z,FDC_WRITE_TRACK_BYTE                         ;#7B46: CA 55 7B
FMT_FEED_GAP:
        ; Feed gap/raw bytes to the data reg while polling DRQ
        in      a,(0D0h)                                       ;#7B49: DB D0
        rrca                                                   ;#7B4B: 0F
        ret     nc                                             ;#7B4C: D0
        rrca                                                   ;#7B4D: 0F
        jr      nc,FMT_FEED_GAP                                ;#7B4E: 30 F9
        outi                                                   ;#7B50: ED A3
        jp      FORMAT_FEED_BYTE                               ;#7B52: C3 44 7B

FDC_WRITE_TRACK_BYTE:
        ; Write Track feed: wait for DRQ (while BUSY) then write D to the data reg (D3h)
        in      a,(0D0h)                                       ;#7B55: DB D0
        rrca                                                   ;#7B57: 0F
        ret     nc                                             ;#7B58: D0
        rrca                                                   ;#7B59: 0F
        jr      nc,FDC_WRITE_TRACK_BYTE                        ;#7B5A: 30 F9
        ld      a,d                                            ;#7B5C: 7A
        out     (0D3h),a                                       ;#7B5D: D3 D3
        jp      FDC_WRITE_TRACK_BYTE                           ;#7B5F: C3 55 7B

FORMAT_CHECK_STATUS:
        ; After Write Track: read FDC status, mask 7Ch write-error bits, re-enable ints
        in      a,(0D0h)                                       ;#7B62: DB D0
        and     7Ch                                            ;#7B64: E6 7C
        push    af                                             ;#7B66: F5
        jr      nz,FMT_CHECK_ERROR                             ;#7B67: 20 04
        ei                                                     ;#7B69: FB
        call    BIOS_ENAINT                                    ;#7B6A: CD D4 FF
FMT_CHECK_ERROR:
        ; Pop the FDC status and classify the write error
        pop     af                                             ;#7B6D: F1
        ret     z                                              ;#7B6E: C8
        ld      b,a                                            ;#7B6F: 47
        bit     6,b                                            ;#7B70: CB 70
        ld      a,0                                            ;#7B72: 3E 00
        jr      nz,FMT_RETRY_OR_FAIL                           ;#7B74: 20 02
        ld      a,10h                                          ;#7B76: 3E 10
FMT_RETRY_OR_FAIL:
        ; Decrement the retry count; retry Write Track or fail
        dec     (iy+FMT_OFFSET_RETRY)                          ;#7B78: FD 35 08
        jr      nz,FMT_WRITE_TRACK                             ;#7B7B: 20 A8
FDC_RESTORE_INT:
        ; Re-enable interrupts (ei + BIOS_ENAINT) after the DI'd FDC transfer
        push    af                                             ;#7B7D: F5
        ei                                                     ;#7B7E: FB
        call    BIOS_ENAINT                                    ;#7B7F: CD D4 FF
        xor     a                                              ;#7B82: AF
        out     (0D4h),a                                       ;#7B83: D3 D4
        pop     af                                             ;#7B85: F1
        scf                                                    ;#7B86: 37
        ret                                                    ;#7B87: C9

FDC_WAIT_DRQ:
        ; Poll status bit 1 (DRQ) until it equals E, with timeout (err 2)
        ld      bc,SUBSLOT_SELECT                              ;#7B88: 01 FF FF
FMT_WAIT_DRQ_LOOP:
        ; Poll the FDC DRQ status bit
        in      a,(0D0h)                                       ;#7B8B: DB D0
        and     2                                              ;#7B8D: E6 02
        cp      e                                              ;#7B8F: BB
        ret     z                                              ;#7B90: C8
        dec     bc                                             ;#7B91: 0B
        ld      a,b                                            ;#7B92: 78
        or      c                                              ;#7B93: B1
        jr      nz,FMT_WAIT_DRQ_LOOP                           ;#7B94: 20 F5
        ld      a,2                                            ;#7B96: 3E 02
        jr      FDC_RESTORE_INT                                ;#7B98: 18 E3

FILL_ZEROS:
        ; Set A=0, then FILL_BYTES (write the 00h sync field)
        xor     a                                              ;#7B9A: AF
        ld      b,0Ch                                          ;#7B9B: 06 0C
FILL_BYTES:
        ; Write B copies of A to (HL), advancing HL
        ld      (hl),a                                         ;#7B9D: 77
        inc     hl                                             ;#7B9E: 23
        djnz    FILL_BYTES                                     ;#7B9F: 10 FC
        ret                                                    ;#7BA1: C9

FORMAT_PARAM_TABLE:
        ; 4 format descriptors {dw detail, media, +2}, one per CHOICE option
        dw      BOOT_BPB_40SS                                  ;#7BA2: B6 7B
        db      MEDIA_40SS, 68h, 1                             ;#7BA4: FC 68 01
        dw      BOOT_BPB_40DS                                  ;#7BA7: D4 7B
        db      MEDIA_40DS, 0D0h, 2                            ;#7BA9: FD D0 02
        dw      BOOT_BPB_80SS                                  ;#7BAC: F2 7B
        db      MEDIA_80SS, 0D0h, 2                            ;#7BAE: F8 D0 02
        dw      BOOT_BPB_80DS                                  ;#7BB1: 10 7C
        db      MEDIA_80DS, 0A0h, 5                            ;#7BB3: F9 A0 05

BOOT_BPB_40SS:
        ; Boot-sector BPB template "MSX-01" (40 trk SS, 360 sec, FCh)
        db      0EBh, 0FEh, 90h                                ;#7BB6: EB FE 90
        db      "MSX-01  " ; OEM name                          ;#7BB9: 4D 53 58 2D 30 31 20 ...
        dw      200h ; bytes per sector                        ;#7BC1: 00 02
        db      1 ; sectors per cluster                        ;#7BC3: 01
        dw      1 ; reserved sectors                           ;#7BC4: 01 00
        db      2 ; number of FATs                             ;#7BC6: 02
        dw      40h ; root-dir entries                         ;#7BC7: 40 00
        dw      168h ; total sectors                           ;#7BC9: 68 01
        db      MEDIA_40SS ; media descriptor                  ;#7BCB: FC
        dw      2 ; sectors per FAT                            ;#7BCC: 02 00
        dw      9 ; sectors per track                          ;#7BCE: 09 00
        dw      1 ; heads                                      ;#7BD0: 01 00
        dw      0 ; hidden sectors                             ;#7BD2: 00 00

BOOT_BPB_40DS:
        ; Boot-sector BPB template "MSX-02" (40 trk DS, 720 sec, FDh)
        db      0EBh, 0FEh, 90h                                ;#7BD4: EB FE 90
        db      "MSX-02  " ; OEM name                          ;#7BD7: 4D 53 58 2D 30 32 20 ...
        dw      200h ; bytes per sector                        ;#7BDF: 00 02
        db      2 ; sectors per cluster                        ;#7BE1: 02
        dw      1 ; reserved sectors                           ;#7BE2: 01 00
        db      2 ; number of FATs                             ;#7BE4: 02
        dw      70h ; root-dir entries                         ;#7BE5: 70 00
        dw      2D0h ; total sectors                           ;#7BE7: D0 02
        db      MEDIA_40DS ; media descriptor                  ;#7BE9: FD
        dw      2 ; sectors per FAT                            ;#7BEA: 02 00
        dw      9 ; sectors per track                          ;#7BEC: 09 00
        dw      2 ; heads                                      ;#7BEE: 02 00
        dw      0 ; hidden sectors                             ;#7BF0: 00 00

BOOT_BPB_80SS:
        ; Boot-sector BPB template "MSX-03" (80 trk SS, 720 sec, F8h)
        db      0EBh, 0FEh, 90h                                ;#7BF2: EB FE 90
        db      "MSX-03  " ; OEM name                          ;#7BF5: 4D 53 58 2D 30 33 20 ...
        dw      200h ; bytes per sector                        ;#7BFD: 00 02
        db      2 ; sectors per cluster                        ;#7BFF: 02
        dw      1 ; reserved sectors                           ;#7C00: 01 00
        db      2 ; number of FATs                             ;#7C02: 02
        dw      70h ; root-dir entries                         ;#7C03: 70 00
        dw      2D0h ; total sectors                           ;#7C05: D0 02
        db      MEDIA_80SS ; media descriptor                  ;#7C07: F8
        dw      2 ; sectors per FAT                            ;#7C08: 02 00
        dw      9 ; sectors per track                          ;#7C0A: 09 00
        dw      1 ; heads                                      ;#7C0C: 01 00
        dw      0 ; hidden sectors                             ;#7C0E: 00 00

BOOT_BPB_80DS:
        ; Boot-sector BPB template "MSX-04" (80 trk DS, 1440 sec, F9h)
        db      0EBh, 0FEh, 90h                                ;#7C10: EB FE 90
        db      "MSX-04  " ; OEM name                          ;#7C13: 4D 53 58 2D 30 34 20 ...
        dw      200h ; bytes per sector                        ;#7C1B: 00 02
        db      2 ; sectors per cluster                        ;#7C1D: 02
        dw      1 ; reserved sectors                           ;#7C1E: 01 00
        db      2 ; number of FATs                             ;#7C20: 02
        dw      70h ; root-dir entries                         ;#7C21: 70 00
        dw      5A0h ; total sectors                           ;#7C23: A0 05
        db      MEDIA_80DS ; media descriptor                  ;#7C25: F9
        dw      3 ; sectors per FAT                            ;#7C26: 03 00
        dw      9 ; sectors per track                          ;#7C28: 09 00
        dw      2 ; heads                                      ;#7C2A: 02 00
        dw      0 ; hidden sectors                             ;#7C2C: 00 00

SECTOR_INTERLEAVE_XLATE:
        ; Map sector index D via SECTOR_INTERLEAVE_TABLE, store at (HL); no static caller
        push    hl                                             ;#7C2E: E5
        push    de                                             ;#7C2F: D5
        ld      e,d                                            ;#7C30: 5A
        ld      d,0                                            ;#7C31: 16 00
        ld      hl,SECTOR_INTERLEAVE_TABLE-1                   ;#7C33: 21 3B 7C
        add     hl,de                                          ;#7C36: 19
        ld      a,(hl)                                         ;#7C37: 7E
        pop     de                                             ;#7C38: D1
        pop     hl                                             ;#7C39: E1
        ld      (hl),a                                         ;#7C3A: 77
        ret                                                    ;#7C3B: C9

SECTOR_INTERLEAVE_TABLE:
        ; 3:1 sector interleave (1,4,7,2,5,8,3,6,9); 1-indexed, base 7C3Bh reuses the ret
        db      1,4,7,2,5,8,3,6,9 ; 3:1 interleave, 1-indexed  ;#7C3C: 01 04 07 02 05 08 03 ...

DOS_LOADER_SRC:
        ; ROM template of the boot-sector code (offset 1Eh of sector 0); runs at C01Eh

        phase   0C01Eh
DISK_BOOT:
        ; Boot-sector entry (NC=skip, HL=DISKVE, DE=$DOSON, A=NOTFIR); from 5ADFh
        ; Boot-sector code (offset 1Eh of sector 0, which loads at C000h). The kernel
        ; enters DISK_BOOT with carry set to attempt a boot (ret nc otherwise),
        ; HL = DISKVE (F323h), DE = $DOSON kernel re-entry (F368h), A = NOTFIR
        ; (disk840620.mac C5AD6). It patches DE into LOADER_ERR_RETRY's call operand,
        ; stashes A in LOADER_BOOT_FLAG, points DISKVE at LOADER_DISK_ERROR, opens
        ; SOLXDOS.SIS (else MSXDOS.SYS), block-reads it to 0100h and jumps there. The
        ; FORMAT path writes this same template into sector 0 (RELOCATE_DOS_LOADER).
        ret     nc                                             ;#C01E: D0
        ; patch the retry call's target with $DOSON
        ld      (LOADER_ERR_RETRY+1),de                        ;#C01F: ED 53 6B C0
        ld      (LOADER_BOOT_FLAG),a                           ;#C023: 32 F3 C0
        ; DISKVE (HL at entry) := handler
        ld      (hl),low(LOADER_DISK_ERROR)                    ;#C026: 36 68
        inc     hl                                             ;#C028: 23
        ld      (hl),high(LOADER_DISK_ERROR)                   ;#C029: 36 C0
LOADER_OPEN_FILE:
        ; Reset SP, open SOLXDOS.SIS then MSXDOS.SYS (BDOS 0Fh); retry re-enters here
        ld      sp,0F51Fh                                      ;#C02B: 31 1F F5
        ld      de,LOADER_FCB_SOLXDOS                          ;#C02E: 11 CD C0
        push    de                                             ;#C031: D5
        ; try SOLXDOS.SIS first
        ld      c,BDOS_FN_OPEN_FILE                            ;#C032: 0E 0F
        call    BDOS                                           ;#C034: CD 7D F3
        or      a                                              ;#C037: B7
        jp      z,LOADER_READ_FILE                             ;#C038: CA 4B C0
        pop     de                                             ;#C03B: D1
        ld      de,LOADER_FCB_MSXDOS                           ;#C03C: 11 A7 C0
        ; fall back to MSXDOS.SYS
        ld      c,BDOS_FN_OPEN_FILE                            ;#C03F: 0E 0F
        call    BDOS                                           ;#C041: CD 7D F3
        inc     a                                              ;#C044: 3C
        jr      z,LOADER_LOAD_FAILED                           ;#C045: 28 2E
        ld      de,LOADER_FCB_MSXDOS                           ;#C047: 11 A7 C0
        push    de                                             ;#C04A: D5
LOADER_READ_FILE:
        ; Either open OK: DTA=0100h, record size 1, block-read the file, jp 100h
        ld      de,100h                                        ;#C04B: 11 00 01
        ; load target = 0100h
        ld      c,BDOS_FN_SET_DTA                              ;#C04E: 0E 1A
        call    BDOS                                           ;#C050: CD 7D F3
        ld      hl,1                                           ;#C053: 21 01 00
        ; record size = 1
        ld      (LOADER_FCB_MSXDOS+FCB_OFFSET_EXTENT_HIGH),hl  ;#C056: 22 B5 C0
        ; record size = 1
        ld      (LOADER_FCB_SOLXDOS+FCB_OFFSET_EXTENT_HIGH),hl ;#C059: 22 DB C0
        pop     de                                             ;#C05C: D1
        ld      hl,3F00h                                       ;#C05D: 21 00 3F
        ; read up to 3F00h records into 0100h
        ld      c,BDOS_FN_RANDOM_BLOCK_READ                    ;#C060: 0E 27
        call    BDOS                                           ;#C062: CD 7D F3
        jp      DOS_CMD_ENTRY_POINT                            ;#C065: C3 00 01

LOADER_DISK_ERROR:
        ; DISKVE target (set at C026h); the C it returns steers the kernel (2 = warm boot)
        ; Disk errors during the loads land here through DISKVE with C = error code
        ; (bit 0 = write flag). Convention (INVOKE_DISK_ERROR, 470Ah): returning C=2
        ; warm-boots the kernel, any other C resumes the failed operation. NZ entry
        ; returns at once; Z entry loops LOADER_ERR_RETRY until the masked code is 2
        ; (not ready), then falls into LOADER_LOAD_FAILED.
        ld      e,b                                            ;#C068: 58
        ret     nz                                             ;#C069: C0
LOADER_ERR_RETRY:
        ; call 0 whose operand C01Fh patches to $DOSON; loops while (C AND FEh)<>2
        call    0                                              ;#C06A: CD 00 00
        ld      a,c                                            ;#C06D: 79
        and     0FEh                                           ;#C06E: E6 FE
        cp      2                                              ;#C070: FE 02
        jp      nz,LOADER_ERR_RETRY                            ;#C072: C2 6A C0
LOADER_LOAD_FAILED:
        ; Give up to ENTRY_BASIC on first boot, else print the message and retry
        ld      a,(LOADER_BOOT_FLAG)                           ;#C075: 3A F3 C0
        and     a                                              ;#C078: A7
        jp      z,ENTRY_BASIC                                  ;#C079: CA 22 40
        ld      de,MSG_LOAD_ERROR                              ;#C07C: 11 8B C0
        ; print MSG_LOAD_ERROR
        ld      c,BDOS_FN_STRING_OUTPUT                        ;#C07F: 0E 09
        call    BDOS                                           ;#C081: CD 7D F3
        ; "Tecle algo": wait for a key, then retry
        ld      c,BDOS_FN_DIRECT_INPUT                         ;#C084: 0E 07
        call    BDOS                                           ;#C086: CD 7D F3
        jr      LOADER_OPEN_FILE                               ;#C089: 18 A0

MSG_LOAD_ERROR:
        ; "Erro na carga / Tecle algo" load-error message ($-terminated, STROUT)
        db      "Erro na carga", 0Dh, 0Ah, "Tecle algo", 0Dh, 0Ah, "$"  ;#C08B: 45 72 72 6F 20 6E 61 20 63 61 72 67 61 0D 0A 54 65 63 6C 65 20 61 6C 67 6F 0D 0A 24

LOADER_FCB_MSXDOS:
        ; Fallback FCB "MSXDOS  SYS" (38 bytes incl R3); record size word at +0Eh
        ; Two 38-byte FCBs (drive byte + 8.3 name + zeroed body incl R3):
        ; LOADER_FCB_MSXDOS here, LOADER_FCB_SOLXDOS at 7CF4h. LOADER_READ_FILE stores
        ; record size 1 into both at +0Eh; the byte after the last FCB is the
        ; LOADER_BOOT_FLAG stash. An unused second copy of the loader tail follows at
        ; 7D1Bh — see UNUSED_DUPLICATE_CODE. (RELOCATE_DOS_LOADER's format-time
        ; patches hit the FAT headers at image offsets 200h/600h/800h, not these FCBs.)
        db      0 ; FCB drive byte: 0 = default drive          ;#C0A7: 00
        EMPTY_FCB "MSXDOS  SYS",26                             ;#C0A8: 4D 53 58 44 4F 53 20 ...

LOADER_FCB_SOLXDOS:
        ; First-choice FCB "SOLXDOS SIS", opened before MSXDOS.SYS
        db      0 ; FCB drive byte: 0 = default drive          ;#C0CD: 00
        EMPTY_FCB "SOLXDOS SIS",26                             ;#C0CE: 53 4F 4C 58 44 4F 53 ...

LOADER_BOOT_FLAG:
        ; NOTFIR copy stashed past the FCBs; 0 = first boot, so failure exits to BASIC
        db      0 ; LOADER_BOOT_FLAG home (NOTFIR stash)       ;#C0F3: 00
        dephase
        dh      "C03AF3C0A7CA2240118BC00E09CD7DF3"             ;#7D1B: C0 3A F3 C0 A7 CA 22 40 11 8B C0 0E 09 CD 7D F3
        dh      "0E07CD7DF318A04572726F206E612063"             ;#7D2B: 0E 07 CD 7D F3 18 A0 45 72 72 6F 20 6E 61 20 63
        dh      "617267610D0A5465636C6520616C676F"             ;#7D3B: 61 72 67 61 0D 0A 54 65 63 6C 65 20 61 6C 67 6F
        dh      "0D0A24004D5358444F53202053595300"             ;#7D4B: 0D 0A 24 00 4D 53 58 44 4F 53 20 20 53 59 53 00
        dh      "00000000000000000000000000000000"             ;#7D5B: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000534F4C58444F"             ;#7D6B: 00 00 00 00 00 00 00 00 00 00 53 4F 4C 58 44 4F
        dh      "53205349530000000000000000000000"             ;#7D7B: 53 20 53 49 53 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000"                         ;#7D8B: 00 00 00 00 00 00 00 00 00 00
        ds      363,0FFh

ERROR_MSG_NONE:
        ; Empty index-0 entry (lone NUL)
        db      0                                              ;#7F00: 00
        db      "Erro na FAT", 0                               ;#7F01: 45 72 72 6F 20 6E 61 20 46 41 54 00
        db      "Acesso incorreto", 0                          ;#7F0D: 41 63 65 73 73 6F 20 69 6E 63 6F 72 72 65 74 6F 00
        db      "Drive invalido", 0                            ;#7F1E: 44 72 69 76 65 20 69 6E 76 61 6C 69 64 6F 00
        db      "Setor invalido", 0                            ;#7F2D: 53 65 74 6F 72 20 69 6E 76 61 6C 69 64 6F 00
        db      "Arquivo ja aberto", 0                         ;#7F3C: 41 72 71 75 69 76 6F 20 6A 61 20 61 62 65 72 74 6F 00
        db      "Arquivo existente", 0                         ;#7F4E: 41 72 71 75 69 76 6F 20 65 78 69 73 74 65 6E 74 65 00
        db      "Disco cheio", 0                               ;#7F60: 44 69 73 63 6F 20 63 68 65 69 6F 00
        db      "Diretorio cheio", 0                           ;#7F6C: 44 69 72 65 74 6F 72 69 6F 20 63 68 65 69 6F 00
        db      "Disco protegido", 0                           ;#7F7C: 44 69 73 63 6F 20 70 72 6F 74 65 67 69 64 6F 00
        db      "Erro de E/S", 0                               ;#7F8C: 45 72 72 6F 20 64 65 20 45 2F 53 00
        db      "Disco desconectado", 0                        ;#7F98: 44 69 73 63 6F 20 64 65 73 63 6F 6E 65 63 74 61 64 6F 00
        db      "Erro ao renomear", 0                          ;#7FAB: 45 72 72 6F 20 61 6F 20 72 65 6E 6F 6D 65 61 72 00
        ds      68,0FFh

END_POINTER:
        end
