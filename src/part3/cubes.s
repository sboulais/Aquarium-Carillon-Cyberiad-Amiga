*----------------------------------------------------------------------------
* cubes.s - part 3: cube behind the broken glass, the end / kuutio
* Part 3: the last effect.  A cube (kuutio) turns in front of a window, comes to
* the camera and goes through.  Then we see it behind the BROKEN glass (rikki
* mennyt lasi), and every piece of the glass bends the light a bit differently.
*
* How the glass works: there is a second picture with 3 colours, which tells what
* sort of glass every pixel is.  At the start it is changed to three masks.  Then
* the cube is copied to the screen three times, through the three masks, every
* time from a different line:
*
*   glass 1:  5 lines lower
*   glass 2: 10 lines lower
*   glass 3: straight
*
* Three blits of the bounding box, that is all.
*
* The colours: cube 2 planes, picture of the glass 2 planes.  The 16 colours are
* "side of the cube + light of the glass", so it looks like transparent.
*----------------------------------------------------------------------------

	include	"custom.i"

pisteet_2d	equ	$38270		; corners on the screen: x, y
rivi_taulu	equ	$38a40		; y -> offset
naytto1		equ	$39ca0
naytto2		equ	$40be0
naytto3		equ	$47b20
maski1		equ	$4ea60		; sorts of glass
maski2		equ	$546e0
maski3		equ	$5a360
tyotila_loppu	equ	$5ffe0
LEVEYS		equ	40		; 320 pixels, planes interleaved: 80 bytes per line

	org	$29000


efekti_alku:
	move.w	#$7ff0,CUSTOM+DMACON		; disable DISK+SPRITE+BLITTER+COPPER+BITPLANE+MASTER+BLITHOG
	move.l	#pisteet_2d,a0
	move.l	#tyotila_loppu,a1
	bsr.w	tyhjenna
	move.w	#4,nopeus_x			; speed of the rotation
	move.w	#4,nopeus_y
	move.w	#2,nopeus_z
	move.l	#cop_takana,d0
	move.l	d0,CUSTOM+COP1LC
	move.w	#$87c0,CUSTOM+DMACON		; enable BLITTER+COPPER+BITPLANE+MASTER+BLITHOG
	lea	CUSTOM,a5
	move.l	#$ffffffff,BLTAFWM(a5)
	move.l	#lasi_kuva,lasi_ptr		; picture of the glass
	move.l	#0,d0
	move.l	#80,d1				; 2 planes, 80 bytes per line
	move.l	#$163,d7
	lea	rivi_taulu,a0
.rivit
	move.l	d0,(a0)+
	add.l	d1,d0
	dbf	d7,.rivit
	move.l	#naytto3,tyotaso_ptr
	move.l	#naytto1,naytto_piilo
	move.l	#naytto2,naytto_nakyva
	jsr	tee_maskit			; make the masks
	move.w	#$fb80,kulma_x			; the first angles
	move.w	#$fe80,kulma_y
	move.w	#$fc80,kulma_z
	move.w	#$b98,kuutio_z			; far away
	move.w	#0,sisalla
	andi.w	#$3fe,kulma_x
	andi.w	#$3fe,kulma_y
	andi.w	#$3fe,kulma_z
	jsr	ruutu_edessa
	move.l	#cop_edessa,d0
	move.l	d0,CUSTOM+COP1LC
	move.w	#$100,ruutuja			; 256 frames: only turn

*============================================================================
* SCENE 1: IN FRONT OF THE GLASS / LASIN EDESSA
*============================================================================
.pyori
	jsr	ruutu_edessa
	addi.w	#4,kulma_x
	andi.w	#$3fe,kulma_x
	addi.w	#2,kulma_y
	andi.w	#$3fe,kulma_y
	addi.w	#4,kulma_z
	andi.w	#$3fe,kulma_z
	subi.w	#1,ruutuja
	bne.s	.pyori
; now it comes nearer
	move.w	#-128,kulma_x
	move.w	#128,kulma_y
	move.w	#128,kulma_z
	move.w	#$b98,kuutio_z
	andi.w	#$3fe,kulma_x
	andi.w	#$3fe,kulma_y
	andi.w	#$3fe,kulma_z
	move.w	#0,sisalla
	move.w	#32,ruutuja			; 32 frames
.lahesty
	jsr	ruutu_edessa
	subi.w	#64,kuutio_z
	addi.w	#4,kulma_x
	andi.w	#$3fe,kulma_x
	addi.w	#4,kulma_y
	andi.w	#$3fe,kulma_y
	addi.w	#4,kulma_z
	andi.w	#$3fe,kulma_z
	subi.w	#1,ruutuja
	bne.s	.lahesty
; and hits the camera: 5 frames, we are "inside", all sides are drawn in red
	move.w	#-1,sisalla
	move.w	#0,kulma_x
	move.w	#$100,kulma_y
	move.w	#$100,kulma_z
	move.w	#0,keskipiste
	move.w	#920,kuutio_z
	move.w	#5,ruutuja
.osuma
	jsr	ruutu_edessa
	subi.w	#64,kuutio_z
	andi.w	#$3fe,kulma_x
	andi.w	#$3fe,kulma_y
	andi.w	#$3fe,kulma_z
	subi.w	#1,ruutuja
	bne.s	.osuma
; crash: one red frame, no bitplanes
	bsr.w	odota_ruutu
	move.w	#0,cop_edessa_bplcon0
	move.w	#$b00,CUSTOM+COLOR00		; red
	bsr.w	odota_ruutu
	bsr.w	odota_ruutu
	move.w	#4,nopeus_x			; other speeds
	move.w	#2,nopeus_y
	move.w	#2,nopeus_z
	move.w	#0,sisalla
	bsr.w	tyhjenna_keski
	move.l	tyotaso_ptr,d0
	move.l	naytto_nakyva,tyotaso_ptr
	move.l	d0,naytto_nakyva
	bsr.w	tyhjenna_keski
; clear the screens
	bsr.w	odota_blit
	move.w	#0,BLTCMOD(a5)
	move.w	#0,BLTBMOD(a5)
	move.w	#0,BLTAMOD(a5)
	move.w	#0,BLTDMOD(a5)
	move.l	#$1000000,BLTCON0(a5)		; channels D, D=0 (clear)
	move.l	naytto_piilo,d0
	move.l	d0,BLTDPT(a5)
	move.w	#$8014,BLTSIZE(a5)		; 512 lines x 20 words
	move.w	#-50,keskipiste			; the centre is outside of the cube: it moves on a circle
	move.l	#cop_takana,d0
	move.l	d0,CUSTOM+COP1LC
	move.l	#400,siirto1			; glass 1: 5 lines
	move.l	#800,siirto2			; glass 2: 10 lines
	move.w	#2800,kuutio_z
	move.w	#16,ruutuja			; 16 frames: away from the camera

*============================================================================
* SCENE 2: BEHIND THE BROKEN GLASS / LASIN TAKANA
*============================================================================
.poispain
	addi.w	#25,kuutio_z
	jsr	ruutu_takana
	subi.w	#1,ruutuja
	bne.s	.poispain
	move.w	#240,ruutuja			; 240 frames: the circle gets bigger
.laajenna
	move.w	#3200,kuutio_z
	jsr	ruutu_takana
	addi.w	#4,keskipiste
	subi.w	#1,ruutuja
	bne.s	.laajenna
	move.w	#450,ruutuja			; 450 frames on the circle
.kierra
	move.w	#3200,kuutio_z
	bsr.w	ruutu_takana
	subi.w	#1,ruutuja
	bne.s	.kierra
	move.w	#179,ruutuja			; 179 frames: falls down and out of the screen
.putoa
	move.w	#3200,kuutio_z
	addi.w	#1,keski_y
	bsr.w	ruutu_takana
	subi.w	#1,ruutuja
	bne.s	.putoa
; "THE END": the cube is out of the screen, so its planes are free.
; Now: planes 1 and 2 = glass, planes 3 and 4 = text
	move.w	#$2200,cop_takana_bplcon0
	move.w	#$2200,cop_takana_bplcon02
	move.w	#$2201,cop_takana_bltddat
	move.l	#cop_takana_color01,a0		; colours of the glass
	move.w	#$346,(a0)+
	lea	2(a0),a0
	move.w	#$457,(a0)+
	lea	2(a0),a0
	move.w	#$568,(a0)+
	lea	2(a0),a0
	move.l	lasi_ptr,d0
	move.w	d0,cop_takana_bpl1ptl
	swap	d0
	move.w	d0,cop_takana_bpl1pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_takana_bpl2ptl
	swap	d0
	move.w	d0,cop_takana_bpl2pth
	swap	d0
	move.l	#loppu_kuva,d0			; the text
	move.w	d0,cop_takana_bpl3ptl
	swap	d0
	move.w	d0,cop_takana_bpl3pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_takana_bpl4ptl
	swap	d0
	move.w	d0,cop_takana_bpl4pth
	swap	d0
	move.l	#99,d7				; wait 2 seconds
.odota
	bsr.w	odota_ruutu
	dbf	d7,.odota
	move.l	#cop_takana_color04,a0		; then 12 text colours: orange
	move.l	#$b62,d0
	move.l	#11,d7
.varit
	move.w	d0,(a0)+
	lea	2(a0),a0
	dbf	d7,.varit
	move.w	#$4200,cop_takana_bplcon02	; planes 3 and 4 on, only for the lines of the text
	move.l	#249,d7				; 5 seconds
.odota2
	bsr.w	odota_ruutu
	dbf	d7,.odota2
	bra.w	lopetus				; and the credits will be loaded

*----------------------------------------------------------------------------
* One frame of scene 2: draw, then copy through the glass
*----------------------------------------------------------------------------
ruutu_takana:
	btst.b	#0,CUSTOM+VPOSR+1
	beq.s	ruutu_takana
.alue2
	btst.b	#0,CUSTOM+VPOSR+1
	bne.s	.alue2
	move.w	nopeus_x,d0
	add.w	d0,kulma_x
	andi.w	#$3fe,kulma_x
	move.w	nopeus_y,d0
	add.w	d0,kulma_y
	andi.w	#$3fe,kulma_y
	move.w	nopeus_z,d0
	add.w	d0,kulma_z
	andi.w	#$3fe,kulma_z
	bsr.w	vaihda_naytto_takana		; double buffer
	move.w	#$400,DMACON(a5)		; blitter nasty off: the CPU has work to do
	bsr.w	tyhjenna_laatikko		; clear the old place
	bsr.w	kierra_pisteet			; turn the points
	bsr.w	laske_rajat			; limits
	bsr.w	piirra_sivut			; lines
	move.w	#$8400,DMACON(a5)		; enable BLITHOG
	bsr.w	tayta				; fill
	bsr.w	lasin_lapi			; copy through the glass
	bsr.w	valot_takana			; light
	rts

*----------------------------------------------------------------------------
* One frame of scene 1
*----------------------------------------------------------------------------
ruutu_edessa:
	btst.b	#0,CUSTOM+VPOSR+1
	beq.s	ruutu_edessa
.alue2
	btst.b	#0,CUSTOM+VPOSR+1
	bne.s	.alue2
	bsr.w	vaihda_naytto_edessa
	move.w	#$400,DMACON(a5)		; disable BLITHOG
	bsr.w	tyhjenna_keski
	bsr.w	kierra_pisteet
	bsr.w	piirra_sivut
	bsr.w	valot_edessa
	bsr.w	laske_rajat
	bsr.w	tayta
	bsr.w	odota_blit
	rts

lopetus:
	move.w	#$7ff0,CUSTOM+DMACON		; everything off
	rts

reset_kone:
	move.l	$4.w,a6				; DEAD CODE: the usual reset
	clr.l	$26(a6)
	move.l	#$fc00d2,VEC_TRAP0.w
	trap	#0
	move.l	#0,d0
	rts

*============================================================================
* LIGHT / VALOT
*
* The hidden side test gives a cross product, and that is the size of the side
* on the screen.  A side that looks at us is big, so it is bright: light for free!
* A table makes a square root out of it, because it looked better.
*
* Sides that are opposite have the same colour number, only one of them can be
* visible: 3 colours are enough for 6 sides.
*============================================================================
valot_takana:
	move.l	#sivun_koot,a0
	move.l	#valo_taulu1,a1
	move.w	(a0),d0
	cmpi.w	#0,(a0)				; back side? then take the other one of the pair
	bge.s	.nakyy1
	move.w	8(a0),d0
.nakyy1
	lsr.w	#5,d0
	lsl.w	#1,d0
	andi.w	#$1ff,d0
	move.w	0(a1,d0.w),valo1
	move.w	2(a0),d0
	cmpi.w	#0,2(a0)
	bge.s	.nakyy2
	move.w	$a(a0),d0
.nakyy2
	lsr.w	#5,d0
	lsl.w	#1,d0
	andi.w	#$1ff,d0
	move.w	0(a1,d0.w),valo2
	move.w	4(a0),d0
	cmpi.w	#0,4(a0)
	bge.s	.nakyy3
	move.w	6(a0),d0
.nakyy3
	lsr.w	#5,d0
	lsl.w	#1,d0
	andi.w	#$1ff,d0
	move.w	0(a1,d0.w),valo3
; 4 lights of the glass * 3 sides.  The two darkest ones are the same
	move.l	#ramppi1,a0
	move.l	#cop_takana_color01,a1
	move.w	valo1,d0
	move.w	valo2,d1
	move.w	valo3,d2
	move.w	0(a0,d0.w),(a1)
	lea	4(a1),a1
	move.w	0(a0,d1.w),(a1)
	lea	4(a1),a1
	move.w	0(a0,d2.w),(a1)
	move.l	#cop_takana_color05,a1
	move.w	0(a0,d0.w),(a1)
	lea	4(a1),a1
	move.w	0(a0,d1.w),(a1)
	lea	4(a1),a1
	move.w	0(a0,d2.w),(a1)
; the brighter spots of the glass have their own colour ramps
	move.l	#ramppi2,a0
	move.l	#cop_takana_color09,a1
	move.w	0(a0,d0.w),(a1)
	lea	4(a1),a1
	move.w	0(a0,d1.w),(a1)
	lea	4(a1),a1
	move.w	0(a0,d2.w),(a1)
	move.l	#ramppi3,a0
	move.l	#cop_takana_color13,a1
	move.w	0(a0,d0.w),(a1)
	lea	4(a1),a1
	move.w	0(a0,d1.w),(a1)
	lea	4(a1),a1
	move.w	0(a0,d2.w),(a1)
	rts

valot_edessa:
	cmpi.w	#-1,sisalla
	beq.w	kaikki_punaisiksi
	move.l	#sivun_koot,a0
	move.l	#valo_taulu2,a1
	move.w	(a0),d0
	cmpi.w	#0,(a0)
	bge.s	.nakyy1
	move.w	8(a0),d0
.nakyy1
	lsr.w	#6,d0
	lsl.w	#1,d0
	andi.w	#$3ff,d0
	move.w	0(a1,d0.w),valo1
	move.w	2(a0),d0
	cmpi.w	#0,2(a0)
	bge.s	.nakyy2
	move.w	$a(a0),d0
.nakyy2
	lsr.w	#6,d0
	lsl.w	#1,d0
	andi.w	#$3ff,d0
	move.w	0(a1,d0.w),valo2
	move.w	4(a0),d0
	cmpi.w	#0,4(a0)
	bge.s	.nakyy3
	move.w	6(a0),d0
.nakyy3
	lsr.w	#6,d0
	lsl.w	#1,d0
	andi.w	#$3ff,d0
	move.w	0(a1,d0.w),valo3
	move.l	#ramppi_punainen,a0		; only red. 4 times the same: the glass does not shine through
	move.l	#cop_edessa_color04,a1
	move.w	valo1,d0
	move.w	0(a0,d0.w),(a1)
	lea	4(a1),a1
	move.w	0(a0,d0.w),(a1)
	lea	4(a1),a1
	move.w	0(a0,d0.w),(a1)
	lea	4(a1),a1
	move.w	0(a0,d0.w),(a1)
	lea	4(a1),a1
	move.w	valo2,d0
	move.w	0(a0,d0.w),(a1)
	lea	4(a1),a1
	move.w	0(a0,d0.w),(a1)
	lea	4(a1),a1
	move.w	0(a0,d0.w),(a1)
	lea	4(a1),a1
	move.w	0(a0,d0.w),(a1)
	lea	4(a1),a1
	move.w	valo3,d0
	move.w	0(a0,d0.w),(a1)
	lea	4(a1),a1
	move.w	0(a0,d0.w),(a1)
	lea	4(a1),a1
	move.w	0(a0,d0.w),(a1)
	lea	4(a1),a1
	move.w	0(a0,d0.w),(a1)
	lea	4(a1),a1
	rts

kaikki_punaisiksi:
	move.l	#cop_edessa_color04,a1
	move.w	#$f00,(a1)
	lea	4(a1),a1
	move.w	#$f00,(a1)
	lea	4(a1),a1
	move.w	#$f00,(a1)
	lea	4(a1),a1
	move.w	#$f00,(a1)
	lea	4(a1),a1
	move.w	#$f00,(a1)
	lea	4(a1),a1
	move.w	#$f00,(a1)
	lea	4(a1),a1
	move.w	#$f00,(a1)
	lea	4(a1),a1
	move.w	#$f00,(a1)
	lea	4(a1),a1
	move.w	#$f00,(a1)
	lea	4(a1),a1
	move.w	#$f00,(a1)
	lea	4(a1),a1
	move.w	#$f00,(a1)
	lea	4(a1),a1
	move.w	#$f00,(a1)
	lea	4(a1),a1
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
	bsr.w	odota_blit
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
* Make the three masks from the map of the glass (two planes = 3 sorts).
* All masks are stored twice: the cube has two interleaved planes.
*----------------------------------------------------------------------------
tee_maskit:
	bsr.w	odota_blit
	move.w	#LEVEYS,BLTCMOD(a5)
	move.w	#LEVEYS,BLTBMOD(a5)
	move.w	#LEVEYS,BLTAMOD(a5)
	move.w	#LEVEYS,BLTDMOD(a5)
	move.l	#$fca0000,BLTCON0(a5)		; D = A or C (with A = B)
	move.l	#maski1,BLTCPT(a5)		; mask 1 = plane 1 (sorts 1 and 3)
	move.l	#maski1,BLTDPT(a5)
	move.l	#lasi_kartta,BLTBPT(a5)
	move.l	#lasi_kartta,BLTAPT(a5)
	move.w	#$8014,BLTSIZE(a5)		; 512 lines x 20 words
	bsr.w	odota_blit
	move.l	#maski1+40,BLTCPT(a5)
	move.l	#maski1+40,BLTDPT(a5)
	move.l	#lasi_kartta,BLTBPT(a5)
	move.l	#lasi_kartta,BLTAPT(a5)
	move.w	#$8014,BLTSIZE(a5)		; 512 lines x 20 words
	bsr.w	odota_blit
	move.l	#maski2,BLTCPT(a5)		; mask 2 = plane 2...
	move.l	#maski2,BLTDPT(a5)
	move.l	#lasi_kartta+40,BLTBPT(a5)
	move.l	#lasi_kartta+40,BLTAPT(a5)
	move.w	#$8014,BLTSIZE(a5)		; 512 lines x 20 words
	bsr.w	odota_blit
	move.l	#maski2+40,BLTCPT(a5)
	move.l	#maski2+40,BLTDPT(a5)
	move.l	#lasi_kartta+40,BLTBPT(a5)
	move.l	#lasi_kartta+40,BLTAPT(a5)
	move.w	#$8014,BLTSIZE(a5)		; 512 lines x 20 words
	bsr.w	odota_blit
	move.l	#$f220000,BLTCON0(a5)		; ...and not plane 1: D = C and not B
	move.l	#maski2,BLTCPT(a5)
	move.l	#maski2,BLTDPT(a5)
	move.l	#lasi_kartta,BLTBPT(a5)
	move.l	#lasi_kartta,BLTAPT(a5)
	move.w	#$8014,BLTSIZE(a5)		; 512 lines x 20 words
	bsr.w	odota_blit
	move.l	#maski2+40,BLTCPT(a5)
	move.l	#maski2+40,BLTDPT(a5)
	move.l	#lasi_kartta,BLTBPT(a5)
	move.l	#lasi_kartta,BLTAPT(a5)
	move.w	#$8014,BLTSIZE(a5)		; 512 lines x 20 words
	bsr.w	odota_blit
	move.l	#$fca0000,BLTCON0(a5)		; mask 3 = plane 1 and plane 2
	move.l	#maski3,BLTCPT(a5)
	move.l	#maski3,BLTDPT(a5)
	move.l	#lasi_kartta,BLTBPT(a5)
	move.l	#lasi_kartta+40,BLTAPT(a5)
	move.w	#$8014,BLTSIZE(a5)		; 512 lines x 20 words
	bsr.w	odota_blit
	move.l	#maski3+40,BLTCPT(a5)
	move.l	#maski3+40,BLTDPT(a5)
	move.l	#lasi_kartta,BLTBPT(a5)
	move.l	#lasi_kartta+40,BLTAPT(a5)
	move.w	#$8014,BLTSIZE(a5)		; 512 lines x 20 words
	bsr.w	odota_blit
	rts

odota_ruutu:
	btst.b	#0,CUSTOM+VPOSR+1
	beq.s	odota_ruutu
.alue2
	btst.b	#0,CUSTOM+VPOSR+1
	bne.s	.alue2
	rts

vaihda_naytto_takana:
	move.w	#LEVEYS,cop_takana_bpl1mod
	move.w	#LEVEYS,cop_takana_bpl2mod
	move.l	naytto_piilo,d0
	move.l	naytto_nakyva,naytto_piilo
	move.l	d0,naytto_nakyva
	move.w	d0,cop_takana_bpl1ptl
	swap	d0
	move.w	d0,cop_takana_bpl1pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_takana_bpl2ptl
	swap	d0
	move.w	d0,cop_takana_bpl2pth
	swap	d0
	move.l	lasi_ptr,d0
	move.w	d0,cop_takana_bpl3ptl
	swap	d0
	move.w	d0,cop_takana_bpl3pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_takana_bpl4ptl
	swap	d0
	move.w	d0,cop_takana_bpl4pth
	swap	d0
	move.w	#$4200,cop_takana_bplcon0	; 4 bitplanes
	rts

vaihda_naytto_edessa:
	move.w	#LEVEYS,cop_edessa_bpl1mod
	move.w	#LEVEYS,cop_edessa_bpl2mod
	move.l	tyotaso_ptr,d0
	move.l	naytto_nakyva,tyotaso_ptr
	move.l	d0,naytto_nakyva
	move.w	d0,cop_edessa_bpl3ptl
	swap	d0
	move.w	d0,cop_edessa_bpl3pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_edessa_bpl4ptl
	swap	d0
	move.w	d0,cop_edessa_bpl4pth
	swap	d0
	move.l	lasi_ptr,d0
	move.w	d0,cop_edessa_bpl1ptl
	swap	d0
	move.w	d0,cop_edessa_bpl1pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_edessa_bpl2ptl
	swap	d0
	move.w	d0,cop_edessa_bpl2pth
	swap	d0
; (sic) 3 planes in the crash, but there is no branch over the next line
	cmpi.w	#-1,sisalla
	bne.s	.nelja
	move.w	#$3200,cop_edessa_bplcon0
.nelja
	move.w	#$4200,cop_edessa_bplcon0
	rts

odota_nappi:
	btst.b	#6,CIAAPRA			; DEAD CODE: wait for the mouse
	bne.s	odota_nappi
	rts

odota_ruutu_vanha:
	btst.b	#0,CUSTOM+VPOSR+1		; DEAD CODE
	beq.s	odota_ruutu_vanha
.alue2
	btst.b	#0,CUSTOM+VPOSR+1
	bne.s	.alue2
	rts

odota_monta:
	btst.b	#0,CUSTOM+VPOSR+1		; DEAD CODE: wait many frames, counter in viive
	beq.s	odota_monta
.alue2
	btst.b	#0,CUSTOM+VPOSR+1
	bne.s	.alue2
	subq.l	#1,viive
	cmpi.l	#0,viive
	bne.w	odota_monta
	rts

odota_blit:
	btst.b	#14,CUSTOM+DMACONR
	bne.s	odota_blit
.loop
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop
	rts

viive_rutiini:
	move.w	muuttuja,d0			; DEAD CODE: the same once more, frames from muuttuja
.ala
	btst.b	#0,5(a5)
	beq.s	.ala
.yla
	btst.b	#0,5(a5)
	bne.s	.yla
	dbf	d0,.ala
	rts

*============================================================================
* ROTATE / KIERRA
*
* First the matrix (9 multiplications less for every point), then all points,
* then the perspective.  x, y and z are 16 bits, sine is 15 bits.
*============================================================================
kierra_pisteet:
	move.w	#-2,pisteita
	lea	sini(pc),a1
	lea	sini+256(pc),a4
	lea	pisteet_2d,a2
	move.w	kulma_x(pc),d5
	move.w	kulma_y(pc),d6
	move.w	kulma_z(pc),d7
; row 1 / rivi 1
	move.w	0(a4,d6.w),d1
	muls.w	0(a4,d7.w),d1
	move.w	0(a1,d7.w),d4
	muls.w	0(a1,d6.w),d4
	add.l	d4,d4
	swap	d4
	muls.w	0(a1,d5.w),d4
	sub.l	d4,d1
	add.l	d1,d1
	swap	d1
	move.w	d1,matriisi
	move.w	0(a4,d5.w),d1
	neg.w	d1
	muls.w	0(a1,d7.w),d1
	add.l	d1,d1
	swap	d1
	move.w	d1,matriisi+2
; row 2 / rivi 2
	move.w	0(a1,d6.w),d1
	muls.w	0(a4,d7.w),d1
	move.w	0(a1,d5.w),d3
	muls.w	0(a1,d7.w),d3
	add.l	d3,d3
	swap	d3
	muls.w	0(a4,d6.w),d3
	add.l	d3,d1
	add.l	d1,d1
	swap	d1
	move.w	d1,matriisi+4
	move.w	0(a1,d7.w),d1
	muls.w	0(a4,d6.w),d1
	move.w	0(a1,d6.w),d3
	muls.w	0(a4,d7.w),d3
	add.l	d3,d3
	swap	d3
	muls.w	0(a1,d5.w),d3
	add.l	d3,d1
	add.l	d1,d1
	swap	d1
	move.w	d1,matriisi+6
	move.w	0(a4,d7.w),d1
	muls.w	0(a4,d5.w),d1
	add.l	d1,d1
	swap	d1
	move.w	d1,matriisi+8
; row 3 / rivi 3
	move.w	0(a1,d6.w),d1
	muls.w	0(a1,d7.w),d1
	move.w	0(a4,d6.w),d3
	muls.w	0(a1,d5.w),d3
	add.l	d3,d3
	swap	d3
	muls.w	0(a4,d7.w),d3
	sub.l	d3,d1
	add.l	d1,d1
	swap	d1
	move.w	d1,matriisi+10
	move.w	0(a1,d6.w),d2
	neg.w	d2
	muls.w	0(a4,d5.w),d2
	add.l	d2,d2
	swap	d2
	move.w	d2,matriisi+12
	move.w	0(a1,d5.w),d1
	move.w	d1,matriisi+14
	move.w	0(a4,d6.w),d1
	muls.w	0(a4,d5.w),d1
	add.l	d1,d1
	swap	d1
	move.w	d1,matriisi+16
; points
	move.l	#kuutio,a4
	lea	$48(a4),a4
	move.w	(a4)+,d7
	addi.w	#1,d7
	lea	matriisi(pc),a1
.piste
	move.w	(a4)+,d0
	add.w	keskipiste,d0			; move the centre of the rotation
	move.w	(a4)+,d1
	move.w	(a4)+,d2
	move.w	d0,d3
	move.w	d1,d4
	move.w	d2,d5
	muls.w	$c(a1),d0
	muls.w	$e(a1),d1
	muls.w	$10(a1),d2
	add.l	d0,d1
	add.l	d1,d2
	add.l	d2,d2
	swap	d2
	move.w	d3,d0
	move.w	d4,d1
	move.w	d5,d6
	muls.w	(a1),d0
	muls.w	2(a1),d1
	muls.w	4(a1),d6
	add.l	d6,d0
	add.l	d0,d1
	add.l	d1,d1
	swap	d1
	muls.w	6(a1),d3
	muls.w	8(a1),d4
	muls.w	$a(a1),d5
	add.l	d3,d4
	add.l	d4,d5
	add.l	d5,d5
	swap	d5
	add.w	kamera(pc),d2			; + distance of the camera
	add.w	kuutio_z,d2			; + distance of the cube
	ext.l	d1
	ext.l	d5
	asl.l	#8,d1				; * 256 / z
	asl.l	#8,d5
	divs.w	d2,d1
	divs.w	d2,d5
	add.w	keski_x,d1			; middle of the screen
	add.w	keski_y,d5
	move.w	d1,(a2)+
	move.w	d5,(a2)+
	addi.w	#1,pisteita
	dbf	d7,.piste
	rts

*----------------------------------------------------------------------------
* DEAD CODE: the older version.  Rotates with three angles one after the other,
* 12 multiplications for every point.  Scale was 280, not 256.
*----------------------------------------------------------------------------
kierra_pisteet_vanha:
	move.w	#-2,pisteita
	move.l	#kuutio,a4
	lea	$48(a4),a4
	move.w	(a4)+,d7
	lea	sini(pc),a1
	lea	sini+256(pc),a6
	lea	pisteet_2d,a2
.piste
	move.w	(a4)+,d0
	asr.w	#2,d0
	move.w	d0,d2
	move.w	(a4)+,d1
	asr.w	#2,d1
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
	asr.w	#2,d1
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
	add.w	kamera(pc),d3			; perspective
	add.w	kuutio_z,d3
	muls.w	#280,d1
	muls.w	#280,d2
	divs.w	d3,d1
	divs.w	d3,d2
	add.w	keski_x,d1
	add.w	keski_y,d2
	move.w	d1,(a2)+
	move.w	d2,(a2)+
	addi.w	#1,pisteita
	dbf	d7,.piste
	rts

*============================================================================
* DRAW THE SIDES / PIIRRA SIVUT
*
* A side = number of lines - 1, colour, corners.  Colour bits tell in which planes
* the lines are drawn.
*============================================================================
piirra_sivut:
	move.l	#sivun_koot,sivu_ptr
	lea	kuutio,a6
	lea	pisteet_2d,a2
	add.l	VPOSR(a6),a6			; list of the sides
	move.w	(a6)+,d6
	move.l	a6,a4
	move.l	a6,a0
.sivu
	move.w	(a6)+,d7
	lea	DMACONR(a6),a6
	move.w	(a6)+,d4
	move.w	(a6),d5
; cross product of the first two lines
	move.w	0(a2,d4.w),d0
	sub.w	0(a2,d5.w),d0
	move.w	2(a2,d4.w),d1
	sub.w	2(a2,d5.w),d1
	move.w	(a6)+,d4
	move.w	(a6),d5
	move.w	0(a2,d4.w),d2
	sub.w	0(a2,d5.w),d2
	move.w	2(a2,d4.w),d3
	sub.w	2(a2,d5.w),d3
	cmpi.w	#-1,sisalla			; "inside" mode: draw everything
	bne.s	.skip
	cmp.l	a4,a0
	beq.w	.piirra
	bra.w	.ohita
.skip
	muls.w	d3,d0
	muls.w	d2,d1
	sub.w	d0,d1
	move.l	sivu_ptr,a5			; keep the size of the side for the lights
	move.w	d1,(a5)+
	move.l	a5,sivu_ptr
	move.l	#$dff000,a5
	cmpi.w	#0,d1				; which way round?
	bge.s	.piirra
.ohita
	add.w	d7,d7				; we see the back of it: next side
	lea	8(a4,d7.w),a4
	move.l	a4,a6
	dbf	d6,.sivu
	rts
.piirra
	lea	2(a4),a4
	move.w	(a4)+,d5
.viiva
	move.w	(a4)+,d4
	move.w	0(a2,d4.w),d0
	move.w	2(a2,d4.w),d1
	move.w	(a4),d4
	move.w	0(a2,d4.w),d2
	move.w	2(a2,d4.w),d3
	btst.l	#0,d5
	beq.w	.taso2
	move.l	tyotaso_ptr,viiva_taso
	bsr.w	piirra_viiva
.taso2
	btst.l	#1,d5
	beq.w	.seuraava
	move.l	tyotaso_ptr,viiva_taso
	addi.l	#LEVEYS,viiva_taso
	bsr.w	piirra_viiva
.seuraava
	dbf	d7,.viiva
	add.l	#2,a4
	move.l	a4,a6
	dbf	d6,.sivu
	rts

*----------------------------------------------------------------------------
* The bounding box of the points
*----------------------------------------------------------------------------
laske_rajat:
	lea	pisteet_2d,a0
	move.w	(a0),d0
	move.w	(a0)+,d1
	move.w	(a0),d2
	move.w	(a0)+,d3
	move.w	pisteita,d4
.piste
	move.w	(a0)+,d5
	cmp.w	d0,d5
	bgt.s	.xmax
	move.w	d5,d0
	bra.s	.y
.xmax
	cmp.w	d1,d5
	blt.s	.y
	move.w	d5,d1
.y
	move.w	(a0)+,d5
	cmp.w	d2,d5
	bgt.s	.ymax
	move.w	d5,d2
	dbf	d4,.piste
	move.w	d0,xmin
	move.w	d1,xmax
	move.w	d2,ymin
	move.w	d3,ymax
	rts
.ymax
	cmp.w	d3,d5
	blt.s	.seuraava
	move.w	d5,d3
.seuraava
	dbf	d4,.piste
	move.w	d0,xmin
	move.w	d1,xmax
	move.w	d2,ymin
	move.w	d3,ymax
	rts

*----------------------------------------------------------------------------
* Fill with the blitter, only the box
*----------------------------------------------------------------------------
tayta:
	move.w	xmin,d0
	move.w	xmax,d1
	move.w	ymin,d2
	move.w	ymax,d3
	subi.w	#16,d0				; round to words
	addi.w	#16,d1
	subq.w	#1,d2
	addq.w	#1,d3
	andi.w	#$fff0,d0
	andi.w	#$fff0,d1
	lsr.w	#3,d0
	lsr.w	#3,d1
	move.w	d0,laatikko_sarake
	neg.w	d0
	add.w	d1,d0
	move.w	#LEVEYS,d5
	sub.w	d0,d5
	move.w	d5,laatikko_modulo
	move.w	d3,d4
	sub.w	d2,d4
	add.w	d4,d4
	lsl.w	#2,d2				; y * 4
	lsl.w	#2,d3
	lea	rivi_taulu,a4
	move.l	0(a4,d2.w),d2			; offset of the first and the last line
	move.l	0(a4,d3.w),d3
	move.l	d2,laatikko_rivi
	bsr.w	odota_blit
	move.w	d5,BLTCMOD(a5)
	move.w	d5,BLTBMOD(a5)
	move.w	d5,BLTAMOD(a5)
	move.w	d5,BLTDMOD(a5)
	move.l	#$9f00012,BLTCON0(a5)		; descending, exclusive fill
	move.l	tyotaso_ptr,a4
	add.l	d3,a4
	add.w	d1,a4
	move.l	a4,BLTAPT(a5)
	move.l	a4,BLTDPT(a5)
	lsl.w	#6,d4
	lsr.w	#1,d0
	add.w	d0,d4
	move.w	d4,laatikko_koko		; keep the size: the copy and the next clear need it
	move.w	d4,BLTSIZE(a5)
	rts

*----------------------------------------------------------------------------
* Clear the box of the last frame
*----------------------------------------------------------------------------
tyhjenna_laatikko:
	bsr.w	odota_blit
	move.l	laatikko_rivi,vanha_rivi
	move.w	laatikko_koko,vanha_koko
	move.w	laatikko_sarake,vanha_sarake
	move.w	laatikko_modulo,vanha_modulo
	cmpi.w	#$5000,vanha_rivi		; too low? (sic) then clear everything
	ble.s	.laatikko
	bra.w	tyhjenna_keski
.laatikko
	move.w	vanha_modulo,BLTCMOD(a5)
	move.w	vanha_modulo,BLTBMOD(a5)
	move.w	vanha_modulo,BLTAMOD(a5)
	move.w	vanha_modulo,BLTDMOD(a5)
	move.l	#$1000000,BLTCON0(a5)		; channels D, D=0 (clear)
	move.l	tyotaso_ptr,d0
	add.l	vanha_rivi,d0
	add.w	vanha_sarake,d0
	move.l	d0,BLTDPT(a5)
	move.w	vanha_koko,BLTSIZE(a5)
	rts

tyhjenna_keski:
	bsr.w	odota_blit			; clear the middle of the screen, 256 x 256
	move.w	#8,BLTCMOD(a5)
	move.w	#8,BLTBMOD(a5)
	move.w	#8,BLTAMOD(a5)
	move.w	#8,BLTDMOD(a5)
	move.l	#$1000000,BLTCON0(a5)		; channels D, D=0 (clear)
	move.l	tyotaso_ptr,d0
	addi.l	#4,d0
	move.l	d0,BLTDPT(a5)
	move.w	#$8010,BLTSIZE(a5)		; 512 lines x 16 words
	rts

*============================================================================
* THROUGH THE GLASS / LASIN LAPI
*
* D = cube and mask (first), D = mask ? cube : D (then the others).
*============================================================================
lasin_lapi:
	bsr.w	odota_blit
	cmpi.w	#$100,ymin			; out of the screen
	ble.s	.sort1
	rts
.sort1
	move.l	laatikko_rivi,d0
	add.w	laatikko_sarake,d0
	subi.l	#$322,d0			; start 10 lines and 1 word earlier...
	move.w	laatikko_modulo,d1
	subi.w	#4,d1
	move.w	d1,BLTCMOD(a5)
	move.w	d1,BLTBMOD(a5)
	move.w	d1,BLTAMOD(a5)
	move.w	d1,BLTDMOD(a5)
	move.w	laatikko_koko,d1
	addi.l	#$d02,d1			; ...and take 52 lines and 2 words more: this clears the old picture, too
	move.l	d0,a0
	move.l	d0,a4
	add.l	tyotaso_ptr,a4
	add.l	naytto_piilo,d0
	move.l	#$dc00000,BLTCON0(a5)		; D = A and B
	move.l	d0,BLTCPT(a5)
	move.l	d0,BLTDPT(a5)
	sub.l	siirto1,a4			; glass 1
	move.l	a4,BLTBPT(a5)
	add.l	#maski1,a0
	move.l	a0,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
; glass 2: 10 lines
	move.l	laatikko_rivi,d0
	add.w	laatikko_sarake,d0
	move.l	d0,a0
	move.l	d0,a4
	add.l	tyotaso_ptr,a4
	add.l	naytto_piilo,d0
	move.w	laatikko_koko,d1
	addi.w	#$600,d1			; 24 lines more
	bsr.w	odota_blit
	move.w	laatikko_modulo,BLTCMOD(a5)
	move.w	laatikko_modulo,BLTBMOD(a5)
	move.w	laatikko_modulo,BLTAMOD(a5)
	move.w	laatikko_modulo,BLTDMOD(a5)
	move.l	#$fca0000,BLTCON0(a5)		; D = mask ? B : C
	move.l	d0,BLTCPT(a5)
	move.l	d0,BLTDPT(a5)
	sub.l	siirto2,a4
	move.l	a4,BLTBPT(a5)
	add.l	#maski2,a0
	move.l	a0,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
; glass 3: no change
	add.l	siirto2,a4
	sub.l	#maski2,a0
	bsr.w	odota_blit
	move.l	#$fca0000,BLTCON0(a5)		; channels ABCD, D=AB OR (NOT A)C
	move.l	d0,BLTCPT(a5)
	move.l	d0,BLTDPT(a5)
	move.l	a4,BLTBPT(a5)
	add.l	#maski3,a0
	move.l	a0,BLTAPT(a5)
	move.w	d1,BLTSIZE(a5)
	bsr.w	odota_blit
	rts

*----------------------------------------------------------------------------
* Line for the fill, one pixel per row.  d0,d1 - d2,d3, always drawn upwards.
*----------------------------------------------------------------------------
piirra_viiva:
	movem.l	d0-d7/a0-a6,-(sp)
	move.l	viiva_taso,a3
	cmp.w	d1,d3
	beq.w	.loppu
	bge.s	.alaspain
	exg	d0,d2
	exg	d1,d3
.alaspain
	subq.w	#1,d3
	moveq	#15,d4				; first pixel in the word
	and.w	d2,d4
	sub.w	d3,d1
	lea	rivi_taulu,a2
	lsl.w	#2,d3
	move.l	0(a2,d3.w),d3
; which octant? (d1 is always negative here, so half of this is never used)
	sub.w	d2,d0
	blt.s	.vasen
	tst.w	d1
	blt.s	.ylos1
	cmp.w	d0,d1
	bge.s	.okt1
	moveq	#17,d6
	bra.s	.valmis
.okt1
	moveq	#1,d6
	exg	d1,d0
	bra.s	.valmis
.ylos1
	neg.w	d1
	cmp.w	d0,d1
	bge.s	.okt2
	moveq	#25,d6
	bra.s	.valmis
.okt2
	moveq	#5,d6
	exg	d1,d0
	bra.s	.valmis
.vasen
	neg.w	d0
	tst.w	d1
	blt.s	.ylos2
	cmp.w	d0,d1
	bge.s	.okt3
	moveq	#21,d6
	bra.s	.valmis
.okt3
	moveq	#9,d5				; BUG: d5 should be d6. Never used, so nobody noticed
	exg	d1,d0
	bra.s	.valmis
.okt4
	moveq	#13,d6
	exg	d1,d0
	bra.s	.valmis
.ylos2
	neg.w	d1
	cmp.w	d0,d1
	bge.s	.okt4
	moveq	#29,d6
.valmis
	add.w	d1,d1
	asr.w	#3,d2
	ext.l	d2
	add.l	d2,d3
	move.w	d1,a4
	sub.w	d0,a4
	ori.w	#$40,d6
	swap	d4
	asr.l	#4,d4
	ori.w	#$b4a,d4			; D = A xor C (for the fill)
	swap	d6
	move.w	d4,d6
	swap	d6
	bset.l	#1,d6				; one dot per row
	add.l	d3,a3
	move.w	a4,d4
	sub.w	d0,d4
	addq.w	#1,d0
	asl.w	#6,d0
	addq.w	#2,d0
.wblit
	btst.b	#14,DMACONR(a5)
	btst.b	#14,DMACONR(a5)
	bne.s	.wblit
	move.w	d1,BLTBMOD(a5)
	move.w	d4,BLTAMOD(a5)
	move.w	#$50,BLTCMOD(a5)
	move.l	d6,BLTCON0(a5)
	move.w	a4,BLTAPTL(a5)
	move.l	a3,BLTCPT(a5)
	move.l	a3,BLTDPT(a5)
	move.l	#$ffff8000,BLTBDAT(a5)
	move.w	d0,BLTSIZE(a5)
.loppu
	movem.l	(sp)+,d0-d7/a0-a6
	rts
cop_takana:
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
	dc.w	COLOR00,$0235
	dc.w	COLOR01
cop_takana_color01:
	dc.w	$0c06
	dc.w	COLOR02,$0905
	dc.w	COLOR03,$0504
	dc.w	COLOR04
cop_takana_color04:
	dc.w	$0346
	dc.w	COLOR05
cop_takana_color05:
	dc.w	$0c06
	dc.w	COLOR06,$0905
	dc.w	COLOR07,$0504
	dc.w	COLOR08,$0457
	dc.w	COLOR09
cop_takana_color09:
	dc.w	$0d06
	dc.w	COLOR10,$0a05
	dc.w	COLOR11,$0504
	dc.w	COLOR12,$0568
	dc.w	COLOR13
cop_takana_color13:
	dc.w	$0e06
	dc.w	COLOR14,$0b05
	dc.w	COLOR15,$0504
	dc.w	BPL1MOD
cop_takana_bpl1mod:
	dc.w	$0000
	dc.w	BPL2MOD
cop_takana_bpl2mod:
	dc.w	$0000
	dc.w	$1901,$fffe			; wait line 25
	dc.w	BPL1PTH
cop_takana_bpl1pth:
	dc.w	$0000
	dc.w	BPL1PTL
cop_takana_bpl1ptl:
	dc.w	$0000
	dc.w	BPL2PTH
cop_takana_bpl2pth:
	dc.w	$0000
	dc.w	BPL2PTL
cop_takana_bpl2ptl:
	dc.w	$0000
	dc.w	BPL3PTH
cop_takana_bpl3pth:
	dc.w	$0000
	dc.w	BPL3PTL
cop_takana_bpl3ptl:
	dc.w	$0000
	dc.w	BPL4PTH
cop_takana_bpl4pth:
	dc.w	$0000
	dc.w	BPL4PTL
cop_takana_bpl4ptl:
	dc.w	$0000
	dc.w	$2001,$fffe			; wait line 32
	dc.w	BPLCON0
cop_takana_bplcon0:
	dc.w	$0000
cop_takana_bltddat:
	dc.w	$ffff,$fffe			; end of list
	dc.w	$9501,$fffe			; wait line 149
	dc.w	BPLCON0
cop_takana_bplcon02:
	dc.w	$4200
	dc.w	$aa01,$fffe			; wait line 170
	dc.w	BPLCON0,$2200			; 2 bitplanes
	dc.w	$ffff,$fffe			; end of list
cop_edessa:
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
	dc.w	COLOR00,$0235
	dc.w	COLOR01,$0346
	dc.w	COLOR02,$0457
	dc.w	COLOR03,$0568
	dc.w	COLOR04
cop_edessa_color04:
	dc.w	$0f00
	dc.w	COLOR05,$0f00
	dc.w	COLOR06,$0f00
	dc.w	COLOR07,$0f00
	dc.w	COLOR08,$0b00
	dc.w	COLOR09,$0b00
	dc.w	COLOR10,$0b00
	dc.w	COLOR11,$0b00
	dc.w	COLOR12,$0800
	dc.w	COLOR13,$0800
	dc.w	COLOR14,$0800
	dc.w	COLOR15,$0800
	dc.w	BPL1MOD
cop_edessa_bpl1mod:
	dc.w	$0000
	dc.w	BPL2MOD
cop_edessa_bpl2mod:
	dc.w	$0000
	dc.w	$1901,$fffe			; wait line 25
	dc.w	BPL1PTH
cop_edessa_bpl1pth:
	dc.w	$0000
	dc.w	BPL1PTL
cop_edessa_bpl1ptl:
	dc.w	$0000
	dc.w	BPL2PTH
cop_edessa_bpl2pth:
	dc.w	$0000
	dc.w	BPL2PTL
cop_edessa_bpl2ptl:
	dc.w	$0000
	dc.w	BPL3PTH
cop_edessa_bpl3pth:
	dc.w	$0000
	dc.w	BPL3PTL
cop_edessa_bpl3ptl:
	dc.w	$0000
	dc.w	BPL4PTH
cop_edessa_bpl4pth:
	dc.w	$0000
	dc.w	BPL4PTL
cop_edessa_bpl4ptl:
	dc.w	$0000
	dc.w	$2001,$fffe			; wait line 32
	dc.w	BPLCON0
cop_edessa_bplcon0:
	dc.w	$0000
	dc.w	$ffff
	dc.w	$fffe
nopeus_x:
	dc.w	$0000
	dc.w	$0000
nopeus_y:
	dc.w	$0000
	dc.w	$0000
nopeus_z:
	dc.w	$0000
	dc.w	$0000
sivu_ptr:
	dc.l	$00000000
sisalla:					; -1 = draw all the sides (the hit)
	dc.w	$0000
	dc.w	$0000
keskipiste:					; radius of the circle
	dc.w	$0000
	dc.w	$0000
siirto1:					; bend of glass 1, bytes
	dc.l	$00000000
siirto2:					; bend of glass 2
	dc.l	$00000000
	dc.w	$007c,$0052,$00c4,$009a		; DEAD: left from something
lasi_ptr:
	dc.l	$00000000
ruutuja:
	dc.w	$0000
	dc.w	$0000,$0000,$0000,$0000,$0000
tyotaso_ptr:					; here the cube is drawn
	dc.l	$00000000
naytto_piilo:
	dc.l	$00000000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000
xmin:
	dc.w	$0000
xmax:
	dc.w	$0000
ymin:
	dc.w	$0000
ymax:
	dc.w	$0000
laatikko_rivi:					; offset of the first line
	dc.l	$00000000
laatikko_koko:					; BLTSIZE
	dc.w	$4016
vanha_rivi:					; the same from the last frame
	dc.l	$00000000
vanha_koko:
	dc.w	$4016
laatikko_sarake:
	dc.w	$0000
	dc.w	$0000
vanha_sarake:
	dc.w	$0000
	dc.w	$0000
laatikko_modulo:
	dc.w	$0000
	dc.w	$0000
vanha_modulo:
	dc.w	$0000
	dc.w	$0000
viiva_taso:
	dc.l	$00000000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000
viive:
	dc.l	$00000000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000
muuttuja:
	dc.w	$0000
	dc.w	$0000,$0000,$0000,$0000,$0000
dosname:					; DEAD
	dc.b	"dos.library"
	dc.b	$00
	dc.w	$0000,$0006,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000
gfxname:					; DEAD
	dc.b	"graphics.library"
	dc.w	$0000,$0000,$0000
pisteita:					; points - 2
	dc.w	$0000
	dc.w	$0000
kamera:
	dc.w	$012c
keski_x:
	dc.w	$00a0
keski_y:
	dc.w	$0080
kuutio_z:
	dc.w	$0294
kulma_x:
	dc.w	$0000
kulma_y:
	dc.w	$0000
kulma_z:
	dc.w	$0000
matriisi:
	dc.w	$0000,$0000,$0000
	dc.w	$0000,$0000,$0000
	dc.w	$0000,$0000,$0000
naytto_nakyva:
	dc.l	$00000000

*----------------------------------------------------------------------------
* DEAD DATA: BLTCON0 and 1 for a cookie cut (D = A ? B : C) and for erasing (D = C and
* not B), 16 shifts.  Some object on the glass was left out.
*----------------------------------------------------------------------------
kuorinta:
	dc.l	$0fca0000,$1fca1000,$2fca2000,$3fca3000
	dc.l	$4fca4000,$5fca5000,$6fca6000,$7fca7000
	dc.l	$8fca8000,$9fca9000,$afcaa000,$bfcab000
	dc.l	$cfcac000,$dfcad000,$efcae000,$ffcaf000
pyyhinta:
	dc.l	$0f220000,$1f221000,$2f222000,$3f223000
	dc.l	$4f224000,$5f225000,$6f226000,$7f227000
	dc.l	$8f228000,$9f229000,$af22a000,$bf22b000
	dc.l	$cf22c000,$df22d000,$ef22e000,$ff22f000
sivun_koot:					; size of the 6 sides on the screen, with sign
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000

*----------------------------------------------------------------------------
* size / 32 -> brightness * 2, something like a square root
*----------------------------------------------------------------------------
valo_taulu1:
	dc.w	$0000,$0002,$0002,$0004,$0004,$0006,$0006,$0008,$0008,$000a,$000a,$000a,$000c,$000c,$000c,$000e
	dc.w	$000e,$000e,$000e,$0010,$0010,$0010,$0010,$0012,$0012,$0012,$0012,$0012,$0014,$0014,$0014,$0014
	dc.w	$0014,$0016,$0016,$0016,$0016,$0016,$0016,$0018,$0018,$0018,$0018,$0018,$0018,$0018,$001a,$001a
	dc.w	$001a,$001a,$001a,$001a,$001a,$001a,$001c,$001c,$001c,$001c,$001c,$001c,$001c,$001c,$001c,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
valo_taulu2:
	dc.w	$0000,$0002,$0002,$0004,$0004,$0006,$0006,$0008,$0008,$000a,$000a,$000a,$000c,$000c,$000c,$000e
	dc.w	$000e,$000e,$000e,$0010,$0010,$0010,$0010,$0012,$0012,$0012,$0012,$0012,$0014,$0014,$0014,$0014
	dc.w	$0014,$0016,$0016,$0016,$0016,$0016,$0016,$0018,$0018,$0018,$0018,$0018,$0018,$0018,$001a,$001a
	dc.w	$001a,$001a,$001a,$001a,$001a,$001a,$001c,$001c,$001c,$001c,$001c,$001c,$001c,$001c,$001c,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
	dc.w	$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e,$001e
ramppi_punainen:
	dc.w	$0000,$0100,$0200,$0300,$0400,$0500,$0600,$0700
	dc.w	$0800,$0900,$0a00,$0b00,$0c00,$0d00,$0e00,$0f00
ramppi1:
	dc.w	$0504,$0504,$0604,$0604,$0704,$0704,$0805,$0805
	dc.w	$0905,$0905,$0a05,$0a05,$0b06,$0b06,$0c06,$0c06
	dc.w	$0c06,$0c06,$0c06,$0c06,$0c06,$0c06,$0c06,$0c06
	dc.w	$0c06,$0c06,$0c06,$0c06
ramppi2:
	dc.w	$0604,$0604,$0704,$0704,$0805,$0805,$0905,$0905
	dc.w	$0a05,$0a05,$0b06,$0b06,$0c06,$0c06,$0d06,$0d06
	dc.w	$0d06,$0d06,$0d06,$0d06,$0d06,$0d06,$0d06,$0d06
	dc.w	$0d06,$0d06,$0d06
ramppi3:
	dc.w	$0704,$0704,$0805,$0805,$0905,$0905,$0a05,$0a05
	dc.w	$0b06,$0b06,$0c06,$0c06,$0d06,$0d06,$0e06,$0e06
	dc.w	$0e06,$0e06,$0e06,$0e06,$0e06,$0e06,$0e06,$0e06
	dc.w	$0e06
valo1:
	dc.w	$0000
valo2:
	dc.w	$0000
valo3:
	dc.w	$0000

*----------------------------------------------------------------------------
* The cube.  First the size and where the sides are, then something from an other
* program (fill patterns?), then points and sides.
*----------------------------------------------------------------------------
kuutio:
	dc.l	$000000d2,$0000007a
	dc.w	$0000,$0f00,$00f0,$000f,$0f0f,$00ff,$0ff0,$0fff	; DEAD
	dc.w	$0002,$0004,$0006,$0008,$000a,$000c,$000e,$000f
	dc.w	$0020,$0040,$0060,$0080,$00a0,$00c0,$00e0,$00f0
	dc.w	$0222,$0444,$0666,$0888,$0aaa,$0ccc,$0eee,$0f0f
kuution_pisteet:				; 8 points
	dc.w	$0007
	dc.w	300,300,300
	dc.w	-300,300,300
	dc.w	300,-300,300
	dc.w	-300,-300,300
	dc.w	300,300,-300
	dc.w	-300,300,-300
	dc.w	300,-300,-300
	dc.w	-300,-300,-300
kuution_sivut:					; 6 sides
	dc.w	$0005
	dc.w	$0003,$0001,$0018,$0010,$0000,$0008,$0018	; lines - 1, colour, corner * 4 ...
	dc.w	$0003,$0002,$000c,$0008,$0000,$0004,$000c
	dc.w	$0003,$0003,$0014,$0004,$0000,$0010,$0014
	dc.w	$0003,$0003,$001c,$0018,$0008,$000c,$001c
	dc.w	$0003,$0001,$001c,$000c,$0004,$0014,$001c
	dc.w	$0003,$0002,$001c,$0014,$0010,$0018,$001c
	dc.w	$0000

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
lasi_kuva:					; 320 x 356 (256 used), 2 planes
	incbin	"data/part3/glass.raw"		; 28480 bytes
loppu_kuva:					; 320 x 22, 2 planes
	incbin	"data/part3/the_end.raw"	; 1760 bytes
lasi_kartta:					; sorts of glass, 320 x 256, 2 planes
	incbin	"data/part3/glass_map.raw"	; 20480 bytes
