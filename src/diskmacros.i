*----------------------------------------------------------------------------
* diskmacros.i - structures on the disk and the script language of the kernel
*
* A part (osa) begins on its own track:
*
*	dc.l	$12345678		magic: is this the right disk?
*	dc.w	track,tracks		where it is, not used by the kernel
*	dc.l	player offset		or -1, if the part has no player
*	dc.l	-1
*	dc.l	start,end ...		the files, offsets from the start of the part
*	dc.l	-1
*	...				the script (kasikirjoitus)
*	dc.l	-1
*	dc.w	track,tracks		the next part
*	dc.l	-1
*
* The commands of the script are words of four letters, so you can read them in
* a monitor.  The names of the macros start with s_ ("script"): MOVE and STOP
* are already used by Motorola.
*----------------------------------------------------------------------------

TRACK		equ	11*512			; bytes on one track (one side)
PART_MAGIC	equ	$12345678

p_file		macro				; label: from label to label_end
	dc.l	\1-osa,\1_end-osa
	endm

p_end		macro				; end of the file table or of the script
	dc.l	-1
	endm

p_next		macro				; track,tracks
	dc.w	\1,\2
	dc.l	-1
	endm

s_move		macro				; file,address: copy a file
	dc.b	"move"
	dc.l	\1,\2
	endm

s_stc		macro				; file,address: decrunch a file (StoneCracker)
	dc.b	0,"stc"
	dc.l	\1,\2
	endm

s_play		macro				; address: start a song
	dc.b	"play"
	dc.l	\1
	endm

s_stop		macro				; stop the song
	dc.b	"stop"
	endm

s_paus		macro				; frames: wait
	dc.b	"paus"
	dc.l	\1
	endm

s_hypp		macro				; address: hyppaa! call the effect
	dc.b	"hypp"
	dc.l	\1
	endm

s_hyp2		macro				; address of a pointer to the effect
	dc.b	"hyp2"
	dc.l	\1
	endm
