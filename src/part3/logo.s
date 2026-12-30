*----------------------------------------------------------------------------
* logo.s - part 3: CN&CO logo with mirror balls / peilipallot
* Part 3: "Contrary to popular belief we are 5 times better than Melon."  "Proof:"
*
* Then the CN&CO logo and balls that fly around it, and in every ball there is a
* bent mirror picture (peilikuva) of the logo, which is different in every place
* of the screen.
*
* How the reflection is made:
*
* - The logo is only 160 x 19 pixels.  At the start it is scaled to 18 heights and
*   every height is shifted 16 times: any pixel column can be copied without
*   a shift.
* - A ball has 128 possible y positions.  For each of them there is a list of 64
*   columns: how high the logo is in this column, and where it begins.  The lists are
*   made by rotating half a circle in 3D, so the reflection moves over the ball like
*   it should.
* - x of the ball moves the logo inside of the ball.
* - So one reflection = 64 blits, one pixel wide.  In a frame 3 balls get a new
*   reflection and in the next frame the other 3: nobody sees it.
*
* Dual playfield (kaksi pelikenttaa): the balls are in the first one, reflections
* and the logo in the second.  Two of the balls are sprites, the others are bobs.
*----------------------------------------------------------------------------

	include	"custom.i"

rivi_taulu	equ	$422de		; y -> offset
peilit1		equ	$426de		; reflections: 6 x 1 KB, two of them
peilit2		equ	$432de
naytto1		equ	$43ede
naytto2		equ	$4abfe
skaalatut	equ	$5191e		; logos: 18 heights, 16 shifts
tyotila_loppu	equ	$69bd6
VIOLETTI	equ	$205
TEKSTI_VARI	equ	$fb5
LEVEYS2		equ	72		; 288 pixels, two interleaved planes
KENTTA2		equ	$3690		; the second playfield starts here: 194 lines

	org	$29000


efekti_alku:
	move.w	#$400,CUSTOM+DMACON		; disable BLITHOG
	move.l	#rivi_taulu,a0
	move.l	#tyotila_loppu,a1
	bsr.w	tyhjenna
	move.w	#0,cop_teksti_bpl1mod
	move.w	#0,cop_teksti_bpl2mod
	move.w	#$7201,cop_teksti_bltddat	; only the lines of the text have a bitplane
	move.w	#$cc01,cop_teksti_bltddat2
	move.l	#teksti1,d0			; the text
	move.w	d0,cop_teksti_bpl1ptl
	swap	d0
	move.w	d0,cop_teksti_bpl1pth
	swap	d0
	move.w	#$1200,cop_teksti_bplcon0
	bsr.w	odota_vbl
	move.l	#cop_teksti,d0
	move.l	d0,CUSTOM+COP1LC
	move.w	#$83e0,CUSTOM+DMACON		; enable SPRITE+BLITTER+COPPER+BITPLANE+MASTER
	move.w	#TEKSTI_VARI,cop_teksti_color01
	move.l	#249,d7				; 5 seconds

*----------------------------------------------------------------------------
* first text screen
*----------------------------------------------------------------------------
.lue
	bsr.w	odota_vbl
	dbf	d7,.lue
; second text screen: "PROOF:"
	move.w	#VIOLETTI,cop_teksti_color01
	move.w	#$400,CUSTOM+DMACON		; disable BLITHOG
	move.w	#0,cop_teksti_bpl1mod
	move.w	#0,cop_teksti_bpl2mod
	move.w	#$9a01,cop_teksti_bltddat
	move.w	#$a401,cop_teksti_bltddat2
	move.l	#teksti2,d0
	move.w	d0,cop_teksti_bpl1ptl
	swap	d0
	move.w	d0,cop_teksti_bpl1pth
	swap	d0
	move.w	#$1200,cop_teksti_bplcon0
	bsr.w	odota_vbl
	move.l	#cop_teksti,d0
	move.l	d0,CUSTOM+COP1LC
	move.w	#$83e0,CUSTOM+DMACON		; enable SPRITE+BLITTER+COPPER+BITPLANE+MASTER
	move.w	#TEKSTI_VARI,cop_teksti_color01
	move.l	#249,d7				; and 5 seconds more
.lue2
	bsr.w	odota_vbl
	dbf	d7,.lue2
	move.w	#VIOLETTI,cop_teksti_color01
	move.w	#$180,CUSTOM+DMACON		; disable COPPER+BITPLANE
; sprite pointers.  4 sprites for one ball
	move.l	#sprite1,d0
	lea	cop_logo_color16+62,a0
	move.w	d0,6(a0)
	swap	d0
	move.w	d0,2(a0)
	move.l	#sprite1+264,d0
	lea	cop_logo_bltddat,a0
	move.w	d0,6(a0)
	swap	d0
	move.w	d0,2(a0)
	move.l	#sprite1+528,d0
	lea	cop_logo_bltddat2,a0
	move.w	d0,6(a0)
	swap	d0
	move.w	d0,2(a0)
	move.l	#sprite1+792,d0
	lea	cop_logo_bltddat3,a0
	move.w	d0,6(a0)
	swap	d0
	move.w	d0,2(a0)
	move.l	#sprite1+1056,d0
	lea	cop_logo_bltddat4,a0
	move.w	d0,6(a0)
	swap	d0
	move.w	d0,2(a0)
	move.l	#sprite1+1320,d0
	lea	cop_logo_bltddat5,a0
	move.w	d0,6(a0)
	swap	d0
	move.w	d0,2(a0)
	move.l	#sprite1+1584,d0
	lea	cop_logo_bltddat6,a0
	move.w	d0,6(a0)
	swap	d0
	move.w	d0,2(a0)
	move.l	#sprite1+1848,d0
	lea	cop_logo_bltddat7,a0
	move.w	d0,6(a0)
	swap	d0
	move.w	d0,2(a0)
; y -> offset
	move.l	#rivi_taulu,a0
	sub.l	a1,a1
	move.l	#255,d7
.rivit
	move.l	a1,(a0)+
	lea	LEVEYS2(a1),a1
	dbf	d7,.rivit
	lea	CUSTOM,a5
	move.l	#$ffffffff,CUSTOM+BLTAFWM
	move.l	#naytto1,naytto_piilo
	move.l	#naytto2,naytto_nakyva
	move.w	#$400,CUSTOM+DMACON		; disable BLITHOG
; tables: this takes a moment, but there is only a blue screen to look at
	bsr.w	tee_rivilistat			; which lines to take for every height
	move.w	#$400,CUSTOM+DMACON		; disable BLITHOG
	bsr.w	skaalaa_logo			; scale and shift the logo
	bsr.w	kaanna_taulu			; turn the order
	bsr.w	tee_kaari			; half a circle
	bsr.w	laske_pallo			; rotate it 128 times
	bsr.w	laske_koot			; heights -> BLTSIZE
	bsr.w	laske_alut			; where the reflections begin
	move.w	#$44,CUSTOM+BPLCON2		; sprites are between the playfields
	move.l	#cop_logo,d0
	move.l	d0,CUSTOM+COP1LC
	move.w	#$83e0,CUSTOM+DMACON		; enable SPRITE+BLITTER+COPPER+BITPLANE+MASTER
	move.w	#0,kohtaus			; two scenes (kaksi kohtausta)
	move.w	#$180,ruutuja			; 384 frames
; white flash / valkoinen valahdys
	move.l	#cop_logo_color00,a0
	move.w	#$fff,(a0)
	lea	4(a0),a0
	move.w	#$fff,(a0)
	lea	4(a0),a0
	move.w	#$fff,(a0)
	lea	4(a0),a0
	move.w	#$fff,(a0)
	lea	4(a0),a0
	move.w	#$fff,(a0)
	lea	4(a0),a0
	move.w	#$fff,(a0)
	lea	4(a0),a0
	move.w	#$fff,(a0)
	lea	4(a0),a0
	move.w	#$fff,(a0)
	bsr.w	odota_vbl
	bsr.w	odota_vbl
.kohtaus
	move.l	#cop_logo_color00,a0		; the real colours
	move.w	#VIOLETTI,(a0)
	lea	4(a0),a0
	move.w	#$56b,(a0)
	lea	4(a0),a0
	move.w	#$337,(a0)
	lea	4(a0),a0
	move.w	#19,(a0)
	lea	4(a0),a0
	move.w	#0,(a0)
	lea	4(a0),a0
	move.w	#$a15,(a0)
	lea	4(a0),a0
	move.w	#$803,(a0)
	lea	4(a0),a0
	move.w	#$502,(a0)
	lea	4(a0),a0
.paasilmukka
	jsr	odota_vbl
	bsr.w	vaihda_naytto
	move.l	lista_ptr,d0			; list of what must be cleared: double buffer
	move.l	lista_ptr2,lista_ptr
	move.l	d0,lista_ptr2
	move.l	peilit_ptr,d0			; reflections: double buffer
	move.l	peilit_ptr2,peilit_ptr
	move.l	d0,peilit_ptr2
	move.l	pallot_ptr,d0			; 3 balls in this frame, 3 in the next
	move.l	pallot_ptr2,pallot_ptr
	move.l	d0,pallot_ptr2
	bsr.w	tyhjenna_pallot			; clear
	bsr.w	piirra_pallot			; balls
	bsr.w	piirra_peilit			; reflections
	bsr.w	piirra_logo			; logo on the top
	bsr.w	sijoita_spritet			; and two balls with sprites
	subi.w	#1,ruutuja
	beq.s	.seuraava
	bra.s	.paasilmukka
.seuraava
	move.w	#$200,ruutuja			; scene 2: 512 frames
	move.w	#8,nopeudet6			; the last ball gets an own way...
	move.w	#6,nopeudet6+2
	move.w	#6,nopeudet6+4
	move.w	#-8,nopeudet6+6
	move.l	#vihreat_varit,a0		; ...and a green colour
	move.l	#cop_logo_color16,a1
	move.w	(a0)+,(a1)
	lea	4(a1),a1
	move.w	(a0)+,(a1)
	lea	4(a1),a1
	move.w	(a0)+,(a1)
	lea	4(a1),a1
	move.w	(a0)+,(a1)
	lea	4(a1),a1
	move.w	(a0)+,(a1)
	lea	4(a1),a1
	move.w	(a0)+,(a1)
	lea	4(a1),a1
	move.w	(a0)+,(a1)
	lea	4(a1),a1
	move.w	(a0)+,(a1)
	lea	4(a1),a1
; white flash again
	move.l	#cop_logo_color00,a0
	move.w	#$fff,(a0)
	lea	4(a0),a0
	move.w	#$fff,(a0)
	lea	4(a0),a0
	move.w	#$fff,(a0)
	lea	4(a0),a0
	move.w	#$fff,(a0)
	lea	4(a0),a0
	move.w	#$fff,(a0)
	lea	4(a0),a0
	move.w	#$fff,(a0)
	lea	4(a0),a0
	move.w	#$fff,(a0)
	lea	4(a0),a0
	move.w	#$fff,(a0)
	bsr.w	odota_vbl
	bsr.w	odota_vbl
	addi.w	#1,kohtaus
	cmpi.w	#2,kohtaus
	bne.w	.kohtaus

lopetus:
	move.w	#$7ff0,CUSTOM+DMACON		; disable DISK+SPRITE+BLITTER+COPPER+BITPLANE+MASTER+BLITHOG
	rts

reset_kone:
	move.l	$4.w,a6				; DEAD CODE: the usual reset
	clr.l	$26(a6)
	move.l	#$fc00d2,VEC_TRAP0.w
	trap	#0
	move.l	#0,d0
	rts

*----------------------------------------------------------------------------
* Clear memory a0-a1: 8 KB blocks with the blitter, the rest with the CPU
*----------------------------------------------------------------------------
tyhjenna:
	move.w	#$8240,CUSTOM+DMACON		; enable BLITTER+MASTER
	move.l	a1,d0
	sub.l	a0,d0
	lsr.l	#8,d0
	lsr.l	#5,d0
	cmpi.l	#1,d0
	beq.s	.tavut
	cmpi.l	#0,d0
	beq.s	.tavut
	subq.l	#1,d0
	lea	CUSTOM,a5
	move.l	#$ffffffff,BLTAFWM(a5)
	move.w	#0,BLTCMOD(a5)
	move.w	#0,BLTBMOD(a5)
	move.w	#0,BLTAMOD(a5)
	move.w	#0,BLTDMOD(a5)
	move.l	#$1000000,BLTCON0(a5)		; channels D, D=0 (clear)
.lohko
	btst.b	#14,CUSTOM+DMACONR
.wblit
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.wblit
	move.l	a0,BLTDPT(a5)
	move.w	#$4010,BLTSIZE(a5)		; 256 lines x 16 words
	add.l	#$2000,a0
	dbf	d0,.lohko
	sub.l	#$2000,a0
.tavut
	move.b	#0,(a0)+
	cmp.l	a0,a1
	bne.s	.tavut
	rts

*----------------------------------------------------------------------------
* Put the 2 x 4 sprites on the screen
*----------------------------------------------------------------------------
sijoita_spritet:
	lea	pallot2+8,a0
	move.w	(a0),d3
	move.w	2(a0),d4
	move.l	#sprite1,a2
	bsr.w	aseta_sprite
	move.w	(a0),d3
	move.w	2(a0),d4
	addi.w	#16,d3
	move.l	#sprite1+264,a2
	bsr.w	aseta_sprite
	move.w	(a0),d3
	move.w	2(a0),d4
	addi.w	#32,d3
	move.l	#sprite1+528,a2
	bsr.w	aseta_sprite
	move.w	(a0),d3
	move.w	2(a0),d4
	addi.w	#48,d3
	move.l	#sprite1+792,a2
	bsr.w	aseta_sprite
	lea	pallot2+4,a0
	move.w	(a0),d3
	move.w	2(a0),d4
	move.l	#sprite1+1056,a2
	bsr.w	aseta_sprite
	move.w	(a0),d3
	move.w	2(a0),d4
	addi.w	#16,d3
	move.l	#sprite1+1320,a2
	bsr.w	aseta_sprite
	move.w	(a0),d3
	move.w	2(a0),d4
	addi.w	#32,d3
	move.l	#sprite1+1584,a2
	bsr.w	aseta_sprite
	move.w	(a0),d3
	move.w	2(a0),d4
	addi.w	#48,d3
	move.l	#sprite1+1848,a2
	bsr.w	aseta_sprite
	rts

aseta_sprite:
	addi.w	#128,d3				; a2 = sprite, d3 = x, d4 = y
	addi.w	#65,d4
	move.w	d3,d2
	andi.w	#1,d2				; lowest bit of x
	andi.b	#$fe,3(a2)
	or.b	d2,3(a2)
	lsr.w	#1,d3				; 8 high bits
	move.b	d3,1(a2)
	move.b	d4,(a2)
	bclr.b	#2,3(a2)			; bit 8 of y start
	btst.l	#8,d4
	beq.s	.ei_ylos
	bset.b	#2,3(a2)
.ei_ylos
	addi.w	#64,d4				; 64 lines
	move.b	d4,2(a2)
	bclr.b	#1,3(a2)
	btst.l	#8,d4
	beq.s	.loppu
	bset.b	#1,3(a2)
.loppu
	rts

*----------------------------------------------------------------------------
* The logo in the middle: D = picture or (screen and not mask)
*----------------------------------------------------------------------------
piirra_logo:
	btst.b	#14,CUSTOM+DMACONR
.wblit
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.wblit
	move.w	#0,BLTAMOD(a5)
	move.w	#$c,BLTBMOD(a5)
	move.w	#$c,BLTDMOD(a5)
	move.l	#$ff40000,BLTCON0(a5)		; channels ABCD, minterm $f4
	move.l	#$ffffffff,BLTAFWM(a5)
	move.l	naytto_piilo,d0
	addi.l	#$4b20,d0
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	#logo_iso,BLTAPT(a5)
	move.l	#logo_maski,BLTCPT(a5)
	move.w	#$170c,BLTSIZE(a5)		; 46 lines * 2 planes, 192 pixels
	rts

*----------------------------------------------------------------------------
* For all the 128 lists: the smallest offset, so the copy needs only 26
* lines and not 64.
*----------------------------------------------------------------------------
laske_alut:
	move.l	#sarake_alut,a0
	move.l	#alut,a1
	move.l	#127,d7
.lista
	move.l	#$7ffff,d0
	move.l	#63,d6
.sarake
	move.l	(a0)+,d1
	cmp.l	d0,d1
	bge.s	.seuraava
	move.l	d1,d0
.seuraava
	dbf	d6,.sarake
	move.l	d0,(a1)+			; offset in the reflection
	divs.w	#16,d0				; and the same for the screen
	muls.w	#LEVEYS2,d0
	move.l	d0,(a1)+
	dbf	d7,.lista
	rts

*----------------------------------------------------------------------------
* Change the heights to ready values: BLTSIZE and offset of the table
*----------------------------------------------------------------------------
laske_koot:
	lea	sarake_koot,a0
	lea	logo_ptrt,a1
	move.l	#$1fff,d7
.loop
	move.l	(a0),d0
	addi.l	#2,d0
	move.l	#18,d1
	sub.l	d0,d1
	asl.l	#6,d1
	move.w	d1,2(a0)
	subi.l	#1,d0
	asl.l	#7,d0				; (height * 2 planes) lines x 1 word
	addi.w	#1,d0
	move.w	d0,(a0)
	lea	4(a0),a0
	dbf	d7,.loop
	rts

*============================================================================
* ROTATE THE HALF CIRCLE / PUOLIYMPYRA
*
* 128 angles x 64 columns.  The y after the rotation says where the logo starts,
* and z how high it is.
*============================================================================
laske_pallo:
	move.w	#-128,kulma_x
	andi.w	#$3fe,kulma_x
	move.l	#sarake_alut,a0
	move.l	#sarake_koot,a3
.kulma
	bsr.w	kierra_kaari
	move.l	#kaari_2d,a4
	move.l	#63,d7
.sarake
	move.w	(a4)+,d0
	move.w	(a4)+,d1
	asr.w	#3,d1				; height = z / 8
	ext.l	d1
	move.l	d1,(a3)+
	asr.w	#2,d0
	asr.w	#1,d1				; start = y / 4 - height / 2, in the middle
	sub.w	d1,d0
	addi.w	#32,d0
	muls.w	#16,d0
	cmpi.l	#64,d0				; (sic) one place that did not look good was corrected by hand
	bne.s	.talleta
	move.l	#80,d0
.talleta
	move.l	d0,(a0)+
	dbf	d7,.sarake
	addi.w	#2,kulma_x
	andi.w	#$3fe,kulma_x
	cmp.l	#sarake_koot,a0
	bne.w	.kulma
	rts

tee_kaari:
	move.l	#kaari,a0			; x, 0, circle(x) for 64 points
	move.l	#kaari_3d,a1
	move.l	#-127,d0
	move.l	#0,d1
	move.l	#63,d7
.loop
	move.w	d0,(a1)+
	move.w	d1,(a1)+
	move.w	(a0)+,(a1)+
	dbf	d7,.loop
	rts

kierra_kaari:
	move.l	#kaari_3d,a4			; rotate 64 points
	move.l	#63,d7
	lea	sini,a1
	lea	sini+256,a6
	lea	kaari_2d,a2
.piste
	move.w	(a4)+,d0
	move.w	d0,d2
	move.w	(a4)+,d1
	move.w	d1,d3
	move.w	kulma_z(pc),d6			; around z
	move.w	0(a6,d6.w),d4
	move.w	0(a1,d6.w),d5
	muls.w	d4,d0
	muls.w	d5,d1
	sub.l	d1,d0
	add.l	d0,d0
	swap	d0
	muls.w	d5,d2
	muls.w	d4,d3
	add.l	d3,d2
	add.l	d2,d2
	swap	d2
	move.w	d2,d4
	move.w	(a4)+,d1
	move.w	d1,d3
	move.w	kulma_x(pc),d6			; around x
	move.w	0(a6,d6.w),d5
	move.w	0(a1,d6.w),d6
	muls.w	d5,d2
	muls.w	d6,d1
	sub.l	d1,d2
	add.l	d2,d2
	swap	d2
	muls.w	d5,d3
	muls.w	d6,d4
	add.l	d4,d3
	add.l	d3,d3
	swap	d3
	move.w	d0,d1
	move.w	d3,d4
	move.w	kulma_y(pc),d6			; around y
	move.w	0(a6,d6.w),d5
	move.w	0(a1,d6.w),d6
	muls.w	d5,d3
	muls.w	d6,d0
	sub.l	d0,d3
	add.l	d3,d3
	swap	d3
	muls.w	d6,d4
	muls.w	d5,d1
	add.l	d4,d1
	add.l	d1,d1
	swap	d1
	move.w	d2,(a2)+
	move.w	d3,(a2)+
	dbf	d7,.piste
	rts

kaanna_taulu:
	move.l	#logo_ptrt,a0			; shifts 0-15 -> 15-0
	move.l	#17,d7
.koko
	move.l	a0,a1
	move.l	#vihreat_varit,a2
	move.l	#15,d6
.loop1
	move.l	(a0)+,-(a2)
	dbf	d6,.loop1
	move.l	a1,a0
	move.l	#valiaika,a2
	move.l	#15,d6
.loop2
	move.l	(a2)+,(a0)+
	dbf	d6,.loop2
	dbf	d7,.koko
	rts

*============================================================================
* CLEAR / TYHJENNYS
*
* The places from two frames ago are in a list.  Ball: 128 lines x 5 words, reflection:
* 52 lines.
*============================================================================
tyhjenna_pallot:
	move.w	#$8400,CUSTOM+DMACON		; enable BLITHOG
	move.l	lista_ptr2,a0			; (the first ball is never drawn, look at piirra_pallot)
	lea	$18(a0),a1
	move.l	(a1)+,d1
	move.l	(a0)+,d0
	move.w	#$1a,BLTCMOD(a5)
	move.w	#$1a,BLTBMOD(a5)
	move.w	#$1a,BLTAMOD(a5)
	move.w	#$1a,BLTDMOD(a5)
	move.l	#$1000000,BLTCON0(a5)		; channels D, D=0 (clear)
	move.l	(a1)+,d1
	move.l	(a0)+,d0
	move.l	d0,BLTDPT(a5)
	move.w	#$2005,BLTSIZE(a5)		; 128 lines x 5 words
	addi.l	#KENTTA2,d0
	add.l	d1,d0
	btst.b	#14,CUSTOM+DMACONR
.loop
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop
	move.l	d0,BLTDPT(a5)
	move.w	#$d05,BLTSIZE(a5)		; 52 lines x 5 words
	move.l	(a1)+,d1
	move.l	(a0)+,d0
	btst.b	#14,CUSTOM+DMACONR
.loop2
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop2
	move.l	d0,BLTDPT(a5)
	move.w	#$2005,BLTSIZE(a5)		; 128 lines x 5 words
	addi.l	#KENTTA2,d0
	add.l	d1,d0
	btst.b	#14,CUSTOM+DMACONR
.loop3
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop3
	move.l	d0,BLTDPT(a5)
	move.w	#$d05,BLTSIZE(a5)		; 52 lines x 5 words
	move.l	(a1)+,d1
	move.l	(a0)+,d0
	btst.b	#14,CUSTOM+DMACONR
.loop4
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop4
	move.l	d0,BLTDPT(a5)
	move.w	#$2005,BLTSIZE(a5)		; 128 lines x 5 words
	addi.l	#KENTTA2,d0
	add.l	d1,d0
	btst.b	#14,CUSTOM+DMACONR
.loop5
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop5
	move.l	d0,BLTDPT(a5)
	move.w	#$d05,BLTSIZE(a5)		; 52 lines x 5 words
	move.l	(a1)+,d1
	move.l	(a0)+,d0
	addi.l	#KENTTA2,d0
	add.l	d1,d0
	btst.b	#14,CUSTOM+DMACONR
.loop6
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop6
	move.l	d0,BLTDPT(a5)
	move.w	#$d05,BLTSIZE(a5)		; 52 lines x 5 words
	move.l	(a1)+,d1
	move.l	(a0)+,d0
	addi.l	#KENTTA2,d0
	add.l	d1,d0
	btst.b	#14,CUSTOM+DMACONR
.loop7
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop7
	move.l	d0,BLTDPT(a5)
	move.w	#$d85,BLTSIZE(a5)		; 54 lines x 5 words
	rts

*============================================================================
* SCALE THE LOGO / LOGON SKAALAUS
*
* The lines are copied one by one with the blitter: a list tells which ones.
* Then the ready picture is copied 15 times, everyone 1 pixel more to the right.
*============================================================================
skaalaa_logo:
	move.l	#skaalatut,a0
	move.l	#logo_ptrt,a1
	move.l	#rivilistat,a2
.koko
	move.l	#0,d0
	move.l	a0,(a1)+			; pointer for shift 0
.rivi
	cmpi.w	#-1,(a2)
	beq.s	.siirrot
	move.w	(a2)+,d1
	muls.w	#40,d1				; 40 bytes: 160 pixels and 2 planes
	addi.l	#logo_pieni,d1
	bsr.w	kopioi_rivi
	add.l	#40,a0
	addi.l	#1,d0
	bra.s	.rivi
.siirrot
	move.l	d0,d2
	asl.w	#1,d2
	asl.w	#6,d2
	addi.w	#11,d2
	muls.w	#40,d0
	move.l	-4(a1),d1
	move.l	#$19f00000,d3			; BLTCON0: shift 1
	move.l	#14,d7
.siirto
	move.l	a0,(a1)+
	bsr.w	siirra_kuva
	addi.l	#$10000000,d3
	add.l	d0,a0
	dbf	d7,.siirto
	lea	2(a2),a2
	cmpi.w	#-1,(a2)+
	bne.w	.koko
	rts

kopioi_rivi:
	btst.b	#14,CUSTOM+DMACONR
.wblit
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.wblit
	move.w	#0,BLTAMOD(a5)
	move.w	#0,BLTBMOD(a5)
	move.w	#0,BLTCMOD(a5)
	move.w	#0,BLTDMOD(a5)
	move.l	#$ffffffff,BLTAFWM(a5)
	move.l	#$9f00000,BLTCON0(a5)		; channels AD, D=A
	move.l	d1,BLTAPT(a5)
	move.l	a0,BLTDPT(a5)
	move.w	#$8a,BLTSIZE(a5)		; 2 lines x 10 words
	rts

siirra_kuva:
	btst.b	#14,CUSTOM+DMACONR
.wblit
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.wblit
	move.w	#$fffe,BLTAMOD(a5)
	move.w	#0,BLTBMOD(a5)
	move.w	#0,BLTCMOD(a5)
	move.w	#$fffe,BLTDMOD(a5)
	move.l	#$ffff0000,BLTAFWM(a5)
	move.l	d3,BLTCON0(a5)
	move.l	d1,BLTAPT(a5)
	move.l	a0,BLTDPT(a5)
	move.w	d2,BLTSIZE(a5)
	rts

*============================================================================
* DRAW THE BALLS / PIIRRA PALLOT
*
* Place = sum of two sines, separately for x and y: 24 angles for 6 balls.
*============================================================================
piirra_pallot:
	lea	nopeudet,a0
	lea	kulmat,a1
	lea	pallot,a2
	lea	sini_x,a3
	lea	sini_y,a4
	move.l	#5,d7
.liike
	move.w	(a1),d0
	add.w	(a0)+,d0
	andi.w	#$7fe,d0
	move.w	d0,(a1)+
	move.w	(a1),d1
	add.w	(a0)+,d1
	andi.w	#$7fe,d1
	move.w	d1,(a1)+
	move.w	0(a3,d0.w),d0
	add.w	0(a3,d1.w),d0
	asr.w	#4,d0				; 0 - 232
	addi.w	#8,d0
	move.w	d0,(a2)+
	move.w	(a1),d0
	add.w	(a0)+,d0
	andi.w	#$7fe,d0
	move.w	d0,(a1)+
	move.w	(a1),d1
	add.w	(a0)+,d1
	andi.w	#$7fe,d1
	move.w	d1,(a1)+
	move.w	0(a4,d0.w),d0
	add.w	0(a4,d1.w),d0
	asr.w	#4,d0
	move.w	d0,(a2)+
	dbf	d7,.liike
; Ball 1: all is calculated, but it is not drawn!  So there are only 5
; balls on the screen.  I suppose it was too slow with 6.
	lea	alut,a1
	move.l	#pallot,a2
	move.l	#rivi_taulu,a3
	move.l	lista_ptr2,a6
	move.l	#kopiointi,a4
	move.l	#peilit1,a0
	btst.b	#14,CUSTOM+DMACONR
.w1
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.w1
	move.w	#$fffe,BLTAMOD(a5)
	move.w	#$fffe,BLTBMOD(a5)
	move.w	#$1a,BLTCMOD(a5)
	move.w	#$1a,BLTDMOD(a5)
	move.l	#$ffff0000,BLTAFWM(a5)
	move.l	#kopiointi,a4
	move.w	(a2)+,d0
	move.w	(a2)+,d1
	lsl.w	#3,d1
	move.l	0(a1,d1.w),d4			; first line of the reflection
	move.l	4(a1,d1.w),d5
	move.l	d5,$18(a6)
	lsr.w	#1,d1
	move.l	0(a3,d1.w),d1
	move.w	d0,d2				; x: words and pixels
	andi.w	#$fff0,d0
	andi.w	#$f,d2
	lsr.w	#3,d0
	lsl.w	#2,d2
	ext.l	d0
	add.l	d0,d1
	add.l	naytto_piilo,d1
	move.l	d1,(a6)+			; remember for clearing
	add.l	#$400,a0
; Ball 2: cookie cut for the ball, and a copy for the reflection
	move.l	#kuorinta,a4
	move.w	(a2)+,d0
	move.w	(a2)+,d1
	lsl.w	#3,d1
	move.l	0(a1,d1.w),d4
	move.l	4(a1,d1.w),d5
	move.l	d5,$18(a6)
	lsr.w	#1,d1
	move.l	0(a3,d1.w),d1
	move.w	d0,d2
	andi.w	#$fff0,d0
	andi.w	#$f,d2
	lsr.w	#3,d0
	lsl.w	#2,d2
	ext.l	d0
	add.l	d0,d1
	add.l	naytto_piilo,d1
	move.l	d1,(a6)+
	btst.b	#14,CUSTOM+DMACONR
.w2
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.w2
	move.l	0(a4,d2.w),BLTCON0(a5)
	move.l	d1,BLTCPT(a5)
	move.l	d1,BLTDPT(a5)
	move.l	#pallo_kuva,BLTBPT(a5)
	move.l	#pallo_maski,BLTAPT(a5)
	move.w	#$2005,BLTSIZE(a5)		; 64 lines * 2 planes x 5 words
	move.l	#kopiointi,a4
	addi.l	#KENTTA2,d1
	add.l	d5,d1
	add.l	a0,d4
	btst.b	#14,CUSTOM+DMACONR
.w2b
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.w2b
	move.l	0(a4,d2.w),BLTCON0(a5)
	move.l	d4,BLTAPT(a5)
	move.l	d1,BLTDPT(a5)
	move.w	#$d05,BLTSIZE(a5)		; 26 lines * 2 planes x 5 words
; Ball 3
	add.l	#$400,a0
	move.l	#kuorinta,a4
	move.w	(a2)+,d0
	move.w	(a2)+,d1
	lsl.w	#3,d1
	move.l	0(a1,d1.w),d4
	move.l	4(a1,d1.w),d5
	move.l	d5,$18(a6)
	lsr.w	#1,d1
	move.l	0(a3,d1.w),d1
	move.w	d0,d2
	andi.w	#$fff0,d0
	andi.w	#$f,d2
	lsr.w	#3,d0
	lsl.w	#2,d2
	ext.l	d0
	add.l	d0,d1
	add.l	naytto_piilo,d1
	move.l	d1,(a6)+
	btst.b	#14,CUSTOM+DMACONR
.w3
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.w3
	move.l	0(a4,d2.w),BLTCON0(a5)
	move.l	d1,BLTCPT(a5)
	move.l	d1,BLTDPT(a5)
	move.l	#pallo_kuva,BLTBPT(a5)
	move.l	#pallo_maski,BLTAPT(a5)
	move.w	#$2005,BLTSIZE(a5)		; 128 lines x 5 words
	move.l	#kopiointi,a4
	addi.l	#KENTTA2,d1
	add.l	d5,d1
	add.l	a0,d4
	btst.b	#14,CUSTOM+DMACONR
.w3b
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.w3b
	move.l	0(a4,d2.w),BLTCON0(a5)
	move.l	d4,BLTAPT(a5)
	move.l	d1,BLTDPT(a5)
	move.w	#$d05,BLTSIZE(a5)		; 52 lines x 5 words
; Ball 4
	add.l	#$400,a0
	move.l	#kuorinta,a4
	move.w	(a2)+,d0
	move.w	(a2)+,d1
	lsl.w	#3,d1
	move.l	0(a1,d1.w),d4
	move.l	4(a1,d1.w),d5
	move.l	d5,$18(a6)
	lsr.w	#1,d1
	move.l	0(a3,d1.w),d1
	move.w	d0,d2
	andi.w	#$fff0,d0
	andi.w	#$f,d2
	lsr.w	#3,d0
	lsl.w	#2,d2
	ext.l	d0
	add.l	d0,d1
	add.l	naytto_piilo,d1
	move.l	d1,(a6)+
	btst.b	#14,CUSTOM+DMACONR
.w4
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.w4
	move.l	0(a4,d2.w),BLTCON0(a5)
	move.l	d1,BLTCPT(a5)
	move.l	d1,BLTDPT(a5)
	move.l	#pallo_kuva,BLTBPT(a5)
	move.l	#pallo_maski,BLTAPT(a5)
	move.w	#$2005,BLTSIZE(a5)		; 128 lines x 5 words
	move.l	#kopiointi,a4
	addi.l	#KENTTA2,d1
	add.l	d5,d1
	add.l	a0,d4
	btst.b	#14,CUSTOM+DMACONR
.w4b
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.w4b
	move.l	0(a4,d2.w),BLTCON0(a5)
	move.l	d4,BLTAPT(a5)
	move.l	d1,BLTDPT(a5)
	move.w	#$d05,BLTSIZE(a5)		; 52 lines x 5 words
; Ball 5 is a sprite: only the reflection.  (Sprites are free!)
	add.l	#$400,a0
	move.l	#kuorinta,a4
	move.w	(a2)+,d0
	move.w	(a2)+,d1
	lsl.w	#3,d1
	move.l	0(a1,d1.w),d4
	move.l	4(a1,d1.w),d5
	move.l	d5,$18(a6)
	lsr.w	#1,d1
	move.l	0(a3,d1.w),d1
	move.w	d0,d2
	andi.w	#$fff0,d0
	andi.w	#$f,d2
	lsr.w	#3,d0
	lsl.w	#2,d2
	ext.l	d0
	add.l	d0,d1
	add.l	naytto_piilo,d1
	move.l	d1,(a6)+
	btst.b	#14,CUSTOM+DMACONR
.w5
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.w5
	move.l	0(a4,d2.w),BLTCON0(a5)
	move.l	#kopiointi,a4
	addi.l	#KENTTA2,d1
	add.l	d5,d1
	add.l	a0,d4
	btst.b	#14,CUSTOM+DMACONR
.w5b
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.w5b
	move.l	0(a4,d2.w),BLTCON0(a5)
	move.l	d4,BLTAPT(a5)
	move.l	d1,BLTDPT(a5)
	move.w	#$d05,BLTSIZE(a5)		; 52 lines x 5 words
; Ball 6 is a sprite, too.  It can fly over the others, so its reflection is cut
; out with the mask of the ball.
	add.l	#$400,a0
	move.l	#kuorinta,a4
	move.w	(a2)+,d0
	move.w	(a2)+,d1
	lsl.w	#3,d1
	move.l	0(a1,d1.w),d4
	move.l	4(a1,d1.w),d5
	move.l	d5,$18(a6)
	lsr.w	#1,d1
	move.l	0(a3,d1.w),d1
	move.w	d0,d2
	andi.w	#$fff0,d0
	andi.w	#$f,d2
	lsr.w	#3,d0
	lsl.w	#2,d2
	ext.l	d0
	add.l	d0,d1
	add.l	naytto_piilo,d1
	move.l	d1,(a6)+
	btst.b	#14,CUSTOM+DMACONR
.w6
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.w6
	move.l	0(a4,d2.w),BLTCON0(a5)
	addi.l	#KENTTA2,d1
	move.l	#pallo_maski,d6
	move.l	a0,d4
	move.l	d4,BLTBPT(a5)
	move.l	d6,BLTAPT(a5)
	move.l	d1,BLTCPT(a5)
	move.l	d1,BLTDPT(a5)
	move.w	#$2005,BLTSIZE(a5)		; 128 lines x 5 words
	add.l	#$400,a0
	rts

*============================================================================
* THE REFLECTIONS / PEILIKUVAT
*
* First clear the old ones: the blitter takes the start and the CPU the end, at
* the same time (movem with 13 registers).
*
* Then 3 balls * 64 columns, all unrolled: 9 KB of code.  One column:
*
*   d0 = address in the reflection      d5 = mask: one pixel, turns to the right
*   d1 = BLTSIZE and height             d6 = column of the scaled logo
*============================================================================
piirra_peilit:
	move.w	#$400,CUSTOM+DMACON		; disable BLITHOG
	movem.l	nollat,d0-d7/a0-a4
	move.l	peilit_ptr2,a6
	lea	$bd0(a6),a6
	btst.b	#14,CUSTOM+DMACONR
.wblit
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.wblit
	move.w	#0,BLTCMOD(a5)
	move.w	#0,BLTBMOD(a5)
	move.w	#0,BLTAMOD(a5)
	move.w	#0,BLTDMOD(a5)
	move.l	#$1000000,BLTCON0(a5)		; channels D, D=0 (clear)
	move.l	peilit_ptr2,d0
	addi.l	#80,d0
	move.l	d0,BLTDPT(a5)
	move.w	#$3584,BLTSIZE(a5)		; 214 lines x 4 words
	moveq	#0,d0
	movem.l	d0-d7/a0-a4,-(a6)
	movem.l	d0-d7/a0-a4,-(a6)
	movem.l	d0-d7/a0-a4,-(a6)
	movem.l	d0-d7/a0-a4,-(a6)
	movem.l	d0-d7/a0-a4,-(a6)
	movem.l	d0-d7/a0-a4,-(a6)
	movem.l	d0-d7/a0-a4,-(a6)
	movem.l	d0-d7/a0-a4,-(a6)
	movem.l	d0-d7/a0-a4,-(a6)
	movem.l	d0-d7/a0-a4,-(a6)
	movem.l	d0-d7/a0-a4,-(a6)
	movem.l	d0-d7/a0-a4,-(a6)
	movem.l	d0-d7/a0-a4,-(a6)
	movem.l	d0-d7/a0-a4,-(a6)
	movem.l	d0-d7/a0-a4,-(a6)
	movem.l	d0-d7/a0-a4,-(a6)
	movem.l	d0-d7/a0-a4,-(a6)
	movem.l	d0-d7/a0-a4,-(a6)
	movem.l	d0-d7/a0-a4,-(a6)
	movem.l	d0-d7/a0-a4,-(a6)
	movem.l	d0-d7/a0-a4,-(a6)
	movem.l	d0-d7/a0-a4,-(a6)
	movem.l	d0-d7/a0-a4,-(a6)
	movem.l	d0-d7/a0-a4,-(a6)
	move.l	#logo_ptrt,a0
	move.l	pallot_ptr2,a1			; the 3 balls of this frame
	move.l	#sarake_alut,a2
	move.l	#sarake_koot,a3
	move.l	peilit_ptr2,d2
	move.w	#$8400,CUSTOM+DMACON		; now the blitter may take everything
	btst.b	#14,CUSTOM+DMACONR
.wblit2
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.wblit2
	move.w	#$12,BLTAMOD(a5)
	move.w	#6,BLTBMOD(a5)
	move.w	#6,BLTDMOD(a5)
	move.l	#$dfc0000,BLTCON0(a5)		; D = (A with mask) or B
	move.w	#$ffff,BLTALWM(a5)
; ball 1: y -> which list
	moveq	#0,d3
	moveq	#0,d4
	move.w	(a1)+,d3
	move.w	(a1)+,d1
	ext.l	d1
	lsl.w	#8,d1
	lea	0(a2,d1.w),a6			; where
	lea	0(a3,d1.w),a4			; how high
	lsr.w	#2,d3				; x / 4 + 33: x in the logo
	addi.w	#33,d3				; words and pixels
	move.w	d3,d4
	andi.w	#$fff0,d3
	andi.w	#$f,d4
	lsr.w	#3,d3
	lsl.w	#2,d4
	move.w	#$8000,d5			; first column: $8000
	move.l	(a6)+,d0			; column 0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1				; BLTSIZE
.loop
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0			; column 1
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop2
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop2
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0			; column 2
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop3
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop3
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0			; and so on... / ja niin edelleen
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop4
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop4
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop5
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop5
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop6
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop6
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop7
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop7
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop8
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop8
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop9
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop9
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop10
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop10
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop11
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop11
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop12
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop12
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop13
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop13
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop14
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop14
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop15
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop15
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop16
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop16
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	addq.l	#2,d2
	addq.w	#2,d3
	move.w	#$8000,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop17
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop17
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop18
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop18
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop19
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop19
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop20
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop20
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop21
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop21
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop22
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop22
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop23
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop23
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop24
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop24
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop25
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop25
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop26
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop26
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop27
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop27
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop28
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop28
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop29
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop29
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop30
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop30
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop31
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop31
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop32
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop32
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	addq.l	#2,d2
	addq.w	#2,d3
	move.w	#$8000,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop33
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop33
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop34
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop34
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop35
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop35
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop36
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop36
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop37
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop37
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop38
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop38
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop39
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop39
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop40
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop40
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop41
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop41
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop42
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop42
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop43
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop43
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop44
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop44
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop45
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop45
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop46
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop46
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop47
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop47
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop48
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop48
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	addq.l	#2,d2
	addq.w	#2,d3
	move.w	#$8000,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop49
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop49
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop50
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop50
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop51
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop51
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop52
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop52
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop53
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop53
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop54
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop54
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop55
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop55
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop56
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop56
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop57
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop57
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop58
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop58
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop59
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop59
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop60
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop60
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop61
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop61
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop62
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop62
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop63
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop63
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop64
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop64
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
; ball 2.  1 KB - 6 bytes, because (sic) d2 is not needed for something else
	addi.l	#$3fa,d2
	move.l	#logo_ptrt,a0
	move.l	#sarake_koot,a3
	moveq	#0,d3
	move.w	(a1)+,d3
	move.w	(a1)+,d1
	ext.l	d1
	lsl.w	#8,d1
	lea	0(a2,d1.w),a6
	lea	0(a3,d1.w),a4
	lsr.w	#2,d3
	addi.w	#33,d3
	move.w	d3,d4
	andi.w	#$fff0,d3
	andi.w	#$f,d4
	lsr.w	#3,d3
	lsl.w	#2,d4
	move.w	#$8000,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop65
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop65
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop66
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop66
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop67
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop67
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop68
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop68
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop69
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop69
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop70
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop70
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop71
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop71
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop72
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop72
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop73
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop73
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop74
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop74
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop75
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop75
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop76
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop76
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop77
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop77
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop78
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop78
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop79
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop79
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop80
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop80
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	addq.l	#2,d2
	addq.w	#2,d3
	move.w	#$8000,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop81
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop81
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop82
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop82
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop83
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop83
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop84
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop84
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop85
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop85
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop86
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop86
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop87
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop87
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop88
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop88
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop89
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop89
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop90
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop90
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop91
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop91
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop92
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop92
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop93
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop93
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop94
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop94
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop95
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop95
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop96
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop96
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	addq.l	#2,d2
	addq.w	#2,d3
	move.w	#$8000,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop97
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop97
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop98
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop98
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop99
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop99
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop100
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop100
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop101
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop101
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop102
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop102
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop103
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop103
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop104
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop104
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop105
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop105
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop106
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop106
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop107
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop107
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop108
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop108
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop109
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop109
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop110
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop110
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop111
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop111
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop112
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop112
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	addq.l	#2,d2
	addq.w	#2,d3
	move.w	#$8000,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop113
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop113
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop114
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop114
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop115
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop115
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop116
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop116
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop117
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop117
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop118
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop118
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop119
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop119
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop120
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop120
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop121
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop121
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop122
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop122
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop123
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop123
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop124
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop124
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop125
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop125
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop126
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop126
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop127
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop127
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop128
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop128
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
; ball 3
	addi.l	#$3fa,d2
	move.l	#logo_ptrt,a0
	move.l	#sarake_koot,a3
	moveq	#0,d3
	move.w	(a1)+,d3
	move.w	(a1)+,d1
	ext.l	d1
	lsl.w	#8,d1
	lea	0(a2,d1.w),a6
	lea	0(a3,d1.w),a4
	lsr.w	#2,d3
	addi.w	#33,d3
	move.w	d3,d4
	andi.w	#$fff0,d3
	andi.w	#$f,d4
	lsr.w	#3,d3
	lsl.w	#2,d4
	move.w	#$8000,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop129
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop129
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop130
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop130
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop131
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop131
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop132
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop132
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop133
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop133
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop134
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop134
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop135
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop135
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop136
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop136
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop137
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop137
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop138
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop138
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop139
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop139
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop140
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop140
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop141
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop141
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop142
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop142
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop143
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop143
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop144
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop144
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	addq.l	#2,d2
	addq.w	#2,d3
	move.w	#$8000,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop145
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop145
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop146
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop146
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop147
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop147
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop148
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop148
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop149
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop149
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop150
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop150
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop151
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop151
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop152
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop152
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop153
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop153
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop154
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop154
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop155
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop155
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop156
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop156
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop157
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop157
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop158
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop158
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop159
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop159
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop160
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop160
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	addq.l	#2,d2
	addq.w	#2,d3
	move.w	#$8000,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop161
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop161
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop162
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop162
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop163
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop163
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop164
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop164
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop165
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop165
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop166
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop166
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop167
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop167
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop168
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop168
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop169
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop169
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop170
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop170
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop171
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop171
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop172
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop172
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop173
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop173
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop174
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop174
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop175
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop175
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop176
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop176
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	addq.l	#2,d2
	addq.w	#2,d3
	move.w	#$8000,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop177
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop177
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop178
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop178
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop179
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop179
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop180
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop180
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop181
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop181
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop182
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop182
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop183
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop183
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop184
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop184
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop185
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop185
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop186
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop186
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop187
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop187
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop188
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop188
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop189
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop189
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop190
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop190
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop191
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop191
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	ror.w	#1,d5
	move.l	(a6)+,d0
	add.l	d2,d0
	move.l	(a4)+,d1
	add.w	d4,d1
	move.l	0(a0,d1.w),d6
	add.w	d3,d6
	swap	d1
.loop192
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop192
	move.w	d5,BLTAFWM(a5)
	move.l	d0,BLTBPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	d6,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	rts

vaihda_naytto:
	move.w	#36,cop_logo_bpl1mod		; double buffer: 2 x 2 planes
	move.w	#36,cop_logo_bpl2mod
	move.l	naytto_piilo,d0
	move.l	naytto_nakyva,naytto_piilo
	move.l	d0,naytto_nakyva
	addi.l	#2,d0
	move.w	d0,cop_logo_bpl1ptl
	swap	d0
	move.w	d0,cop_logo_bpl1pth
	swap	d0
	addi.l	#36,d0
	move.w	d0,cop_logo_bpl3ptl
	swap	d0
	move.w	d0,cop_logo_bpl3pth
	swap	d0
	subi.l	#36,d0
	addi.l	#KENTTA2,d0
	move.w	d0,cop_logo_bpl2ptl
	swap	d0
	move.w	d0,cop_logo_bpl2pth
	swap	d0
	addi.l	#$9d8,d0
	addi.l	#36,d0				; the logo needs the fourth plane only in the middle
	move.w	d0,cop_logo_bpl4ptl
	swap	d0
	move.w	d0,cop_logo_bpl4pth
	swap	d0
	move.w	#$3200,cop_logo_bplcon0
	move.w	#$4200,cop_logo_bplcon02
	move.w	#$3200,cop_logo_bplcon03
	addi.w	#$400,cop_logo_bplcon0		; + dual playfield
	addi.w	#$400,cop_logo_bplcon02
	addi.w	#$400,cop_logo_bplcon03
	rts

*----------------------------------------------------------------------------
* Which lines of the logo are needed for the heights 19 - 2: Bresenham again
*----------------------------------------------------------------------------
tee_rivilistat:
	move.l	#rivilistat,a0
	move.w	#19,d4
	move.w	#17,d6
.koko
	bsr.w	tee_lista
	subi.w	#1,d4
	move.w	#-1,(a0)+
	dbf	d6,.koko
	rts

tee_lista:
	move.w	d4,d1
	move.w	#19,d0
	move.w	#0,d2
	move.w	#-1,d3
	move.w	d1,d7
	subq.w	#1,d7
	bra.s	.rivi
.talleta
	move.w	d3,(a0)+
.rivi
	sub.w	d0,d2
	bpl.s	.seuraava
.lisaa
	addi.w	#1,d3
	add.w	d1,d2
	bmi.s	.lisaa
.seuraava
	dbf	d7,.talleta
	rts

odota_vbl:
	btst.b	#5,CUSTOM+INTREQR+1
	beq.w	odota_vbl
	move.w	#$20,CUSTOM+INTREQ		; and clear it
	rts
kohtaus:
	dc.w	$0000
	dc.w	$0000
ruutuja:
	dc.w	$0000
	dc.w	$0000
peilit_ptr:
	dc.l	peilit1
peilit_ptr2:
	dc.l	peilit2
kulma_x:
	dc.w	$0000
	dc.w	$0000
kulma_y:
	dc.w	$0000
	dc.w	$0000
kulma_z:
	dc.w	$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000
naytto_piilo:
	dc.l	$00000000
naytto_nakyva:
	dc.l	$00000000
nollat:						; zeros for the movem
	ds.w	40
kuorinta:					; BLTCON0 and 1 for 16 shifts: cookie cut
	dc.l	$0fca0000,$1fca1000,$2fca2000,$3fca3000
	dc.l	$4fca4000,$5fca5000,$6fca6000,$7fca7000
	dc.l	$8fca8000,$9fca9000,$afcaa000,$bfcab000
	dc.l	$cfcac000,$dfcad000,$efcae000,$ffcaf000
kopiointi:					; the same for a plain copy
	dc.l	$09f00000,$19f01000,$29f02000,$39f03000
	dc.l	$49f04000,$59f05000,$69f06000,$79f07000
	dc.l	$89f08000,$99f09000,$a9f0a000,$b9f0b000
	dc.l	$c9f0c000,$d9f0d000,$e9f0e000,$f9f0f000
lista_ptr:
	dc.l	lista1
lista_ptr2:
	dc.l	lista2

*----------------------------------------------------------------------------
* Two lists of places to clear: 6 screen addresses, 12 offsets
*----------------------------------------------------------------------------
lista1:
	dc.l	$00043ede,$00043ede,$00043ede,$00043ede
	dc.l	$00043ede,$00043ede,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050
lista2:
	dc.l	$0004abfe,$0004abfe,$0004abfe,$0004abfe
	dc.l	$0004abfe,$0004abfe,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050
alut:						; for 128 y: start in the reflection, start on the screen
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	dc.l	$00000050,$00000050,$00000050,$00000050
	ds.w	8
gfxname:					; DEAD: never used
	dc.b	"graphics.library",0
	dc.b	$00
logo_ptrt:					; 18 heights x 16 shifts -> picture
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
rivilistat:
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$ffff
pallot_ptr:
	dc.l	pallot
pallot_ptr2:
	dc.l	pallot2
pallot:						; x, y for 6 balls
	dc.w	$0000,$0000
	dc.w	$0000,$0000
	dc.w	$0000,$0000
pallot2:					; (the last 3)
	dc.w	$0000,$0000
	dc.w	$0000,$0000
	dc.w	$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
nopeudet:					; 4 speeds for every ball
	dc.w	$0006,$0006,$0006,$0006
	dc.w	$0006,$0006,$0006,$0006
	dc.w	$0006,$0006,$0006,$0006
	dc.w	$0006,$0006,$0006,$0006
	dc.w	$0006,$0006,$0006,$0006
nopeudet6:
	dc.w	$0006,$0006,$0006,$0006
kulmat:						; and 4 angles
	dc.w	$0202,$0202,$0000,$0000
	dc.w	$039a,$039a,$0198,$0198
	dc.w	$0532,$0532,$0330,$0330
	dc.w	$06ca,$06ca,$04c8,$04c8
	dc.w	$0862,$0862,$0660,$0660
	dc.w	$09fa,$09fa,$07f8,$07f8
sini_x:
	dc.w	$03c3,$03c8,$03ce,$03d3,$03d9,$03de,$03e4,$03e9,$03ef,$03f4,$03fa,$03ff,$0405,$040a,$0410,$0415
	dc.w	$041b,$0420,$0425,$042b,$0430,$0436,$043b,$0441,$0446,$044c,$0451,$0456,$045c,$0461,$0467,$046c
	dc.w	$0471,$0477,$047c,$0482,$0487,$048c,$0492,$0497,$049c,$04a2,$04a7,$04ac,$04b2,$04b7,$04bc,$04c1
	dc.w	$04c7,$04cc,$04d1,$04d6,$04dc,$04e1,$04e6,$04eb,$04f0,$04f6,$04fb,$0500,$0505,$050a,$050f,$0514
	dc.w	$0519,$051e,$0524,$0529,$052e,$0533,$0538,$053d,$0542,$0547,$054b,$0550,$0555,$055a,$055f,$0564
	dc.w	$0569,$056e,$0572,$0577,$057c,$0581,$0586,$058a,$058f,$0594,$0598,$059d,$05a2,$05a6,$05ab,$05b0
	dc.w	$05b4,$05b9,$05bd,$05c2,$05c6,$05cb,$05cf,$05d4,$05d8,$05dc,$05e1,$05e5,$05e9,$05ee,$05f2,$05f6
	dc.w	$05fb,$05ff,$0603,$0607,$060b,$060f,$0614,$0618,$061c,$0620,$0624,$0628,$062c,$0630,$0634,$0638
	dc.w	$063c,$063f,$0643,$0647,$064b,$064f,$0652,$0656,$065a,$065d,$0661,$0665,$0668,$066c,$066f,$0673
	dc.w	$0676,$067a,$067d,$0681,$0684,$0687,$068b,$068e,$0691,$0695,$0698,$069b,$069e,$06a1,$06a4,$06a7
	dc.w	$06ab,$06ae,$06b1,$06b4,$06b6,$06b9,$06bc,$06bf,$06c2,$06c5,$06c8,$06ca,$06cd,$06d0,$06d2,$06d5
	dc.w	$06d7,$06da,$06dd,$06df,$06e2,$06e4,$06e6,$06e9,$06eb,$06ed,$06f0,$06f2,$06f4,$06f6,$06f9,$06fb
	dc.w	$06fd,$06ff,$0701,$0703,$0705,$0707,$0709,$070b,$070d,$070e,$0710,$0712,$0714,$0715,$0717,$0719
	dc.w	$071a,$071c,$071d,$071f,$0720,$0722,$0723,$0724,$0726,$0727,$0728,$072a,$072b,$072c,$072d,$072e
	dc.w	$072f,$0730,$0731,$0732,$0733,$0734,$0735,$0736,$0737,$0737,$0738,$0739,$073a,$073a,$073b,$073b
	dc.w	$073c,$073c,$073d,$073d,$073e,$073e,$073e,$073f,$073f,$073f,$073f,$0740,$0740,$0740,$0740,$0740
	dc.w	$0740,$0740,$0740,$0740,$0740,$073f,$073f,$073f,$073f,$073e,$073e,$073e,$073d,$073d,$073c,$073c
	dc.w	$073b,$073b,$073a,$073a,$0739,$0738,$0737,$0737,$0736,$0735,$0734,$0733,$0732,$0731,$0730,$072f
	dc.w	$072e,$072d,$072c,$072b,$072a,$0728,$0727,$0726,$0724,$0723,$0722,$0720,$071f,$071d,$071c,$071a
	dc.w	$0719,$0717,$0715,$0714,$0712,$0710,$070e,$070d,$070b,$0709,$0707,$0705,$0703,$0701,$06ff,$06fd
	dc.w	$06fb,$06f9,$06f6,$06f4,$06f2,$06f0,$06ed,$06eb,$06e9,$06e6,$06e4,$06e2,$06df,$06dd,$06da,$06d7
	dc.w	$06d5,$06d2,$06d0,$06cd,$06ca,$06c7,$06c5,$06c2,$06bf,$06bc,$06b9,$06b6,$06b4,$06b1,$06ae,$06ab
	dc.w	$06a7,$06a4,$06a1,$069e,$069b,$0698,$0695,$0691,$068e,$068b,$0687,$0684,$0681,$067d,$067a,$0676
	dc.w	$0673,$066f,$066c,$0668,$0665,$0661,$065d,$065a,$0656,$0652,$064f,$064b,$0647,$0643,$063f,$063c
	dc.w	$0638,$0634,$0630,$062c,$0628,$0624,$0620,$061c,$0618,$0614,$060f,$060b,$0607,$0603,$05ff,$05fb
	dc.w	$05f6,$05f2,$05ee,$05e9,$05e5,$05e1,$05dc,$05d8,$05d4,$05cf,$05cb,$05c6,$05c2,$05bd,$05b9,$05b4
	dc.w	$05af,$05ab,$05a6,$05a2,$059d,$0598,$0594,$058f,$058a,$0586,$0581,$057c,$0577,$0572,$056e,$0569
	dc.w	$0564,$055f,$055a,$0555,$0550,$054b,$0547,$0542,$053d,$0538,$0533,$052e,$0529,$0524,$051e,$0519
	dc.w	$0514,$050f,$050a,$0505,$0500,$04fb,$04f6,$04f0,$04eb,$04e6,$04e1,$04dc,$04d6,$04d1,$04cc,$04c7
	dc.w	$04c1,$04bc,$04b7,$04b2,$04ac,$04a7,$04a2,$049c,$0497,$0492,$048c,$0487,$0482,$047c,$0477,$0471
	dc.w	$046c,$0467,$0461,$045c,$0456,$0451,$044c,$0446,$0441,$043b,$0436,$0430,$042b,$0425,$0420,$041b
	dc.w	$0415,$0410,$040a,$0405,$03ff,$03fa,$03f4,$03ef,$03e9,$03e4,$03de,$03d9,$03d3,$03ce,$03c8,$03c3
	dc.w	$03bd,$03b8,$03b2,$03ad,$03a7,$03a2,$039c,$0397,$0391,$038c,$0386,$0381,$037b,$0376,$0370,$036b
	dc.w	$0365,$0360,$035b,$0355,$0350,$034a,$0345,$033f,$033a,$0334,$032f,$032a,$0324,$031f,$0319,$0314
	dc.w	$030e,$0309,$0304,$02fe,$02f9,$02f4,$02ee,$02e9,$02e4,$02de,$02d9,$02d4,$02ce,$02c9,$02c4,$02bf
	dc.w	$02b9,$02b4,$02af,$02aa,$02a4,$029f,$029a,$0295,$0290,$028a,$0285,$0280,$027b,$0276,$0271,$026c
	dc.w	$0267,$0262,$025c,$0257,$0252,$024d,$0248,$0243,$023e,$0239,$0235,$0230,$022b,$0226,$0221,$021c
	dc.w	$0217,$0212,$020e,$0209,$0204,$01ff,$01fa,$01f6,$01f1,$01ec,$01e8,$01e3,$01de,$01da,$01d5,$01d0
	dc.w	$01cc,$01c7,$01c3,$01be,$01ba,$01b5,$01b1,$01ac,$01a8,$01a4,$019f,$019b,$0197,$0192,$018e,$018a
	dc.w	$0185,$0181,$017d,$0179,$0175,$0171,$016c,$0168,$0164,$0160,$015c,$0158,$0154,$0150,$014c,$0148
	dc.w	$0144,$0141,$013d,$0139,$0135,$0131,$012e,$012a,$0126,$0123,$011f,$011b,$0118,$0114,$0111,$010d
	dc.w	$010a,$0106,$0103,$00ff,$00fc,$00f9,$00f5,$00f2,$00ef,$00eb,$00e8,$00e5,$00e2,$00df,$00dc,$00d9
	dc.w	$00d5,$00d2,$00cf,$00cc,$00ca,$00c7,$00c4,$00c1,$00be,$00bb,$00b8,$00b6,$00b3,$00b0,$00ae,$00ab
	dc.w	$00a9,$00a6,$00a3,$00a1,$009e,$009c,$009a,$0097,$0095,$0093,$0090,$008e,$008c,$008a,$0087,$0085
	dc.w	$0083,$0081,$007f,$007d,$007b,$0079,$0077,$0075,$0073,$0072,$0070,$006e,$006c,$006b,$0069,$0067
	dc.w	$0066,$0064,$0063,$0061,$0060,$005e,$005d,$005c,$005a,$0059,$0058,$0056,$0055,$0054,$0053,$0052
	dc.w	$0051,$0050,$004f,$004e,$004d,$004c,$004b,$004a,$0049,$0049,$0048,$0047,$0046,$0046,$0045,$0045
	dc.w	$0044,$0044,$0043,$0043,$0042,$0042,$0042,$0041,$0041,$0041,$0041,$0040,$0040,$0040,$0040,$0040
	dc.w	$0040,$0040,$0040,$0040,$0040,$0041,$0041,$0041,$0041,$0042,$0042,$0042,$0043,$0043,$0044,$0044
	dc.w	$0045,$0045,$0046,$0046,$0047,$0048,$0049,$0049,$004a,$004b,$004c,$004d,$004e,$004f,$0050,$0051
	dc.w	$0052,$0053,$0054,$0055,$0056,$0058,$0059,$005a,$005c,$005d,$005e,$0060,$0061,$0063,$0064,$0066
	dc.w	$0067,$0069,$006b,$006c,$006e,$0070,$0072,$0073,$0075,$0077,$0079,$007b,$007d,$007f,$0081,$0083
	dc.w	$0085,$0087,$008a,$008c,$008e,$0090,$0093,$0095,$0097,$009a,$009c,$009e,$00a1,$00a3,$00a6,$00a9
	dc.w	$00ab,$00ae,$00b0,$00b3,$00b6,$00b9,$00bb,$00be,$00c1,$00c4,$00c7,$00ca,$00cc,$00cf,$00d2,$00d5
	dc.w	$00d9,$00dc,$00df,$00e2,$00e5,$00e8,$00eb,$00ef,$00f2,$00f5,$00f9,$00fc,$00ff,$0103,$0106,$010a
	dc.w	$010d,$0111,$0114,$0118,$011b,$011f,$0123,$0126,$012a,$012e,$0131,$0135,$0139,$013d,$0141,$0145
	dc.w	$0148,$014c,$0150,$0154,$0158,$015c,$0160,$0164,$0168,$016c,$0171,$0175,$0179,$017d,$0181,$0185
	dc.w	$018a,$018e,$0192,$0197,$019b,$019f,$01a4,$01a8,$01ac,$01b1,$01b5,$01ba,$01be,$01c3,$01c7,$01cc
	dc.w	$01d1,$01d5,$01da,$01de,$01e3,$01e8,$01ec,$01f1,$01f6,$01fa,$01ff,$0204,$0209,$020e,$0212,$0217
	dc.w	$021c,$0221,$0226,$022b,$0230,$0235,$0239,$023e,$0243,$0248,$024d,$0252,$0257,$025c,$0262,$0267
	dc.w	$026c,$0271,$0276,$027b,$0280,$0285,$028a,$0290,$0295,$029a,$029f,$02a4,$02aa,$02af,$02b4,$02b9
	dc.w	$02bf,$02c4,$02c9,$02ce,$02d4,$02d9,$02de,$02e4,$02e9,$02ee,$02f4,$02f9,$02fe,$0304,$0309,$030f
	dc.w	$0314,$0319,$031f,$0324,$032a,$032f,$0334,$033a,$033f,$0345,$034a,$0350,$0355,$035b,$0360,$0365
	dc.w	$036b,$0370,$0376,$037b,$0381,$0386,$038c,$0391,$0397,$039c,$03a2,$03a7,$03ad,$03b2,$03b8,$03bd
sini_y:
	dc.w	$01fe,$0201,$0204,$0207,$020a,$020d,$0210,$0213,$0216,$021a,$021d,$0220,$0223,$0226,$0229,$022c
	dc.w	$022f,$0232,$0236,$0239,$023c,$023f,$0242,$0245,$0248,$024b,$024e,$0251,$0254,$0257,$025b,$025e
	dc.w	$0261,$0264,$0267,$026a,$026d,$0270,$0273,$0276,$0279,$027c,$027f,$0282,$0285,$0288,$028b,$028e
	dc.w	$0291,$0294,$0297,$029a,$029d,$02a0,$02a3,$02a6,$02a9,$02ac,$02ae,$02b1,$02b4,$02b7,$02ba,$02bd
	dc.w	$02c0,$02c3,$02c6,$02c8,$02cb,$02ce,$02d1,$02d4,$02d7,$02d9,$02dc,$02df,$02e2,$02e5,$02e7,$02ea
	dc.w	$02ed,$02f0,$02f2,$02f5,$02f8,$02fa,$02fd,$0300,$0302,$0305,$0308,$030a,$030d,$0310,$0312,$0315
	dc.w	$0318,$031a,$031d,$031f,$0322,$0324,$0327,$0329,$032c,$032e,$0331,$0333,$0336,$0338,$033b,$033d
	dc.w	$033f,$0342,$0344,$0347,$0349,$034b,$034e,$0350,$0352,$0355,$0357,$0359,$035b,$035e,$0360,$0362
	dc.w	$0364,$0367,$0369,$036b,$036d,$036f,$0371,$0373,$0375,$0378,$037a,$037c,$037e,$0380,$0382,$0384
	dc.w	$0386,$0388,$038a,$038c,$038d,$038f,$0391,$0393,$0395,$0397,$0399,$039a,$039c,$039e,$03a0,$03a2
	dc.w	$03a3,$03a5,$03a7,$03a8,$03aa,$03ac,$03ad,$03af,$03b1,$03b2,$03b4,$03b5,$03b7,$03b8,$03ba,$03bb
	dc.w	$03bd,$03be,$03c0,$03c1,$03c2,$03c4,$03c5,$03c7,$03c8,$03c9,$03cb,$03cc,$03cd,$03ce,$03d0,$03d1
	dc.w	$03d2,$03d3,$03d4,$03d5,$03d7,$03d8,$03d9,$03da,$03db,$03dc,$03dd,$03de,$03df,$03e0,$03e1,$03e2
	dc.w	$03e3,$03e3,$03e4,$03e5,$03e6,$03e7,$03e8,$03e8,$03e9,$03ea,$03eb,$03eb,$03ec,$03ed,$03ed,$03ee
	dc.w	$03ef,$03ef,$03f0,$03f0,$03f1,$03f1,$03f2,$03f2,$03f3,$03f3,$03f4,$03f4,$03f4,$03f5,$03f5,$03f5
	dc.w	$03f6,$03f6,$03f6,$03f7,$03f7,$03f7,$03f7,$03f7,$03f7,$03f8,$03f8,$03f8,$03f8,$03f8,$03f8,$03f8
	dc.w	$03f8,$03f8,$03f8,$03f8,$03f8,$03f8,$03f8,$03f7,$03f7,$03f7,$03f7,$03f7,$03f7,$03f6,$03f6,$03f6
	dc.w	$03f5,$03f5,$03f5,$03f4,$03f4,$03f4,$03f3,$03f3,$03f2,$03f2,$03f1,$03f1,$03f0,$03f0,$03ef,$03ef
	dc.w	$03ee,$03ed,$03ed,$03ec,$03eb,$03eb,$03ea,$03e9,$03e8,$03e8,$03e7,$03e6,$03e5,$03e4,$03e3,$03e3
	dc.w	$03e2,$03e1,$03e0,$03df,$03de,$03dd,$03dc,$03db,$03da,$03d9,$03d8,$03d7,$03d5,$03d4,$03d3,$03d2
	dc.w	$03d1,$03d0,$03ce,$03cd,$03cc,$03cb,$03c9,$03c8,$03c7,$03c5,$03c4,$03c2,$03c1,$03c0,$03be,$03bd
	dc.w	$03bb,$03ba,$03b8,$03b7,$03b5,$03b4,$03b2,$03b1,$03af,$03ad,$03ac,$03aa,$03a8,$03a7,$03a5,$03a3
	dc.w	$03a2,$03a0,$039e,$039c,$039a,$0399,$0397,$0395,$0393,$0391,$038f,$038d,$038c,$038a,$0388,$0386
	dc.w	$0384,$0382,$0380,$037e,$037c,$037a,$0378,$0375,$0373,$0371,$036f,$036d,$036b,$0369,$0366,$0364
	dc.w	$0362,$0360,$035e,$035b,$0359,$0357,$0355,$0352,$0350,$034e,$034b,$0349,$0347,$0344,$0342,$033f
	dc.w	$033d,$033b,$0338,$0336,$0333,$0331,$032e,$032c,$0329,$0327,$0324,$0322,$031f,$031d,$031a,$0318
	dc.w	$0315,$0312,$0310,$030d,$030a,$0308,$0305,$0302,$0300,$02fd,$02fa,$02f8,$02f5,$02f2,$02f0,$02ed
	dc.w	$02ea,$02e7,$02e5,$02e2,$02df,$02dc,$02d9,$02d7,$02d4,$02d1,$02ce,$02cb,$02c8,$02c6,$02c3,$02c0
	dc.w	$02bd,$02ba,$02b7,$02b4,$02b1,$02ae,$02ac,$02a9,$02a6,$02a3,$02a0,$029d,$029a,$0297,$0294,$0291
	dc.w	$028e,$028b,$0288,$0285,$0282,$027f,$027c,$0279,$0276,$0273,$0270,$026d,$026a,$0267,$0264,$0261
	dc.w	$025e,$025b,$0257,$0254,$0251,$024e,$024b,$0248,$0245,$0242,$023f,$023c,$0239,$0236,$0232,$022f
	dc.w	$022c,$0229,$0226,$0223,$0220,$021d,$021a,$0216,$0213,$0210,$020d,$020a,$0207,$0204,$0201,$01fe
	dc.w	$01fa,$01f7,$01f4,$01f1,$01ee,$01eb,$01e8,$01e5,$01e2,$01de,$01db,$01d8,$01d5,$01d2,$01cf,$01cc
	dc.w	$01c9,$01c6,$01c2,$01bf,$01bc,$01b9,$01b6,$01b3,$01b0,$01ad,$01aa,$01a7,$01a4,$01a1,$019d,$019a
	dc.w	$0197,$0194,$0191,$018e,$018b,$0188,$0185,$0182,$017f,$017c,$0179,$0176,$0173,$0170,$016d,$016a
	dc.w	$0167,$0164,$0161,$015e,$015b,$0158,$0155,$0152,$014f,$014c,$014a,$0147,$0144,$0141,$013e,$013b
	dc.w	$0138,$0135,$0132,$0130,$012d,$012a,$0127,$0124,$0121,$011f,$011c,$0119,$0116,$0113,$0111,$010e
	dc.w	$010b,$0108,$0106,$0103,$0100,$00fe,$00fb,$00f8,$00f5,$00f3,$00f0,$00ee,$00eb,$00e8,$00e6,$00e3
	dc.w	$00e0,$00de,$00db,$00d9,$00d6,$00d4,$00d1,$00cf,$00cc,$00ca,$00c7,$00c5,$00c2,$00c0,$00bd,$00bb
	dc.w	$00b9,$00b6,$00b4,$00b1,$00af,$00ad,$00aa,$00a8,$00a6,$00a3,$00a1,$009f,$009d,$009a,$0098,$0096
	dc.w	$0094,$0091,$008f,$008d,$008b,$0089,$0087,$0085,$0083,$0080,$007e,$007c,$007a,$0078,$0076,$0074
	dc.w	$0072,$0070,$006e,$006c,$006b,$0069,$0067,$0065,$0063,$0061,$005f,$005e,$005c,$005a,$0058,$0056
	dc.w	$0055,$0053,$0051,$0050,$004e,$004c,$004b,$0049,$0047,$0046,$0044,$0043,$0041,$0040,$003e,$003d
	dc.w	$003b,$003a,$0038,$0037,$0036,$0034,$0033,$0031,$0030,$002f,$002d,$002c,$002b,$002a,$0028,$0027
	dc.w	$0026,$0025,$0024,$0023,$0021,$0020,$001f,$001e,$001d,$001c,$001b,$001a,$0019,$0018,$0017,$0016
	dc.w	$0015,$0015,$0014,$0013,$0012,$0011,$0010,$0010,$000f,$000e,$000d,$000d,$000c,$000b,$000b,$000a
	dc.w	$0009,$0009,$0008,$0008,$0007,$0007,$0006,$0006,$0005,$0005,$0004,$0004,$0004,$0003,$0003,$0003
	dc.w	$0002,$0002,$0002,$0001,$0001,$0001,$0001,$0001,$0001,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0001,$0001,$0001,$0001,$0001,$0001,$0002,$0002,$0002
	dc.w	$0003,$0003,$0003,$0004,$0004,$0004,$0005,$0005,$0006,$0006,$0007,$0007,$0008,$0008,$0009,$0009
	dc.w	$000a,$000b,$000b,$000c,$000d,$000d,$000e,$000f,$0010,$0010,$0011,$0012,$0013,$0014,$0015,$0015
	dc.w	$0016,$0017,$0018,$0019,$001a,$001b,$001c,$001d,$001e,$001f,$0020,$0021,$0023,$0024,$0025,$0026
	dc.w	$0027,$0028,$002a,$002b,$002c,$002d,$002f,$0030,$0031,$0033,$0034,$0036,$0037,$0038,$003a,$003b
	dc.w	$003d,$003e,$0040,$0041,$0043,$0044,$0046,$0047,$0049,$004b,$004c,$004e,$0050,$0051,$0053,$0055
	dc.w	$0056,$0058,$005a,$005c,$005e,$005f,$0061,$0063,$0065,$0067,$0069,$006b,$006c,$006e,$0070,$0072
	dc.w	$0074,$0076,$0078,$007a,$007c,$007e,$0080,$0083,$0085,$0087,$0089,$008b,$008d,$008f,$0092,$0094
	dc.w	$0096,$0098,$009a,$009d,$009f,$00a1,$00a3,$00a6,$00a8,$00aa,$00ad,$00af,$00b1,$00b4,$00b6,$00b9
	dc.w	$00bb,$00bd,$00c0,$00c2,$00c5,$00c7,$00ca,$00cc,$00cf,$00d1,$00d4,$00d6,$00d9,$00db,$00de,$00e0
	dc.w	$00e3,$00e6,$00e8,$00eb,$00ee,$00f0,$00f3,$00f6,$00f8,$00fb,$00fe,$0100,$0103,$0106,$0108,$010b
	dc.w	$010e,$0111,$0113,$0116,$0119,$011c,$011f,$0121,$0124,$0127,$012a,$012d,$0130,$0132,$0135,$0138
	dc.w	$013b,$013e,$0141,$0144,$0147,$014a,$014c,$014f,$0152,$0155,$0158,$015b,$015e,$0161,$0164,$0167
	dc.w	$016a,$016d,$0170,$0173,$0176,$0179,$017c,$017f,$0182,$0185,$0188,$018b,$018e,$0191,$0194,$0197
	dc.w	$019a,$019d,$01a1,$01a4,$01a7,$01aa,$01ad,$01b0,$01b3,$01b6,$01b9,$01bc,$01bf,$01c2,$01c6,$01c9
	dc.w	$01cc,$01cf,$01d2,$01d5,$01d8,$01db,$01de,$01e2,$01e5,$01e8,$01eb,$01ee,$01f1,$01f4,$01f7,$01fa
kaari:						; half a circle, radius 128
	dc.w	$000d,$0023,$002f,$0038,$0040,$0046,$004c,$0051,$0056,$005a,$005e,$0062,$0065,$0068,$006b,$006d
	dc.w	$0070,$0072,$0074,$0076,$0077,$0079,$007a,$007b,$007c,$007d,$007e,$007f,$007f,$0080,$0080,$0080
	dc.w	$0080,$0080,$0080,$007f,$007f,$007e,$007d,$007c,$007b,$007a,$0079,$0077,$0076,$0074,$0072,$0070
	dc.w	$006d,$006b,$0068,$0065,$0062,$005e,$005a,$0056,$0051,$004c,$0046,$0040,$0038,$002f,$0023,$000d
kaari_3d:
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
kaari_2d:
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
sarake_alut:					; 128 lists x 64 columns: where
	ds.w	16384

*----------------------------------------------------------------------------
* (The filling is not zero: the source had a "dcb.l 8192,$c10000" or like that.
* $c1 would be a BLTSIZE of 3 lines, but it is always written over.)
*----------------------------------------------------------------------------
sarake_koot:					; 128 lists x 64 columns: how high
	dcb.l	8192,$c10000
valiaika:
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000000
vihreat_varit:
	dc.w	$0000,$0477,$0244,$0022,$0000,$0477,$0244,$0022
cop_teksti:
	dc.w	DIWSTRT,$2081
	dc.w	DIWSTOP,$20c1
	dc.w	DDFSTRT,$0038
	dc.w	DDFSTOP,$00d0
	dc.w	SPR7PTH,$0000
	dc.w	SPR7PTL,$0000
	dc.w	COLOR00,$0205
	dc.w	COLOR01
cop_teksti_color01:
	dc.w	$0205
	dc.w	COLOR02,$0337
	dc.w	COLOR03,$0013
	dc.w	SPR0PTH,$0000
	dc.w	SPR0PTL,$0000
	dc.w	SPR1PTH,$0000
	dc.w	SPR1PTL,$0000
	dc.w	SPR2PTH,$0000
	dc.w	SPR2PTL,$0000
	dc.w	SPR3PTH,$0000
	dc.w	SPR3PTL,$0000
	dc.w	SPR4PTH,$0000
	dc.w	SPR4PTL,$0000
	dc.w	SPR5PTH,$0000
	dc.w	SPR5PTL,$0000
	dc.w	SPR6PTH,$0000
	dc.w	SPR6PTL,$0000
	dc.w	SPR7PTH,$0000
	dc.w	SPR7PTL,$0000
	dc.w	BPL1MOD
cop_teksti_bpl1mod:
	dc.w	$0000
	dc.w	BPL2MOD
cop_teksti_bpl2mod:
	dc.w	$0000
	dc.w	$2001,$fffe			; wait line 32
	dc.w	BPL1PTH
cop_teksti_bpl1pth:
	dc.w	$0000
	dc.w	BPL1PTL
cop_teksti_bpl1ptl:
	dc.w	$0000
cop_teksti_bltddat:
	dc.w	$4101,$fffe			; wait line 65
	dc.w	BPLCON0
cop_teksti_bplcon0:
	dc.w	$0000
cop_teksti_bltddat2:
	dc.w	$4101,$fffe			; wait line 65
	dc.w	BPLCON0,$0000			; 0 bitplanes
	dc.w	$ffff
	dc.w	$fffe
cop_logo:
	dc.w	DIWSTRT,$2081
	dc.w	DIWSTOP,$20c1
	dc.w	DDFSTRT,$0040
	dc.w	DDFSTOP,$00c8
	dc.w	SPR7PTH,$0000
	dc.w	SPR7PTL,$0000
	dc.w	COLOR00
cop_logo_color00:
	dc.w	$0205
	dc.w	COLOR01,$056b
	dc.w	COLOR02,$0337
	dc.w	COLOR03,$0013
	dc.w	COLOR08,$0000
	dc.w	COLOR09,$0a15
	dc.w	COLOR10,$0803
	dc.w	COLOR11,$0502
	dc.w	COLOR16
cop_logo_color16:
	dc.w	$0000
	dc.w	COLOR17,$056b
	dc.w	COLOR18,$0337
	dc.w	COLOR19,$0013
	dc.w	COLOR20,$0000
	dc.w	COLOR21,$056b
	dc.w	COLOR22,$0337
	dc.w	COLOR23,$0013
	dc.w	COLOR24,$0000
	dc.w	COLOR25,$056b
	dc.w	COLOR26,$0337
	dc.w	COLOR27,$0013
	dc.w	COLOR28,$0000
	dc.w	COLOR29,$056b
	dc.w	COLOR30,$0337
	dc.w	COLOR31,$0013
	dc.w	SPR0PTH,$0000
	dc.w	SPR0PTL,$0000
cop_logo_bltddat:
	dc.w	SPR1PTH,$0000
	dc.w	SPR1PTL,$0000
cop_logo_bltddat2:
	dc.w	SPR2PTH,$0000
	dc.w	SPR2PTL,$0000
cop_logo_bltddat3:
	dc.w	SPR3PTH,$0000
	dc.w	SPR3PTL,$0000
cop_logo_bltddat4:
	dc.w	SPR4PTH,$0000
	dc.w	SPR4PTL,$0000
cop_logo_bltddat5:
	dc.w	SPR5PTH,$0000
	dc.w	SPR5PTL,$0000
cop_logo_bltddat6:
	dc.w	SPR6PTH,$0000
	dc.w	SPR6PTL,$0000
cop_logo_bltddat7:
	dc.w	SPR7PTH,$0000
	dc.w	SPR7PTL,$0000
	dc.w	BPL1MOD
cop_logo_bpl1mod:
	dc.w	$0000
	dc.w	BPL2MOD
cop_logo_bpl2mod:
	dc.w	$0000
	dc.w	$2001,$fffe			; wait line 32
	dc.w	BPL1PTH
cop_logo_bpl1pth:
	dc.w	$0000
	dc.w	BPL1PTL
cop_logo_bpl1ptl:
	dc.w	$0000
	dc.w	BPL2PTH
cop_logo_bpl2pth:
	dc.w	$0000
	dc.w	BPL2PTL
cop_logo_bpl2ptl:
	dc.w	$0000
	dc.w	BPL3PTH
cop_logo_bpl3pth:
	dc.w	$0000
	dc.w	BPL3PTL
cop_logo_bpl3ptl:
	dc.w	$0000
	dc.w	BPL4PTH
cop_logo_bpl4pth:
	dc.w	$0000
	dc.w	BPL4PTL
cop_logo_bpl4ptl:
	dc.w	$0000
	dc.w	$4101,$fffe			; wait line 65
	dc.w	BPLCON0
cop_logo_bplcon0:
	dc.w	$0000
	dc.w	$6401,$fffe			; wait line 100
	dc.w	BPLCON0
cop_logo_bplcon02:
	dc.w	$0000
	dc.w	$dc01,$fffe			; wait line 220
	dc.w	BPLCON0
cop_logo_bplcon03:
	dc.w	$0000
	dc.w	$ffe1,$fffe			; wait line 255
	dc.w	BPLCON0,$0000			; 0 bitplanes
	dc.w	$ffff,$fffe			; end of list
sprite1:					; 8 sprites, 64 lines
	incbin	"data/part3/ball_sprites.raw"	; 2112 bytes
logo_iso:					; 192 x 46, 2 planes
	incbin	"data/part3/logo.raw"		; 2208 bytes
logo_maski:
	incbin	"data/part3/logo_mask.raw"	; 2208 bytes

*----------------------------------------------------------------------------
* Sine: 512 steps and a quarter more, so that cosine is the same table
*----------------------------------------------------------------------------
sini:
	dc.w	0,402,804,1206,1608,2009,2410,2811,3212,3612,4011,4410,4808,5205,5602,5998
	dc.w	6393,6786,7179,7571,7962,8351,8739,9126,9512,9896,10278,10659,11039,11417,11793,12167
	dc.w	12539,12910,13279,13645,14010,14372,14732,15090,15446,15800,16151,16499,16846,17189,17530,17869
	dc.w	18204,18537,18868,19195,19519,19841,20159,20475,20787,21096,21403,21705,22005,22301,22594,22884
	dc.w	23170,23452,23731,24007,24279,24547,24811,25072,25329,25582,25832,26077,26319,26556,26790,27019
	dc.w	27245,27466,27683,27896,28105,28310,28510,28706,28898,29085,29268,29447,29621,29791,29956,30117
	dc.w	30273,30424,30571,30714,30852,30985,31113,31237,31356,31470,31580,31685,31785,31880,31971,32057
	dc.w	32137,32213,32285,32351,32412,32469,32521,32567,32609,32646,32678,32705,32728,32745,32757,32765
	dc.w	32767,32765,32757,32745,32728,32705,32678,32646,32609,32567,32521,32469,32412,32351,32285,32213
	dc.w	32137,32057,31971,31880,31785,31685,31580,31470,31356,31237,31113,30985,30852,30714,30571,30424
	dc.w	30273,30117,29956,29791,29621,29447,29268,29085,28898,28706,28510,28310,28105,27896,27683,27466
	dc.w	27245,27019,26790,26556,26319,26077,25832,25582,25329,25072,24811,24547,24279,24007,23731,23452
	dc.w	23170,22884,22594,22301,22005,21705,21402,21096,20787,20475,20159,19841,19519,19195,18867,18537
	dc.w	18204,17869,17530,17189,16846,16499,16151,15800,15446,15090,14732,14372,14010,13645,13278,12910
	dc.w	12539,12167,11793,11417,11039,10659,10278,9896,9512,9126,8739,8351,7962,7571,7179,6786
	dc.w	6392,5998,5602,5205,4808,4410,4011,3611,3212,2811,2410,2009,1608,1206,804,402
	dc.w	0,-402,-804,-1206,-1607,-2009,-2410,-2811,-3211,-3611,-4011,-4409,-4808,-5205,-5602,-5997
	dc.w	-6392,-6786,-7179,-7571,-7961,-8351,-8739,-9126,-9511,-9896,-10278,-10659,-11039,-11416,-11792,-12167
	dc.w	-12539,-12910,-13278,-13645,-14009,-14372,-14732,-15090,-15446,-15799,-16150,-16499,-16845,-17189,-17530,-17868
	dc.w	-18204,-18537,-18867,-19195,-19519,-19840,-20159,-20474,-20787,-21096,-21402,-21705,-22005,-22301,-22594,-22883
	dc.w	-23169,-23452,-23731,-24007,-24278,-24547,-24811,-25072,-25329,-25582,-25831,-26077,-26318,-26556,-26789,-27019
	dc.w	-27244,-27466,-27683,-27896,-28105,-28309,-28510,-28706,-28898,-29085,-29268,-29446,-29621,-29790,-29956,-30116
	dc.w	-30272,-30424,-30571,-30713,-30851,-30984,-31113,-31237,-31356,-31470,-31580,-31684,-31785,-31880,-31970,-32056
	dc.w	-32137,-32213,-32284,-32350,-32412,-32468,-32520,-32567,-32609,-32646,-32678,-32705,-32727,-32744,-32757,-32764
	dc.w	-32767,-32764,-32757,-32744,-32727,-32705,-32678,-32646,-32609,-32567,-32520,-32468,-32412,-32350,-32284,-32213
	dc.w	-32137,-32056,-31970,-31880,-31784,-31684,-31579,-31470,-31355,-31236,-31113,-30984,-30851,-30713,-30571,-30424
	dc.w	-30272,-30116,-29955,-29790,-29620,-29446,-29268,-29085,-28897,-28706,-28509,-28309,-28105,-27896,-27683,-27465
	dc.w	-27244,-27019,-26789,-26556,-26318,-26076,-25831,-25582,-25328,-25071,-24811,-24546,-24278,-24006,-23731,-23452
	dc.w	-23169,-22883,-22593,-22300,-22004,-21705,-21402,-21096,-20786,-20474,-20158,-19840,-19518,-19194,-18867,-18537
	dc.w	-18204,-17868,-17529,-17188,-16845,-16499,-16150,-15799,-15445,-15090,-14732,-14371,-14009,-13644,-13278,-12909
	dc.w	-12538,-12166,-11792,-11416,-11038,-10659,-10278,-9895,-9511,-9125,-8738,-8350,-7961,-7570,-7178,-6785
	dc.w	-6392,-5997,-5601,-5204,-4807,-4409,-4010,-3611,-3211,-2810,-2410,-2008,-1607,-1205,-803,-401
	dc.w	0,402,804,1206,1608,2009,2410,2811,3212,3612,4011,4410,4808,5205,5602,5998
	dc.w	6393,6786,7179,7571,7962,8351,8739,9126,9512,9896,10278,10659,11039,11417,11793,12167
	dc.w	12539,12910,13279,13645,14010,14372,14732,15090,15446,15800,16151,16499,16846,17189,17530,17869
	dc.w	18204,18537,18868,19195,19519,19841,20159,20475,20787,21096,21403,21705,22005,22301,22594,22884
	dc.w	23170,23452,23731,24007,24279,24547,24811,25072,25329,25582,25832,26077,26319,26556,26790,27019
	dc.w	27245,27466,27683,27896,28105,28310,28510,28706,28898,29085,29268,29447,29621,29791,29956,30117
	dc.w	30273,30424,30571,30714,30852,30985,31113,31237,31356,31470,31580,31685,31785,31880,31971,32057
	dc.w	32137,32213,32285,32351,32412,32469,32521,32567,32609,32646,32678,32705,32728,32745,32757,32765
	dc.w	32767,32765,32757,32745,32728,32705,32678,32646,32609,32567,32521,32469,32412,32351,32285,32213
	dc.w	32137,32057,31971,31880,31785,31685,31580,31470,31356,31237,31113,30985,30852,30714,30571,30424
	dc.w	30273,30117,29956,29791,29621,29447,29268,29085,28898,28706,28510,28310,28105,27896,27683,27466
	dc.w	27245,27019,26790,26556,26319,26077,25832,25582,25329,25072,24811,24547,24279,24007,23731,23452
	dc.w	23170,22884,22594,22301,22005,21705,21402,21096,20787,20475,20159,19841,19519,19195,18867,18537
	dc.w	18204,17869,17530,17189,16846,16499,16151,15800,15446,15090,14732,14372,14010,13645,13278,12910
	dc.w	12539,12167,11793,11417,11039,10659,10278,9896,9512,9126,8739,8351,7962,7571,7179,6786
	dc.w	6392,5998,5602,5205,4808,4410,4011,3611,3212,2811,2410,2009,1608,1206,804,402
	dc.w	0,-402,-804,-1206,-1607,-2009,-2410,-2811,-3211,-3611,-4011,-4409,-4808,-5205,-5602,-5997
	dc.w	-6392,-6786,-7179,-7571,-7961,-8351,-8739,-9126,-9511,-9896,-10278,-10659,-11039,-11416,-11792,-12167
	dc.w	-12539,-12910,-13278,-13645,-14009,-14372,-14732,-15090,-15446,-15799,-16150,-16499,-16845,-17189,-17530,-17868
	dc.w	-18204,-18537,-18867,-19195,-19519,-19840,-20159,-20474,-20787,-21096,-21402,-21705,-22005,-22301,-22594,-22883
	dc.w	-23169,-23452,-23731,-24007,-24278,-24547,-24811,-25072,-25329,-25582,-25831,-26077,-26318,-26556,-26789,-27019
	dc.w	-27244,-27466,-27683,-27896,-28105,-28309,-28510,-28706,-28898,-29085,-29268,-29446,-29621,-29790,-29956,-30116
	dc.w	-30272,-30424,-30571,-30713,-30851,-30984,-31113,-31237,-31356,-31470,-31580,-31684,-31785,-31880,-31970,-32056
	dc.w	-32137,-32213,-32284,-32350,-32412,-32468,-32520,-32567,-32609,-32646,-32678,-32705,-32727,-32744,-32757,-32764
	dc.w	-32767,-32764,-32757,-32744,-32727,-32705,-32678,-32646,-32609,-32567,-32520,-32468,-32412,-32350,-32284,-32213
	dc.w	-32137,-32056,-31970,-31880,-31784,-31684,-31579,-31470,-31355,-31236,-31113,-30984,-30851,-30713,-30571,-30424
	dc.w	-30272,-30116,-29955,-29790,-29620,-29446,-29268,-29085,-28897,-28706,-28509,-28309,-28105,-27896,-27683,-27465
	dc.w	-27244,-27019,-26789,-26556,-26318,-26076,-25831,-25582,-25328,-25071,-24811,-24546,-24278,-24006,-23731,-23452
	dc.w	-23169,-22883,-22593,-22300,-22004,-21705,-21402,-21096,-20786,-20474,-20158,-19840,-19518,-19194,-18867,-18537
	dc.w	-18204,-17868,-17529,-17188,-16845,-16499,-16150,-15799,-15445,-15090,-14732,-14371,-14009,-13644,-13278,-12909
	dc.w	-12538,-12166,-11792,-11416,-11038,-10659,-10278,-9895,-9511,-9125,-8738,-8350,-7961,-7570,-7178,-6785
	dc.w	-6392,-5997,-5601,-5204,-4807,-4409,-4010,-3611,-3211,-2810,-2410,-2008,-1607,-1205,-803,-401
logo_pieni:					; 160 x 19, 2 planes
	incbin	"data/part3/logo_small.raw"	; 760 bytes
pallo_kuva:					; 64 x 64, 2 planes
	incbin	"data/part3/ball.raw"		; 1024 bytes
pallo_maski:
	incbin	"data/part3/ball_mask.raw"	; 1024 bytes
teksti2:					; 320 x 10
	incbin	"data/part3/text_proof.raw"	; 400 bytes
teksti1:					; 320 x 90
	incbin	"data/part3/text_melon.raw"	; 3600 bytes
