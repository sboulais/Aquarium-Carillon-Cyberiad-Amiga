*----------------------------------------------------------------------------
* kernel_reloc.s - kernel, relocator / ytimen siirtaja
* This little program is what the bootblock starts at $30000.  It moves both
* stacks to the extra memory and copies the
* real kernel down to $1000: after that the whole chip memory above the kernel
* is free for the parts, and the system is history.
*----------------------------------------------------------------------------

	include	"custom.i"

kernel_image	equ	$30064		; the kernel is right after this program / ydin on heti taman perassa
KERNEL_ORG	equ	$1000		; home of the kernel / ytimen kotiosoite
KERNEL_LONGS	equ	$9c4		; a bit more than its real size

	org	$30000


siirto_alku:
	move.l	a0,kernel_base			; base of the extra 512 KB, from the bootblock
; trap #0 is the short way to supervisor mode, but only for a visit: both
; stacks are moved, then rte goes back.  The whole demo runs in USER mode.
	move.l	#.supervisor,$80
	trap	#0				; -> .supervisor
	move.l	(sp)+,d1			; user stack: save the return address, move the stack...
	move.l	kernel_base(pc),sp
	add.l	#$7c830,sp			; ...to the top of the extra memory
	move.l	d1,-(sp)			; and put the address back
	bra.s	.kopioi
.supervisor
	move.w	(sp)+,d0			; status register and return address of the trap
	move.l	(sp)+,d1
	move.l	kernel_base(pc),sp
	add.l	#$7cc18,sp			; supervisor stack: 1000 bytes above the user stack
	move.l	d1,-(sp)
	move.w	d0,-(sp)
	rte					; back to user mode, right after the trap
.kopioi
	move.l	#kernel_image,a0
	move.l	#$1000,a1
	move.l	#KERNEL_LONGS-1,d7
.loop
	move.l	(a0)+,(a1)+
	dbf	d7,.loop
	move.l	#$10000,a0			; useless: overwritten by the next line / turha rivi
	move.l	kernel_base,a0			; the kernel wants the base in a0
	jmp	KERNEL_ORG
kernel_base:
	dc.l	$00000000
