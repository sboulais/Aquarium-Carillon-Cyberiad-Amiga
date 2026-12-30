*----------------------------------------------------------------------------
* halftone.s - part 3: halftone head and flower / rasterikuvat
* Part 3: pictures made of dots, like in a newspaper (rasterikuva).
* One entry point is a turning head (paa), the other an opening flower (kukka).
*
* One dot is one byte wide: 8 hires pixels x 4 lines, and has 8 sizes.  The pictures are only 64 x 32 or 64 x 43
* "pixels", but one picture is not just changed to the next one: every dot
* grows or shrinks smoothly.  How it works / nain se toimii:
*
*   1. Change all pictures to words 0-7 (the brightness).
*   2. Subtract every picture from the next one: only the changes are left,
*      -7 to 7, and multiply by 16 so that they are ready offsets for a table.
*   3. For every step:  dot = dot + table[change + step]
*
* The table divides a change to 3 or 5 steps.  For example 7 = 2+3+2 and
* 2 = 1+0+1.  The sum is always exactly right, so there is no rounding error,
* although only whole numbers are used and the picture is never read again.
*----------------------------------------------------------------------------

	include	"custom.i"

tyotila		equ	$301b0
naytto1		equ	$30530
naytto2		equ	$385b0
pisteet		equ	$40630		; the picture now, one word per dot
kuvat		equ	$41bb0		; the pictures as words
tyotila_loppu	equ	$675b0
VIOLETTI	equ	$205		; the colour of the background in the whole demo
KUVA		equ	4096		; one picture as words: 64 * 32 * 2 bytes

	org	$29000

aseta_taulu:					; the script knows only this table
	dc.l	paa
	dc.l	kukka

*============================================================================
* THE HEAD / PAA
*============================================================================
paa:
	move.l	#cop_rasteri,d0
	move.l	d0,CUSTOM+COP1LC
	move.w	#$8340,CUSTOM+DMACON		; enable BLITTER+BITPLANE+MASTER
	move.l	#tyotila,a0
	move.l	#tyotila_loppu,a1
	bsr.w	tyhjenna
	lea	CUSTOM,a5
	move.l	#$ffffffff,BLTAFWM(a5)
	move.l	#naytto1,naytto_piilo
	move.l	#naytto2,naytto_nakyva
	move.w	#$2200,bplcon			; 2 bitplanes...
	addi.w	#$8000,bplcon			; ...in hires
	move.w	#64,cop_rasteri_bpl1mod
	move.w	#64,cop_rasteri_bpl2mod
	bsr.w	odota_vbl
	bsr.w	vaihda_naytto
	move.w	bplcon,cop_rasteri_bplcon0
	move.w	#$8080,CUSTOM+DMACON		; enable COPPER
	bsr.w	odota_vbl
	bsr.w	odota_vbl
; fade in two thin lines, above and below the picture
	move.w	#VIOLETTI,cop_rasteri_color00
	move.w	#VIOLETTI,cop_rasteri_color002
	bsr.w	odota_vbl
	move.w	#$437,cop_rasteri_color00	; 6 steps by hand
	move.w	#$437,cop_rasteri_color002
	bsr.w	odota_vbl
	move.w	#$669,cop_rasteri_color00
	move.w	#$669,cop_rasteri_color002
	bsr.w	odota_vbl
	move.w	#$99c,cop_rasteri_color00
	move.w	#$99c,cop_rasteri_color002
	bsr.w	odota_vbl
	move.w	#$ccf,cop_rasteri_color00
	move.w	#$ccf,cop_rasteri_color002
	bsr.w	odota_vbl
	move.w	#$fff,cop_rasteri_color00
	move.w	#$fff,cop_rasteri_color002
; sizes of this effect
	move.l	#$1000,kuvan_koko		; bytes of one picture as words: 64 * 32 * 2
	move.w	#$1000,kuvan_koko_w
	move.l	#$100,pisteita			; loops for the brightness: 256 * 8 dots + 1
	move.l	#31,piste_riveja		; lines of dots - 1
	move.l	#$1c000,kuvien_koko		; bytes for all 28 pictures
	move.l	#$1cff,muutoksia		; loops for the changes - 1
	move.l	#31,kuvan_rivit			; lines - 1
	move.l	#16,rivi_modulo			; next line: skip the two other planes
; 14 pictures, one after the other
	move.l	#paa_kuvat,kuva_ptr
	move.l	#kuvat,a4
	bsr.w	pura_kuva
	move.l	#paa_kuvat+768,kuva_ptr
	move.l	#kuvat+1*KUVA,a4
	bsr.w	pura_kuva
	move.l	#paa_kuvat+1536,kuva_ptr
	move.l	#kuvat+2*KUVA,a4
	bsr.w	pura_kuva
	move.l	#paa_kuvat+2304,kuva_ptr
	move.l	#kuvat+3*KUVA,a4
	bsr.w	pura_kuva
	move.l	#paa_kuvat+3072,kuva_ptr
	move.l	#kuvat+4*KUVA,a4
	bsr.w	pura_kuva
	move.l	#paa_kuvat+3840,kuva_ptr
	move.l	#kuvat+5*KUVA,a4
	bsr.w	pura_kuva
	move.l	#paa_kuvat+4608,kuva_ptr
	move.l	#kuvat+6*KUVA,a4
	bsr.w	pura_kuva
	move.l	#paa_kuvat+5376,kuva_ptr
	move.l	#kuvat+7*KUVA,a4
	bsr.w	pura_kuva
	move.l	#paa_kuvat+6144,kuva_ptr
	move.l	#kuvat+8*KUVA,a4
	bsr.w	pura_kuva
	move.l	#paa_kuvat+6912,kuva_ptr
	move.l	#kuvat+9*KUVA,a4
	bsr.w	pura_kuva
	move.l	#paa_kuvat+7680,kuva_ptr
	move.l	#kuvat+10*KUVA,a4
	bsr.w	pura_kuva
	move.l	#paa_kuvat+8448,kuva_ptr
	move.l	#kuvat+11*KUVA,a4
	bsr.w	pura_kuva
	move.l	#paa_kuvat+9216,kuva_ptr
	move.l	#kuvat+12*KUVA,a4
	bsr.w	pura_kuva
	move.l	#paa_kuvat+9984,kuva_ptr
	move.l	#kuvat+13*KUVA,a4
	bsr.w	pura_kuva
; and the same 13 pictures backwards: the head turns back.  Memory was cheap.
	move.l	#paa_kuvat+9216,kuva_ptr
	move.l	#kuvat+14*KUVA,a4
	bsr.w	pura_kuva
	move.l	#paa_kuvat+8448,kuva_ptr
	move.l	#kuvat+15*KUVA,a4
	bsr.w	pura_kuva
	move.l	#paa_kuvat+7680,kuva_ptr
	move.l	#kuvat+16*KUVA,a4
	bsr.w	pura_kuva
	move.l	#paa_kuvat+6912,kuva_ptr
	move.l	#kuvat+17*KUVA,a4
	bsr.w	pura_kuva
	move.l	#paa_kuvat+6144,kuva_ptr
	move.l	#kuvat+18*KUVA,a4
	bsr.w	pura_kuva
	move.l	#paa_kuvat+5376,kuva_ptr
	move.l	#kuvat+19*KUVA,a4
	bsr.w	pura_kuva
	move.l	#paa_kuvat+4608,kuva_ptr
	move.l	#kuvat+20*KUVA,a4
	bsr.w	pura_kuva
	move.l	#paa_kuvat+3840,kuva_ptr
	move.l	#kuvat+21*KUVA,a4
	bsr.w	pura_kuva
	move.l	#paa_kuvat+3072,kuva_ptr
	move.l	#kuvat+22*KUVA,a4
	bsr.w	pura_kuva
	move.l	#paa_kuvat+2304,kuva_ptr
	move.l	#kuvat+23*KUVA,a4
	bsr.w	pura_kuva
	move.l	#paa_kuvat+1536,kuva_ptr
	move.l	#kuvat+24*KUVA,a4
	bsr.w	pura_kuva
	move.l	#paa_kuvat+768,kuva_ptr
	move.l	#kuvat+25*KUVA,a4
	bsr.w	pura_kuva
	move.l	#paa_kuvat,kuva_ptr
	move.l	#kuvat+26*KUVA,a4
	bsr.w	pura_kuva
	move.l	#tyhja_kuva,kuva_ptr		; the last two are empty: the head goes away
	move.l	#kuvat+27*KUVA,a4
	bsr.w	pura_kuva
	move.l	#tyhja_kuva,kuva_ptr
	move.l	#kuvat+28*KUVA,a4
	bsr.w	pura_kuva
	bsr.w	laske_muutokset
; play it / esita
	move.l	#kuvat,kuva_ptr
	move.w	#28,muutos_maara		; 28 changes
	move.w	#0,askel
	move.w	#6,askelia			; 3 steps (2 bytes per step)
	move.l	#askeleet3,taulu_ptr		; table: 3 steps
	bsr.w	esita
; fade out
	bsr.w	odota_vbl
	move.w	#$fff,cop_rasteri_color00
	move.w	#$fff,cop_rasteri_color002
	bsr.w	odota_vbl
	move.w	#$ccf,cop_rasteri_color00
	move.w	#$ccf,cop_rasteri_color002
	bsr.w	odota_vbl
	move.w	#$99c,cop_rasteri_color00
	move.w	#$99c,cop_rasteri_color002
	bsr.w	odota_vbl
	move.w	#$669,cop_rasteri_color00
	move.w	#$669,cop_rasteri_color002
	bsr.w	odota_vbl
	move.w	#$437,cop_rasteri_color00
	move.w	#$437,cop_rasteri_color002
	bsr.w	odota_vbl
	move.w	#VIOLETTI,cop_rasteri_color00
	move.w	#VIOLETTI,cop_rasteri_color002
	bsr.w	odota_vbl
	move.w	#$8180,CUSTOM+DMACON		; enable COPPER+BITPLANE
	rts

*============================================================================
* THE FLOWER / KUKKA
*============================================================================
kukka:
	move.l	#cop_rasteri,d0
	move.l	d0,CUSTOM+COP1LC
	move.w	#$83c0,CUSTOM+DMACON		; enable BLITTER+COPPER+BITPLANE+MASTER
	move.l	#tyotila,a0
	move.l	#tyotila_loppu,a1
	bsr.w	tyhjenna
	lea	CUSTOM,a5
	move.l	#$ffffffff,BLTAFWM(a5)
	move.l	#naytto1,naytto_piilo
	move.l	#naytto2,naytto_nakyva
	move.w	#$2200,bplcon
	addi.w	#$8000,bplcon
	move.w	#64,cop_rasteri_bpl1mod
	move.w	#64,cop_rasteri_bpl2mod
	bsr.w	odota_vbl
	bsr.w	vaihda_naytto
	move.w	bplcon,cop_rasteri_bplcon0
	move.w	#$5301,cop_rasteri_color00+10	; the window is higher, 43 lines of dots
	move.w	#-255,cop_rasteri_bltddat
	bsr.w	odota_vbl
	move.w	#VIOLETTI,cop_rasteri_color00
	move.w	#VIOLETTI,cop_rasteri_color002
	bsr.w	odota_vbl
	move.w	#$437,cop_rasteri_color00
	move.w	#$437,cop_rasteri_color002
	bsr.w	odota_vbl
	move.w	#$669,cop_rasteri_color00
	move.w	#$669,cop_rasteri_color002
	bsr.w	odota_vbl
	move.w	#$99c,cop_rasteri_color00
	move.w	#$99c,cop_rasteri_color002
	bsr.w	odota_vbl
	move.w	#$ccf,cop_rasteri_color00
	move.w	#$ccf,cop_rasteri_color002
	bsr.w	odota_vbl
	move.w	#$fff,cop_rasteri_color00
	move.w	#$fff,cop_rasteri_color002
	bsr.w	odota_vbl
; Clear the pictures, one word at a time. (sic) What about the blitter?
	move.l	#kuvat,a0
.tyhjenna1
	move.w	#0,(a0)+
	cmp.l	#tyotila_loppu,a0
	bne.s	.tyhjenna1
	move.l	#pisteet,a0
.tyhjenna2
	move.w	#0,(a0)+
	cmp.l	#kuvat,a0
	bne.s	.tyhjenna2
	move.l	#$1580,kuvan_koko		; one picture: 64 * 43 * 2
	move.w	#$1580,kuvan_koko_w
	move.l	#$158,pisteita
	move.l	#41,piste_riveja
	move.l	#$2af,kuvan_rivit
	move.l	#$ec80,kuvien_koko
	move.l	#$101f,muutoksia
	move.l	#kukka_kuvat,kuva_ptr		; all pictures are in one tall picture
	addi.l	#24,kuva_ptr			; first line is empty
	move.l	#16,rivi_modulo
	move.l	#kuvat,a4
	bsr.w	pura_kuva
	bsr.w	laske_muutokset
	move.l	#kuvat,kuva_ptr
	move.w	#12,muutos_maara		; 12 changes
	move.w	#0,askel
	move.w	#10,askelia			; 5 steps
	move.l	#askeleet5,taulu_ptr		; table: 5 steps
	bsr.w	esita
; look at the flower for 2 seconds
	move.l	#99,d7
.katso
	bsr.w	odota_vbl
	dbf	d7,.katso
	bsr.w	odota_vbl
	move.w	#$fff,cop_rasteri_color00
	move.w	#$fff,cop_rasteri_color002
	bsr.w	odota_vbl
	move.w	#$ccf,cop_rasteri_color00
	move.w	#$ccf,cop_rasteri_color002
	bsr.w	odota_vbl
	move.w	#$99c,cop_rasteri_color00
	move.w	#$99c,cop_rasteri_color002
	bsr.w	odota_vbl
	move.w	#$669,cop_rasteri_color00
	move.w	#$669,cop_rasteri_color002
	bsr.w	odota_vbl
	move.w	#$437,cop_rasteri_color00
	move.w	#$437,cop_rasteri_color002
	bsr.w	odota_vbl
	move.w	#VIOLETTI,cop_rasteri_color00
	move.w	#VIOLETTI,cop_rasteri_color002
	bsr.w	odota_vbl
	move.w	#$8180,CUSTOM+DMACON		; enable COPPER+BITPLANE
	rts
	jmp	tyhja_rutiini			; DEAD CODE

*----------------------------------------------------------------------------
* Main loop for both / yhteinen paasilmukka
*----------------------------------------------------------------------------
esita:
	move.l	kuva_ptr,alku_ptr
.ruutu
	btst.b	#0,CUSTOM+VPOSR+1
	beq.s	.ruutu
.ruutu2
	btst.b	#0,CUSTOM+VPOSR+1
	bne.s	.ruutu2
	addi.l	#1,hidastus_laskuri
	move.l	hidastus_laskuri,d0		; one step in 4 frames, only 12.5 pictures per second...
	cmp.l	hidastus,d0			; ...but the eye does not see it, because everything moves
	bne.w	.ruutu
	move.l	#0,hidastus_laskuri
	bsr.w	vaihda_naytto
	bsr.w	piirra_pisteet
	addi.w	#2,askel			; next step
	move.w	askel,d0
	cmp.w	askelia,d0
	bne.w	.ruutu				; all the steps done?
	move.w	#0,askel
	move.l	kuvan_koko,d0			; next picture
	add.l	d0,kuva_ptr
	move.w	muutos_maara,d0
	muls.w	kuvan_koko_w,d0
	add.l	alku_ptr,d0			; was it the last one?
	cmp.l	kuva_ptr,d0
	beq.w	.valmis
	bra.w	.ruutu
.valmis
	rts

tyhja_rutiini:
	rts					; DEAD CODE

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

*============================================================================
* FROM 3 BITPLANES TO WORDS / BITTITASOISTA SANOIKSI
*
* a4 = where to.  The colours of the pictures are in a strange order (it was
* best for the drawing program), so they are changed with a list of compares:
*
*   colour      0  1  2  3  4  5  6  7
*   brightness  0  7  6  5  4  3  2  1
*
* (sic) This is just 8 - colour, but it took 8 times 24 lines of source.
*============================================================================
pura_kuva:
	move.l	kuva_ptr,a0
	move.l	kuvan_rivit,d7
.rivi
	moveq	#7,d6
.tavu
	move.b	(a0)+,d0			; three planes, 8 bytes per line each
	move.b	7(a0),d1
	move.b	$f(a0),d2
	move.w	#0,d4				; pixel 1
	btst.l	#7,d0
	beq.s	.skip
	addi.b	#1,d4
.skip
	btst.l	#7,d1
	beq.s	.skip2
	addi.b	#2,d4
.skip2
	btst.l	#7,d2
	beq.s	.skip3
	addi.b	#4,d4
.skip3
	cmpi.w	#1,d4
	bne.s	.skip4
	move.w	#7,d4
	bra.w	.skip9
.skip4
	cmpi.w	#2,d4
	bne.s	.skip5
	move.w	#6,d4
	bra.w	.skip9
.skip5
	cmpi.w	#3,d4
	bne.s	.skip6
	move.w	#5,d4
	bra.w	.skip9
.skip6
	cmpi.w	#5,d4
	bne.s	.skip7
	move.w	#3,d4
	bra.w	.skip9
.skip7
	cmpi.w	#6,d4
	bne.s	.skip8
	move.w	#2,d4
	bra.w	.skip9
.skip8
	cmpi.w	#7,d4
	bne.s	.skip9
	move.w	#1,d4
	bra.w	.skip9
.skip9
	move.w	d4,(a4)+
	move.w	#0,d4				; pixel 2
	btst.l	#6,d0
	beq.s	.skip10
	addi.b	#1,d4
.skip10
	btst.l	#6,d1
	beq.s	.skip11
	addi.b	#2,d4
.skip11
	btst.l	#6,d2
	beq.s	.skip12
	addi.b	#4,d4
.skip12
	cmpi.w	#1,d4
	bne.s	.skip13
	move.w	#7,d4
	bra.w	.skip18
.skip13
	cmpi.w	#2,d4
	bne.s	.skip14
	move.w	#6,d4
	bra.w	.skip18
.skip14
	cmpi.w	#3,d4
	bne.s	.skip15
	move.w	#5,d4
	bra.w	.skip18
.skip15
	cmpi.w	#5,d4
	bne.s	.skip16
	move.w	#3,d4
	bra.w	.skip18
.skip16
	cmpi.w	#6,d4
	bne.s	.skip17
	move.w	#2,d4
	bra.w	.skip18
.skip17
	cmpi.w	#7,d4
	bne.s	.skip18
	move.w	#1,d4
	bra.w	.skip18
.skip18
	move.w	d4,(a4)+
	move.w	#0,d4				; pixel 3
	btst.l	#5,d0
	beq.s	.skip19
	addi.b	#1,d4
.skip19
	btst.l	#5,d1
	beq.s	.skip20
	addi.b	#2,d4
.skip20
	btst.l	#5,d2
	beq.s	.skip21
	addi.b	#4,d4
.skip21
	cmpi.w	#1,d4
	bne.s	.skip22
	move.w	#7,d4
	bra.w	.skip27
.skip22
	cmpi.w	#2,d4
	bne.s	.skip23
	move.w	#6,d4
	bra.w	.skip27
.skip23
	cmpi.w	#3,d4
	bne.s	.skip24
	move.w	#5,d4
	bra.w	.skip27
.skip24
	cmpi.w	#5,d4
	bne.s	.skip25
	move.w	#3,d4
	bra.w	.skip27
.skip25
	cmpi.w	#6,d4
	bne.s	.skip26
	move.w	#2,d4
	bra.w	.skip27
.skip26
	cmpi.w	#7,d4
	bne.s	.skip27
	move.w	#1,d4
	bra.w	.skip27
.skip27
	move.w	d4,(a4)+
	move.w	#0,d4				; pixel 4
	btst.l	#4,d0
	beq.s	.skip28
	addi.b	#1,d4
.skip28
	btst.l	#4,d1
	beq.s	.skip29
	addi.b	#2,d4
.skip29
	btst.l	#4,d2
	beq.s	.skip30
	addi.b	#4,d4
.skip30
	cmpi.w	#1,d4
	bne.s	.skip31
	move.w	#7,d4
	bra.w	.skip36
.skip31
	cmpi.w	#2,d4
	bne.s	.skip32
	move.w	#6,d4
	bra.w	.skip36
.skip32
	cmpi.w	#3,d4
	bne.s	.skip33
	move.w	#5,d4
	bra.w	.skip36
.skip33
	cmpi.w	#5,d4
	bne.s	.skip34
	move.w	#3,d4
	bra.w	.skip36
.skip34
	cmpi.w	#6,d4
	bne.s	.skip35
	move.w	#2,d4
	bra.w	.skip36
.skip35
	cmpi.w	#7,d4
	bne.s	.skip36
	move.w	#1,d4
	bra.w	.skip36
.skip36
	move.w	d4,(a4)+
	move.w	#0,d4				; pixel 5
	btst.l	#3,d0
	beq.s	.skip37
	addi.b	#1,d4
.skip37
	btst.l	#3,d1
	beq.s	.skip38
	addi.b	#2,d4
.skip38
	btst.l	#3,d2
	beq.s	.skip39
	addi.b	#4,d4
.skip39
	cmpi.w	#1,d4
	bne.s	.skip40
	move.w	#7,d4
	bra.w	.skip45
.skip40
	cmpi.w	#2,d4
	bne.s	.skip41
	move.w	#6,d4
	bra.w	.skip45
.skip41
	cmpi.w	#3,d4
	bne.s	.skip42
	move.w	#5,d4
	bra.w	.skip45
.skip42
	cmpi.w	#5,d4
	bne.s	.skip43
	move.w	#3,d4
	bra.w	.skip45
.skip43
	cmpi.w	#6,d4
	bne.s	.skip44
	move.w	#2,d4
	bra.w	.skip45
.skip44
	cmpi.w	#7,d4
	bne.s	.skip45
	move.w	#1,d4
	bra.w	.skip45
.skip45
	move.w	d4,(a4)+
	move.w	#0,d4				; pixel 6
	btst.l	#2,d0
	beq.s	.skip46
	addi.b	#1,d4
.skip46
	btst.l	#2,d1
	beq.s	.skip47
	addi.b	#2,d4
.skip47
	btst.l	#2,d2
	beq.s	.skip48
	addi.b	#4,d4
.skip48
	cmpi.w	#1,d4
	bne.s	.skip49
	move.w	#7,d4
	bra.w	.skip54
.skip49
	cmpi.w	#2,d4
	bne.s	.skip50
	move.w	#6,d4
	bra.w	.skip54
.skip50
	cmpi.w	#3,d4
	bne.s	.skip51
	move.w	#5,d4
	bra.w	.skip54
.skip51
	cmpi.w	#5,d4
	bne.s	.skip52
	move.w	#3,d4
	bra.w	.skip54
.skip52
	cmpi.w	#6,d4
	bne.s	.skip53
	move.w	#2,d4
	bra.w	.skip54
.skip53
	cmpi.w	#7,d4
	bne.s	.skip54
	move.w	#1,d4
	bra.w	.skip54
.skip54
	move.w	d4,(a4)+
	move.w	#0,d4				; pixel 7
	btst.l	#1,d0
	beq.s	.skip55
	addi.b	#1,d4
.skip55
	btst.l	#1,d1
	beq.s	.skip56
	addi.b	#2,d4
.skip56
	btst.l	#1,d2
	beq.s	.skip57
	addi.b	#4,d4
.skip57
	cmpi.w	#1,d4
	bne.s	.skip58
	move.w	#7,d4
	bra.w	.skip63
.skip58
	cmpi.w	#2,d4
	bne.s	.skip59
	move.w	#6,d4
	bra.w	.skip63
.skip59
	cmpi.w	#3,d4
	bne.s	.skip60
	move.w	#5,d4
	bra.w	.skip63
.skip60
	cmpi.w	#5,d4
	bne.s	.skip61
	move.w	#3,d4
	bra.w	.skip63
.skip61
	cmpi.w	#6,d4
	bne.s	.skip62
	move.w	#2,d4
	bra.w	.skip63
.skip62
	cmpi.w	#7,d4
	bne.s	.skip63
	move.w	#1,d4
	bra.w	.skip63
.skip63
	move.w	d4,(a4)+
	move.w	#0,d4				; pixel 8
	btst.l	#0,d0
	beq.s	.skip64
	addi.b	#1,d4
.skip64
	btst.l	#0,d1
	beq.s	.skip65
	addi.b	#2,d4
.skip65
	btst.l	#0,d2
	beq.s	.skip66
	addi.b	#4,d4
.skip66
	cmpi.w	#1,d4
	bne.s	.skip67
	move.w	#7,d4
	bra.w	.skip72
.skip67
	cmpi.w	#2,d4
	bne.s	.skip68
	move.w	#6,d4
	bra.w	.skip72
.skip68
	cmpi.w	#3,d4
	bne.s	.skip69
	move.w	#5,d4
	bra.w	.skip72
.skip69
	cmpi.w	#5,d4
	bne.s	.skip70
	move.w	#3,d4
	bra.w	.skip72
.skip70
	cmpi.w	#6,d4
	bne.s	.skip71
	move.w	#2,d4
	bra.w	.skip72
.skip71
	cmpi.w	#7,d4
	bne.s	.skip72
	move.w	#1,d4
	bra.w	.skip72
.skip72
	move.w	d4,(a4)+
	dbf	d6,.tavu
	add.l	rivi_modulo,a0
	dbf	d7,.rivi
	rts

*----------------------------------------------------------------------------
* Pictures -> changes.  From the end to the beginning, so it can be done in
* the same memory.  * 16 = one line of the table.
*----------------------------------------------------------------------------
laske_muutokset:
	move.l	#kuvat,a0
	move.l	a0,a1
	add.l	kuvien_koko,a0
	add.l	kuvien_koko,a1
	add.l	kuvan_koko,a1
	move.l	muutoksia,d7
.loop
	move.w	-(a1),d0
	sub.w	-(a0),d0
	asl.w	#4,d0
	move.w	d0,(a1)
	move.w	-(a1),d0
	sub.w	-(a0),d0
	asl.w	#4,d0
	move.w	d0,(a1)
	move.w	-(a1),d0
	sub.w	-(a0),d0
	asl.w	#4,d0
	move.w	d0,(a1)
	move.w	-(a1),d0
	sub.w	-(a0),d0
	asl.w	#4,d0
	move.w	d0,(a1)
	move.w	-(a1),d0
	sub.w	-(a0),d0
	asl.w	#4,d0
	move.w	d0,(a1)
	move.w	-(a1),d0
	sub.w	-(a0),d0
	asl.w	#4,d0
	move.w	d0,(a1)
	move.w	-(a1),d0
	sub.w	-(a0),d0
	asl.w	#4,d0
	move.w	d0,(a1)
	move.w	-(a1),d0
	sub.w	-(a0),d0
	asl.w	#4,d0
	move.w	d0,(a1)
	dbf	d7,.loop
	rts

vaihda_naytto:
	move.l	naytto_piilo,d0			; double buffer
	move.l	naytto_nakyva,d1
	move.l	d0,naytto_nakyva
	move.l	d1,naytto_piilo
	move.w	d0,cop_rasteri_bpl1ptl
	swap	d0
	move.w	d0,cop_rasteri_bpl1pth
	swap	d0
	addi.l	#64,d0				; the second plane is on the next line of the same buffer
	move.w	d0,cop_rasteri_bpl2ptl
	swap	d0
	move.w	d0,cop_rasteri_bpl2pth
	swap	d0
	rts

*============================================================================
* DRAW THE DOTS / PIIRRA PISTEET
*
* Memory: 64 bytes per line in hires, the two planes are interleaved.  So one
* dot is 8 bytes, one below the other: 4 lines with 4 colours.
*============================================================================
piirra_pisteet:
	bsr.w	odota_blit
	lea	CUSTOM,a5
	move.w	#0,BLTCMOD(a5)
	move.w	#0,BLTBMOD(a5)
	move.w	#0,BLTAMOD(a5)
	move.w	#0,BLTDMOD(a5)
	move.l	#$1000000,BLTCON0(a5)		; channels D, D=0 (clear)
	move.l	naytto_piilo,d0
	move.l	d0,BLTDPT(a5)
	move.w	#$420,BLTSIZE(a5)		; clear 16 x 64 bytes...
	addi.l	#$400,d0
	bsr.w	odota_blit
	move.l	d0,BLTDPT(a5)
	move.w	#$5220,BLTSIZE(a5)		; ...and then the rest
; new brightness for all the dots, unrolled 8 times
	move.l	#pisteet,a0
	move.l	kuva_ptr,a4
	move.l	taulu_ptr,a6
	move.l	pisteita,d7
.kirkkaus
	move.w	(a4)+,d0
	add.w	askel,d0
	move.w	0(a6,d0.w),d0
	add.w	d0,(a0)+
	move.w	(a4)+,d0
	add.w	askel,d0
	move.w	0(a6,d0.w),d0
	add.w	d0,(a0)+
	move.w	(a4)+,d0
	add.w	askel,d0
	move.w	0(a6,d0.w),d0
	add.w	d0,(a0)+
	move.w	(a4)+,d0
	add.w	askel,d0
	move.w	0(a6,d0.w),d0
	add.w	d0,(a0)+
	move.w	(a4)+,d0
	add.w	askel,d0
	move.w	0(a6,d0.w),d0
	add.w	d0,(a0)+
	move.w	(a4)+,d0
	add.w	askel,d0
	move.w	0(a6,d0.w),d0
	add.w	d0,(a0)+
	move.w	(a4)+,d0
	add.w	askel,d0
	move.w	0(a6,d0.w),d0
	add.w	d0,(a0)+
	move.w	(a4)+,d0
	add.w	askel,d0
	move.w	0(a6,d0.w),d0
	add.w	d0,(a0)+
	dbf	d7,.kirkkaus
; one byte on the screen = one dot.  Jump to the routine of its size
	move.l	#pisteet,a0
	move.l	#piste_taulu,a1
	move.l	naytto_piilo,a2
	moveq	#0,d0
	move.l	piste_riveja,d7
.rivi
	moveq	#7,d6
.piste
	move.w	(a0)+,d0
	asl.w	#2,d0
	move.l	0(a1,d0.w),a3
	jsr	(a3)
	lea	1(a2),a2
	move.w	(a0)+,d0
	asl.w	#2,d0
	move.l	0(a1,d0.w),a3
	jsr	(a3)
	lea	1(a2),a2
	move.w	(a0)+,d0
	asl.w	#2,d0
	move.l	0(a1,d0.w),a3
	jsr	(a3)
	lea	1(a2),a2
	move.w	(a0)+,d0
	asl.w	#2,d0
	move.l	0(a1,d0.w),a3
	jsr	(a3)
	lea	1(a2),a2
	move.w	(a0)+,d0
	asl.w	#2,d0
	move.l	0(a1,d0.w),a3
	jsr	(a3)
	lea	1(a2),a2
	move.w	(a0)+,d0
	asl.w	#2,d0
	move.l	0(a1,d0.w),a3
	jsr	(a3)
	lea	1(a2),a2
	move.w	(a0)+,d0
	asl.w	#2,d0
	move.l	0(a1,d0.w),a3
	jsr	(a3)
	lea	1(a2),a2
	move.w	(a0)+,d0
	asl.w	#2,d0
	move.l	0(a1,d0.w),a3
	jsr	(a3)
	lea	1(a2),a2
	dbf	d6,.piste
	lea	$1c0(a2),a2			; to the next line of dots
	dbf	d7,.rivi
	rts

*----------------------------------------------------------------------------
* Eight sizes, two planes in turns.  Only so many bytes are written as the dot
* needs, the rest is clear already.
*----------------------------------------------------------------------------
piste7:
	move.b	#45,(a2)			; the biggest
	move.b	#51,$40(a2)
	move.b	#63,$80(a2)
	move.b	#64,$c0(a2)
	move.b	#63,$100(a2)
	move.b	#64,$140(a2)
	move.b	#45,$180(a2)
	move.b	#51,$1c0(a2)
	rts

piste6:
	move.b	#18,(a2)
	move.b	#30,$40(a2)
	move.b	#30,$80(a2)
	move.b	#33,$c0(a2)
	move.b	#30,$100(a2)
	move.b	#33,$140(a2)
	move.b	#18,$180(a2)
	move.b	#30,$1c0(a2)
	rts

piste5:
	move.b	#12,(a2)
	move.b	#12,$40(a2)
	move.b	#12,$80(a2)
	move.b	#18,$c0(a2)
	move.b	#12,$100(a2)
	move.b	#18,$140(a2)
	move.b	#12,$180(a2)
	move.b	#12,$1c0(a2)
	rts

piste4:
	move.b	#30,$80(a2)
	move.b	#18,$c0(a2)
	move.b	#22,$100(a2)
	move.b	#26,$140(a2)
	rts

piste3:
	move.b	#12,$80(a2)
	move.b	#8,$c0(a2)
	move.b	#12,$100(a2)
	move.b	#12,$140(a2)
	rts

piste2:
	move.b	#8,$80(a2)
	move.b	#12,$c0(a2)
	rts

piste1:
	move.b	#4,$80(a2)
	move.b	#4,$c0(a2)
	rts

piste0:
	rts					; nothing at all

odota_blit:
	btst.b	#14,CUSTOM+DMACONR
.loop
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop
	rts

odota_vbl:
	btst.b	#5,CUSTOM+INTREQR+1		; wait for the vertical blank bit
	beq.w	odota_vbl
	move.w	#$20,CUSTOM+INTREQ		; clear requests VERTB
	rts
taulu_ptr:
	dc.l	$00000000
askelia:					; steps * 2
	dc.w	$0000
	dc.w	$0000
rivi_modulo:
	dc.l	$00000000
kuvan_koko:					; bytes, as words
	dc.l	$00000000
kuvan_koko_w:
	dc.w	$0000
	dc.w	$0000
pisteita:					; dots / 8
	dc.l	$00000000
	dc.w	$0000,$0000
kuvien_koko:
	dc.l	$00000000
	dc.w	$0000,$0000
piste_riveja:
	dc.l	$00000000
kuvan_rivit:
	dc.l	$00000000
muutoksia:
	dc.l	$00000000
	dc.w	$0003,$0000,$0000
bplcon:
	dc.w	$0000
	dc.w	$0000,$0000,$0000
alku_ptr:
	dc.l	$00000000
muutos_maara:
	dc.w	$0000
	dc.w	$0029
hidastus:					; frames for one step
	dc.l	$00000004
hidastus_laskuri:
	dc.l	$00000000
askel:
	dc.w	$0000
	dc.w	$0000
kuva_ptr:
	dc.l	$00000000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
piste_taulu_vanha:				; DEAD: the same table once more
	dc.l	piste0,piste1,piste2,piste3
	dc.l	piste4,piste5,piste6,piste7
piste_taulu:
	dc.l	piste0,piste1,piste2,piste3
	dc.l	piste4,piste5,piste6,piste7

*----------------------------------------------------------------------------
* The changes divided to steps: one line = one change, from -7 to 7.  The
* pointer points to the middle, to the line of 0.
*----------------------------------------------------------------------------
askeleet5_alku:
	dc.w	-2,-1,-2,-1,-2,0,0,0
	dc.w	-1,-2,-1,-2,-1,0,0,0
	dc.w	-1,-1,-2,-1,-1,0,0,0
	dc.w	-1,-1,-1,-1,-1,0,0,0
	dc.w	-1,-1,0,-1,-1,0,0,0
	dc.w	-1,0,-1,0,-1,0,0,0
	dc.w	0,-1,0,-1,0,0,0,0
	dc.w	0,0,-1,0,0,0,0,0
askeleet5:					; 5 steps, sum = change
	dc.w	0,0,0,0,0,0,0,0
	dc.w	0,0,1,0,0,0,0,0
	dc.w	0,1,0,1,0,0,0,0
	dc.w	1,0,1,0,1,0,0,0
	dc.w	1,1,0,1,1,0,0,0
	dc.w	1,1,1,1,1,0,0,0
	dc.w	1,1,2,1,1,0,0,0
	dc.w	1,2,1,2,1,0,0,0
	dc.w	2,1,2,1,2,0,0,0
	dc.w	-3,-2,-3,0,0,0,0,0
	dc.w	-2,-3,-2,0,0,0,0,0
	dc.w	-2,-2,-2,0,0,0,0,0
	dc.w	-2,-1,-2,0,0,0,0,0
	dc.w	-1,-2,-1,0,0,0,0,0
	dc.w	-1,-1,-1,0,0,0,0,0
	dc.w	-1,0,-1,0,0,0,0,0
	dc.w	0,-1,0,0,0,0,0,0
askeleet3:					; 3 steps, sum = change
	dc.w	0,0,0,0,0,0,0,0
	dc.w	0,1,0,0,0,0,0,0
	dc.w	1,0,1,0,0,0,0,0
	dc.w	1,1,1,0,0,0,0,0
	dc.w	1,2,1,0,0,0,0,0
	dc.w	2,1,2,0,0,0,0,0
	dc.w	2,2,2,0,0,0,0,0
	dc.w	2,3,2,0,0,0,0,0
	dc.w	3,2,3,0,0,0,0,0
naytto_piilo:
	dc.l	$00000000
naytto_nakyva:
	dc.l	$00000000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
gfxname:					; DEAD: never used
	dc.b	"graphics.library",0
	dc.b	0
cop_rasteri:
	dc.w	DIWSTRT,$2081
	dc.w	DIWSTOP,$20c1
	dc.w	DDFSTRT,$004c
	dc.w	DDFSTOP,$00c4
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
cop_rasteri_bpl1mod:
	dc.w	$0000
	dc.w	BPL2MOD
cop_rasteri_bpl2mod:
	dc.w	$0000
	dc.w	COLOR00,$0205
	dc.w	COLOR01,$0fc5
	dc.w	COLOR02,$0e99
	dc.w	COLOR03,$0e58
	dc.w	COLOR04,$0fff
	dc.w	COLOR05,$0fff
	dc.w	COLOR06,$0fff
	dc.w	COLOR07,$0fff
	dc.w	COLOR08,$0fff
	dc.w	COLOR09,$0fff
	dc.w	COLOR10,$0fff
	dc.w	COLOR11,$0fff
	dc.w	COLOR12,$0fff
	dc.w	COLOR13,$0fff
	dc.w	COLOR14,$0fff
	dc.w	COLOR15,$0fff
	dc.w	COLOR16,$0fff
	dc.w	COLOR17,$0fff
	dc.w	COLOR18,$0fff
	dc.w	COLOR19,$0fff
	dc.w	COLOR20,$0fff
	dc.w	COLOR21,$0fff
	dc.w	COLOR22,$0fff
	dc.w	COLOR23,$0fff
	dc.w	COLOR24,$0fff
	dc.w	COLOR25,$0fff
	dc.w	COLOR26,$0fff
	dc.w	COLOR27,$0fff
	dc.w	COLOR28,$0fff
	dc.w	COLOR29,$0fff
	dc.w	COLOR30,$0fff
	dc.w	COLOR31,$0fff
	dc.w	$1901,$fffe			; wait line 25
	dc.w	BPL1PTH
cop_rasteri_bpl1pth:
	dc.w	$0000
	dc.w	BPL1PTL
cop_rasteri_bpl1ptl:
	dc.w	$0000
	dc.w	BPL2PTH
cop_rasteri_bpl2pth:
	dc.w	$0000
	dc.w	BPL2PTL
cop_rasteri_bpl2ptl:
	dc.w	$0000
	dc.w	BPL3PTH,$0000
	dc.w	BPL3PTL,$0000
	dc.w	BPL4PTH,$0000
	dc.w	BPL4PTL,$0000
	dc.w	BPL5PTH,$0000
	dc.w	BPL5PTL,$0000
	dc.w	BPL6PTH,$0000
	dc.w	BPL6PTL,$0000
	dc.w	$4107,$fffe			; wait line 65
	dc.w	COLOR00
cop_rasteri_color00:
	dc.w	$0205
	dc.w	$4207,$fffe			; wait line 66
	dc.w	COLOR00,$0205
	dc.w	$6901,$fffe			; wait line 105
	dc.w	BPLCON0
cop_rasteri_bplcon0:
	dc.w	$0000
cop_rasteri_bltddat:
	dc.w	$e901,$fffe			; wait line 233
	dc.w	BPLCON0,$0000			; 0 bitplanes
	dc.w	$ffe1,$fffe			; wait line 255
	dc.w	$0d07,$fffe			; wait line 13
	dc.w	COLOR00
cop_rasteri_color002:
	dc.w	$0205
	dc.w	$0e07,$fffe			; wait line 14
	dc.w	COLOR00,$0205
	dc.w	$ffe1,$fffe			; wait line 255
	dc.w	$ffff
	dc.w	$fffe
kukka_kuvat:					; 64 x 559, 3 interleaved planes: 13 pictures
	incbin	"data/part3/flower.raw"		; 13416 bytes
paa_kuvat:					; 64 x 32 x 14
	incbin	"data/part3/head.raw"		; 10752 bytes
tyhja_kuva:
	ds.w	12
