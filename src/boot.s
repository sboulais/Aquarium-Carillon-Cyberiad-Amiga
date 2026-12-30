*----------------------------------------------------------------------------
* boot.s - bootblock / kaynnistyslohko
* The first two sectors of the disk.  Kickstart loads them, checks the sum
* and jumps to offset 12 with an open trackdisk request in a1.
*
* 1. read the kernel (sectors 2-21) to $30000 with trackdisk.device
* 2. drive motor off, multitasking off, every DMA and interrupt off
* 3. look for 512 KB of extra memory; no extra memory, no demo: reset
* 4. jump to the kernel with the base of the extra memory in a0
*----------------------------------------------------------------------------

	include	"custom.i"

KERNEL_LOAD	equ	$30000		; here the kernel lands first / ytimen latausosoite
KERNEL_SIZE	equ	$2800		; 20 sectors
KERNEL_DISK	equ	$400		; right after the bootblock
TESTISANA	equ	$12345678	; the coder's favourite magic number, also used in the part headers
_DoIO		equ	-456		; exec
_Forbid		equ	-132

	org	$0

boot_header:					; "DOS",0: a normal OFS disk as far as Kickstart knows
	dc.l	$444f5300
	dc.l	$1b798c94			; checksum (tarkistussumma)
	dc.l	$00000000			; root block: never filled in, there is no file system

boot_start:
	move.l	boot_header+4.w,a6		; exec
	move.w	#2,$1c(a1)			; io_Command = CMD_READ
	move.l	#KERNEL_SIZE,$24(a1)		; io_Length
	move.l	#KERNEL_LOAD,$28(a1)		; io_Data
	move.l	#KERNEL_DISK,$2c(a1)		; io_Offset
	jsr	_DoIO(a6)			; DoIO()
; the nops are the "safety delay" of 1993: every CIA access gets a few
	nop
	nop
	move.b	#$fd,CIABPRB			; /MTR low with DF0 selected...
	nop
	nop
	move.b	#$f5,CIABPRB			; ...then high: drive 0 latches "motor off"
	move.l	boot_header+4,a6
	jsr	_Forbid(a6)			; Forbid(), and never Permit()
; wait for the blitter: read DMACONR once first, the old Agnus bug
	btst.b	#14,CUSTOM+DMACONR
.loop
	btst.b	#14,CUSTOM+DMACONR
; lights out / valot pois
	bne.s	.loop
	move.w	#$7fff,CUSTOM+DMACON		; disable all
	move.w	#$7fff,CUSTOM+INTENA		; interrupts all
	move.w	#$7fff,CUSTOM+INTREQ		; clear requests all
	move.w	#$7fff,CUSTOM+ADKCON
	lea	muisti_alku(pc),a3
; fast_ram is the only variable; it sits behind the code
	move.l	boot_header+4,a6
	move.l	$3e(a6),(a3)
; MaxLocMem = end of chip memory.  Anything but 512 KB means there is at
; least 1 MB of chip: then the demo simply lives in the upper half.
	cmpi.l	#$80000,(a3)
	beq.s	etsi_muisti
	move.l	#$80000,(a3)
	bra.s	etsi_muisti_loytyi

etsi_muisti:
	move.l	#$200000,a1			; memory hunt: from $200000 up to $f00000 in 512 KB steps
.kokeile
	move.l	#$12345678,(a1)			; write the magic and see if it sticks
	cmpi.l	#$12345678,(a1)
	bne.s	.seuraava
	move.l	a1,(a3)
	bra.s	etsi_muisti_loytyi
.seuraava
	add.l	#$80000,a1
	cmp.l	#$f00000,a1
	bne.s	.kokeile
; No extra memory at all.  Be rude: kill the exec checksum so that the
; reset is a cold one, go to supervisor mode and restart through the ROM.
	move.l	boot_header+4.w,a6		; exec
	clr.l	$26(a6)				; ColdCapture/ChkBase area: force a cold start
	move.l	#$fc00d2,VEC_TRAP0.w		; trap 0 jumps into the Kickstart 1.x reset code
	trap	#0				; TRAP takes us to supervisor mode and to the ROM
	move.l	#boot_header,d0

etsi_muisti_loytyi:
	move.l	muisti_alku(pc),a0		; found it / loytyi
	jmp	KERNEL_LOAD			; to the kernel, a0 = base of the extra memory
muisti_alku:					; base of the extra 512 KB
	dc.l	$00000000

*----------------------------------------------------------------------------
* A lonely $3f2 = HUNK_END.  The bootblock was cut out of an executable that the
* assembler had written, and the end marker of the hunk came along with it.
*----------------------------------------------------------------------------
hunk_end:
	dc.l	$000003f2
	ds.w	390
