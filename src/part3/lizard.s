*----------------------------------------------------------------------------
* lizard.s - part 3: the lizard / lisko
* Part 3: a lizard (lisko) crawls in with a long shadow behind it, falls to four
* pieces, and the pieces become the letters C N C D.
*
* The shapes come from the morph engine, see part2/plusminus.s.  Really new is
* the motion blur (liike-epatarkkuus), and it is the best trick of the demo:
*
* Every pixel of the screen is a 5 bit COUNTER, the bits are the 5 bitplanes.
* There are also the last 14 pictures in a ring buffer, one bitplane each.
* In every frame:
*
*   1. draw the new picture in one bitplane
*   2. ADD it to the counters: a chain of "xor" and "and", like in a real
*      adder, but the blitter does 16 pixels at a time
*   3. SUBTRACT the picture that was added a while ago
*
* So the counter always tells in how many of the last pictures the pixel was
* set, and the palette is a simple ramp.  Here it is the last 13 pictures.  The
* price is one drawing, one copy and 18 small blits (320 x 100), and it would be
* the same for a blur of 31 pictures.
*----------------------------------------------------------------------------

	include	"custom.i"

kehykset	equ	$2bcea		; all the ready made frames
lisa_b		equ	$4438a		; how many points to add after each point of shape B
lisa_a		equ	$44b5a		; the same for shape A
pisteet_a	equ	$4532a		; shape A with all its points
pisteet_b	equ	$462ca		; shape B, the same number of points
pisteet_c	equ	$4726a		; one frame between them
kehys_lista	equ	$4820a		; pointers to the frames
rivi_taulu	equ	$491aa		; line -> offset
pisteet_2d	equ	$49722		; points on the screen
laskurit1	equ	$5b3fa		; the 5 bitplanes of counters, two of them
laskurit2	equ	$6021a
; the carries of the adder / muistibitit
muisti1		equ	$6503a
muisti2		equ	$65fda
muisti3		equ	$66f7a
muisti4		equ	$67f1a
tyotila_loppu	equ	$69e5a
LISTAN_LOPPU	equ	$e5f6		; -6666 as a word...
LISTAN_LOPPU_L	equ	$ffffe5f6	; ...and as a long word
LEVEYS		equ	44		; line of the drawing buffers, 352 pixels
XMAX		equ	351
YMAX		equ	287
KOKO		equ	$1914		; BLTSIZE: 100 lines x 20 words
BLIT_AND	equ	$dc0		; D = A and B, the carry (muistibitti)
BLIT_XOR	equ	$d3c		; D = A xor B, the sum

	org	$29000


efekti_alku:
	bra.w	alku

*----------------------------------------------------------------------------
* From, to, number of frames between.
*----------------------------------------------------------------------------
morph_taulu:
	dc.l	muoto_05,muoto_04,$00000014
	dc.l	muoto_03,muoto_02,$00000014
	dc.l	muoto_02,muoto_01,$00000014
	dc.l	muoto_08,muoto_07,$00000014
	dc.l	muoto_07,muoto_06,$00000014
	dc.l	muoto_11,muoto_10,$00000014
	dc.l	muoto_10,muoto_09,$00000014
	dc.l	muoto_14,muoto_13,$00000014
	dc.l	muoto_13,muoto_12,$00000014
	dc.l	$ffffe5f6
muoto_01:
	dc.w	-85,-28,0,-90,-30,0,-93,-28,0
	dc.w	-93,-24,0,-91,-21,0,-88,-21,0
	dc.w	-86,-24,0,-74,-24,0,-74,-16,0
	dc.w	-89,-16,0,-96,-14,0,-103,-11,0
	dc.w	-108,-6,0,-109,0,0,-108,3,0
	dc.w	-103,8,0,-96,11,0,-89,13,0
	dc.w	-74,13,0,-74,21,0,-86,21,0
	dc.w	-88,19,0,-92,19,0,-94,22,0
	dc.w	-93,25,0,-90,27,0,-85,26,0
	dc.w	-70,26,0,-70,10,0,-80,9,0
	dc.w	-88,7,0,-94,4,0,-98,0,0
	dc.w	-98,-3,0,-94,-7,0,-88,-10,0
	dc.w	-80,-12,0,-70,-12,0,-70,-28,0
	dc.w	-6666
muoto_02:
	dc.w	-85,-28,0,-90,-30,0,-95,-28,0
	dc.w	-96,-23,0,-94,-20,0,-88,-20,0
	dc.w	-85,-23,0,-73,-23,0,-73,-15,0
	dc.w	-85,-15,0,-95,-13,0,-103,-10,0
	dc.w	-108,-5,0,-109,0,0,-108,3,0
	dc.w	-103,8,0,-96,11,0,-89,13,0
	dc.w	-73,13,0,-73,21,0,-86,21,0
	dc.w	-88,18,0,-93,18,0,-96,23,0
	dc.w	-94,27,0,-89,28,0,-85,26,0
	dc.w	-67,26,0,-67,9,0,-71,6,0
	dc.w	-74,5,0,-77,2,0,-78,0,0
	dc.w	-77,-4,0,-74,-6,0,-71,-7,0
	dc.w	-69,-8,0,-67,-11,0,-67,-28,0
	dc.w	-6666
muoto_03:
	dc.w	-81,-29,0,-90,-30,0,-95,-28,0
	dc.w	-95,-22,0,-90,-19,0,-86,-20,0
	dc.w	-85,-23,0,-73,-23,0,-73,-15,0
	dc.w	-85,-15,0,-95,-13,0,-103,-10,0
	dc.w	-108,-5,0,-109,0,0,-108,3,0
	dc.w	-103,8,0,-96,11,0,-89,13,0
	dc.w	-73,13,0,-74,20,0,-83,22,0
	dc.w	-88,18,0,-93,18,0,-97,23,0
	dc.w	-96,28,0,-89,29,0,-85,28,0
	dc.w	-69,28,0,-66,20,0,-65,6,0
	dc.w	-64,3,0,-64,1,0,-64,-3,0
	dc.w	-65,-5,0,-65,-6,0,-65,-7,0
	dc.w	-65,-10,0,-65,-21,0,-68,-28,0
	dc.w	-6666
muoto_04:
	dc.w	-62,0,1,-65,-4,0,-65,-21,0
	dc.w	-69,-28,0,-78,-29,0,-89,-29,0
	dc.w	-92,-30,0,-95,-27,0,-94,-22,0
	dc.w	-90,-19,0,-86,-20,0,-83,-23,0
	dc.w	-72,-23,0,-73,-15,1,-84,-15,0
	dc.w	-91,-13,0,-100,-11,0,-106,-7,0
	dc.w	-108,-1,0,-108,4,0,-102,9,0
	dc.w	-95,12,0,-87,14,0,-72,14,1
	dc.w	-74,20,0,-79,22,0,-83,22,0
	dc.w	-84,22,0,-85,21,0,-86,18,0
	dc.w	-90,18,0,-91,18,0,-95,20,0
	dc.w	-97,24,0,-95,28,0,-91,28,0
	dc.w	-90,29,0,-86,28,0,-75,28,0
	dc.w	-68,28,0,-65,19,0,-65,5,0
	dc.w	-62,1,1,-60,4,0,-59,10,0
	dc.w	-56,15,0,-45,16,0,-33,15,0
	dc.w	-24,11,0,-22,4,0,-20,1,1
	dc.w	-17,6,0,-14,10,0,-9,13,0
	dc.w	1,14,0,12,14,1,12,21,0
	dc.w	9,23,0,2,22,0,0,18,0
	dc.w	-3,18,0,-6,18,0,-10,21,0
	dc.w	-12,24,0,-12,28,0,-8,30,0
	dc.w	-3,28,0,2,28,0,15,29,0
	dc.w	19,23,0,21,9,0,25,1,1
	dc.w	29,2,0,31,8,0,33,12,0
	dc.w	42,14,0,60,14,0,77,10,0
	dc.w	88,6,0,92,4,0,94,-1,0
	dc.w	89,-6,0,88,-6,0,78,-10,0
	dc.w	67,-13,0,58,-14,0,46,-14,0
	dc.w	45,-14,0,38,-14,0,33,-11,0
	dc.w	31,-7,0,30,-4,0,27,-2,1
	dc.w	25,-2,0,22,-7,0,20,-14,0
	dc.w	18,-26,0,12,-29,0,10,-29,0
	dc.w	9,-29,0,1,-29,0,0,-29,0
	dc.w	-2,-29,0,-7,-30,0,-8,-30,0
	dc.w	-10,-30,0,-13,-27,0,-14,-22,0
	dc.w	-10,-20,0,-6,-17,0,-1,-20,0
	dc.w	2,-22,0,11,-22,0,11,-15,1
	dc.w	5,-14,0,-4,-14,0,-13,-12,0
	dc.w	-16,-8,0,-18,-5,0,-20,-1,1
	dc.w	-22,-3,0,-22,-4,0,-23,-10,0
	dc.w	-25,-11,0,-31,-14,0,-41,-15,0
	dc.w	-49,-15,0,-55,-14,0,-58,-11,0
	dc.w	-60,-5,0,-61,-1,1,-6666
muoto_05:
	dc.w	-60,-17,1,-64,-20,0,-69,-27,0
	dc.w	-74,-29,0,-82,-29,0,-91,-29,0
	dc.w	-97,-31,0,-99,-31,0,-98,-27,0
	dc.w	-99,-21,0,-95,-19,0,-92,-17,0
	dc.w	-93,-14,0,-89,-15,0,-84,-22,0
	dc.w	-79,-23,0,-75,-19,0,-76,-19,0
	dc.w	-73,-14,1,-77,-15,0,-83,-14,0
	dc.w	-84,-14,0,-90,-12,0,-97,-10,0
	dc.w	-105,-7,0,-108,-3,0,-108,5,0
	dc.w	-100,8,0,-91,12,0,-82,15,0
	dc.w	-77,14,0,-72,12,1,-75,20,0
	dc.w	-79,22,0,-80,22,0,-85,22,0
	dc.w	-85,21,0,-91,15,0,-91,16,0
	dc.w	-94,19,0,-101,18,0,-98,22,0
	dc.w	-98,21,0,-99,26,0,-102,28,0
	dc.w	-101,31,0,-92,29,0,-78,28,0
	dc.w	-71,29,0,-67,23,0,-68,23,0
	dc.w	-63,19,0,-60,16,1,-51,17,0
	dc.w	-31,19,0,-20,18,1,-10,15,0
	dc.w	-5,14,0,-4,14,0,1,14,0
	dc.w	7,14,1,11,19,0,10,24,0
	dc.w	5,24,0,-3,20,0,-4,20,0
	dc.w	-3,25,0,-7,28,0,-8,28,0
	dc.w	-3,32,0,-5,36,0,0,38,0
	dc.w	5,33,0,19,25,0,22,23,0
	dc.w	24,15,0,26,10,1,37,10,0
	dc.w	48,11,0,67,10,0,95,5,0
	dc.w	109,-1,0,102,-4,0,88,-7,0
	dc.w	69,-11,0,52,-11,0,40,-11,0
	dc.w	31,-10,0,25,-11,1,23,-17,0
	dc.w	22,-24,0,17,-28,0,13,-29,0
	dc.w	12,-29,0,8,-30,0,4,-34,0
	dc.w	1,-37,0,-6,-37,0,-3,-34,0
	dc.w	-4,-31,0,-8,-27,0,-3,-25,0
	dc.w	-4,-22,0,-4,-21,0,-3,-20,0
	dc.w	2,-22,0,6,-25,0,12,-22,0
	dc.w	7,-14,1,-1,-14,0,-6,-15,0
	dc.w	-13,-17,0,-19,-18,1,-27,-18,0
	dc.w	-32,-18,0,-41,-18,0,-42,-18,0
	dc.w	-51,-16,0,-53,-15,1,-56,-15,0
	dc.w	-6666
muoto_06:
	dc.w	-29,-15,0,-33,-15,0,-36,-15,0
	dc.w	-36,0,0,-44,-5,0,-50,-9,0
	dc.w	-55,-12,0,-64,-16,0,-64,-14,0
	dc.w	-64,-8,0,-64,-1,0,-64,8,0
	dc.w	-64,13,0,-54,13,0,-54,-4,0
	dc.w	-45,2,0,-38,6,0,-32,9,0
	dc.w	-25,13,0,-25,9,0,-25,0,0
	dc.w	-25,-6,0,-25,-8,0,-25,-13,0
	dc.w	-25,-15,0,-6666
muoto_07:
	dc.w	-27,-13,0,-31,-14,0,-37,-11,0
	dc.w	-40,-9,0,-45,-9,0,-50,-12,0
	dc.w	-53,-15,0,-57,-16,0,-60,-14,0
	dc.w	-62,-11,0,-64,-3,0,-65,5,0
	dc.w	-61,12,0,-55,13,0,-49,12,0
	dc.w	-46,9,0,-36,9,0,-31,13,0
	dc.w	-26,14,0,-24,11,0,-21,5,0
	dc.w	-21,-2,0,-21,-6,0,-23,-10,0
	dc.w	-24,-12,0,-6666
muoto_08:
	dc.w	-31,-14,0,-40,-15,0,-41,-15,0
	dc.w	-49,-15,0,-55,-14,0,-58,-11,0
	dc.w	-60,-5,0,-60,4,0,-59,10,0
	dc.w	-56,15,0,-45,16,0,-33,15,0
	dc.w	-24,11,0,-22,4,0,-22,-4,0
	dc.w	-23,-10,0,-25,-11,0,-6666
muoto_09:
	dc.w	26,-1,0,26,4,0,26,9,0
	dc.w	26,14,0,38,14,0,52,13,0
	dc.w	62,9,0,68,4,0,69,2,0
	dc.w	70,-1,0,70,-3,0,69,-5,0
	dc.w	66,-8,0,60,-12,0,56,-14,0
	dc.w	52,-15,0,44,-15,0,26,-15,0
	dc.w	26,-10,0,26,-7,0,-6666
muoto_10:
	dc.w	31,-11,0,29,-6,0,29,-2,0
	dc.w	29,2,0,29,7,0,33,12,0
	dc.w	38,14,0,60,14,0,70,9,0
	dc.w	74,6,0,77,4,0,79,0,0
	dc.w	78,-4,0,76,-6,0,74,-8,0
	dc.w	67,-12,0,58,-14,0,52,-15,0
	dc.w	44,-15,0,35,-15,0,-6666
muoto_11:
	dc.w	33,-11,0,31,-7,0,30,-4,0
	dc.w	29,2,0,31,8,0,33,12,0
	dc.w	42,14,0,60,14,0,77,10,0
	dc.w	88,6,0,92,4,0,94,-1,0
	dc.w	89,-6,0,88,-6,0,78,-10,0
	dc.w	67,-13,0,58,-14,0,46,-14,0
	dc.w	45,-14,0,38,-14,0,-6666
muoto_12:
	dc.w	37,-11,0,37,9,0,48,8,0
	dc.w	52,6,0,55,4,0,57,2,0
	dc.w	58,-2,0,56,-5,0,51,-9,0
	dc.w	47,-10,0,41,-11,0,-6666
muoto_13:
	dc.w	46,-5,0,44,-2,0,45,4,0
	dc.w	48,6,0,52,5,0,55,4,0
	dc.w	57,2,0,58,-2,0,56,-5,0
	dc.w	52,-6,0,50,-6,0,-6666
muoto_14:
	dc.w	51,-1,0,52,-1,0,-6666
	dc.w	$0000
etaisyys:
	dc.w	$07d0

alku:
	bsr.w	odota_vbl
	move.w	#$83c0,CUSTOM+DMACON		; enable BLITTER+COPPER+BITPLANE+MASTER
	lea	CUSTOM,a5
	move.l	#$ffffffff,BLTAFWM(a5)
	bsr.w	odota_blit
	move.l	#kehykset,a0
	move.l	#tyotila_loppu,a1
	bsr.w	tyhjenna
	bsr.w	odota_blit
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
; two sets of counters / kaksi laskuritaulua
	move.l	#laskurit2,naytto_piilo
	move.l	#laskurit1,naytto_nakyva
	move.l	#rengas,a0			; first picture of the ring buffer
	move.l	(a0),uusi_kuva
	bsr.w	vaihda_naytto
	move.l	#cop_lisko,d0
	move.l	d0,CUSTOM+COP1LC
	move.l	kehys_lista_ptr,a0
	move.l	#LISTAN_LOPPU_L,(a0)+		; end marker of the frame list
	move.l	#kehys_lista,kehys_lista_ptr

*============================================================================
* THE SHOW / ITSE ESITYS
*
* Send a new pair (ball + sign) from some direction, wait a moment, send the
* next one.  $14c = the frames of the minus sign, $2a0 = the frames of plus.
*============================================================================
esitys_2:
	move.l	#$dff000,a5
; fade in, step by step by hand / valot syttyvat
	bsr.w	odota_vbl

*============================================================================
* THE SHOW / ITSE ESITYS
*
* Five objects: frame.l, x, y, angle.  First only the lizard is there.
*============================================================================
esitys:
	move.l	#oliot,a0
	move.l	#0,(a0)+			; x = 200: outside on the right
	move.w	#200,(a0)+
	move.w	#-100,(a0)+
	move.w	#0,(a0)+
	move.l	#-1,(a0)+
	move.w	#0,(a0)+
	move.w	#-100,(a0)+
	move.w	#0,(a0)+
	move.l	#-1,(a0)+
	move.w	#0,(a0)+
	move.w	#-100,(a0)+
	move.w	#0,(a0)+
	move.l	#-1,(a0)+
	move.w	#0,(a0)+
	move.w	#-100,(a0)+
	move.w	#0,(a0)+
	move.l	#-1,(a0)+
	move.w	#0,(a0)+
	move.w	#-100,(a0)+
	move.w	#0,(a0)+
	move.w	#4000,etaisyys			; far away
	move.l	#99,ruutuja			; 99 frames: the lizard comes in
.sisaan
	bsr.w	piirra_ruutu
	subi.w	#20,etaisyys			; nearer
	subi.w	#2,oliot+4			; and to the left
	subi.l	#1,ruutuja
	bne.w	.sisaan
	move.l	#13,ruutuja			; it stands, the shadow catches it / varjo saa kiinni
.seis
	bsr.w	piirra_ruutu
	subi.l	#1,ruutuja
	bne.w	.seis
	move.l	#79,ruutuja			; pause of 79 frames, nothing is drawn
.tauko
	bsr.w	odota_vbl
	subi.l	#1,ruutuja
	bne.w	.tauko
	move.l	#21,ruutuja			; 21 frames: the lizard falls to pieces
.palasiksi
	bsr.w	piirra_ruutu
	addi.l	#4,oliot
	subi.l	#1,ruutuja
	bne.w	.palasiksi
; now five objects in the place of one: C, C, N, D and the hole of the D
	move.l	#oliot,a0
	move.l	#88,(a0)+			; frame 22: head -> C
	move.w	#0,(a0)+
	move.w	#-100,(a0)+
	move.w	#0,(a0)+
	move.l	#88,(a0)+			; the same again, 88 to the right -> the other C
	move.w	#88,(a0)+
	move.w	#-100,(a0)+
	move.w	#0,(a0)+
	move.l	#$108,(a0)+			; frame 66: N
	move.w	#0,(a0)+
	move.w	#-100,(a0)+
	move.w	#0,(a0)+
	move.l	#440,(a0)+			; frame 110: D
	move.w	#0,(a0)+
	move.w	#-100,(a0)+
	move.w	#0,(a0)+
	move.l	#$268,(a0)+			; frame 154: starts as nothing, and grows to the hole in the D
	move.w	#0,(a0)+
	move.w	#-100,(a0)+
	move.w	#0,(a0)+
	move.l	#41,ruutuja			; 41 frames of morph
.kirjaimiksi
	addi.l	#4,oliot
	addi.l	#4,oliot+10
	addi.l	#4,oliot+20
	addi.l	#4,oliot+30
	addi.l	#4,oliot+40
	bsr.w	piirra_ruutu
	subi.l	#1,ruutuja
	bne.w	.kirjaimiksi
	move.l	#11,ruutuja			; let the blur calm down
.odota
	bsr.w	piirra_ruutu
	subi.l	#1,ruutuja
	bne.w	.odota
; (sic) a loop without anything in it: the call has been taken away
	move.l	#11,ruutuja
.tyhja
	subi.l	#1,ruutuja
	bne.w	.tyhja

*----------------------------------------------------------------------------
* The logo jumps back and forth, twice, 7 frames each way
*----------------------------------------------------------------------------
.pumppaa
	move.l	#7,ruutuja
.kauas1
	bsr.w	piirra_ruutu
	addi.w	#20,etaisyys
	subi.l	#1,ruutuja
	bne.w	.kauas1
	move.l	#7,ruutuja
.lahelle1
	bsr.w	piirra_ruutu
	subi.w	#20,etaisyys
	subi.l	#1,ruutuja
	bne.w	.lahelle1
	move.l	#7,ruutuja
.kauas2
	bsr.w	piirra_ruutu
	addi.w	#20,etaisyys
	subi.l	#1,ruutuja
	bne.w	.kauas2
	move.l	#7,ruutuja
.lahelle2
	bsr.w	piirra_ruutu
	subi.w	#20,etaisyys
	subi.l	#1,ruutuja
	bne.w	.lahelle2
	move.l	#12,ruutuja			; calm down
.odota2
	bsr.w	piirra_ruutu
	subi.l	#1,ruutuja
	bne.w	.odota2
	move.l	#39,ruutuja
.tauko2
	bsr.w	odota_vbl
	subi.l	#1,ruutuja
	bne.w	.tauko2
; the morph backwards: letters -> pieces
	move.l	#41,ruutuja
.takaisin
	bsr.w	piirra_ruutu
	subi.l	#4,oliot
	subi.l	#4,oliot+10
	subi.l	#4,oliot+20
	subi.l	#4,oliot+30
	subi.l	#4,oliot+40
	subi.l	#1,ruutuja
	bne.w	.takaisin
; one object again: pieces -> lizard
	move.l	#oliot,a0
	move.l	#84,(a0)+
	move.w	#0,(a0)+
	move.w	#-100,(a0)+
	move.w	#0,(a0)+
	move.l	#-1,(a0)+
	move.w	#0,(a0)+
	move.w	#-100,(a0)+
	move.w	#0,(a0)+
	move.l	#-1,(a0)+
	move.w	#0,(a0)+
	move.w	#-100,(a0)+
	move.w	#0,(a0)+
	move.l	#-1,(a0)+
	move.w	#0,(a0)+
	move.w	#-100,(a0)+
	move.w	#0,(a0)+
	move.l	#-1,(a0)+
	move.w	#0,(a0)+
	move.w	#-100,(a0)+
	move.w	#0,(a0)+
	move.l	#21,ruutuja			; 21 frames
.liskoksi
	bsr.w	piirra_ruutu
	addi.w	#60,etaisyys			; it already runs away
	subi.w	#1,oliot+4
	subi.l	#4,oliot
	subi.l	#1,ruutuja
	bne.w	.liskoksi
	move.l	#119,ruutuja			; 119 frames: out to the left, smaller and smaller
.ulos
	bsr.w	piirra_ruutu
	addi.w	#60,etaisyys
	subi.w	#1,oliot+4
	subi.l	#1,ruutuja
	bne.w	.ulos
; show nothing: 19 frames, until the counters are all zero
	move.l	#oliot,a0
	move.l	#$268,(a0)+
	move.l	#19,ruutuja
.loppu
	bsr.w	piirra_ruutu
	subi.l	#1,ruutuja
	bne.w	.loppu
	move.w	#$180,CUSTOM+DMACON		; disable COPPER+BITPLANE
	rts

*----------------------------------------------------------------------------
* Draw one frame / yksi ruutu
*----------------------------------------------------------------------------
piirra_ruutu:
	jsr	odota_vbl
	move.l	laatikko_ptr(pc),d0		; swap the bounding boxes together with the screens
	move.l	laatikko_ptr2(pc),d1
	move.l	d1,laatikko_ptr
	move.l	d0,laatikko_ptr2
	move.l	laatikko_ptr(pc),a0
	movem.w	(a0)+,d0-d3			; the box that was drawn two frames ago...
	movem.w	d0-d3,pyyhi_laatikko		; ...will be cleared
; turn the ring buffer: every pointer one step up, the first to the end
	move.l	#rengas,a0
	move.l	(a0)+,d0
.rengas
	move.l	(a0),-4(a0)
	lea	4(a0),a0
	cmp.l	#rengas_loppu,a0
	bne.s	.rengas
	move.l	(a0),-4(a0)
	move.l	d0,(a0)
	move.l	#rengas,a0			; the oldest one: draw the new picture in it
	move.l	(a0),uusi_kuva
	move.l	4(a0),vanha_kuva		; the next oldest: this will be subtracted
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
	cmp.l	#kayrat,a0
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
	andi.w	#$3fe,(a0)			; angle
	move.w	(a0)+,kulma
	bsr.w	laske_pisteet
	bsr.w	piirra_viivat
	addi.l	#10,olio_ptr
	bra.s	.olio
.valmis
	bsr.w	tayta_laatikko
	move.l	#$dff000,a5
; The counters are double buffered, too: copy those that are on the screen
	move.l	naytto_nakyva,a0
	move.l	naytto_piilo,a1
	move.w	#$7d14,d0			; 500 lines x 20 words = 5 planes of 100 lines
	bsr.w	odota_blit
	bsr.w	kopioi
	bsr.w	odota_blit

*----------------------------------------------------------------------------
* Add the new picture / yhteenlasku
*
*   carry = plane and new,  plane = plane xor new,  new = carry
*
* for all five planes.  Modulos are set twice, first the values for 44 bytes
* wide planes, then the right ones.  Loops were not invented yet.
*----------------------------------------------------------------------------
yhteenlasku:
	lea	CUSTOM,a6
	move.w	#BLIT_AND,d0
	move.w	#BLIT_XOR,d1
	move.w	#4,d2				; the picture is 44 bytes wide, the counters 40
	move.l	naytto_piilo,a0			; bit 0: the carry first...
	add.l	taso_siirto,a0
	move.l	uusi_kuva,a1
	lea	muisti1,a2
	move.w	d0,BLTCON0(a6)
	move.w	#0,BLTCON1(a6)
	move.w	#0,BLTBMOD(a6)
	move.w	d2,BLTAMOD(a6)
	move.w	#0,BLTDMOD(a6)
	move.l	a0,BLTBPT(a6)
	move.l	a1,BLTAPT(a6)
	move.l	a2,BLTDPT(a6)
	move.w	#KOKO,BLTSIZE(a6)		; 100 lines x 20 words
	move.l	naytto_piilo,a0			; ...then the sum
	add.l	taso_siirto,a0
	move.l	uusi_kuva,a1
	bsr.w	odota_blit
	move.w	d1,BLTCON0(a6)
	move.w	#0,BLTCON1(a6)
	move.w	#$22,BLTBMOD(a6)
	move.w	#2,BLTAMOD(a6)
	move.w	#$22,BLTDMOD(a6)
	move.w	#0,BLTBMOD(a6)
	move.w	d2,BLTAMOD(a6)
	move.w	#0,BLTDMOD(a6)
	move.l	a0,BLTBPT(a6)
	move.l	a1,BLTAPT(a6)
	move.l	a0,BLTDPT(a6)
	move.w	#KOKO,BLTSIZE(a6)		; 100 lines x 20 words
	move.w	#0,d2
	move.l	naytto_piilo,a0			; bit 1
	add.l	taso_siirto+4,a0
	lea	muisti1,a1
	lea	muisti2,a2
	bsr.w	odota_blit
	move.w	#BLIT_AND,BLTCON0(a6)		; channels ABD, D=A AND B
	move.w	#0,BLTCON1(a6)
	move.w	#$22,BLTBMOD(a6)
	move.w	#2,BLTAMOD(a6)
	move.w	#2,BLTDMOD(a6)
	move.w	#0,BLTBMOD(a6)
	move.w	#0,BLTAMOD(a6)
	move.w	#0,BLTDMOD(a6)
	move.l	a0,BLTBPT(a6)
	move.l	a1,BLTAPT(a6)
	move.l	a2,BLTDPT(a6)
	move.w	#KOKO,BLTSIZE(a6)		; 100 lines x 20 words
	move.l	naytto_piilo,a0
	add.l	taso_siirto+4,a0
	lea	muisti1,a1
	bsr.w	odota_blit
	move.w	#BLIT_XOR,BLTCON0(a6)		; channels ABD, minterm $3c
	move.w	#0,BLTCON1(a6)
	move.w	#$22,BLTBMOD(a6)
	move.w	#2,BLTAMOD(a6)
	move.w	#$22,BLTDMOD(a6)
	move.w	#0,BLTBMOD(a6)
	move.w	#0,BLTAMOD(a6)
	move.w	#0,BLTDMOD(a6)
	move.l	a0,BLTBPT(a6)
	move.l	a1,BLTAPT(a6)
	move.l	a0,BLTDPT(a6)
	move.w	#KOKO,BLTSIZE(a6)		; 100 lines x 20 words
	move.l	naytto_piilo,a0			; bit 2
	add.l	taso_siirto+8,a0
	lea	muisti2,a1
	lea	muisti3,a2
	bsr.w	odota_blit
	move.w	#BLIT_AND,BLTCON0(a6)		; channels ABD, D=A AND B
	move.w	#0,BLTCON1(a6)
	move.w	#$22,BLTBMOD(a6)
	move.w	#2,BLTAMOD(a6)
	move.w	#2,BLTDMOD(a6)
	move.w	#0,BLTBMOD(a6)
	move.w	#0,BLTAMOD(a6)
	move.w	#0,BLTDMOD(a6)
	move.l	a0,BLTBPT(a6)
	move.l	a1,BLTAPT(a6)
	move.l	a2,BLTDPT(a6)
	move.w	#KOKO,BLTSIZE(a6)		; 100 lines x 20 words
	move.l	naytto_piilo,a0
	add.l	taso_siirto+8,a0
	lea	muisti2,a1
	bsr.w	odota_blit
	move.w	#BLIT_XOR,BLTCON0(a6)		; channels ABD, minterm $3c
	move.w	#0,BLTCON1(a6)
	move.w	#$22,BLTBMOD(a6)
	move.w	#2,BLTAMOD(a6)
	move.w	#$22,BLTDMOD(a6)
	move.w	#0,BLTBMOD(a6)
	move.w	#0,BLTAMOD(a6)
	move.w	#0,BLTDMOD(a6)
	move.l	a0,BLTBPT(a6)
	move.l	a1,BLTAPT(a6)
	move.l	a0,BLTDPT(a6)
	move.w	#KOKO,BLTSIZE(a6)		; 100 lines x 20 words
	move.l	naytto_piilo,a0			; bit 3
	add.l	taso_siirto+12,a0
	lea	muisti3,a1
	lea	muisti4,a2
	bsr.w	odota_blit
	move.w	#BLIT_AND,BLTCON0(a6)		; channels ABD, D=A AND B
	move.w	#0,BLTCON1(a6)
	move.w	#$22,BLTBMOD(a6)
	move.w	#2,BLTAMOD(a6)
	move.w	#2,BLTDMOD(a6)
	move.w	#0,BLTBMOD(a6)
	move.w	#0,BLTAMOD(a6)
	move.w	#0,BLTDMOD(a6)
	move.l	a0,BLTBPT(a6)
	move.l	a1,BLTAPT(a6)
	move.l	a2,BLTDPT(a6)
	move.w	#KOKO,BLTSIZE(a6)		; 100 lines x 20 words
	move.l	naytto_piilo,a0
	add.l	taso_siirto+12,a0
	lea	muisti3,a1
	bsr.w	odota_blit
	move.w	#BLIT_XOR,BLTCON0(a6)		; channels ABD, minterm $3c
	move.w	#0,BLTCON1(a6)
	move.w	#$22,BLTBMOD(a6)
	move.w	#2,BLTAMOD(a6)
	move.w	#$22,BLTDMOD(a6)
	move.w	#0,BLTBMOD(a6)
	move.w	#0,BLTAMOD(a6)
	move.w	#0,BLTDMOD(a6)
	move.l	a0,BLTBPT(a6)
	move.l	a1,BLTAPT(a6)
	move.l	a0,BLTDPT(a6)
	move.w	#KOKO,BLTSIZE(a6)		; 100 lines x 20 words
	move.l	naytto_piilo,a0			; bit 4: the carry of this one is always 0
	add.l	taso_siirto+16,a0
	lea	muisti4,a1
	bsr.w	odota_blit
	move.w	#BLIT_XOR,BLTCON0(a6)		; channels ABD, minterm $3c
	move.w	#0,BLTCON1(a6)
	move.w	#$22,BLTBMOD(a6)
	move.w	#2,BLTAMOD(a6)
	move.w	#$22,BLTDMOD(a6)
	move.w	#0,BLTBMOD(a6)
	move.w	#0,BLTAMOD(a6)
	move.w	#0,BLTDMOD(a6)
	move.l	a0,BLTBPT(a6)
	move.l	a1,BLTAPT(a6)
	move.l	a0,BLTDPT(a6)
	move.w	#KOKO,BLTSIZE(a6)		; 100 lines x 20 words

*----------------------------------------------------------------------------
* Subtract the old picture / vahennyslasku
*
* The same thing, only xor and "and" change places.  After the xor a plane has a 1
* exactly where we had to borrow from the next bit: an elegant one.
*----------------------------------------------------------------------------
vahennyslasku:
	bsr.w	odota_blit
	move.w	#4,d2
	move.l	naytto_piilo,a0
	add.l	taso_siirto,a0
	move.l	vanha_kuva,a1			; bit 0: first the xor...
	bsr.w	odota_blit
	move.w	d1,BLTCON0(a6)
	move.w	#0,BLTCON1(a6)
	move.w	#$22,BLTBMOD(a6)
	move.w	#2,BLTAMOD(a6)
	move.w	#$22,BLTDMOD(a6)
	move.w	#0,BLTBMOD(a6)
	move.w	d2,BLTAMOD(a6)
	move.w	#0,BLTDMOD(a6)
	move.l	a0,BLTBPT(a6)
	move.l	a1,BLTAPT(a6)
	move.l	a0,BLTDPT(a6)
	move.w	#KOKO,BLTSIZE(a6)		; 100 lines x 20 words
	move.l	naytto_piilo,a0			; ...then the borrow
	add.l	taso_siirto,a0
	move.l	vanha_kuva,a1
	lea	muisti1,a2
	move.w	d0,BLTCON0(a6)
	move.w	#0,BLTCON1(a6)
	move.w	#0,BLTBMOD(a6)
	move.w	d2,BLTAMOD(a6)
	move.w	#0,BLTDMOD(a6)
	move.l	a0,BLTBPT(a6)
	move.l	a1,BLTAPT(a6)
	move.l	a2,BLTDPT(a6)
	move.w	#KOKO,BLTSIZE(a6)		; 100 lines x 20 words
	move.w	#0,d2				; bit 1
	move.l	naytto_piilo,a0
	add.l	taso_siirto+4,a0
	lea	muisti1,a1
	bsr.w	odota_blit
	move.w	#BLIT_XOR,BLTCON0(a6)		; channels ABD, minterm $3c
	move.w	#0,BLTCON1(a6)
	move.w	#$22,BLTBMOD(a6)
	move.w	#2,BLTAMOD(a6)
	move.w	#$22,BLTDMOD(a6)
	move.w	#0,BLTBMOD(a6)
	move.w	#0,BLTAMOD(a6)
	move.w	#0,BLTDMOD(a6)
	move.l	a0,BLTBPT(a6)
	move.l	a1,BLTAPT(a6)
	move.l	a0,BLTDPT(a6)
	move.w	#KOKO,BLTSIZE(a6)		; 100 lines x 20 words
	move.l	naytto_piilo,a0
	add.l	taso_siirto+4,a0
	lea	muisti1,a1
	lea	muisti2,a2
	bsr.w	odota_blit
	move.w	#BLIT_AND,BLTCON0(a6)		; channels ABD, D=A AND B
	move.w	#0,BLTCON1(a6)
	move.w	#$22,BLTBMOD(a6)
	move.w	#2,BLTAMOD(a6)
	move.w	#2,BLTDMOD(a6)
	move.w	#0,BLTBMOD(a6)
	move.w	#0,BLTAMOD(a6)
	move.w	#0,BLTDMOD(a6)
	move.l	a0,BLTBPT(a6)
	move.l	a1,BLTAPT(a6)
	move.l	a2,BLTDPT(a6)
	move.w	#KOKO,BLTSIZE(a6)		; 100 lines x 20 words
	move.l	naytto_piilo,a0			; bit 2
	add.l	taso_siirto+8,a0
	lea	muisti2,a1
	bsr.w	odota_blit
	move.w	#BLIT_XOR,BLTCON0(a6)		; channels ABD, minterm $3c
	move.w	#0,BLTCON1(a6)
	move.w	#$22,BLTBMOD(a6)
	move.w	#2,BLTAMOD(a6)
	move.w	#$22,BLTDMOD(a6)
	move.w	#0,BLTBMOD(a6)
	move.w	#0,BLTAMOD(a6)
	move.w	#0,BLTDMOD(a6)
	move.l	a0,BLTBPT(a6)
	move.l	a1,BLTAPT(a6)
	move.l	a0,BLTDPT(a6)
	move.w	#KOKO,BLTSIZE(a6)		; 100 lines x 20 words
	move.l	naytto_piilo,a0
	add.l	taso_siirto+8,a0
	lea	muisti2,a1
	lea	muisti3,a2
	bsr.w	odota_blit
	move.w	#BLIT_AND,BLTCON0(a6)		; channels ABD, D=A AND B
	move.w	#0,BLTCON1(a6)
	move.w	#$22,BLTBMOD(a6)
	move.w	#2,BLTAMOD(a6)
	move.w	#2,BLTDMOD(a6)
	move.w	#0,BLTBMOD(a6)
	move.w	#0,BLTAMOD(a6)
	move.w	#0,BLTDMOD(a6)
	move.l	a0,BLTBPT(a6)
	move.l	a1,BLTAPT(a6)
	move.l	a2,BLTDPT(a6)
	move.w	#KOKO,BLTSIZE(a6)		; 100 lines x 20 words
	move.l	naytto_piilo,a0			; bit 3
	add.l	taso_siirto+12,a0
	lea	muisti3,a1
	bsr.w	odota_blit
	move.w	#BLIT_XOR,BLTCON0(a6)		; channels ABD, minterm $3c
	move.w	#0,BLTCON1(a6)
	move.w	#$22,BLTBMOD(a6)
	move.w	#2,BLTAMOD(a6)
	move.w	#$22,BLTDMOD(a6)
	move.w	#0,BLTBMOD(a6)
	move.w	#0,BLTAMOD(a6)
	move.w	#0,BLTDMOD(a6)
	move.l	a0,BLTBPT(a6)
	move.l	a1,BLTAPT(a6)
	move.l	a0,BLTDPT(a6)
	move.w	#KOKO,BLTSIZE(a6)		; 100 lines x 20 words
	move.l	naytto_piilo,a0
	add.l	taso_siirto+12,a0
	lea	muisti3,a1
	lea	muisti4,a2
	bsr.w	odota_blit
	move.w	#BLIT_AND,BLTCON0(a6)		; channels ABD, D=A AND B
	move.w	#0,BLTCON1(a6)
	move.w	#$22,BLTBMOD(a6)
	move.w	#2,BLTAMOD(a6)
	move.w	#2,BLTDMOD(a6)
	move.w	#0,BLTBMOD(a6)
	move.w	#0,BLTAMOD(a6)
	move.w	#0,BLTDMOD(a6)
	move.l	a0,BLTBPT(a6)
	move.l	a1,BLTAPT(a6)
	move.l	a2,BLTDPT(a6)
	move.w	#KOKO,BLTSIZE(a6)		; 100 lines x 20 words
	move.l	naytto_piilo,a0			; bit 4
	add.l	taso_siirto+16,a0
	lea	muisti4,a1
	bsr.w	odota_blit
	move.w	#BLIT_XOR,BLTCON0(a6)		; channels ABD, minterm $3c
	move.w	#0,BLTCON1(a6)
	move.w	#$22,BLTBMOD(a6)
	move.w	#2,BLTAMOD(a6)
	move.w	#$22,BLTDMOD(a6)
	move.w	#0,BLTBMOD(a6)
	move.w	#0,BLTAMOD(a6)
	move.w	#0,BLTDMOD(a6)
	move.l	a0,BLTBPT(a6)
	move.l	a1,BLTAPT(a6)
	move.l	a0,BLTDPT(a6)
	move.w	#KOKO,BLTSIZE(a6)		; 100 lines x 20 words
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
	move.w	#$7ff0,CUSTOM+DMACON		; disable DISK+SPRITE+BLITTER+COPPER+BITPLANE+MASTER+BLITHOG
	rts

reset_kone:
	move.l	$4.w,a6				; DEAD CODE: the usual reset
	clr.l	$26(a6)
	move.l	#$fc00d2,VEC_TRAP0.w
	trap	#0
	move.l	#0,d0
	rts

kopioi:
	bsr.w	odota_blit			; copy with the blitter, a0 -> a1, d0 = BLTSIZE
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
	move.l	uusi_kuva,d0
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
	move.l	uusi_kuva,d0
	move.l	d0,BLTDPT(a5)
	move.w	#$4014,BLTSIZE(a5)		; 256 lines x 20 words
	rts

*----------------------------------------------------------------------------
* Points of the frame -> screen: rotate, perspective, clip, bounding box.
*
*   x' = x cos - y sin      y' = x sin + y cos
*
* In this version the place of the object is added after the perspective, and
* x and y are in the right registers: the bug of the other effects is not here.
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
	move.w	d0,d2
	move.w	(a4)+,d1
	move.w	d1,d3
	move.w	kulma(pc),d5			; angle, 2 bytes per step
	move.w	0(a6,d5.w),d4
	move.w	0(a1,d5.w),d5
	muls.w	d4,d0				; x cos - y sin
	muls.w	d5,d1
	sub.l	d1,d0
	add.l	d0,d0
	swap	d0
	muls.w	d5,d2				; x sin + y cos
	muls.w	d4,d3
	add.l	d3,d2
	add.l	d2,d2
	swap	d2
	ext.l	d0
	ext.l	d2
	asl.l	#8,d0				; * 2048
	asl.l	#8,d2
	asl.l	#3,d0
	asl.l	#3,d2
	divs.w	d6,d0				; / distance = perspective
	divs.w	d6,d2
	add.w	keski_x,d0
	add.w	keski_y,d2
	add.w	olio_x,d0
	add.w	olio_y,d2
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
	add.l	uusi_kuva,d0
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
	move.w	#0,cop_lisko_bpl1mod		; swap the counters, five bitplane pointers
	move.w	#0,cop_lisko_bpl2mod
	move.l	naytto_piilo,d0
	move.l	naytto_nakyva,naytto_piilo
	move.l	d0,naytto_nakyva
	move.l	naytto_nakyva,d0
	add.l	taso_siirto,d0
	move.w	d0,cop_lisko_bpl1ptl
	swap	d0
	move.w	d0,cop_lisko_bpl1pth
	swap	d0
	move.l	naytto_nakyva,d0
	add.l	taso_siirto+4,d0
	move.w	d0,cop_lisko_bpl2ptl
	swap	d0
	move.w	d0,cop_lisko_bpl2pth
	swap	d0
	move.l	naytto_nakyva,d0
	add.l	taso_siirto+8,d0
	move.w	d0,cop_lisko_bpl3ptl
	swap	d0
	move.w	d0,cop_lisko_bpl3pth
	swap	d0
	move.l	naytto_nakyva,d0
	add.l	taso_siirto+12,d0
	move.w	d0,cop_lisko_bpl4ptl
	swap	d0
	move.w	d0,cop_lisko_bpl4pth
	swap	d0
	move.l	naytto_nakyva,d0
	add.l	taso_siirto+16,d0
	move.w	d0,cop_lisko_bpl5ptl
	swap	d0
	move.w	d0,cop_lisko_bpl5pth
	swap	d0
	move.w	#$5200,cop_lisko_bplcon0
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
	move.l	uusi_kuva,a0
	move.w	#LEVEYS,d0
	mulu.w	4(a1),d0
	subi.l	#$108,d0			; start 6 lines higher: the box may have grown (varmuuden vuoksi)
	add.l	d0,a0
	move.w	6(a1),d7
	sub.w	4(a1),d7
	addi.w	#13,d7
	move.w	d7,d0
	lsl.w	#6,d7
	move.w	(a1),d0
	subi.w	#16,d0
	lsr.w	#3,d0
	add.w	d0,a0
	move.w	2(a1),d0
	sub.w	(a1),d0
	addi.w	#32,d0				; and take a word more on both sides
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
	move.l	uusi_kuva,a0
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
taso_siirto:					; offsets of the five planes of counters
	dc.l	$00000000
	dc.l	$00000fa0
	dc.l	$00001f40
	dc.l	$00002ee0
	dc.l	$00003e80
oliot:						; frame offset.l, x, y, angle
	dc.w	$ffff,$ffff,$0000,$0000,$0000
	dc.w	$ffff,$ffff,$0000,$0000,$0000
	dc.w	$ffff,$ffff,$0000,$0000,$0000
	dc.w	$ffff,$ffff,$0000,$0000,$0000
	dc.w	$ffff,$ffff,$0000,$0000,$0000

*----------------------------------------------------------------------------
* DEAD DATA: curves for something that was left out / poisjaaneita kayria
*----------------------------------------------------------------------------
kayrat:
	dc.w	$0008,$0014,$0020,$002c,$0038,$0040,$004c,$0054,$005c,$0064
	dc.w	$006c,$0070,$0074,$0078,$0078,$0004,$0008,$0010,$0014,$001c
	dc.w	$0020,$0024,$002c,$0030,$0034,$0034,$0038,$0038,$003c,$003c
	dc.w	$003c,$0064,$0064,$0063,$0063,$0062,$0061,$005f,$005e,$005c
	dc.w	$005a,$0058,$0056,$0054,$0051,$004e,$004b,$0049,$0045,$0042
	dc.w	$003f,$003c,$0038,$0035,$0031,$002e,$002e,$0050,$0050,$004f
	dc.w	$004f,$004e,$004d,$004b,$004a,$0048,$0046,$0044,$0042,$0040
	dc.w	$003e,$003b,$0038,$0036,$0033,$0030,$002d,$0004,$000c,$0014
	dc.w	$001c,$0024,$002c,$0032,$003a,$0042,$0048,$004e,$0054,$005a
	dc.w	$0060,$0066,$006a,$006e,$0072,$0076,$0078,$007a,$007c,$007e
	dc.w	$0080,$0080
ruutuja:
	dc.l	$00000000
kehys_nro:					; frame offset of this object
	dc.l	$00000000
olio_ptr:
	dc.l	$00000000
	ds.w	4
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
	dc.w	$0000,$0000,$0000,$0000
eka_avain:					; 1 = the first point is a key point
	dc.l	$00000000
segmentteja:					; segments left
	dc.l	$00000000
morph_ptr:					; place in morph_taulu
	dc.l	$00000000
kehys_ptr:					; where the next frame is stored
	dc.l	$00000000
kulma:
	dc.w	$0000,$0000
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
uusi_kuva:					; picture that is added
	dc.l	$00000000
vanha_kuva:					; picture that is subtracted
	dc.l	$00000000
naytto_piilo:					; counters, hidden...
	dc.l	$00000000
naytto_nakyva:					; ...and visible
	dc.l	$00000000

*----------------------------------------------------------------------------
* The ring buffer: 14 bitplanes of 352 x 116
*----------------------------------------------------------------------------
rengas:
	dc.l	$00049a9a
	dc.l	$0004ae8a
	dc.l	$0004c2a6
	dc.l	$0004d6c2
	dc.l	$0004eade
	dc.l	$0004fefa
	dc.l	$00051316
	dc.l	$00052732
	dc.l	$00053b4e
	dc.l	$00054f6a
	dc.l	$00056386
	dc.l	$000577a2
	dc.l	$00058bbe
rengas_loppu:
	dc.l	$00059fdc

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
cop_lisko:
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
cop_lisko_bpl1mod:
	dc.w	$0000
	dc.w	BPL2MOD
cop_lisko_bpl2mod:
	dc.w	$0000
	dc.w	COLOR00,$0000
	dc.w	$2001,$fffe			; wait line 32
	dc.w	BPL1PTH
cop_lisko_bpl1pth:
	dc.w	$0000
	dc.w	BPL1PTL
cop_lisko_bpl1ptl:
	dc.w	$0000
	dc.w	BPL2PTH
cop_lisko_bpl2pth:
	dc.w	$0000
	dc.w	BPL2PTL
cop_lisko_bpl2ptl:
	dc.w	$0000
	dc.w	BPL3PTH
cop_lisko_bpl3pth:
	dc.w	$0000
	dc.w	BPL3PTL
cop_lisko_bpl3ptl:
	dc.w	$0000
	dc.w	BPL4PTH
cop_lisko_bpl4pth:
	dc.w	$0000
	dc.w	BPL4PTL
cop_lisko_bpl4ptl:
	dc.w	$0000
	dc.w	BPL5PTH
cop_lisko_bpl5pth:
	dc.w	$0000
	dc.w	BPL5PTL
cop_lisko_bpl5ptl:
	dc.w	$0000
	dc.w	BPL6PTH,$0000
	dc.w	BPL6PTL,$0000
	dc.w	$6d01,$fffe			; wait line 109
	dc.w	BPLCON0
cop_lisko_bplcon0:
	dc.w	$0000
	dc.w	COLOR01,$0302
	dc.w	COLOR02,$0303
	dc.w	COLOR03,$0305
	dc.w	COLOR04,$0306
	dc.w	COLOR05,$0307
	dc.w	COLOR06,$0308
	dc.w	COLOR07,$0309
	dc.w	COLOR08,$030a
	dc.w	COLOR09,$030b
	dc.w	COLOR10,$030c
	dc.w	COLOR11,$030d
	dc.w	COLOR12,$030e
	dc.w	COLOR13,$030f
	dc.w	COLOR14,$030f
	dc.w	COLOR15,$030f
	dc.w	$d101,$fffe			; wait line 209
	dc.w	BPLCON0,$0000			; 0 bitplanes
	dc.w	$ffe1,$fffe			; wait line 255
	dc.w	$1b07,$fffe			; wait line 27
	dc.w	DIWSTOP,$2bc1
	dc.w	$2b07,$fffe			; wait line 43
	dc.w	COLOR00,$0000
	dc.w	$2c07,$fffe			; wait line 44
	dc.w	COLOR00,$0000
	dc.w	$ffff,$fffe			; end of list
