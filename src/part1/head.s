*----------------------------------------------------------------------------
* head.s - part 1: the head and the bubbles / paa ja kuplat
* Part 1: "CYBERIAD+CARILLON PRESENTS", then a head with tentacles for hair
* fades in, bubbles rise behind it, and at the end the name of the demo slides
* down along the right side.
*
* The picture is 224 x 274 pixels in 32 colours, planes interleaved line by
* line (28 bytes x 5 = 140 bytes per line).  Interleaved means that one blit
* does all five planes at once: used everywhere in this file.
*
* TRICK 1: the screen is cut in three by the copper.  Only the hair (lines 32-126)
* and the bottom are double buffered; the face in the middle is never touched
* by the bubbles, so there the copper shows the original picture itself.
* TRICK 2: the bubbles are drawn first and the head is pasted over them with a
* second blit, using a mask made of all planes OR'ed together.
*----------------------------------------------------------------------------

	include	"custom.i"

; buffers behind the program / puskurit ohjelman perassa
rivi_taulu	equ	$28340		; line number -> offset, 320 long words
kulmat		equ	$28840		; two sine angles for every bubble
kupla_xy	equ	$288a8		; swinging of the bubbles, narrow and wide
paa_maski	equ	$28910		; mask of the head, 5 planes interleaved
naytto1		equ	$37370		; two screens / kaksi ruutua
naytto2		equ	$47ab8
puskurit_loppu	equ	$58200
LEVEYS		equ	28		; width of the picture in bytes / kuvan leveys
RIVI		equ	140		; one line: 5 planes x 28 bytes
LISTAN_LOPPU	equ	$e5f6		; -6666: the coder's end marker in every table

	org	$19000


paa_alku:
	move.w	#$7ff0,CUSTOM+DMACON		; disable DISK+SPRITE+BLITTER+COPPER+BITPLANE+MASTER+BLITHOG
	move.w	#$8640,CUSTOM+DMACON		; blitter has priority over the CPU
; clear everything behind the program
	move.l	#rivi_taulu,a0
	move.l	#puskurit_loppu,a1
	bsr.w	tyhjenna
; table of line offsets: a table is faster than mulu
	move.l	#rivi_taulu,a0
	sub.l	a1,a1
	move.l	#$13f,d7
.rivit
	move.l	a1,(a0)+
	lea	RIVI(a1),a1
	dbf	d7,.rivit
	lea	CUSTOM,a5			; a5 = custom chips in all of these effects
	move.l	#$ffffffff,CUSTOM+BLTAFWM
	move.l	#naytto1,naytto_piilo		; the screen we draw on...
	move.l	#naytto2,naytto_nakyva		; ...and the one we show

*----------------------------------------------------------------------------
* Make the mask of the head: OR the five planes together into plane 1 of the
* mask, then copy that to the other four.  The blits are done in pieces,
* because the old Agnus can only do 1024 lines at a time.
*----------------------------------------------------------------------------
.maski
	move.l	#kuva_paa,a0			; plane 1, first 200 lines
	move.l	#paa_maski,a1
	move.l	#$320e,d0			; 200 lines x 14 words
	bsr.w	or_taso
	move.l	#kuva_paa+28000,a0		; plane 1, the rest
	move.l	#paa_maski+28000,a1
	move.l	#$120e,d0			; 72 lines
	bsr.w	or_taso
	move.l	#kuva_paa+28,a0			; plane 2
	move.l	#paa_maski,a1
	move.l	#$320e,d0
	bsr.w	or_taso
	move.l	#kuva_paa+28028,a0
	move.l	#paa_maski+28000,a1
	move.l	#$120e,d0
	bsr.w	or_taso
	move.l	#kuva_paa+56,a0			; plane 3
	move.l	#paa_maski,a1
	move.l	#$320e,d0
	bsr.w	or_taso
	move.l	#kuva_paa+28056,a0
	move.l	#paa_maski+28000,a1
	move.l	#$120e,d0
	bsr.w	or_taso
	move.l	#kuva_paa+84,a0			; plane 4
	move.l	#paa_maski,a1
	move.l	#$fa0e,d0
	bsr.w	or_taso
	move.l	#kuva_paa+28084,a0
	move.l	#paa_maski+28000,a1
	move.l	#$120e,d0
	bsr.w	or_taso
	move.l	#kuva_paa+112,a0		; plane 5
	move.l	#paa_maski,a1
	move.l	#$fa0e,d0
	bsr.w	or_taso
	move.l	#kuva_paa+28112,a0
	move.l	#paa_maski+28000,a1
	move.l	#$120e,d0
	bsr.w	or_taso
	move.l	#paa_maski,a0			; copy the mask to plane 2
	move.l	#paa_maski+28,a1
	move.l	#$fa0e,d0
	bsr.w	or_taso
	move.l	#paa_maski+28000,a0
	move.l	#paa_maski+28028,a1
	move.l	#$120e,d0
	bsr.w	or_taso
	move.l	#paa_maski,a0			; plane 3
	move.l	#paa_maski+56,a1
	move.l	#$fa0e,d0
	bsr.w	or_taso
	move.l	#paa_maski+28000,a0
	move.l	#paa_maski+28056,a1
	move.l	#$120e,d0
	bsr.w	or_taso
	move.l	#paa_maski,a0			; plane 4
	move.l	#paa_maski+84,a1
	move.l	#$fa0e,d0
	bsr.w	or_taso
	move.l	#paa_maski+28000,a0
	move.l	#paa_maski+28084,a1
	move.l	#$120e,d0
	bsr.w	or_taso
	move.l	#paa_maski,a0			; plane 5
	move.l	#paa_maski+112,a1
	move.l	#$fa0e,d0
	bsr.w	or_taso
	move.l	#paa_maski+28000,a0
	move.l	#paa_maski+28112,a1
	move.l	#$120e,d0
	bsr.w	or_taso
; an empty column over the place of the logo
	move.l	#kuva_logo2,a0
	move.l	#kuva_paa+13442,a1
	bsr.w	piirra_logo
; the picture to both screens
	move.l	#kuva_paa,a0
	move.l	#naytto1+4480,a1
	move.l	#$fa0e,d0
	bsr.w	kopioi_kuva
	move.l	#kuva_paa+28000,a0
	move.l	#naytto1+32480,a1
	move.l	#$5a0e,d0
	bsr.w	kopioi_kuva
	move.l	#kuva_paa,a0
	move.l	#naytto2+4480,a1
	move.l	#$fa0e,d0
	bsr.w	kopioi_kuva
	move.l	#kuva_paa+28000,a0
	move.l	#naytto2+32480,a1
	move.l	#$5a0e,d0
	bsr.w	kopioi_kuva
; First the title / ensin otsikko
	bsr.w	nayta_otsikko
	move.l	#cop_otsikko,d0
	move.l	d0,CUSTOM+COP1LC
	move.w	#$8180,CUSTOM+DMACON		; enable COPPER+BITPLANE
	move.l	#159,d7				; show it for 160 frames
.otsikko
	bsr.w	odota_ruutu
	dbf	d7,.otsikko
	move.w	#$180,CUSTOM+DMACON		; bitplanes off
	bsr.w	odota_ruutu
	bsr.w	vaihda_ruutu
	move.l	#cop_paa,d0
	move.l	d0,CUSTOM+COP1LC
	move.w	#$8180,CUSTOM+DMACON		; bitplanes on again
	bsr.w	odota_ruutu
; Fade in: 16 palettes of 32 colours, one every second frame
	move.l	#paletit,a0
	move.l	#15,d7
.haivytys
	bsr.w	odota_ruutu
	bsr.w	odota_ruutu
	move.l	#cop_paa_varit,a1		; the first colour value of the copper list
	move.l	#31,d6
.varit
	move.w	(a0)+,(a1)+
	lea	2(a1),a1			; skip the register number
	dbf	d6,.varit
	dbf	d7,.haivytys
	bsr.w	liikuta_kuplat			; bubbles to their first place

*----------------------------------------------------------------------------
* Main loop of the bubbles / kuplien paasilmukka
*----------------------------------------------------------------------------
.kuplat
	jsr	odota_ruutu
; swap the two lists of dirty rectangles
	move.l	siivous1,d0
	move.l	siivous2,siivous1
	move.l	d0,siivous2
	bsr.w	vaihda_ruutu			; swap screens
	bsr.w	siivoa				; clean the old bubbles away
	bsr.w	liikuta_kuplat			; move
	bsr.w	piirra_kuplat			; draw
	cmpi.w	#-370,kupla_taulu		; until the first bubble has risen high enough
	beq.s	.logo
	bra.s	.kuplat
.logo
	bsr.w	nayta_kuva			; show the original picture, no more double buffering
	move.l	#34,d7				; 35 steps
	move.l	#logo_liuku,a2
.logo_alas
	bsr.w	odota_ruutu
	move.l	#kuva_logo2,a0
	sub.w	(a2)+,a0			; start higher every time = the logo slides down
	move.l	#kuva_paa+13442,a1
	bsr.w	piirra_logo			; right into the picture that is on the screen
	dbf	d7,.logo_alas
; the same table backwards: and out again it goes
	move.l	#34,d7
	move.l	#logo_loppu,a2
.logo_pois
	bsr.w	odota_ruutu
	move.l	#kuva_logo,a0
	sub.w	-(a2),a0
	move.l	#kuva_paa+13442,a1
	bsr.w	piirra_logo
	dbf	d7,.logo_pois
	rts

*----------------------------------------------------------------------------
* DEAD CODE: reset the machine.  Behind every effect the coder left the
* exit of the stand-alone test version.
*----------------------------------------------------------------------------
reset_kone:
	move.l	$4.w,a6
	clr.l	$26(a6)
	move.l	#$fc00d2,VEC_TRAP0.w
	trap	#0
	move.l	#0,d0				; never comes here
	rts

*----------------------------------------------------------------------------
* Clear memory a0-a1 with the blitter, in blocks of 8 KB, and the last bytes
* with the CPU.  Every effect of the demo has a copy of this routine.
*----------------------------------------------------------------------------
tyhjenna:
	move.w	#$8240,CUSTOM+DMACON		; enable BLITTER+MASTER
	move.l	a1,d0				; length / 8192
	sub.l	a0,d0
	lsr.l	#8,d0
	lsr.l	#5,d0
	cmpi.l	#1,d0
	beq.s	.tavut				; bug: exactly one block is cleared with the CPU, too
	cmpi.l	#0,d0
	beq.s	.tavut
	subq.l	#1,d0
	lea	CUSTOM,a5
	move.l	#$ffffffff,BLTAFWM(a5)
	move.w	#0,BLTCMOD(a5)
	move.w	#0,BLTBMOD(a5)
	move.w	#0,BLTAMOD(a5)
	move.w	#0,BLTDMOD(a5)
	move.l	#$1000000,BLTCON0(a5)		; only D on: clear
.lohko
	bsr.w	odota_blit
	move.l	a0,BLTDPT(a5)
	move.w	#$4010,BLTSIZE(a5)		; 256 lines x 16 words
	add.l	#$2000,a0
	dbf	d0,.lohko
	sub.l	#$2000,a0			; oops: one step back, clears the last block twice
.tavut
	move.b	#0,(a0)+
	cmp.l	a0,a1
	bne.s	.tavut
	rts

*----------------------------------------------------------------------------
* Move the bubbles: up one line per frame, and swing with the sum of two sines
*----------------------------------------------------------------------------
liikuta_kuplat:
	lea	kupla_taulu,a0
	lea	kulmat,a1
.kulmat
	cmpi.w	#LISTAN_LOPPU,(a0)
	beq.s	.paikat
	subi.w	#1,(a0)+			; y - 1
	lea	4(a0),a0
	move.w	(a1),d0				; first angle
	add.w	(a0)+,d0
	andi.w	#$1fe,d0			; 256 steps of 2 bytes
	move.w	d0,(a1)+
	move.w	(a1),d0				; second angle
	add.w	(a0)+,d0
	andi.w	#$1fe,d0
	move.w	d0,(a1)+
	lea	$c(a0),a0
	bra.s	.kulmat
.paikat
	lea	kulmat,a0
	lea	kupla_xy,a1
	lea	sini_x,a2			; big sine for x...
	lea	sini_y,a3			; ...and a wider one for the place above the face
	move.l	#24,d7				; 25 bubbles
.loop
	move.w	(a0),d0
	move.w	2(a0),d1
	move.w	0(a2,d0.w),d0
	add.w	0(a2,d1.w),d0
	asr.w	#6,d0				; the sum of two sines never looks the same
	move.w	d0,(a1)+
	move.w	(a0)+,d0
	move.w	(a0)+,d1
	move.w	0(a3,d0.w),d0
	add.w	0(a3,d1.w),d0
	asr.w	#6,d0
	move.w	d0,(a1)+
	dbf	d7,.loop
	rts
	rts					; an rts too many / yksi rts liikaa

*----------------------------------------------------------------------------
* Copy the picture, a0 -> a1, d0 = BLTSIZE
*----------------------------------------------------------------------------
kopioi_kuva:
	bsr.w	odota_blit
	move.w	#0,BLTAMOD(a5)
	move.w	#0,BLTBMOD(a5)
	move.w	#0,BLTCMOD(a5)
	move.w	#0,BLTDMOD(a5)
	move.l	#$ffffffff,BLTAFWM(a5)
	move.l	#$9f00000,BLTCON0(a5)		; channels AD, D=A
	move.l	a0,BLTAPT(a5)
	move.l	a1,BLTDPT(a5)
	move.w	d0,BLTSIZE(a5)
	rts

*----------------------------------------------------------------------------
* Copy the 32 pixel wide logo column into the picture
*----------------------------------------------------------------------------
piirra_logo:
	bsr.w	odota_blit
	move.w	#0,BLTAMOD(a5)
	move.w	#0,BLTBMOD(a5)
	move.w	#0,BLTCMOD(a5)
	move.w	#$18,BLTDMOD(a5)
	move.l	#$ffffffff,BLTAFWM(a5)
	move.l	#$9f00000,BLTCON0(a5)		; channels AD, D=A
	move.l	a0,BLTAPT(a5)
	move.l	a1,BLTDPT(a5)
	move.w	#$dc02,BLTSIZE(a5)		; 880 lines (176 x 5 planes) x 2 words
	rts

*----------------------------------------------------------------------------
* Mask maker: OR one plane into the mask / yhdista maskiin
*----------------------------------------------------------------------------
or_taso:
	bsr.w	odota_blit
	move.w	#$70,BLTAMOD(a5)		; skip the four other planes
	move.w	#$70,BLTBMOD(a5)
	move.w	#$70,BLTCMOD(a5)
	move.w	#$70,BLTDMOD(a5)
	move.l	#$ffffffff,BLTAFWM(a5)
	move.l	#$dfc0000,BLTCON0(a5)		; D = A or B
	move.l	a0,BLTAPT(a5)
	move.l	a1,BLTBPT(a5)
	move.l	a1,BLTDPT(a5)
	move.w	d0,BLTSIZE(a5)
	rts

*----------------------------------------------------------------------------
* Draw the bubbles / piirra kuplat
*
* Every bubble needs two blits:
*   1. cookie-cut the bubble on the screen
*   2. cookie-cut the head over it, so it stays behind the head
* The place and size are saved in a list for the cleaner.
*----------------------------------------------------------------------------
piirra_kuplat:
	move.l	#bltcon_maski,a4		; BLTCON0/1 for the 16 shifts
	bsr.w	odota_blit
	move.l	#$ffff0000,BLTAFWM(a5)		; twice the same line, just to be sure
	move.l	#$ffff0000,BLTAFWM(a5)
	move.l	#rivi_taulu,a1
	move.l	siivous1,a0			; list of dirty rectangles
	move.l	#kupla_xy,a2
	move.l	#kupla_taulu,a3
.kupla
	cmpi.w	#LISTAN_LOPPU,(a3)
	beq.w	.loppu
	move.w	(a3)+,d1			; y
; outside of the screen, or behind the face where nobody could see it?
	cmpi.w	#$130,d1
	bgt.w	.piilossa
	cmpi.w	#0,d1
	blt.w	.piilossa
	cmpi.w	#128,d1
	blt.w	.nakyy
	cmpi.w	#224,d1
	bgt.w	.nakyy
	bra.w	.piilossa
.nakyy
	move.w	(a2)+,d0			; x + swing
	add.w	(a3)+,d0
	cmpi.w	#150,d1				; still under the face?
	bgt.s	.paikka
	move.w	(a2),d0				; above it: the other x and the wide swing
	add.w	(a3),d0
.paikka
	lea	2(a2),a2
	lea	2(a3),a3
	lea	4(a3),a3
	lsl.w	#2,d1				; line * 4 -> line_table
	move.l	0(a1,d1.w),d1
	move.w	d0,d2
	andi.w	#$fff0,d0
	andi.w	#$f,d2				; low bits = shift
	lsr.w	#3,d0
	lsl.w	#2,d2
	ext.l	d0
	add.l	d0,d1
	move.l	d1,d3
	add.l	naytto_piilo,d1			; address on the hidden screen
	btst.b	#14,CUSTOM+DMACONR
.odota
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.odota
	move.l	0(a4,d2.w),BLTCON0(a5)		; cookie-cut with this shift
	move.l	d1,BLTCPT(a5)
	move.l	d1,BLTDPT(a5)
	move.l	d1,(a0)+			; remember the place...
	move.l	(a3)+,d0
	move.l	d0,BLTBPT(a5)			; B = image
	move.l	(a3)+,d0
	move.l	d0,BLTAPT(a5)			; A = mask
	move.w	(a3)+,d0
	move.w	#$fffe,BLTAMOD(a5)
	move.w	#$fffe,BLTBMOD(a5)
	move.w	d0,BLTCMOD(a5)
	move.w	d0,BLTDMOD(a5)
	move.w	(a3)+,d2
	move.w	d2,(a0)+			; ...and the size
	move.w	d2,BLTSIZE(a5)			; go!
	bsr.w	odota_blit
	bsr.w	odota_blit
; second blit: the head over the bubble
	move.l	#$fca0000,BLTCON0(a5)		; D = AB + aC, no shift
	move.l	d3,d1
	add.l	naytto_piilo,d1
	move.l	d1,BLTDPT(a5)
	move.l	d1,BLTCPT(a5)
	move.l	d3,d1
	addi.l	#kuva_paa,d3			; same place in the picture (B)...
	subi.l	#$1180,d3			; the screen starts 32 lines above the picture
	move.l	d3,BLTBPT(a5)
	addi.l	#paa_maski,d1			; ...and in its mask (A)
	subi.l	#$1180,d1
	cmpi.w	#$2803,d2			; the big bubble is one word wider
	beq.w	.iso
	move.l	d1,BLTAPT(a5)
	move.w	#$16,BLTAMOD(a5)
	move.w	#$16,BLTBMOD(a5)
	move.w	#$16,BLTCMOD(a5)
	move.w	#$16,BLTDMOD(a5)
	addi.w	#1,d2				; one word more than the bubble
	move.w	d2,BLTSIZE(a5)
	bra.w	.kupla
.iso
	move.l	d1,BLTAPT(a5)
	move.w	#$14,BLTAMOD(a5)
	move.w	#$14,BLTBMOD(a5)
	move.w	#$14,BLTCMOD(a5)
	move.w	#$14,BLTDMOD(a5)
	move.w	#$2804,BLTSIZE(a5)		; 160 lines x 4 words
	bra.w	.kupla
.loppu
	move.l	#-1,(a0)+
	rts
.piilossa
	lea	$14(a3),a3			; not visible: skip it
	lea	4(a2),a2
	bra.w	.kupla

*----------------------------------------------------------------------------
* Restore the background under the bubbles that were drawn two frames ago
*----------------------------------------------------------------------------
siivoa:
	move.l	#bltcon_kopio,a4
	bsr.w	odota_blit
	move.l	#$ffffffff,BLTAFWM(a5)
	move.l	#rivi_taulu,a1
	move.l	siivous1,a0			; the list of this screen
	move.l	#kupla_xy,a2
	move.l	#kupla_taulu,a3
.loop
	cmpi.l	#-1,(a0)
	beq.w	.loppu
	move.l	(a0)+,d1
	move.w	(a0)+,d2
	move.l	d1,d0
	sub.l	naytto_piilo,d0			; screen address -> address in the original picture
	addi.l	#kuva_paa,d0
	subi.l	#$1180,d0
	btst.b	#14,CUSTOM+DMACONR
.odota
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.odota
	move.l	#$9f00000,BLTCON0(a5)		; plain copy
	move.l	d1,BLTDPT(a5)
	move.l	d0,BLTAPT(a5)
	lea	$c(a3),a3
	cmpi.w	#$2803,d2
	beq.w	.iso
	move.w	#$16,BLTAMOD(a5)
	move.w	#$16,BLTBMOD(a5)
	move.w	#$16,BLTCMOD(a5)
	move.w	#$16,BLTDMOD(a5)
	addi.w	#1,d2
	move.w	d2,BLTSIZE(a5)
	bra.w	.loop
.iso
	move.w	#$14,BLTAMOD(a5)
	move.w	#$14,BLTBMOD(a5)
	move.w	#$14,BLTCMOD(a5)
	move.w	#$14,BLTDMOD(a5)
	move.w	#$2804,BLTSIZE(a5)		; 160 lines x 4 words
	bra.w	.loop
.loppu
	rts
; DEAD CODE: skip a bubble, from an older version of the loop
	lea	$10(a3),a3
	lea	4(a2),a2
	bra.w	.loop

odota_ruutu:
	btst.b	#0,CUSTOM+VPOSR+1		; wait for the next frame
	beq.s	odota_ruutu
.ylos
	btst.b	#0,CUSTOM+VPOSR+1
	bne.s	.ylos
	rts

*----------------------------------------------------------------------------
* Put the title picture in its copper list
*----------------------------------------------------------------------------
nayta_otsikko:
	move.w	#0,cop_otsikko_bpl1mod
	move.w	#0,cop_otsikko_bpl2mod
	move.l	#kuva_otsikko,d0
	move.w	d0,cop_otsikko_bpl1ptl
	swap	d0
	move.w	d0,cop_otsikko_bpl1pth
	swap	d0
	move.w	#$1200,cop_otsikko_bplcon0	; one plane
	rts

*----------------------------------------------------------------------------
* Swap the screens and put all pointers to the copper list
*----------------------------------------------------------------------------
vaihda_ruutu:
	move.w	#112,cop_paa_bpl1mod		; modulo: skip the other 4 planes
	move.w	#112,cop_paa_bpl2mod
	move.l	naytto_piilo,d0			; swap
	move.l	naytto_nakyva,naytto_piilo
	move.l	d0,naytto_nakyva
	addi.l	#$1180,d0			; 32 lines down: bubbles may be partly outside
	move.w	d0,cop_ylaosa_bpl1ptl
	swap	d0
	move.w	d0,cop_ylaosa_bpl1pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_ylaosa_bpl2ptl
	swap	d0
	move.w	d0,cop_ylaosa_bpl2pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_ylaosa_bpl3ptl
	swap	d0
	move.w	d0,cop_ylaosa_bpl3pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_ylaosa_bpl4ptl
	swap	d0
	move.w	d0,cop_ylaosa_bpl4pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_ylaosa_bpl5ptl
	swap	d0
	move.w	d0,cop_ylaosa_bpl5pth
	swap	d0
	subi.l	#112,d0				; lower part: 198 lines below
	addi.l	#$6c48,d0
	move.w	d0,cop_alaosa_bpl1ptl
	swap	d0
	move.w	d0,cop_alaosa_bpl1pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_alaosa_bpl2ptl
	swap	d0
	move.w	d0,cop_alaosa_bpl2pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_alaosa_bpl3ptl
	swap	d0
	move.w	d0,cop_alaosa_bpl3pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_alaosa_bpl4ptl
	swap	d0
	move.w	d0,cop_alaosa_bpl4pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_alaosa_bpl5ptl
	swap	d0
	move.w	d0,cop_alaosa_bpl5pth
	swap	d0
	move.l	#kuva_paa,d0			; middle: always the picture itself (line 95)
	addi.l	#$33f4,d0
	move.w	d0,cop_keski_bpl1ptl
	swap	d0
	move.w	d0,cop_keski_bpl1pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_keski_bpl2ptl
	swap	d0
	move.w	d0,cop_keski_bpl2pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_keski_bpl3ptl
	swap	d0
	move.w	d0,cop_keski_bpl3pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_keski_bpl4ptl
	swap	d0
	move.w	d0,cop_keski_bpl4pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_keski_bpl5ptl
	swap	d0
	move.w	d0,cop_keski_bpl5pth
	swap	d0
	move.w	#$5200,cop_ylaosa_bplcon0	; 5 bitplanes, 32 colours
	rts

*----------------------------------------------------------------------------
* The same without swapping: all three parts show the original picture
*----------------------------------------------------------------------------
nayta_kuva:
	move.w	#112,cop_paa_bpl1mod
	move.w	#112,cop_paa_bpl2mod
	move.l	#kuva_paa,d0
	move.w	d0,cop_ylaosa_bpl1ptl
	swap	d0
	move.w	d0,cop_ylaosa_bpl1pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_ylaosa_bpl2ptl
	swap	d0
	move.w	d0,cop_ylaosa_bpl2pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_ylaosa_bpl3ptl
	swap	d0
	move.w	d0,cop_ylaosa_bpl3pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_ylaosa_bpl4ptl
	swap	d0
	move.w	d0,cop_ylaosa_bpl4pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_ylaosa_bpl5ptl
	swap	d0
	move.w	d0,cop_ylaosa_bpl5pth
	swap	d0
	subi.l	#112,d0
	addi.l	#$6c48,d0
	move.w	d0,cop_alaosa_bpl1ptl
	swap	d0
	move.w	d0,cop_alaosa_bpl1pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_alaosa_bpl2ptl
	swap	d0
	move.w	d0,cop_alaosa_bpl2pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_alaosa_bpl3ptl
	swap	d0
	move.w	d0,cop_alaosa_bpl3pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_alaosa_bpl4ptl
	swap	d0
	move.w	d0,cop_alaosa_bpl4pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_alaosa_bpl5ptl
	swap	d0
	move.w	d0,cop_alaosa_bpl5pth
	swap	d0
	move.l	#kuva_paa,d0
	addi.l	#$33f4,d0
	move.w	d0,cop_keski_bpl1ptl
	swap	d0
	move.w	d0,cop_keski_bpl1pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_keski_bpl2ptl
	swap	d0
	move.w	d0,cop_keski_bpl2pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_keski_bpl3ptl
	swap	d0
	move.w	d0,cop_keski_bpl3pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_keski_bpl4ptl
	swap	d0
	move.w	d0,cop_keski_bpl4pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_keski_bpl5ptl
	swap	d0
	move.w	d0,cop_keski_bpl5pth
	swap	d0
	move.w	#$5200,cop_ylaosa_bplcon0
	rts

*----------------------------------------------------------------------------
* DEAD CODE: clear the whole hidden screen.  Not needed any more: the dirty
* rectangles do the job much faster.
*----------------------------------------------------------------------------
tyhjenna_ruutu:
	bsr.w	odota_blit
	move.w	#0,BLTCMOD(a5)
	move.w	#0,BLTBMOD(a5)
	move.w	#0,BLTAMOD(a5)
	move.w	#0,BLTDMOD(a5)
	move.l	#$1000000,BLTCON0(a5)		; channels D, D=0 (clear)
	move.l	naytto_piilo,d0
	move.l	d0,BLTDPT(a5)
	move.w	#$76ce,BLTSIZE(a5)		; 475 lines x 14 words
	bsr.w	odota_blit
	move.w	#0,BLTCMOD(a5)
	move.w	#0,BLTBMOD(a5)
	move.w	#0,BLTAMOD(a5)
	move.w	#0,BLTDMOD(a5)
	move.l	#$1000000,BLTCON0(a5)		; channels D, D=0 (clear)
	move.l	naytto_piilo,d0
	addi.l	#$6c48,d0
	move.l	d0,BLTDPT(a5)
	move.w	#$5c8e,BLTSIZE(a5)		; 370 lines x 14 words
	rts

odota_blit:
	btst.b	#14,CUSTOM+DMACONR		; wait for the blitter; the first read is for the Agnus bug
.loop
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop
	rts

*============================================================================
* COPPER LISTS / KUPARILISTAT
*
* Black background is a cheap trick: the demo uses $006, almost black blue.
*============================================================================
cop_otsikko:					; list for the title
	dc.w	DIWSTRT,$2081
	dc.w	DIWSTOP,$20c1
	dc.w	DDFSTRT,$0038
	dc.w	DDFSTOP,$00d0
	dc.w	SPR7PTH,$0000
	dc.w	SPR7PTL,$0000
	dc.w	BPLCON0,$0000			; 0 bitplanes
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
cop_otsikko_bpl1mod:
	dc.w	$0000
	dc.w	BPL2MOD
cop_otsikko_bpl2mod:
	dc.w	$0000
	dc.w	COLOR00,$0006
	dc.w	COLOR01,$0fb5
	dc.w	COLOR02,$0fee
	dc.w	COLOR03,$0fdd
	dc.w	COLOR28,$08bc
	dc.w	COLOR29,$09de
	dc.w	COLOR30,$0713
	dc.w	COLOR31,$0632
	dc.w	$1901,$fffe			; wait line 25
	dc.w	BPL1PTH
cop_otsikko_bpl1pth:
	dc.w	$0000
	dc.w	BPL1PTL
cop_otsikko_bpl1ptl:
	dc.w	$0000
	dc.w	$9001,$fffe			; wait line 144
	dc.w	BPLCON0
cop_otsikko_bplcon0:
	dc.w	$0000
	dc.w	$af01,$fffe			; wait line 175
	dc.w	BPLCON0,$0000			; 0 bitplanes
	dc.w	$ffff,$ffff			; skip if beyond line 255
cop_paa:					; list for the head
	dc.w	DIWSTRT,$2081
	dc.w	DIWSTOP,$20c1
	dc.w	DDFSTRT,$0050
	dc.w	DDFSTOP,$00b8
	dc.w	SPR7PTH,$0000
	dc.w	SPR7PTL,$0000
	dc.w	BPLCON0,$0000			; 0 bitplanes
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
cop_paa_bpl1mod:
	dc.w	$0000
	dc.w	BPL2MOD
cop_paa_bpl2mod:
	dc.w	$0000
	dc.w	COLOR00
cop_paa_varit:					; 32 colours, written by the fade
	dc.w	$0006				; 32 colours, written by the fade
	dc.w	COLOR01,$0006
	dc.w	COLOR02,$0006
	dc.w	COLOR03,$0006
	dc.w	COLOR04,$0006
	dc.w	COLOR05,$0006
	dc.w	COLOR06,$0006
	dc.w	COLOR07,$0006
	dc.w	COLOR08,$0006
	dc.w	COLOR09,$0006
	dc.w	COLOR10,$0006
	dc.w	COLOR11,$0006
	dc.w	COLOR12,$0006
	dc.w	COLOR13,$0006
	dc.w	COLOR14,$0006
	dc.w	COLOR15,$0006
	dc.w	COLOR16,$0006
	dc.w	COLOR17,$0006
	dc.w	COLOR18,$0006
	dc.w	COLOR19,$0006
	dc.w	COLOR20,$0006
	dc.w	COLOR21,$0006
	dc.w	COLOR22,$0006
	dc.w	COLOR23,$0006
	dc.w	COLOR24,$0006
	dc.w	COLOR25,$0006
	dc.w	COLOR26,$0006
	dc.w	COLOR27,$0006
	dc.w	COLOR28,$0006
	dc.w	COLOR29,$0006
	dc.w	COLOR30,$0006
	dc.w	COLOR31,$0006
	dc.w	$1901,$fffe			; wait line 25
cop_ylaosa:					; bitplanes: the hair, double buffered
	dc.w	BPL1PTH
cop_ylaosa_bpl1pth:
	dc.w	$0000
	dc.w	BPL1PTL
cop_ylaosa_bpl1ptl:
	dc.w	$0000
	dc.w	BPL2PTH
cop_ylaosa_bpl2pth:
	dc.w	$0000
	dc.w	BPL2PTL
cop_ylaosa_bpl2ptl:
	dc.w	$0000
	dc.w	BPL3PTH
cop_ylaosa_bpl3pth:
	dc.w	$0000
	dc.w	BPL3PTL
cop_ylaosa_bpl3ptl:
	dc.w	$0000
	dc.w	BPL4PTH
cop_ylaosa_bpl4pth:
	dc.w	$0000
	dc.w	BPL4PTL
cop_ylaosa_bpl4ptl:
	dc.w	$0000
	dc.w	BPL5PTH
cop_ylaosa_bpl5pth:
	dc.w	$0000
	dc.w	BPL5PTL
cop_ylaosa_bpl5ptl:
	dc.w	$0000
	dc.w	$2001,$fffe			; wait line 32
	dc.w	BPLCON0
cop_ylaosa_bplcon0:
	dc.w	$0000
	dc.w	$7f01
cop_keski:					; the face, straight from the picture
	dc.w	$fffe				; the face, straight from the picture
	dc.w	BPL1PTH
cop_keski_bpl1pth:
	dc.w	$0000
	dc.w	BPL1PTL
cop_keski_bpl1ptl:
	dc.w	$0000
	dc.w	BPL2PTH
cop_keski_bpl2pth:
	dc.w	$0000
	dc.w	BPL2PTL
cop_keski_bpl2ptl:
	dc.w	$0000
	dc.w	BPL3PTH
cop_keski_bpl3pth:
	dc.w	$0000
	dc.w	BPL3PTL
cop_keski_bpl3ptl:
	dc.w	$0000
	dc.w	BPL4PTH
cop_keski_bpl4pth:
	dc.w	$0000
	dc.w	BPL4PTL
cop_keski_bpl4ptl:
	dc.w	$0000
	dc.w	BPL5PTH
cop_keski_bpl5pth:
	dc.w	$0000
	dc.w	BPL5PTL
cop_keski_bpl5ptl:
	dc.w	$0000
	dc.w	$e601
cop_alaosa:					; the neck, double buffered
	dc.w	$fffe				; the neck, double buffered
	dc.w	BPL1PTH
cop_alaosa_bpl1pth:
	dc.w	$0000
	dc.w	BPL1PTL
cop_alaosa_bpl1ptl:
	dc.w	$0000
	dc.w	BPL2PTH
cop_alaosa_bpl2pth:
	dc.w	$0000
	dc.w	BPL2PTL
cop_alaosa_bpl2ptl:
	dc.w	$0000
	dc.w	BPL3PTH
cop_alaosa_bpl3pth:
	dc.w	$0000
	dc.w	BPL3PTL
cop_alaosa_bpl3ptl:
	dc.w	$0000
	dc.w	BPL4PTH
cop_alaosa_bpl4pth:
	dc.w	$0000
	dc.w	BPL4PTL
cop_alaosa_bpl4ptl:
	dc.w	$0000
	dc.w	BPL5PTH
cop_alaosa_bpl5pth:
	dc.w	$0000
	dc.w	BPL5PTL
cop_alaosa_bpl5ptl:
	dc.w	$0000
	dc.w	DIWSTOP,$30c1
	dc.w	$ffff,$fffe			; end of list
	dc.w	$ffe1,$fffe			; wait line 255
	dc.w	$1b07,$fffe			; wait line 27

*----------------------------------------------------------------------------
* The head by Dean: 224 x 274, 32 colours, interleaved
*----------------------------------------------------------------------------
kuva_paa:
	incbin	"data/part1/head.raw"		; 38360 bytes
	ds.w	8

*----------------------------------------------------------------------------
* Another library name that nobody uses
*----------------------------------------------------------------------------
gfxname:
	dc.b	"graphics.library",0
	dc.b	0
siivous1:					; dirty lists: of this screen...
	dc.l	$0002335e
siivous2:					; ...and of the other one
	dc.l	$000234ee
siivous_lista1:
	dcb.l	100,$ffffffff
siivous_lista2:
	dcb.l	100,$ffffffff
naytto_piilo:					; screen we draw on (piilossa)
	dc.l	$00000000
naytto_nakyva:					; screen that is shown
	dc.l	$00000000

*----------------------------------------------------------------------------
* BLTCON0 and BLTCON1 for every shift: a table saves two shifts and an OR
*----------------------------------------------------------------------------
bltcon_maski:					; cookie-cut, D = AB + aC
	dc.l	$0fca0000,$1fca1000,$2fca2000,$3fca3000
	dc.l	$4fca4000,$5fca5000,$6fca6000,$7fca7000
	dc.l	$8fca8000,$9fca9000,$afcaa000,$bfcab000
	dc.l	$cfcac000,$dfcad000,$efcae000,$ffcaf000
bltcon_kopio:					; copy, only the first is used
	dc.l	$09f00000,$19f01000,$29f02000,$39f03000
	dc.l	$49f04000,$59f05000,$69f06000,$79f07000
	dc.l	$89f08000,$99f09000,$a9f0a000,$b9f0b000
	dc.l	$c9f0c000,$d9f0d000,$e9f0e000,$f9f0f000

*----------------------------------------------------------------------------
* The bubbles: y, x below the face, x above it, speeds of the two angles,
* image, mask, modulo, blit size.  A bubble goes under the chin and comes out
* of the hair in another place: nobody can see the jump.
* They start below the screen, one after the other: y grows.
*----------------------------------------------------------------------------
kupla_taulu:
	dc.w	$0122,$0096,$005a,$fffe,$0004,$0002,$76a8,$0002,$7a40,$0018,$0502
	dc.w	$0131,$0096,$0046,$fffe,$0004,$0002,$76a8,$0002,$7a40,$0018,$0502
	dc.w	$014e,$00a5,$0078,$0002,$fffa,$0002,$7658,$0002,$79f0,$0018,$0a02
	dc.w	$013a,$00a0,$0041,$fffc,$0006,$0002,$7658,$0002,$79f0,$0018,$0a02
	dc.w	$0145,$0096,$0046,$fffe,$0004,$0002,$76a8,$0002,$7a40,$0018,$0502
	dc.w	$015c,$00a4,$0091,$fffe,$0006,$0002,$75b8,$0002,$7950,$0018,$1402
	dc.w	$0168,$00aa,$005a,$fffe,$0004,$0002,$76a8,$0002,$7a40,$0018,$0502
	dc.w	$018a,$0099,$007d,$fffe,$0004,$0002,$7658,$0002,$79f0,$0018,$0a02
	dc.w	$01a4,$009a,$0069,$0002,$0004,$0002,$76a8,$0002,$7a40,$0018,$0502
	dc.w	$01a9,$0096,$0046,$fffe,$0004,$0002,$76a8,$0002,$7a40,$0018,$0502
	dc.w	$01cc,$009e,$0069,$0002,$0004,$0002,$7338,$0002,$76d0,$0016,$2803
	dc.w	$01d6,$00af,$0041,$fffe,$0006,$0002,$76a8,$0002,$7a40,$0018,$0502
	dc.w	$01f0,$00a3,$007d,$fffc,$0002,$0002,$7658,$0002,$79f0,$0018,$0a02
	dc.w	$0200,$00a0,$007d,$0004,$0002,$0002,$76a8,$0002,$7a40,$0018,$0502
	dc.w	$020d,$00a3,$007d,$fffc,$0002,$0002,$7658,$0002,$79f0,$0018,$0a02
	dc.w	$0221,$0096,$005a,$fffe,$0004,$0002,$76a8,$0002,$7a40,$0018,$0502
	dc.w	$0230,$0096,$0046,$fffe,$0004,$0002,$76a8,$0002,$7a40,$0018,$0502
	dc.w	$024d,$00a5,$0078,$0002,$fffa,$0002,$7658,$0002,$79f0,$0018,$0a02
	dc.w	$0239,$00a0,$0041,$fffc,$0006,$0002,$7658,$0002,$79f0,$0018,$0a02
	dc.w	$0239,$00af,$0041,$fffe,$0006,$0002,$76a8,$0002,$7a40,$0018,$0502
	dc.w	$025b,$00a4,$0091,$fffe,$0006,$0002,$75b8,$0002,$7950,$0018,$1402
	dc.w	$0289,$0099,$007d,$fffe,$0004,$0002,$7658,$0002,$79f0,$0018,$0a02
	dc.w	$02a3,$009a,$0069,$0002,$0004,$0002,$76a8,$0002,$7a40,$0018,$0502
kupla_loppu:
	dc.w	$e5f6

*----------------------------------------------------------------------------
* DEAD DATA: the four sizes of bubbles, as a menu for cut and paste
*----------------------------------------------------------------------------
kupla_koot:
	dc.w	$0002,$7338,$0002,$76d0,$0016,$2803
	dc.w	$0002,$75b8,$0002,$7950,$0018,$1402
	dc.w	$0002,$7658,$0002,$79f0,$0018,$0a02
	dc.w	$0002,$76a8,$0002,$7a40,$0018,$0502
sini_x:						; 256 steps, +-24 pixels
	dc.w	9,28,47,66,85,103,122,141,159,177,196,214,232,250,268,285
	dc.w	303,320,337,354,370,387,403,419,434,450,465,480,494,509,523,536
	dc.w	550,563,575,588,600,611,622,633,644,654,664,673,682,690,698,706
	dc.w	713,720,726,732,738,743,747,751,755,758,761,763,765,767,767,768
	dc.w	768,767,767,765,763,761,758,755,751,747,743,738,732,726,720,713
	dc.w	706,698,690,682,673,664,654,644,633,622,611,600,588,575,563,550
	dc.w	536,523,509,494,480,465,450,434,419,403,387,370,354,337,320,303
	dc.w	285,268,250,232,214,196,177,159,141,122,103,85,66,47,28,9
	dc.w	-9,-28,-47,-66,-85,-103,-122,-141,-159,-177,-196,-214,-232,-250,-268,-285
	dc.w	-303,-320,-337,-354,-370,-387,-403,-419,-434,-450,-465,-480,-494,-509,-523,-536
	dc.w	-550,-563,-575,-588,-600,-611,-622,-633,-644,-654,-664,-673,-682,-690,-698,-706
	dc.w	-713,-720,-726,-732,-738,-743,-747,-751,-755,-758,-761,-763,-765,-767,-767,-768
	dc.w	-768,-767,-767,-765,-763,-761,-758,-755,-751,-747,-743,-738,-732,-726,-720,-713
	dc.w	-706,-698,-690,-682,-673,-664,-654,-644,-633,-622,-611,-600,-588,-575,-563,-550
	dc.w	-536,-523,-509,-494,-480,-465,-450,-434,-419,-403,-387,-370,-354,-337,-320,-303
	dc.w	-285,-268,-250,-232,-214,-196,-177,-159,-141,-122,-103,-85,-66,-47,-28,-9
sini_y:						; 256 steps, +-40 pixels
	dc.w	16,47,78,110,141,172,203,234,265,296,326,357,387,416,446,475
	dc.w	504,533,561,589,617,645,671,698,724,750,775,800,824,848,871,894
	dc.w	916,938,959,979,999,1019,1037,1055,1073,1090,1106,1121,1136,1150,1164,1176
	dc.w	1188,1200,1210,1220,1229,1238,1245,1252,1258,1264,1268,1272,1275,1278,1279,1280
	dc.w	1280,1279,1278,1275,1272,1268,1264,1258,1252,1245,1238,1229,1220,1210,1200,1188
	dc.w	1176,1164,1150,1136,1121,1106,1090,1073,1055,1037,1019,999,979,959,938,916
	dc.w	894,871,848,824,800,775,750,724,698,671,645,617,589,561,533,504
	dc.w	475,446,416,387,357,326,296,265,234,203,172,141,110,78,47,16
	dc.w	-16,-47,-78,-110,-141,-172,-203,-234,-265,-296,-326,-357,-387,-416,-446,-475
	dc.w	-504,-533,-561,-589,-617,-645,-671,-698,-724,-750,-775,-800,-824,-848,-871,-894
	dc.w	-916,-938,-959,-979,-999,-1019,-1037,-1055,-1073,-1090,-1106,-1121,-1136,-1150,-1164,-1176
	dc.w	-1188,-1200,-1210,-1220,-1229,-1238,-1245,-1252,-1258,-1264,-1268,-1272,-1275,-1278,-1279,-1280
	dc.w	-1280,-1279,-1278,-1275,-1272,-1268,-1264,-1258,-1252,-1245,-1238,-1229,-1220,-1210,-1200,-1188
	dc.w	-1176,-1164,-1150,-1136,-1121,-1106,-1090,-1073,-1055,-1037,-1019,-999,-979,-959,-938,-916
	dc.w	-894,-871,-848,-824,-800,-775,-750,-724,-698,-671,-645,-617,-589,-561,-533,-504
	dc.w	-475,-446,-416,-387,-356,-326,-296,-265,-234,-203,-172,-141,-110,-78,-47,-16

*----------------------------------------------------------------------------
* How far the logo is: it slides fast first and slows down
*----------------------------------------------------------------------------
logo_liuku:
	dc.w	$0000,$0000,$0014,$0028,$0050,$0064,$008c,$00c8,$0104,$0140,$017c,$01cc,$021c,$026c,$02d0,$0334
	dc.w	$0398,$0410,$0474,$04ec,$0564,$05f0,$0668,$06f4,$0780,$080c,$0898,$0938,$09c4,$0a64,$0b04,$0b90
	dc.w	$0c30,$0cd0,$0d70
logo_loppu:
	ds.w	1760
kuva_logo:
	incbin	"data/part1/logo_out.raw"	; 3520 bytes
	ds.w	1600
kuva_logo2:					; the "Aquarium" logo, 32 pixels wide
	incbin	"data/part1/logo_in.raw"	; 3520 bytes
kupla_iso:					; 32 x 32
	incbin	"data/part1/bubble32.raw"	; 640 bytes
kupla_16:					; 16 x 16
	incbin	"data/part1/bubble16.raw"	; 160 bytes
kupla_8:					; 16 x 8
	incbin	"data/part1/bubble8.raw"	; 80 bytes
kupla_4:					; 16 x 4
	incbin	"data/part1/bubble4.raw"	; 40 bytes
maski_iso:
	incbin	"data/part1/bubble32m.raw"	; 640 bytes
maski_16:
	incbin	"data/part1/bubble16m.raw"	; 160 bytes
maski_8:
	incbin	"data/part1/bubble8m.raw"	; 80 bytes
maski_4:
	incbin	"data/part1/bubble4m.raw"	; 40 bytes

*----------------------------------------------------------------------------
* "CYBERIAD+CARILLON PRESENTS", 320 x 31.  It really is stored as a mirror
* image, and so it is on the screen: peilikuva, tahallaan.
*----------------------------------------------------------------------------
kuva_otsikko:
	incbin	"data/part1/title.raw"		; 1240 bytes
paletit:					; fade in: 16 x 32 colours
	dc.w	$0005,$0006,$0006,$0006,$0005,$0005,$0006,$0005,$0005,$0005,$0005,$0005,$0005,$0005,$0005,$0005
	dc.w	$0005,$0005,$0005,$0005,$0005,$0005,$0005,$0005,$0005,$0005,$0005,$0005,$0006,$0006,$0005,$0005
	dc.w	$0005,$0116,$0116,$0116,$0116,$0105,$0116,$0116,$0115,$0116,$0115,$0115,$0105,$0105,$0105,$0105
	dc.w	$0005,$0005,$0005,$0105,$0105,$0105,$0105,$0005,$0005,$0005,$0005,$0016,$0116,$0116,$0005,$0005
	dc.w	$0005,$0227,$0227,$0226,$0216,$0215,$0226,$0226,$0216,$0216,$0215,$0216,$0215,$0115,$0115,$0105
	dc.w	$0105,$0004,$0004,$0215,$0205,$0105,$0105,$0005,$0005,$0005,$0006,$0016,$0126,$0127,$0105,$0104
	dc.w	$0005,$0337,$0337,$0337,$0326,$0315,$0337,$0336,$0326,$0326,$0325,$0326,$0215,$0215,$0215,$0215
	dc.w	$0114,$0104,$0004,$0315,$0215,$0215,$0204,$0104,$0115,$0015,$0016,$0126,$0227,$0237,$0104,$0104
	dc.w	$0005,$0448,$0448,$0447,$0436,$0425,$0447,$0437,$0436,$0436,$0325,$0326,$0325,$0215,$0315,$0215
	dc.w	$0214,$0104,$0004,$0315,$0315,$0315,$0204,$0104,$0115,$0015,$0016,$0126,$0237,$0248,$0204,$0104
	dc.w	$0005,$0559,$0558,$0548,$0537,$0426,$0558,$0547,$0436,$0436,$0436,$0436,$0425,$0325,$0325,$0314
	dc.w	$0214,$0114,$0103,$0425,$0415,$0314,$0304,$0104,$0114,$0015,$0116,$0137,$0347,$0348,$0204,$0214
	dc.w	$0005,$0669,$0669,$0658,$0647,$0536,$0668,$0657,$0546,$0546,$0536,$0536,$0435,$0325,$0425,$0324
	dc.w	$0314,$0213,$0103,$0525,$0425,$0414,$0304,$0204,$0114,$0015,$0126,$0237,$0348,$0359,$0304,$0213
	dc.w	$0005,$077a,$0779,$0769,$0757,$0636,$0779,$0768,$0656,$0657,$0646,$0646,$0535,$0435,$0535,$0424
	dc.w	$0324,$0213,$0113,$0635,$0525,$0524,$0414,$0204,$0224,$0125,$0126,$0247,$0458,$0469,$0304,$0313
	dc.w	$0005,$088a,$087a,$0879,$0757,$0736,$0879,$0768,$0756,$0757,$0646,$0656,$0635,$0535,$0535,$0424
	dc.w	$0323,$0213,$0112,$0635,$0625,$0524,$0513,$0203,$0224,$0125,$0126,$0247,$0469,$057a,$0303,$0313
	dc.w	$0005,$099b,$098a,$098a,$0868,$0846,$098a,$0878,$0866,$0867,$0756,$0756,$0645,$0535,$0635,$0534
	dc.w	$0423,$0313,$0112,$0735,$0635,$0624,$0513,$0303,$0224,$0125,$0136,$0358,$0569,$058a,$0403,$0313
	dc.w	$0005,$0aab,$0a9b,$0a8a,$0968,$0846,$0a9a,$0989,$0867,$0867,$0856,$0867,$0745,$0644,$0644,$0534
	dc.w	$0423,$0322,$0212,$0845,$0734,$0624,$0613,$0303,$0224,$0125,$0237,$0358,$0579,$068b,$0403,$0422
	dc.w	$0005,$0bbc,$0bab,$0b9a,$0a78,$0956,$0baa,$0a99,$0977,$0977,$0966,$0967,$0855,$0644,$0744,$0634
	dc.w	$0533,$0322,$0211,$0945,$0834,$0734,$0613,$0303,$0334,$0135,$0237,$0368,$068a,$069b,$0503,$0422
	dc.w	$0005,$0ccc,$0cbc,$0cab,$0b88,$0a56,$0cbb,$0b99,$0a87,$0a88,$0966,$0977,$0855,$0744,$0844,$0644
	dc.w	$0533,$0422,$0211,$0945,$0844,$0834,$0713,$0403,$0334,$0135,$0247,$0468,$068a,$07ac,$0503,$0422
	dc.w	$0005,$0ddd,$0dcc,$0dbb,$0c89,$0b66,$0dcb,$0caa,$0b87,$0b88,$0a76,$0a77,$0965,$0754,$0854,$0743
	dc.w	$0633,$0422,$0211,$0a55,$0944,$0833,$0713,$0403,$0333,$0135,$0247,$0479,$079a,$07bc,$0603,$0522
	dc.w	$0005,$0eee,$0edd,$0ecc,$0d99,$0c66,$0edc,$0dba,$0c97,$0c98,$0b76,$0b87,$0a65,$0854,$0954,$0743
	dc.w	$0632,$0421,$0210,$0b55,$0a44,$0933,$0812,$0402,$0333,$0135,$0247,$0479,$07ab,$08cd,$0602,$0521
	dc.w	$0005,$0ffe,$0fed,$0fdc,$0ea9,$0d76,$0fec,$0eca,$0da7,$0da8,$0c86,$0c97,$0b75,$0964,$0a64,$0853
	dc.w	$0742,$0531,$0320,$0c65,$0b54,$0a43,$0922,$0512,$0443,$0245,$0357,$0589,$08bb,$09dd,$0712,$0631
