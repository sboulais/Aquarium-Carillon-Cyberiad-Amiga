*----------------------------------------------------------------------------
*
*	A Q U A R I U M	   by Carillon & Cyberiad
*
* aquarium.s - the whole disk / koko levyke
*
* This file puts everything together to one image of 160 * 5632 bytes.  All the
* offsets of the file tables come from the labels, so if you change an effect
* you only have to start "make" again.
*
* The programs are assembled first, every one for its own address, see Makefile.
*
*	track   0-1	boot, relocator, kernel
*	track   2-15	part 1	head
*	track  16-41	part 2	explosion, plus and minus
*	track  42-125	part 3	everything else
*	track 126-159	not used... but not empty
*----------------------------------------------------------------------------

	include	"diskmacros.i"

; where things live in the chip memory
SONG		equ	$6000		; songs / laulut
SONG2		equ	$8000
PLUSMINUS	equ	$12000
HEAD		equ	$19000
EXPLOSION	equ	$24000
EFFECT		equ	$29000		; all the effects of part 3

levy:
;---------------------------------------------------------------- tracks 0-1 --
	incbin	"build/boot.bin"
	incbin	"build/kernel_reloc.bin"
	incbin	"build/kernel.bin"

;---------------------------------------------------------------- part 1 ------
; The head with the bubbles (paa ja kuplat).  It stays on the screen while
; part 2 is loaded.
osa1:
osa		set	osa1
	dc.l	PART_MAGIC
	dc.w	(osa1-levy)/TRACK,(osa2-osa1)/TRACK
	dc.l	player1-osa
	p_end
	p_file	head				; 0
	p_file	song_head			; 1
	p_end

	s_move	1,SONG
	s_move	0,HEAD
	s_hypp	HEAD
	p_end
	p_next	(osa2-levy)/TRACK,25

player1:
	incbin	"build/player.bin"
head:
	incbin	"build/head.bin"
head_end:
song_head:
	incbin	"data/part1/song_head.p50"
song_head_end:
	dc.l	PART_MAGIC			; every part ends with the magic, too

; The rest of the last track is what was in the memory of the machine when the disk
; was written: compiled C, with calls to $25xxxx and $26xxxx.
	incbin	"data/disk/leftover_part1.raw"

;---------------------------------------------------------------- part 2 ------
; The header says 26 tracks, but part 1 asks only 25 of them: the last one has
; nothing but old rubbish (roskaa) in it.
osa2:
osa		set	osa2
	dc.l	PART_MAGIC
	dc.w	(osa2-levy)/TRACK,(osa3-osa2)/TRACK
	dc.l	player2-osa
	p_end
	p_file	explosion			; 0, crunched
	p_file	song_plusminus			; 1
	p_file	plusminus			; 2
	p_end

	s_stc	0,EXPLOSION			; everything is only put in its place here...
	s_move	2,PLUSMINUS
	s_move	1,SONG2
	p_end
	p_next	(osa3-levy)/TRACK,(osa3_end-osa3)/TRACK

player2:
	incbin	"build/player.bin"
explosion:
	incbin	"build/explosion.s401"
explosion_end:
song_plusminus:
	incbin	"data/part2/song_plusminus.p50"
song_plusminus_end:
plusminus:
	incbin	"build/plusminus.bin"
plusminus_end:
	dc.w	$4e5d				; "unlk a5": rubbish, to have a long word address
	dc.l	PART_MAGIC
	incbin	"data/disk/leftover_part2.raw"	; "sysiclass": from the Intuition library

;---------------------------------------------------------------- part 3 ------
osa3:
osa		set	osa3
	dc.l	PART_MAGIC
	dc.w	(osa3-levy)/TRACK,(osa3_end-osa3)/TRACK
	dc.l	player3-osa
	p_end
F_HALFTONE	equ	0
	p_file	halftone
F_SONG_MAIN	equ	1
	p_file	song_main
F_CUBES		equ	2
	p_file	cubes
F_LOGO		equ	3
	p_file	logo
F_SONG_ENDING	equ	4
	p_file	song_ending
F_CREDITS	equ	5			; crunched
	p_file	credits
F_TEXTS		equ	6
	p_file	texts
F_SONG_JINGLE	equ	7
	p_file	song_jingle
F_FUSION	equ	8
	p_file	fusion
F_CELLS		equ	9
	p_file	cells
F_SPIKEBALL	equ	10
	p_file	spikeball
F_AEROPLANE	equ	11
	p_file	aeroplane
F_LIZARD	equ	12
	p_file	lizard
F_HAND		equ	13
	p_file	hand
F_RUNNER	equ	14
	p_file	runner
	p_end

; pointers in the start of texts.s
T_HYPOTHESIS	equ	EFFECT+0*4
T_EMPTY		equ	EFFECT+1*4
T_DESIGN	equ	EFFECT+2*4
T_EXERCISING	equ	EFFECT+3*4
T_SURR		equ	EFFECT+4*4
T_HOPP		equ	EFFECT+5*4
T_NAX		equ	EFFECT+6*4
T_RAI		equ	EFFECT+7*4
T_LYRICS	equ	EFFECT+8*4

; Show a text for \2 frames / nayta teksti.  The program is copied again before
; every call, because an effect may have been there.
TEKSTI		macro
	s_move	F_TEXTS,EFFECT
	s_hyp2	\1
	s_paus	\2
	s_move	F_TEXTS,EFFECT
	s_hyp2	T_EMPTY
	endm

EFF		macro
	s_move	\1,EFFECT
	s_hypp	EFFECT
	endm

; the script / kasikirjoitus
	s_play	SONG				; the head is still there, now with music
	s_paus	250
	s_stop
	s_play	SONG2
	s_hypp	PLUSMINUS
	s_stop
	s_hypp	EXPLOSION
	EFF	F_LIZARD
	s_move	F_SONG_MAIN,SONG
	s_play	SONG
	TEKSTI	T_DESIGN,150
	EFF	F_HAND
	s_move	F_HALFTONE,EFFECT		; first entry: the head
	s_hyp2	EFFECT+0*4
	EFF	F_SPIKEBALL
	s_move	F_HALFTONE,EFFECT		; second entry: the flower
	s_hyp2	EFFECT+1*4
	EFF	F_AEROPLANE
	s_move	F_FUSION,EFFECT
	s_hyp2	EFFECT+0*4
	s_paus	5
	EFF	F_CELLS
	TEKSTI	T_EXERCISING,150
	EFF	F_RUNNER
	TEKSTI	T_SURR,25
	TEKSTI	T_HOPP,25
	TEKSTI	T_NAX,25
	TEKSTI	T_RAI,25
	TEKSTI	T_LYRICS,25
	EFF	F_RUNNER
	TEKSTI	T_HYPOTHESIS,200
	EFF	F_LOGO
	s_stop
	s_paus	10
	s_move	F_SONG_JINGLE,SONG
	s_play	SONG
	s_paus	250
	s_stop
	s_move	F_SONG_ENDING,SONG
	s_play	SONG
	EFF	F_CUBES
	s_stc	F_CREDITS,EFFECT
	s_hypp	EFFECT				; and from here we never come back
	s_stop
	p_end
	p_next	58,13				; (sic) there is no part on track 58

player3:
	incbin	"build/player.bin"
halftone:
	incbin	"build/halftone.bin"
halftone_end:
song_main:
	incbin	"data/part3/song_main.p50"
song_main_end:
cubes:
	incbin	"build/cubes.bin"
cubes_end:
logo:
	incbin	"build/logo.bin"
logo_end:
song_ending:
	incbin	"data/part3/song_ending.p50"
song_ending_end:
credits:
	incbin	"build/credits.s401"
credits_end:
texts:
	incbin	"build/texts.bin"
texts_end:
song_jingle:
	incbin	"data/part3/song_jingle.p50"
song_jingle_end:
fusion:
	incbin	"build/fusion.bin"
fusion_end:
cells:
	incbin	"build/cells.bin"
cells_end:
spikeball:
	incbin	"build/spikeball.bin"
spikeball_end:
aeroplane:
	incbin	"build/aeroplane.bin"
aeroplane_end:
lizard:
	incbin	"build/lizard.bin"
lizard_end:
hand:
	incbin	"build/hand.bin"
hand_end:
runner:
	incbin	"build/runner.bin"
runner_end:
	dc.l	PART_MAGIC

; The rest of the last track: here it is a piece of the last song again, from the
; middle of its samples.
	incbin	"data/disk/leftover_part3.raw"	; song_ending.p50, bytes $4940-$76f7
osa3_end:

;---------------------------------------------------------------- the rest ----
; 34 tracks which nobody reads, and they are all the same.  Sectors 0 and 1 are
; full of the signature of the copy program.  Sectors 2-10 are the real contents
; of track 0 of SOME OTHER DISK: blocks of an AmigaDOS file, one of them (sector 7)
; is even its list of blocks.  The file is the module of the last song.
	rept	34
	rept	2*512/8+1
	dc.b	"(W)XCOPY"
	endr
	incbin	"data/disk/leftover_track0.raw"
	endr
levy_end:
