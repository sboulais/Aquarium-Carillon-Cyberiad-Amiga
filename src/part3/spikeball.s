*----------------------------------------------------------------------------
* spikeball.s - part 3: the spiky ball / piikkipallo
* Part 3: a ball grows spikes in time with the music (piikkipallo), seven times.
*
* The morph engine again; the beginning is the same as in part2/plusminus.s and
* is explained there.  New in this version: every point is divided by the
* distance, so the shape can come closer and go away.
*----------------------------------------------------------------------------

	include	"custom.i"

kehykset	equ	$2ab14		; all the ready made frames
lisa_b		equ	$431b4		; how many points to add after each point of shape B
lisa_a		equ	$43984		; the same for shape A
pisteet_a	equ	$44154		; shape A with all its points
pisteet_b	equ	$450f4		; shape B, the same number of points
pisteet_c	equ	$46094		; one frame between them
kehys_lista	equ	$47034		; pointers to the frames
rivi_taulu	equ	$47fd4		; line -> offset
pisteet_2d	equ	$4854c		; points on the screen
naytto1		equ	$488c4
naytto2		equ	$4ba70
tyotila_loppu	equ	$4ef0a
LISTAN_LOPPU	equ	$e5f6		; -6666 as a word...
LISTAN_LOPPU_L	equ	$ffffe5f6	; ...and as a long word
LEVEYS		equ	44		; 352 pixels, overscan
XMAX		equ	351
YMAX		equ	287

	org	$29000


efekti_alku:
	bra.w	alku

*----------------------------------------------------------------------------
* From, to, number of frames between.
*----------------------------------------------------------------------------
morph_taulu:
	dc.l	muoto_01,muoto_02,$0000000a
	dc.l	muoto_03,muoto_04,$00000014
	dc.l	$ffffe5f6
muoto_01:
	dc.w	-2,-66,1,-2,-52,1,3,-52,1
	dc.w	10,-51,1,16,-49,1,19,-47,1
	dc.w	25,-60,1,29,-57,1,22,-45,1
	dc.w	24,-44,1,29,-40,1,33,-36,1
	dc.w	36,-32,1,38,-29,1,49,-35,1
	dc.w	52,-31,1,40,-25,1,42,-20,1
	dc.w	44,-14,1,44,-4,1,56,-4,1
	dc.w	56,1,1,44,1,1,44,11,1
	dc.w	42,17,1,40,22,1,52,28,1
	dc.w	49,32,1,38,26,1,36,29,1
	dc.w	33,33,1,29,37,1,24,41,1
	dc.w	22,42,1,29,54,1,25,57,1
	dc.w	19,44,1,16,46,1,10,48,1
	dc.w	3,49,1,-2,49,1,-2,63,1
	dc.w	-6,63,1,-6,49,1,-11,49,1
	dc.w	-18,48,1,-24,46,1,-27,44,1
	dc.w	-33,57,1,-37,54,1,-30,42,1
	dc.w	-32,41,1,-37,37,1,-41,33,1
	dc.w	-44,29,1,-46,26,1,-57,32,1
	dc.w	-60,28,1,-48,22,1,-50,17,1
	dc.w	-52,11,1,-52,1,1,-64,1,1
	dc.w	-64,-4,1,-52,-4,1,-52,-14,1
	dc.w	-50,-20,1,-48,-25,1,-60,-31,1
	dc.w	-57,-35,1,-46,-29,1,-44,-32,1
	dc.w	-41,-36,1,-37,-40,1,-32,-44,1
	dc.w	-30,-45,1,-37,-57,1,-33,-60,1
	dc.w	-27,-47,1,-24,-49,1,-18,-51,1
	dc.w	-11,-52,1,-6,-52,1,-6,-66,1
	dc.w	-6666
muoto_02:
	dc.w	29,-57,1,22,-45,1,24,-44,1
	dc.w	29,-40,1,33,-36,1,36,-32,1
	dc.w	38,-29,1,49,-35,1,52,-31,1
	dc.w	40,-25,1,42,-20,1,44,-14,1
	dc.w	44,-4,1,56,-4,1,56,1,1
	dc.w	44,1,1,44,11,1,42,17,1
	dc.w	40,22,1,52,28,1,49,32,1
	dc.w	38,26,1,36,29,1,33,33,1
	dc.w	29,37,1,24,41,1,22,42,1
	dc.w	29,54,1,25,57,1,19,44,1
	dc.w	16,46,1,10,48,1,3,49,1
	dc.w	-2,49,1,-2,63,1,-6,63,1
	dc.w	-6,49,1,-11,49,1,-18,48,1
	dc.w	-24,46,1,-27,44,1,-33,57,1
	dc.w	-37,54,1,-30,42,1,-32,41,1
	dc.w	-37,37,1,-41,33,1,-44,29,1
	dc.w	-46,26,1,-57,32,1,-60,28,1
	dc.w	-48,22,1,-50,17,1,-52,11,1
	dc.w	-52,1,1,-64,1,1,-64,-4,1
	dc.w	-52,-4,1,-52,-14,1,-50,-20,1
	dc.w	-48,-25,1,-60,-31,1,-57,-35,1
	dc.w	-46,-29,1,-44,-32,1,-41,-36,1
	dc.w	-37,-40,1,-32,-44,1,-30,-45,1
	dc.w	-37,-57,1,-33,-60,1,-27,-47,1
	dc.w	-24,-49,1,-18,-51,1,-11,-52,1
	dc.w	-6,-52,1,-6,-66,1,-2,-66,1
	dc.w	-2,-52,1,3,-52,1,10,-51,1
	dc.w	16,-49,1,19,-47,1,25,-60,1
	dc.w	-6666
muoto_03:
	dc.w	2,-47,1,22,-38,1,33,-27,1
	dc.w	40,-10,1,40,7,1,36,19,1
	dc.w	22,35,1,13,41,1,2,44,1
	dc.w	-9,44,1,-35,30,1,-40,24,1
	dc.w	-45,14,1,-47,7,1,-47,-10,1
	dc.w	-45,-17,1,-35,-33,1,-20,-44,1
	dc.w	-9,-47,1,-6666
muoto_04:
	dc.w	33,-27,1,40,-10,1,40,7,1
	dc.w	36,19,1,22,35,1,13,41,1
	dc.w	2,44,1,-9,44,1,-35,30,1
	dc.w	-40,24,1,-45,14,1,-47,7,1
	dc.w	-47,-10,1,-45,-17,1,-35,-33,1
	dc.w	-20,-44,1,-9,-47,1,2,-47,1
	dc.w	22,-38,1,-6666
	dc.w	$0000
etaisyys:					; distance
	dc.w	$1068

alku:
	bsr.w	odota_vbl
	move.w	#$8240,CUSTOM+DMACON		; enable BLITTER+MASTER
	lea	CUSTOM,a5
	move.l	#$ffffffff,BLTAFWM(a5)
	bsr.w	odota_blit
	move.l	#kehykset,a0
	move.l	#tyotila_loppu,a1
	bsr.w	tyhjenna
	bsr.w	odota_blit
	move.l	#naytto1,naytto_piilo
	move.l	#naytto2,naytto_nakyva
	move.l	#kehykset,kehys_ptr
	move.l	#kehys_lista,kehys_lista_ptr
	sub.l	a0,a0
	move.l	#$15d,d7
	lea	rivi_taulu,a1			; line offsets for the line drawer
.loop
	move.l	a0,(a1)+
	lea	LEVEYS(a0),a0
	dbf	d7,.loop
	move.l	#morph_taulu,morph_ptr

*============================================================================
* MORPH ENGINE, FIRST HALF: PREPARE THE FRAMES / LASKETAAN KEHYKSET VALMIIKSI
*
* Count the key points of both shapes.  They must match.
*============================================================================
morph_seuraava:
	move.l	morph_ptr,a1
	cmpi.l	#LISTAN_LOPPU_L,(a1)
	beq.w	lopetus
	move.l	(a1)+,a0			; shape A
	move.l	#0,d0
.laske_a
	cmpi.w	#LISTAN_LOPPU,(a0)
	beq.s	.b
	lea	4(a0),a0
	cmpi.w	#1,(a0)+
	bne.s	.a_ei
	addi.l	#1,d0
.a_ei
	bra.s	.laske_a
.b
	move.l	(a1)+,a2			; shape B
	move.l	#0,d1
.laske_b
	cmpi.w	#LISTAN_LOPPU,(a2)
	beq.s	.vertaa
	lea	4(a2),a2
	cmpi.w	#1,(a2)+
	bne.s	.b_ei
	addi.l	#1,d1
.b_ei
	bra.s	.laske_b
.vertaa
	cmp.l	d0,d1
	beq.s	.ok
; different number of key points: my data is wrong.  Red screen and out.
	move.w	#$f00,CUSTOM+COLOR00
	bsr.w	odota_vbl
	bsr.w	odota_vbl
	bra.w	lopetus
.ok
	move.l	d0,segmentteja
; a last point that is no key point closes the shape with one more segment
	cmpi.w	#0,-2(a2)
	bne.s	.b_loppu
	addi.l	#1,segmentteja
	bra.s	.eka
.b_loppu
	cmpi.w	#0,-2(a0)
	bne.s	.eka
	addi.l	#1,segmentteja
.eka
; does the shape start with a key point?
	move.l	#0,eka_avain
	move.l	morph_ptr,a0
	move.l	(a0),a1
	cmpi.w	#0,4(a1)
	beq.s	.eka_b
	move.l	#1,eka_avain
.eka_b
	move.l	morph_ptr,a0
	move.l	4(a0),a1
	cmpi.w	#0,4(a1)
	beq.s	.nollaa
	move.l	#1,eka_avain
.nollaa
	move.l	#lisa_b,a0
.nolla_a
	move.l	#0,(a0)+
	cmp.l	#lisa_a,a0
	bne.s	.nolla_a
	move.l	#lisa_a,a0
.nolla_b
	move.l	#0,(a0)+
	cmp.l	#pisteet_a,a0
	bne.s	.nolla_b
	move.l	morph_ptr,a0
	move.l	(a0)+,a1
	move.l	(a0)+,a2

*----------------------------------------------------------------------------
* Go through the segments (from one key point to the next) and count the points
* in between.  The shape with fewer points gets the difference as extra points,
* spread with 8 bit fixed point, like Bresenham's line.
*----------------------------------------------------------------------------
segmentti:
	move.l	a1,a4
	move.l	a2,a5
	move.l	#0,d0
.laske_a
	cmpi.w	#LISTAN_LOPPU,(a1)
	beq.s	.b
	lea	4(a1),a1
	cmpi.w	#0,(a1)+
	bne.s	.b
	addi.l	#1,d0
	bra.s	.laske_a
.b
	move.l	#0,d1
.laske_b
	cmpi.w	#LISTAN_LOPPU,(a2)
	beq.s	.vertaa
	lea	4(a2),a2
	cmpi.w	#0,(a2)+
	bne.s	.vertaa
	addi.l	#1,d1
	bra.s	.laske_b
.vertaa
	cmp.l	d0,d1
	beq.w	seuraava_segmentti		; same number already: nothing to add
	move.l	morph_ptr,a0
	sub.l	(a0)+,a4			; offset in the shape...
	sub.l	(a0),a5
	move.l	a4,d2
	divs.w	#6,d2				; ...divided by 6 = number of the point
	ext.l	d2
	move.l	d2,a4
	move.l	a5,d2
	divs.w	#6,d2
	ext.l	d2
	move.l	d2,a5
	cmp.l	d0,d1
	bge.s	.a_puuttuu
	exg	d0,d1				; B has fewer points
	move.l	#lisa_b,a3
	add.l	a5,a3
	sub.l	eka_avain,a3
	move.l	#0,d2
	sub.l	d0,d1
	asl.l	#8,d0				; step = points * 256 / (difference + 1)
	addi.l	#1,d1
	divs.w	d1,d0
	subi.l	#1,d1
	ext.l	d0
.jaa_b
	add.l	d0,d2
	move.l	d2,d3
	asr.l	#8,d3
	addi.b	#1,0(a3,d3.w)			; one more point here
	subi.l	#1,d1
	bne.s	.jaa_b
	bra.w	seuraava_segmentti
.a_puuttuu
	move.l	#lisa_a,a3
	add.l	a4,a3
	sub.l	eka_avain,a3
	move.l	#0,d2
	sub.l	d0,d1
	asl.l	#8,d0
	addi.l	#1,d1
	divs.w	d1,d0
	subi.l	#1,d1
	ext.l	d0
.jaa_a
	add.l	d0,d2
	move.l	d2,d3
	asr.l	#8,d3
	addi.b	#1,0(a3,d3.w)
	subi.l	#1,d1
	bne.s	.jaa_a

seuraava_segmentti:
	move.l	#1,eka_avain
	subi.l	#1,segmentteja
	bne.w	segmentti

*----------------------------------------------------------------------------
* Now make the new point lists.  An extra point is put on the line between its
* neighbours, again with 8 bit fixed point.
*----------------------------------------------------------------------------
tee_pisteet_a:
	move.l	morph_ptr,a0
	move.l	(a0)+,a4
	move.l	#pisteet_a,a5
	move.l	#lisa_a,a3
.piste
	cmpi.w	#LISTAN_LOPPU,(a4)
	beq.w	tee_pisteet_b
	cmpi.b	#0,(a3)				; extra points after this one?
	beq.s	.suora
	move.w	(a4),(a5)+
	move.w	2(a4),(a5)+
	moveq	#0,d4
	move.b	(a3)+,d4
	ext.w	d4
	move.w	(a4)+,d0
	move.w	(a4)+,d1
	lea	2(a4),a4
	move.w	(a4),d2
	move.w	2(a4),d3
	cmpi.w	#LISTAN_LOPPU,(a4)
	bne.s	.jaa
	move.l	morph_ptr,a0			; last point: the next one is the first
	move.l	(a0),a0
	move.w	(a0)+,d2
	move.w	(a0)+,d3
.jaa
	sub.w	d0,d2
	sub.w	d1,d3
	ext.l	d2
	ext.l	d3
	asl.l	#8,d2
	asl.l	#8,d3
	addi.w	#1,d4
	divs.w	d4,d2
	divs.w	d4,d3
	subi.w	#1,d4
	ext.l	d2
	ext.l	d3
	moveq	#0,d5
	moveq	#0,d6
.lisaa
	add.l	d2,d5
	move.l	d5,d7
	asr.l	#8,d7
	add.w	d0,d7
	move.w	d7,(a5)+
	add.l	d3,d6
	move.l	d6,d7
	asr.l	#8,d7
	add.w	d1,d7
	move.w	d7,(a5)+
	subi.w	#1,d4
	bne.w	.lisaa
	bra.w	.piste
.suora
	move.w	(a4)+,(a5)+
	move.w	(a4)+,(a5)+
	lea	2(a4),a4
	lea	1(a3),a3
	bra.w	.piste

tee_pisteet_b:
	move.w	#LISTAN_LOPPU,(a5)+
	move.l	morph_ptr,a0
	move.l	4(a0),a4
	move.l	#pisteet_b,a5
	move.l	#lisa_b,a3
.piste
	cmpi.w	#LISTAN_LOPPU,(a4)
	beq.w	valmis_kehys
	cmpi.b	#0,(a3)
	beq.s	.suora
	move.w	(a4),(a5)+
	move.w	2(a4),(a5)+
	moveq	#0,d4
	move.b	(a3)+,d4
	ext.w	d4
	move.w	(a4)+,d0
	move.w	(a4)+,d1
	lea	2(a4),a4
	move.w	(a4),d2
	move.w	2(a4),d3
	cmpi.w	#LISTAN_LOPPU,(a4)
	bne.s	.jaa
	move.l	morph_ptr,a0
	move.l	4(a0),a0
	move.w	(a0)+,d2
	move.w	(a0)+,d3
.jaa
	sub.w	d0,d2
	sub.w	d1,d3
	addi.w	#1,d2				; rounding: not done in the other half
	addi.w	#1,d3
	ext.l	d2
	ext.l	d3
	asl.l	#8,d2
	asl.l	#8,d3
	addi.w	#1,d4
	divs.w	d4,d2
	divs.w	d4,d3
	subi.w	#1,d4
	ext.l	d2
	ext.l	d3
	moveq	#0,d5
	moveq	#0,d6
.lisaa
	add.l	d2,d5
	move.l	d5,d7
	asr.l	#8,d7
	add.w	d0,d7
	move.w	d7,(a5)+
	add.l	d3,d6
	move.l	d6,d7
	asr.l	#8,d7
	add.w	d1,d7
	move.w	d7,(a5)+
	subi.w	#1,d4
	bne.w	.lisaa
	bra.w	.piste
.suora
	move.w	(a4)+,(a5)+
	move.w	(a4)+,(a5)+
	lea	2(a4),a4
	lea	1(a3),a3
	bra.w	.piste

valmis_kehys:
	move.w	#LISTAN_LOPPU,(a5)+		; first frame = shape A itself
	move.l	kehys_lista_ptr,a0
	move.l	kehys_ptr,(a0)+
	move.l	a0,kehys_lista_ptr
	move.l	#pisteet_a,a0
	bsr.w	talleta_kehys
	move.l	morph_ptr,a0
	move.l	8(a0),d0
	cmpi.l	#0,d0				; no frames between?
	beq.s	viimeinen_kehys
	move.l	d0,d7
	subi.l	#1,d7
	addi.l	#1,d0

*----------------------------------------------------------------------------
* The frames between: A + (B - A) * n / frames
*----------------------------------------------------------------------------
.kehys_alku
	move.l	#1,d1
.kehys
	move.l	#pisteet_a,a0
	move.l	#pisteet_b,a1
	move.l	#pisteet_c,a2
.laske
	cmpi.w	#LISTAN_LOPPU,(a0)
	beq.s	.kehys_valmis
	move.w	(a0)+,d2
	move.w	(a1)+,d3
	sub.w	d2,d3
	muls.w	d1,d3
	divs.w	d0,d3
	add.w	d3,d2
	move.w	d2,(a2)+
	bra.s	.laske
.kehys_valmis
	addi.w	#1,d1
	move.w	#LISTAN_LOPPU,(a2)+
	move.l	kehys_lista_ptr,a0
	move.l	kehys_ptr,(a0)+
	move.l	a0,kehys_lista_ptr
	move.l	#pisteet_c,a0
	bsr.w	talleta_kehys
	dbf	d7,.kehys

viimeinen_kehys:
	move.l	kehys_lista_ptr,a0		; last frame = shape B
	move.l	kehys_ptr,(a0)+
	move.l	a0,kehys_lista_ptr
	move.l	#pisteet_b,a0
	bsr.w	talleta_kehys
	addi.l	#12,morph_ptr			; next pair of shapes
	move.l	morph_ptr,a0
	move.l	(a0),d0
	cmpi.l	#LISTAN_LOPPU_L,d0
	bne.w	morph_seuraava
	bsr.w	vaihda_naytto
	move.l	#cop_muoto,d0
	move.l	d0,CUSTOM+COP1LC
	move.w	#$87c0,CUSTOM+DMACON		; enable BLITTER+COPPER+BITPLANE+MASTER+BLITHOG
	move.l	kehys_lista_ptr,a0
	move.l	#LISTAN_LOPPU_L,(a0)+		; end marker of the frame list
	move.l	#kehys_lista,kehys_lista_ptr

*============================================================================
* THE SHOW / ITSE ESITYS
*
* Fade in, run the frames 7 times, fade out.
*============================================================================
esitys:
	move.l	#$dff000,a5
; fade in, step by step by hand / valot syttyvat
	bsr.w	odota_vbl
	move.w	#$205,cop_muoto_color00
	bsr.w	odota_vbl
	move.w	#$437,cop_muoto_color00
	bsr.w	odota_vbl
	move.w	#$669,cop_muoto_color00
	bsr.w	odota_vbl
	move.w	#$99c,cop_muoto_color00
	bsr.w	odota_vbl
	move.w	#$ccf,cop_muoto_color00
	bsr.w	odota_vbl
	move.w	#$fff,cop_muoto_color00
	move.l	#oliot,a0			; one object: frame, x, y, angle.  -1 = this one is off
	move.l	#0,(a0)+
	move.w	#0,(a0)+
	move.w	#0,(a0)+
	move.w	#0,(a0)+
	move.l	#-1,(a0)+
	move.w	#0,(a0)+
	move.w	#0,(a0)+
	move.w	#0,(a0)+
	move.l	#etaisyys_taulu,taulu_ptr	; the distance follows a table, all 7 rounds in one go
	move.l	#7,kierroksia			; seven rounds
.kierros
	move.l	#oliot,a0
	move.l	#0,(a0)+
	move.w	#0,(a0)+
	move.w	#0,(a0)+
	move.w	#0,(a0)+
	move.l	#-1,(a0)+
	move.w	#0,(a0)+
	move.w	#0,(a0)+
	move.w	#0,(a0)+
	move.l	#11,ruutuja			; 11 frames in a round
.ruutu
	bsr.w	piirra_ruutu
; new distance: a big number in the table brings the ball nearer
	move.l	taulu_ptr,a0
	move.w	(a0)+,d0
	neg.w	d0
	addi.w	#4200,d0
	move.w	d0,etaisyys
	move.l	a0,taulu_ptr
	addi.l	#4,oliot			; next frame pointer
	subi.l	#1,ruutuja
	bne.w	.ruutu
	subi.l	#1,kierroksia
	bne.w	.kierros
; fade out / valot sammuvat
	bsr.w	odota_vbl
	move.w	#$fff,cop_muoto_color00
	bsr.w	odota_vbl
	move.w	#$ccf,cop_muoto_color00
	bsr.w	odota_vbl
	move.w	#$99c,cop_muoto_color00
	bsr.w	odota_vbl
	move.w	#$669,cop_muoto_color00
	bsr.w	odota_vbl
	move.w	#$437,cop_muoto_color00
	bsr.w	odota_vbl
	move.w	#$205,cop_muoto_color00
	bsr.w	odota_vbl
	move.w	#$180,CUSTOM+DMACON		; bitplanes and copper off
	rts

*----------------------------------------------------------------------------
* Draw one frame / yksi ruutu
*----------------------------------------------------------------------------
piirra_ruutu:
	bsr.w	odota_vbl
	move.l	laatikko_ptr(pc),d0		; swap the bounding boxes together with the screens
	move.l	laatikko_ptr2(pc),d1
	move.l	d1,laatikko_ptr
	move.l	d0,laatikko_ptr2
	move.l	laatikko_ptr(pc),a0
	movem.w	(a0)+,d0-d3			; the box that was drawn two frames ago...
	movem.w	d0-d3,pyyhi_laatikko		; ...will be cleared
	bsr.w	vaihda_naytto
	bsr.w	tyhjenna_laatikko
	move.l	laatikko_ptr,a0
	move.w	#$7530,d0			; new box: min = 30000, max = -1
	moveq	#-1,d1
	move.w	d0,(a0)
	move.w	d0,4(a0)
	move.w	d1,2(a0)
	move.w	d1,6(a0)
	move.l	#oliot,olio_ptr			; go through the objects
.olio
	move.l	olio_ptr,a0
	cmp.l	#etaisyys_taulu,a0
	beq.s	.valmis
	move.l	(a0),d0
	cmpi.l	#-1,d0
	bne.s	.piirra
	addi.l	#10,olio_ptr			; -1: not in use, 10 bytes to the next one
	bra.s	.olio
.piirra
	move.l	(a0)+,kehys_nro
	move.w	(a0)+,olio_x
	move.w	(a0)+,olio_y			; y
	andi.w	#$3fe,(a0)			; angle: only 512 steps, please
	move.w	(a0)+,kulma
	bsr.w	laske_pisteet
	bsr.w	piirra_viivat
	addi.l	#10,olio_ptr
	bra.s	.olio
.valmis
	bsr.w	tayta_laatikko
	bsr.w	odota_blit
	rts

*----------------------------------------------------------------------------
* DEAD CODE: loop until the left mouse button.  From the time when the effect
* was a program of its own.
*----------------------------------------------------------------------------
odota_nappi:
	btst.b	#6,CIAAPRA
	bne.w	piirra_ruutu

lopetus:
	move.w	#$7ff0,CUSTOM+DMACON		; bitplanes, copper, everything off
	rts

reset_kone:
	move.l	$4.w,a6				; DEAD CODE: the usual reset
	clr.l	$26(a6)
	move.l	#$fc00d2,VEC_TRAP0.w
	trap	#0
	move.l	#0,d0
	rts

*----------------------------------------------------------------------------
* DEAD CODE: copy blitter routine, d0 = BLTSIZE
*----------------------------------------------------------------------------
kopioi:
	move.w	#$24,BLTAMOD(a5)
	move.w	#0,BLTBMOD(a5)
	move.w	#0,BLTCMOD(a5)
	move.w	#0,BLTDMOD(a5)
	move.l	#$ffffffff,BLTAFWM(a5)
	move.l	a0,BLTAPT(a5)
	move.l	a1,BLTDPT(a5)
	move.w	d0,BLTSIZE(a5)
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

talleta_kehys:
	move.l	kehys_ptr,a1			; copy the points a0 to the frame store
.loop
	cmpi.w	#LISTAN_LOPPU,(a0)
	beq.s	.loppu
	move.w	(a0)+,(a1)+
	move.w	(a0)+,(a1)+
	bra.s	.loop
.loppu
	move.w	#LISTAN_LOPPU,(a1)+
	move.l	a1,kehys_ptr
	rts

*----------------------------------------------------------------------------
* DEAD CODE: fill the whole screen / tayta koko ruutu
*----------------------------------------------------------------------------
tayta_ruutu:
	bsr.w	odota_blit
	move.l	#$ffffffff,BLTAFWM(a5)
	move.w	#0,BLTCMOD(a5)
	move.w	#0,BLTBMOD(a5)
	move.w	#0,BLTAMOD(a5)
	move.w	#0,BLTDMOD(a5)
	move.l	#$9f00012,BLTCON0(a5)		; channels AD, D=A
	move.l	naytto_piilo,d0
	addi.l	#$2bff,d0
	move.l	d0,BLTAPT(a5)
	move.l	d0,BLTDPT(a5)
	move.w	#$4014,BLTSIZE(a5)		; 256 lines x 20 words
	rts

tyhjenna_ruutu:
	bsr.w	odota_blit			; DEAD CODE: and clear it
	move.l	#$ffffffff,BLTAFWM(a5)
	move.w	#0,BLTCMOD(a5)
	move.w	#0,BLTBMOD(a5)
	move.w	#0,BLTAMOD(a5)
	move.w	#0,BLTDMOD(a5)
	move.l	#$1000000,BLTCON0(a5)		; channels D, D=0 (clear)
	move.l	naytto_piilo,d0
	move.l	d0,BLTDPT(a5)
	move.w	#$4014,BLTSIZE(a5)		; 256 lines x 20 words
	rts

*----------------------------------------------------------------------------
* Points of the frame -> screen.  This version has the perspective: 2048 * x /
* distance.  Clip, and keep the bounding box up to date.
*
* The rotation has been taken out here, too, only the registers are still
* loaded for it.  And look at the second add: y of the object goes to x!
* Nobody noticed, because y is always 0 / ei haittaa, y on aina nolla.
*----------------------------------------------------------------------------
laske_pisteet:
	move.l	#kehys_lista,a4
	add.l	kehys_nro,a4
	move.l	(a4),a4
	lea	sini,a1
	lea	kosini,a6
	lea	pisteet_2d,a2
	move.w	etaisyys,d6
	move.l	laatikko_ptr,a0
.piste
	move.w	(a4)+,d0
	add.w	olio_x,d0
	move.w	d0,d2
	move.w	(a4)+,d1
	add.w	olio_y,d0			; (sic) should be d1
	move.w	d1,d3				; and what is d3 for?
	move.w	d1,d2
	ext.l	d0
	ext.l	d2
	asl.l	#8,d0				; * 2048
	asl.l	#8,d2
	asl.l	#3,d0
	asl.l	#3,d2
	divs.w	d6,d0				; / distance = perspective
	divs.w	d6,d2
	add.w	keski_x,d0			; from the middle of the screen
	add.w	keski_y,d2
; poor man's clipping: outside points are pressed against the border
	cmpi.w	#0,d0
	bge.s	.x_ok
	move.w	#0,d0
.x_ok
	cmpi.w	#0,d2
	bge.s	.y_ok
	move.w	#0,d2
.y_ok
	cmpi.w	#XMAX,d0
	blt.s	.x_ok2
	move.w	#XMAX,d0
.x_ok2
	cmpi.w	#YMAX,d2
	blt.s	.y_ok2
	move.w	#YMAX,d2
.y_ok2
	move.w	d0,(a2)+
	move.w	d2,(a2)+
	cmp.w	(a0)+,d0			; xmin?
	bge.s	.xmax
	move.w	d0,-2(a0)
.xmax
	cmp.w	(a0)+,d0
	ble.s	.ymin
	move.w	d0,-2(a0)
.ymin
	cmp.w	(a0)+,d2
	bge.s	.ymax
	move.w	d2,-2(a0)
.ymax
	cmp.w	(a0),d2
	ble.s	.seuraava
	move.w	d2,(a0)
.seuraava
	subq.l	#6,a0
	cmpi.w	#LISTAN_LOPPU,(a4)
	bne.w	.piste
	move.w	#LISTAN_LOPPU,(a2)
	rts

*----------------------------------------------------------------------------
* Draw the outline / piirra aariviivat
*----------------------------------------------------------------------------
piirra_viivat:
	move.l	#pisteet_2d,a0
	move.l	#rivi_taulu,a4
	lea	CUSTOM+DMACONR,a6		; a6 = CUSTOM + 2: the busy bit can be tested with btst #6,(a6)
	bsr.w	odota_blit
	move.l	#$ffff8000,BLTBDAT-DMACONR(a6)	; both words at once: solid line, one pixel pen
	move.w	#LEVEYS,BLTDMOD-DMACONR(a6)
	move.w	#LEVEYS,BLTCMOD-DMACONR(a6)
	move.l	#$ffffffff,BLTAFWM-DMACONR(a6)
.viiva
	cmpi.w	#LISTAN_LOPPU,4(a0)
	beq.s	.viimeinen
	movem.w	(a0)+,d0-d1
	movem.w	(a0),d2-d3
	move.l	#1,d7
	bsr.w	viiva
	bra.s	.viiva
.viimeinen
	movem.w	(a0)+,d0-d1			; last line: back to the first point
	move.l	#pisteet_2d,a0
	movem.w	(a0),d2-d3
	move.l	#1,d7
	bsr.w	viiva
	rts

*----------------------------------------------------------------------------
* Line from d0,d1 to d2,d3 for the area filler: always downwards, only one
* pixel on every line, and XOR.  a4 = line offsets.
*----------------------------------------------------------------------------
viiva:
	cmp.w	d3,d1
	bls.s	.alas
	exg	d0,d2
	exg	d1,d3
.alas
	sub.w	d1,d3
	beq.w	.ei_mitaan			; horizontal: the filler does not want it / vaakaviivat pois
	moveq	#0,d4
	sub.w	d0,d2
	bpl.s	.oikea
	addq.w	#4,d4
	neg.w	d2
.oikea
	cmp.w	d3,d2
	bhi.s	.jyrkka
	addq.w	#2,d4
	exg	d2,d3
.jyrkka
	moveq	#15,d6
	and.w	d0,d6				; x and 15 = first pixel
	ror.w	#4,d6
	addi.w	#$b4a,d6			; XOR minterm $4a, channels A, C, D
	lsr.w	#3,d0
	ext.l	d0
	lsl.w	#2,d1
	add.l	0(a4,d1.w),d0
	add.l	naytto_piilo,d0
	move.w	d2,d5
	lsl.w	#6,d5
	addq.w	#2,d5				; length and width 2
	add.w	d3,d3				; 2 * dy
	move.w	d3,d1
	sub.w	d2,d3
	bhi.s	.wblit
	addq.w	#8,d4
	subq.w	#2,d3
	subq.w	#2,d1
.wblit
	btst.b	#6,(a6)
	bne.s	.wblit
	move.w	oktantit(pc,d4.w),BLTCON1-DMACONR(a6)
	move.w	d3,BLTAPTL-DMACONR(a6)
	sub.w	d2,d3
	swap	d1
	move.w	d3,d1
	move.l	d1,BLTBMOD-DMACONR(a6)
	move.w	d6,BLTCON0-DMACONR(a6)
	move.l	d0,BLTCPT-DMACONR(a6)		; pointers C and A...
	move.l	d0,BLTDPT-DMACONR(a6)
	move.w	d5,BLTSIZE-DMACONR(a6)
.ei_mitaan
	rts
oktantit:					; BLTCON1 for the eight octants, bit 1 = one pixel per line
	dc.w	$0013,$0003,$0017,$000b,$0053,$0043,$0057,$004b

vaihda_naytto:
	move.w	#4,cop_muoto_bpl1mod
	move.w	#4,cop_muoto_bpl2mod
	move.l	naytto_piilo,d0
	move.l	naytto_nakyva,naytto_piilo
	move.l	d0,naytto_nakyva
	addi.l	#$2c2,d0			; 16 lines down
	move.w	d0,cop_muoto_bpl1ptl
	swap	d0
	move.w	d0,cop_muoto_bpl1pth
	swap	d0
	move.w	#$1200,cop_muoto_bplcon0
	rts

odota_blit:
	btst.b	#14,CUSTOM+DMACONR
.loop
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop
	rts

odota_vbl:
	btst.b	#5,CUSTOM+INTREQR+1		; wait for the vertical blank bit
	beq.w	odota_vbl
	move.w	#$20,CUSTOM+INTREQ		; and clear it
	rts

odota_ruutu:
	btst.b	#0,CUSTOM+VPOSR+1		; DEAD CODE: the other way to wait
	beq.s	odota_vbl
.ylos
	btst.b	#0,CUSTOM+VPOSR+1
	bne.s	.ylos
	rts

*----------------------------------------------------------------------------
* Clear the old box / pyyhi vanha laatikko pois.
* The same four tests are done before the clear and before the fill, because an
* empty box is still 30000,-1.
*----------------------------------------------------------------------------
tyhjenna_laatikko:
	lea	pyyhi_laatikko,a1
	cmpi.w	#0,2(a1)
	bge.s	.testi2
	rts
.testi2
	cmpi.w	#15,6(a1)
	bge.s	.testi3
	rts
.testi3
	cmpi.w	#XMAX,(a1)
	blt.s	.testi4
	rts
.testi4
	cmpi.w	#$10f,4(a1)
	blt.s	.tyhjenna
	rts
.tyhjenna
	move.l	naytto_piilo,a0
	move.w	#LEVEYS,d0
	mulu.w	4(a1),d0
	add.l	d0,a0
	move.w	6(a1),d7
	sub.w	4(a1),d7
	addi.w	#3,d7
	move.w	d7,d0
	lsl.w	#6,d7
	move.w	(a1),d0
	lsr.w	#3,d0
	add.w	d0,a0
	move.w	2(a1),d0
	sub.w	(a1),d0
	lsr.w	#4,d0
	addq.w	#2,d0
	or.w	d0,d7
	add.w	d0,d0
	moveq	#44,d1
	sub.w	d0,d1
	move.w	#$400,DMACON(a5)		; no blitter nasty: the CPU can calculate the next points...
.wblit
	btst.b	#6,DMACONR(a5)
	bne.s	.wblit
	move.l	#$1000000,BLTCON0(a5)		; channels D, D=0 (clear)
	move.w	d1,BLTDMOD(a5)
	move.l	a0,BLTDPT(a5)
	move.w	d7,BLTSIZE(a5)
	rts

*----------------------------------------------------------------------------
* Fill the new box.  The filler works backwards, from the last word to the first.
*----------------------------------------------------------------------------
tayta_laatikko:
	move.l	laatikko_ptr(pc),a1
	cmpi.w	#0,2(a1)
	bge.s	.testi2
	rts
.testi2
	cmpi.w	#15,6(a1)
	bge.s	.testi3
	rts
.testi3
	cmpi.w	#XMAX,(a1)
	blt.s	.testi4
	rts
.testi4
	cmpi.w	#$10f,4(a1)
	blt.s	.tayta
	rts
.tayta
	move.l	naytto_piilo,a0
	move.w	#LEVEYS,d0
	mulu.w	6(a1),d0
	lea	$58(a0,d0.l),a0
	move.w	6(a1),d7
	sub.w	4(a1),d7
	addi.w	#3,d7
	move.w	d7,d0
	lsl.w	#6,d7
	move.w	2(a1),d0
	lsr.w	#3,d0
	add.w	d0,a0
	move.w	2(a1),d0
	sub.w	(a1),d0
	lsr.w	#4,d0
	addq.w	#2,d0
	or.w	d0,d7
	add.w	d0,d0
	moveq	#44,d1
	sub.w	d0,d1
	move.w	#$8400,DMACON(a5)		; blitter nasty: the CPU has nothing to do now
.wblit
	btst.b	#6,DMACONR(a5)
	bne.s	.wblit
	move.w	#$9f0,BLTCON0(a5)		; channels AD, D=A
	move.w	#$12,BLTCON1(a5)		; descending, exclusive fill
	move.w	d1,BLTAMOD(a5)
	move.w	d1,BLTDMOD(a5)
	move.l	a0,BLTAPT(a5)
	move.l	a0,BLTDPT(a5)
	move.w	d7,BLTSIZE(a5)
	rts
oliot:						; frame offset.l, x, y, angle
	dc.w	$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$000c,$0000,$0000,$0000
etaisyys_taulu:					; how much nearer, for every frame
	dc.w	72,215,358,501,642,782,920,1057,1191,1323
	dc.w	1453,1579,1703,1822,1939,2051,2159,2263,2362,2456
	dc.w	2546,2630,2710,2783,2851,2914,2970,3020,3065,3103
	dc.w	3135,3161,3180,3193,3199,3199,3193,3180,3161,3135
	dc.w	3103,3065,3020,2970,2914,2851,2783,2710,2630,2546
	dc.w	2456,2362,2263,2159,2051,1939,1822,1703,1579,1453
	dc.w	1323,1191,1057,920,782,642,501,358,215,72
	dc.w	27,81,134,188,241,293,345,396,447,496
	dc.w	545,592,638,683,727,769,810,849,886,921
	dc.w	955,986,1016,1044,1069,1093,1114,1133,1149,1164
	dc.w	1176,1185,1192,1197,1200,1200,1197,1192,1185,1176
	dc.w	1164,1149,1133,1114,1093,1069,1044,1016,986,955
	dc.w	921,886,849,810,769,727,683,638,592,545
	dc.w	496,447,396,345,293,241,188,134,81,27
ruutuja:
	dc.l	$00000000
kierroksia:
	dc.l	$00000000
	ds.w	4
kehys_nro:					; frame offset of this object
	dc.l	$00000000
olio_ptr:
	dc.l	$00000000
	dc.l	0
taulu_ptr:					; place in etaisyys_taulu
	dc.l	$00000000
laatikko_ptr:					; box of the hidden screen
	dc.l	laatikko1
laatikko_ptr2:					; box of the other one
	dc.l	laatikko2
laatikko_ptr3:					; a third one: triple buffering was planned
	dc.l	laatikko3
laatikko1:
	dc.w	$0002,$0002,$0002,$0002
laatikko2:
	dc.w	$0002,$0002,$0002,$0002
laatikko3:
	dc.w	$0002,$0002,$0002,$0002
pyyhi_laatikko:					; box to be cleared: xmin, xmax, ymin, ymax
	dc.w	$0000,$0000,$0000,$0000
	ds.w	4
eka_avain:					; 1 = the first point is a key point
	dc.l	$00000000
segmentteja:					; segments left
	dc.l	$00000000
morph_ptr:					; place in morph_taulu
	dc.l	$00000000
kehys_ptr:					; where the next frame is stored
	dc.l	$00000000
kulma:
	dc.w	$0000
	dc.w	$0000
olio_x:
	dc.w	$0000
olio_y:
	dc.w	$0000
keski_x:					; middle of the screen
	dc.w	$00b0
keski_y:
	dc.w	$0090
kehys_lista_ptr:
	dc.l	$00000000
naytto_piilo:
	dc.l	$00000000
naytto_nakyva:
	dc.l	$00000000

*----------------------------------------------------------------------------
* Sine, 512 steps and a quarter more for the cosine: not used here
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
kosini:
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
cop_muoto:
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
cop_muoto_bpl1mod:
	dc.w	$0000
	dc.w	BPL2MOD
cop_muoto_bpl2mod:
	dc.w	$0000
	dc.w	COLOR00
cop_muoto_color00:
	dc.w	$0205
	dc.w	COLOR01,$0000
	dc.w	COLOR02,$0408
	dc.w	COLOR03,$0924
	dc.w	COLOR04,$0000
	dc.w	COLOR05,$0000
	dc.w	COLOR06,$0000
	dc.w	COLOR07,$0000
	dc.w	$2001,$fffe			; wait line 32
	dc.w	BPL1PTH
cop_muoto_bpl1pth:
	dc.w	$0000
	dc.w	BPL1PTL
cop_muoto_bpl1ptl:
	dc.w	$0000
	dc.w	BPL2PTH,$0000
	dc.w	BPL2PTL,$0000
	dc.w	BPL3PTH,$0000
	dc.w	BPL3PTL,$0000
	dc.w	BPL4PTH,$0000
	dc.w	BPL4PTL,$0000
	dc.w	BPL5PTH,$0000
	dc.w	BPL5PTL,$0000
	dc.w	BPL6PTH,$0000
	dc.w	BPL6PTL,$0000
	dc.w	$2c01,$fffe			; wait line 44
	dc.w	BPLCON0
cop_muoto_bplcon0:
	dc.w	$0000
	dc.w	$ffe1,$fffe			; wait line 255
	dc.w	$1b07,$fffe			; wait line 27
	dc.w	DIWSTOP,$2bc1
	dc.w	$ffff,$fffe			; end of list
