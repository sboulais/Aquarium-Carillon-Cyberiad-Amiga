*----------------------------------------------------------------------------
* fusion.s - part 3: FUSION, wave text / aaltoteksti
* Part 3: "FUSION" in big letters that wave like a sheet, and a second text.
*
* The wave has its own y for EVERY PIXEL COLUMN, but it needs only one small
* blit for 4 columns.  This is how / nain se toimii:
*
* In 4 neighbour columns a smooth curve can make only a few different steps.
* All the steps that can happen were listed: 37 combinations, and if we forget
* where the piece starts, they need only 17 different "bent" pictures of a
* letter.  These are drawn in memory before the start, pixel column by pixel
* column.  In the main loop we look at the 4 y values, find the bent picture
* with three subtractions and two tables, and blit 4 columns at a time with a mask.
*
* It is just as if the letters were made of rubber (kumia).
*----------------------------------------------------------------------------

	include	"custom.i"

kuva_taulu	equ	$2d2ca		; 3 steps -> offset of the bent picture
koko_taulu	equ	$2d4c2		; 3 steps -> BLTSIZE and correction for y
nollat		equ	$2d6ba		; only zeros, for the movem
teksti_osoitteet	equ	$2d70a	; the text as pointers
kirjain_taulu	equ	$2e6aa		; ASCII -> two halves of a letter
naytto1		equ	$2ea6a
naytto2		equ	$3926a
sini_rivi	equ	$43a6a		; y for every pixel column, 352 words
rivi_taulu	equ	$43d4a		; y -> offset on the screen, 300 longs
taivutetut	equ	$441fa		; the bent letters / taivutetut kirjaimet, 184 KB
LEVEYS		equ	42		; bytes per line and plane, the planes are interleaved
TASOT		equ	3
KORKEUS		equ	38		; of a letter

	org	$29000

aseta_taulu:
	dc.l	fuusio
	dc.l	nussi

fuusio:
	move.l	#txt_fuusio,teksti_lahde	; text 1: FUSION
	bsr.w	aalto
	move.w	#$7ff0,CUSTOM+DMACON		; disable DISK+SPRITE+BLITTER+COPPER+BITPLANE+MASTER+BLITHOG
	rts

nussi:
	move.l	#txt_nussi,teksti_lahde		; text 2: something in bad Finnish (sic)
	bsr.w	aalto
	move.w	#$7ff0,CUSTOM+DMACON		; disable DISK+SPRITE+BLITTER+COPPER+BITPLANE+MASTER+BLITHOG
	rts

aalto:
	move.w	#0,cop_aalto_bplcon0
	move.w	#88,cop_aalto_bpl1mod
	move.w	#88,cop_aalto_bpl2mod
	move.w	#56,cop_aalto_ddfstrt
	move.w	#200,cop_aalto_ddfstop
	lea	cop_aalto,a0			; the display window: 40 bytes from 42
	move.l	a0,CUSTOM+COP1LC
	move.w	#$83c0,CUSTOM+DMACON		; enable BLITTER+COPPER+BITPLANE+MASTER
; clear the "empty letter"
	move.l	#kuva_taulu,a0
	move.l	#taivutetut,a1
	bsr.w	tyhjenna
; the step tables are written as pixels, change them to table offsets:
; (step + 2) * 4
	lea	askel_lista,a0
.askeleet
	move.l	(a0),d0
	addi.l	#2,d0
	mulu.w	#4,d0
	move.l	d0,(a0)+
	cmp.l	#aalto1,a0
	bne.s	.askeleet
; y -> offset: 42 bytes * 3 planes
	lea	rivi_taulu,a0
	clr.l	d0
	move.l	#$12b,d7
.rivit
	move.l	d0,(a0)+
	addi.l	#126,d0
	dbf	d7,.rivit
; clear the room for the bent letters: 9 * 20 KB
	move.l	#taivutetut,d0
	move.l	#8,d7
.tyhjenna
	bsr.w	odota_blit
	move.l	d0,CUSTOM+BLTDPT
	move.l	#$1000000,CUSTOM+BLTCON0	; channels D, D=0 (clear)
	move.w	#0,CUSTOM+BLTDMOD
	move.w	#$4028,CUSTOM+BLTSIZE		; 256 lines x 40 words
	addi.l	#$5000,d0
	dbf	d7,.tyhjenna
	move.w	#$5801,sini_koko		; BLTSIZE: 352 lines x 1 word
	move.l	#21,sini_kerrat			; 22 * 16 additions
	move.l	#18,palstoja			; 19 words per line
	move.l	#kirjaimet,kirjaimet_ptr
	move.w	#46,kirjain_modulo		; modulo of the letters: 48 bytes - 2 bytes, written in the code
	jsr	alusta
	move.l	#2,kirjain_askel		; next half of a letter: 2 bytes
	jsr	taivuta				; now make the bent letters
; where every half letter begins: a table with 2 pointers for every ASCII code
	lea	kirjain_jarjestys2,a0
	move.w	kirjain_koko,d1
	ext.l	d1
	clr.l	d0
.osoite
	moveq	#0,d4
	move.b	(a0)+,d4
	cmpi.w	#255,d4
	bne.w	.kaksi
	bra.w	.skip
	subi.b	#32,d4				; DEAD CODE: the version with one pointer only
	asl.l	#3,d4
	lea	kirjain_taulu,a1
	add.w	d4,a1
	move.l	d0,(a1)
	add.l	d1,d0
	jmp	.osoite
.kaksi
	subi.b	#32,d4
	asl.l	#3,d4
	lea	kirjain_taulu,a1
	add.w	d4,a1
	move.l	d0,(a1)
	add.l	d1,d0
	add.l	#4,a1
	move.l	d0,(a1)
	add.l	d1,d0
	jmp	.osoite
; change the text to a list of pointers
.skip
	move.l	teksti_lahde,a0
	lea	teksti_osoitteet,a2
.teksti
	moveq	#0,d4
	move.b	(a0)+,d4
	cmpi.w	#255,d4
	bne.w	.ei_loppu
	bra.w	.teksti_loppu
.ei_loppu
	subi.b	#32,d4
	asl.l	#3,d4
	cmpi.l	#0,d4
	bne.w	.ei_vali
	move.l	#$ffff,(a2)+
	jmp	.teksti
	lea	kirjain_taulu,a1		; DEAD CODE: the version with one pointer only
	add.w	d4,a1
	move.l	(a1),d4
	addi.l	#taivutetut,d4
	move.l	d4,(a2)+
	jmp	.teksti
.ei_vali
	lea	kirjain_taulu,a1		; $ffff = space, nothing is drawn (vali)
	add.w	d4,a1
	move.l	(a1),d4
	addi.l	#taivutetut,d4
	move.l	d4,(a2)+
	moveq	#0,d4
	move.l	4(a1),d4
	addi.l	#taivutetut,d4
	move.l	d4,(a2)+
	jmp	.teksti
.teksti_loppu
	move.l	#255,(a2)			; $ff = end of the text

*----------------------------------------------------------------------------
* Main loop / paasilmukka
*----------------------------------------------------------------------------
silmukka:
	btst.b	#5,CUSTOM+INTREQR+1
	beq.w	silmukka
	move.w	#$20,CUSTOM+INTREQ		; wait for the vertical blank
	bsr.w	vaihda_naytto
; smooth scroll in the hardware: 16 - position, for both playfields
	moveq	#0,d0
	move.w	#16,d0
	sub.w	sijainti,d0
	cmpi.w	#16,d0
	bne.w	.vieritys
	move.w	#0,d0
.vieritys
	move.w	d0,d1
	asl.w	#4,d1
	add.w	d0,d1
	move.w	d1,cop_aalto_bplcon1
	bsr.w	tyhjenna_naytto			; clear...
	bsr.w	piirra_aalto			; ...and draw
	cmpi.w	#1,loppu_lippu
	bne.s	silmukka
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

alusta:
	move.l	#teksti_osoitteet,teksti_ptr
	move.l	#naytto1,naytto_piilo
	move.l	#naytto2,naytto_nakyva
	move.l	#aalto1_loppu,aalto1_ptr	; end of the first period: it is read backwards
	move.l	#aalto2,aalto2_ptr
	move.w	korkeus,d0			; size of a half letter: 38 lines * 3 planes * 2 bytes
	move.w	tasoja,d1
	mulu.w	d0,d1
	mulu.w	#2,d1
	move.l	d1,koko
	move.w	d1,rivit_yht
	rts

*============================================================================
* THE BENT LETTERS / TAIVUTETUT KIRJAIMET
*
* For all the 24 half letters: draw it 17 times, every time with another set
* of steps.  A letter of 16 columns = 16 blits with a mask of only one pixel
* (BLTAFWM) and D = A or B: the columns are added together.
*
* The 17 pictures have different heights, because the bend needs 0-4 lines more.
*
* 24 * 17 * 16 = 6528 blits: that is why the screen is empty for a moment.
*============================================================================
taivuta:
	lea	kirjain_jarjestys,a0
	move.l	kirjaimet_ptr,d4		; picture of the letters
	move.l	#taivutetut,d0
	move.w	rivit_yht,d3
	lsl.w	#5,d3				; BLTSIZE: 114 lines x 1 word (planes together)
	addi.w	#1,d3
	move.l	#muodot,a6
	jsr	odota_blit
	move.w	#0,CUSTOM+BLTCON1
	move.w	#$ffff,CUSTOM+BLTALWM
	move.w	#0,CUSTOM+BLTCMOD
	move.w	#0,CUSTOM+BLTBMOD
kirjain_modulo	equ	*+2			; modulo, written by the init code
	move.w	#0,CUSTOM+BLTAMOD
	move.w	#0,CUSTOM+BLTDMOD
	move.w	#$dfc,CUSTOM+BLTCON0		; channels ABD, D=A OR B
.kirjain
	moveq	#0,d5
	move.b	(a0)+,d5
	cmpi.w	#255,d5
	bne.w	.piirra
	bra.w	.valmis
.piirra
	move.w	#$8000,d2			; $8000 = the first column
	move.w	#15,d7
	lea	muodot,a6			; steps of the 17 shapes
.loop
	move.l	d0,d1
	move.w	(a6)+,d5
	lsl.w	#1,d5
	mulu.w	tasoja,d5
	add.l	d5,d1
	bsr.w	odota_blit
	move.l	d4,CUSTOM+BLTAPT
	move.l	d1,CUSTOM+BLTDPT
	move.l	d1,CUSTOM+BLTBPT
	move.w	d2,CUSTOM+BLTAFWM
	move.w	d3,CUSTOM+BLTSIZE
	ror.w	#1,d2
	dbf	d7,.loop
	add.l	koko,d0				; next shape
	move.w	#$8000,d2
	move.w	#15,d7
.loop2
	move.l	d0,d1
	move.w	(a6)+,d5
	lsl.w	#1,d5
	mulu.w	tasoja,d5
	add.l	d5,d1
	bsr.w	odota_blit
	move.l	d4,CUSTOM+BLTAPT
	move.l	d1,CUSTOM+BLTDPT
	move.l	d1,CUSTOM+BLTBPT
	move.w	d2,CUSTOM+BLTAFWM
	move.w	d3,CUSTOM+BLTSIZE
	ror.w	#1,d2
	dbf	d7,.loop2
	add.l	koko,d0
	move.w	tasoja,d1
	mulu.w	#2,d1
	add.l	d1,d0
	move.w	#$8000,d2
	move.w	#15,d7
.loop3
	move.l	d0,d1
	move.w	(a6)+,d5
	lsl.w	#1,d5
	mulu.w	tasoja,d5
	add.l	d5,d1
	bsr.w	odota_blit
	move.l	d4,CUSTOM+BLTAPT
	move.l	d1,CUSTOM+BLTDPT
	move.l	d1,CUSTOM+BLTBPT
	move.w	d2,CUSTOM+BLTAFWM
	move.w	d3,CUSTOM+BLTSIZE
	ror.w	#1,d2
	dbf	d7,.loop3
	add.l	koko,d0
	move.w	tasoja,d1
	mulu.w	#2,d1
	add.l	d1,d0
	move.w	#$8000,d2
	move.w	#15,d7
.loop4
	move.l	d0,d1
	move.w	(a6)+,d5
	lsl.w	#1,d5
	mulu.w	tasoja,d5
	add.l	d5,d1
	bsr.w	odota_blit
	move.l	d4,CUSTOM+BLTAPT
	move.l	d1,CUSTOM+BLTDPT
	move.l	d1,CUSTOM+BLTBPT
	move.w	d2,CUSTOM+BLTAFWM
	move.w	d3,CUSTOM+BLTSIZE
	ror.w	#1,d2
	dbf	d7,.loop4
	add.l	koko,d0
	move.w	tasoja,d1
	mulu.w	#2,d1
	add.l	d1,d0
	move.w	#$8000,d2
	move.w	#15,d7
.loop5
	move.l	d0,d1
	move.w	(a6)+,d5
	lsl.w	#1,d5
	mulu.w	tasoja,d5
	add.l	d5,d1
	bsr.w	odota_blit
	move.l	d4,CUSTOM+BLTAPT
	move.l	d1,CUSTOM+BLTDPT
	move.l	d1,CUSTOM+BLTBPT
	move.w	d2,CUSTOM+BLTAFWM
	move.w	d3,CUSTOM+BLTSIZE
	ror.w	#1,d2
	dbf	d7,.loop5
	add.l	koko,d0
	move.w	tasoja,d1
	mulu.w	#2,d1
	add.l	d1,d0
	move.w	#$8000,d2
	move.w	#15,d7
.loop6
	move.l	d0,d1
	move.w	(a6)+,d5
	lsl.w	#1,d5
	mulu.w	tasoja,d5
	add.l	d5,d1
	bsr.w	odota_blit
	move.l	d4,CUSTOM+BLTAPT
	move.l	d1,CUSTOM+BLTDPT
	move.l	d1,CUSTOM+BLTBPT
	move.w	d2,CUSTOM+BLTAFWM
	move.w	d3,CUSTOM+BLTSIZE
	ror.w	#1,d2
	dbf	d7,.loop6
	add.l	koko,d0
	move.w	tasoja,d1
	mulu.w	#2,d1
	add.l	d1,d0
	move.w	#$8000,d2
	move.w	#15,d7
.loop7
	move.l	d0,d1
	move.w	(a6)+,d5
	lsl.w	#1,d5
	mulu.w	tasoja,d5
	add.l	d5,d1
	bsr.w	odota_blit
	move.l	d4,CUSTOM+BLTAPT
	move.l	d1,CUSTOM+BLTDPT
	move.l	d1,CUSTOM+BLTBPT
	move.w	d2,CUSTOM+BLTAFWM
	move.w	d3,CUSTOM+BLTSIZE
	ror.w	#1,d2
	dbf	d7,.loop7
	add.l	koko,d0
	move.w	tasoja,d1
	mulu.w	#2,d1
	add.l	d1,d0
	move.w	#$8000,d2
	move.w	#15,d7
.loop8
	move.l	d0,d1
	move.w	(a6)+,d5
	lsl.w	#1,d5
	mulu.w	tasoja,d5
	add.l	d5,d1
	bsr.w	odota_blit
	move.l	d4,CUSTOM+BLTAPT
	move.l	d1,CUSTOM+BLTDPT
	move.l	d1,CUSTOM+BLTBPT
	move.w	d2,CUSTOM+BLTAFWM
	move.w	d3,CUSTOM+BLTSIZE
	ror.w	#1,d2
	dbf	d7,.loop8
	add.l	koko,d0
	move.w	tasoja,d1
	mulu.w	#4,d1
	add.l	d1,d0
	move.w	#$8000,d2
	move.w	#15,d7
.loop9
	move.l	d0,d1
	move.w	(a6)+,d5
	lsl.w	#1,d5
	mulu.w	tasoja,d5
	add.l	d5,d1
	bsr.w	odota_blit
	move.l	d4,CUSTOM+BLTAPT
	move.l	d1,CUSTOM+BLTDPT
	move.l	d1,CUSTOM+BLTBPT
	move.w	d2,CUSTOM+BLTAFWM
	move.w	d3,CUSTOM+BLTSIZE
	ror.w	#1,d2
	dbf	d7,.loop9
	add.l	koko,d0
	move.w	tasoja,d1
	mulu.w	#4,d1
	add.l	d1,d0
	move.w	#$8000,d2
	move.w	#15,d7
.loop10
	move.l	d0,d1
	move.w	(a6)+,d5
	lsl.w	#1,d5
	mulu.w	tasoja,d5
	add.l	d5,d1
	bsr.w	odota_blit
	move.l	d4,CUSTOM+BLTAPT
	move.l	d1,CUSTOM+BLTDPT
	move.l	d1,CUSTOM+BLTBPT
	move.w	d2,CUSTOM+BLTAFWM
	move.w	d3,CUSTOM+BLTSIZE
	ror.w	#1,d2
	dbf	d7,.loop10
	add.l	koko,d0
	move.w	tasoja,d1
	mulu.w	#4,d1
	add.l	d1,d0
	move.w	#$8000,d2
	move.w	#15,d7
.loop11
	move.l	d0,d1
	move.w	(a6)+,d5
	lsl.w	#1,d5
	mulu.w	tasoja,d5
	add.l	d5,d1
	bsr.w	odota_blit
	move.l	d4,CUSTOM+BLTAPT
	move.l	d1,CUSTOM+BLTDPT
	move.l	d1,CUSTOM+BLTBPT
	move.w	d2,CUSTOM+BLTAFWM
	move.w	d3,CUSTOM+BLTSIZE
	ror.w	#1,d2
	dbf	d7,.loop11
	add.l	koko,d0
	move.w	tasoja,d1
	mulu.w	#4,d1
	add.l	d1,d0
	move.w	#$8000,d2
	move.w	#15,d7
.loop12
	move.l	d0,d1
	move.w	(a6)+,d5
	lsl.w	#1,d5
	mulu.w	tasoja,d5
	add.l	d5,d1
	bsr.w	odota_blit
	move.l	d4,CUSTOM+BLTAPT
	move.l	d1,CUSTOM+BLTDPT
	move.l	d1,CUSTOM+BLTBPT
	move.w	d2,CUSTOM+BLTAFWM
	move.w	d3,CUSTOM+BLTSIZE
	ror.w	#1,d2
	dbf	d7,.loop12
	add.l	koko,d0
	move.w	tasoja,d1
	mulu.w	#4,d1
	add.l	d1,d0
	move.w	#$8000,d2
	move.w	#15,d7
.loop13
	move.l	d0,d1
	move.w	(a6)+,d5
	lsl.w	#1,d5
	mulu.w	tasoja,d5
	add.l	d5,d1
	bsr.w	odota_blit
	move.l	d4,CUSTOM+BLTAPT
	move.l	d1,CUSTOM+BLTDPT
	move.l	d1,CUSTOM+BLTBPT
	move.w	d2,CUSTOM+BLTAFWM
	move.w	d3,CUSTOM+BLTSIZE
	ror.w	#1,d2
	dbf	d7,.loop13
	add.l	koko,d0
	move.w	tasoja,d1
	mulu.w	#4,d1
	add.l	d1,d0
	move.w	#$8000,d2
	move.w	#15,d7
.loop14
	move.l	d0,d1
	move.w	(a6)+,d5
	lsl.w	#1,d5
	mulu.w	tasoja,d5
	add.l	d5,d1
	bsr.w	odota_blit
	move.l	d4,CUSTOM+BLTAPT
	move.l	d1,CUSTOM+BLTDPT
	move.l	d1,CUSTOM+BLTBPT
	move.w	d2,CUSTOM+BLTAFWM
	move.w	d3,CUSTOM+BLTSIZE
	ror.w	#1,d2
	dbf	d7,.loop14
	add.l	koko,d0
	move.w	tasoja,d1
	mulu.w	#6,d1
	add.l	d1,d0
	move.w	#$8000,d2
	move.w	#15,d7
.loop15
	move.l	d0,d1
	move.w	(a6)+,d5
	lsl.w	#1,d5
	mulu.w	tasoja,d5
	add.l	d5,d1
	bsr.w	odota_blit
	move.l	d4,CUSTOM+BLTAPT
	move.l	d1,CUSTOM+BLTDPT
	move.l	d1,CUSTOM+BLTBPT
	move.w	d2,CUSTOM+BLTAFWM
	move.w	d3,CUSTOM+BLTSIZE
	ror.w	#1,d2
	dbf	d7,.loop15
	add.l	koko,d0
	move.w	tasoja,d1
	mulu.w	#6,d1
	add.l	d1,d0
	move.w	#$8000,d2
	move.w	#15,d7
.loop16
	move.l	d0,d1
	move.w	(a6)+,d5
	lsl.w	#1,d5
	mulu.w	tasoja,d5
	add.l	d5,d1
	bsr.w	odota_blit
	move.l	d4,CUSTOM+BLTAPT
	move.l	d1,CUSTOM+BLTDPT
	move.l	d1,CUSTOM+BLTBPT
	move.w	d2,CUSTOM+BLTAFWM
	move.w	d3,CUSTOM+BLTSIZE
	ror.w	#1,d2
	dbf	d7,.loop16
	add.l	koko,d0
	move.w	tasoja,d1
	mulu.w	#8,d1
	add.l	d1,d0
	move.w	#$8000,d2
	move.w	#15,d7
.loop17
	move.l	d0,d1
	move.w	(a6)+,d5
	lsl.w	#1,d5
	mulu.w	tasoja,d5
	add.l	d5,d1
	bsr.w	odota_blit
	move.l	d4,CUSTOM+BLTAPT
	move.l	d1,CUSTOM+BLTDPT
	move.l	d1,CUSTOM+BLTBPT
	move.w	d2,CUSTOM+BLTAFWM
	move.w	d3,CUSTOM+BLTSIZE
	ror.w	#1,d2
	dbf	d7,.loop17
	add.l	koko,d0
	move.w	tasoja,d1
	mulu.w	#8,d1
	add.l	d1,d0
	add.l	kirjain_askel,d4		; next half letter
	jmp	.kirjain
.valmis
; Size of all the 17 pictures of one half letter.  d2 is not cleared, it still
; has $8000 from the drawing... but $8000 * 6 is 0 in 16 bits.  Pure luck (tuuria)!
	move.w	rivit_yht,d0
	move.w	d0,rivit_yht2
	add.w	rivit_yht,d2
	move.w	tasoja,d1
	mulu.w	#2,d1
	add.w	d1,d2
	mulu.w	#6,d2
	add.w	d2,d0
	move.w	rivit_yht,d2
	move.w	tasoja,d1
	mulu.w	#4,d1
	add.w	d1,d2
	mulu.w	#6,d2
	add.w	d2,d0
	move.w	rivit_yht,d2
	move.w	tasoja,d1
	mulu.w	#6,d1
	add.w	d1,d2
	mulu.w	#2,d2
	add.w	d2,d0
	move.w	rivit_yht,d2
	move.w	tasoja,d1
	mulu.w	#8,d1
	add.w	d1,d2
	mulu.w	#2,d2
	add.w	d2,d0
	move.w	d0,kirjain_koko
; Table for the main loop: 3 steps -> picture and size.  37 times the same
; thing, this was done with copy and paste.
	lea	askel_lista,a6
	lea	painot1,a2
	lea	kuva_taulu,a3
	lea	koko_taulu,a4
	jsr	laske_indeksi
	move.l	#0,d2				; offset of the picture
	move.l	d2,0(a3,d5.w)
	move.l	d2,apu				; (the shapes are in the same order as the lists of steps)
	moveq	#0,d2
	move.w	rivit_yht2,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)			; BLTSIZE
	move.w	#24,2(a4,d5.w)			; correction for y: 24 bytes = 6 lines, less if the piece goes up
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	move.l	d2,0(a3,d5.w)
	moveq	#0,d2
	move.w	rivit_yht2,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#24,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	move.l	d2,0(a3,d5.w)
	moveq	#0,d2
	move.w	rivit_yht2,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#24,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	move.l	d2,0(a3,d5.w)
	moveq	#0,d2
	move.w	rivit_yht2,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#24,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	move.l	d2,0(a3,d5.w)
	moveq	#0,d2
	move.w	rivit_yht2,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#24,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	move.l	d2,0(a3,d5.w)
	moveq	#0,d2
	move.w	rivit_yht2,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#24,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	move.l	d2,0(a3,d5.w)
	moveq	#0,d2
	move.w	rivit_yht2,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#24,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	move.l	d2,0(a3,d5.w)
	moveq	#0,d2
	move.w	rivit_yht2,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#24,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	move.l	d2,0(a3,d5.w)
	moveq	#0,d2
	move.w	rivit_yht2,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#24,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	add.w	rivit_yht2,d2
	move.l	d2,0(a3,d5.w)
	move.l	d2,apu
	moveq	#0,d2
	move.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#2,d3
	add.w	d3,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#24,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	add.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#2,d3
	add.l	d3,d2
	move.l	d2,0(a3,d5.w)
	move.l	d2,apu
	moveq	#0,d2
	move.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#2,d3
	add.w	d3,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#20,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	add.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#2,d3
	add.l	d3,d2
	move.l	d2,0(a3,d5.w)
	move.l	d2,apu
	moveq	#0,d2
	move.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#2,d3
	add.w	d3,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#24,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	add.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#2,d3
	add.l	d3,d2
	move.l	d2,0(a3,d5.w)
	move.l	d2,apu
	moveq	#0,d2
	move.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#2,d3
	add.w	d3,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#24,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	add.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#2,d3
	add.l	d3,d2
	move.l	d2,0(a3,d5.w)
	move.l	d2,apu
	moveq	#0,d2
	move.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#2,d3
	add.w	d3,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#20,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	add.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#2,d3
	add.l	d3,d2
	move.l	d2,0(a3,d5.w)
	move.l	d2,apu
	moveq	#0,d2
	move.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#2,d3
	add.w	d3,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#20,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	add.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#2,d3
	add.l	d3,d2
	move.l	d2,0(a3,d5.w)
	move.l	d2,apu
	moveq	#0,d2
	move.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#4,d3
	add.w	d3,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#24,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	add.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#4,d3
	add.l	d3,d2
	move.l	d2,0(a3,d5.w)
	move.l	d2,apu
	moveq	#0,d2
	move.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#4,d3
	add.w	d3,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#16,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	add.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#4,d3
	add.l	d3,d2
	move.l	d2,0(a3,d5.w)
	move.l	d2,apu
	moveq	#0,d2
	move.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#4,d3
	add.w	d3,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#24,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	add.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#4,d3
	add.l	d3,d2
	move.l	d2,0(a3,d5.w)
	move.l	d2,apu
	moveq	#0,d2
	move.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#4,d3
	add.w	d3,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#24,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	move.l	d2,0(a3,d5.w)
	moveq	#0,d2
	move.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#4,d3
	add.w	d3,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#24,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	move.l	d2,0(a3,d5.w)
	moveq	#0,d2
	move.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#4,d3
	add.w	d3,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#24,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	move.l	d2,0(a3,d5.w)
	moveq	#0,d2
	move.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#4,d3
	add.w	d3,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#24,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	add.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#4,d3
	add.l	d3,d2
	move.l	d2,0(a3,d5.w)
	move.l	d2,apu
	moveq	#0,d2
	move.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#4,d3
	add.w	d3,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#16,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	add.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#4,d3
	add.l	d3,d2
	move.l	d2,0(a3,d5.w)
	move.l	d2,apu
	moveq	#0,d2
	move.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#4,d3
	add.w	d3,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#16,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	move.l	d2,0(a3,d5.w)
	moveq	#0,d2
	move.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#4,d3
	add.w	d3,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#16,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	move.l	d2,0(a3,d5.w)
	moveq	#0,d2
	move.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#4,d3
	add.w	d3,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#16,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	move.l	d2,0(a3,d5.w)
	moveq	#0,d2
	move.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#4,d3
	add.w	d3,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#16,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	add.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#4,d3
	add.l	d3,d2
	move.l	d2,0(a3,d5.w)
	move.l	d2,apu
	moveq	#0,d2
	move.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#6,d3
	add.w	d3,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#24,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	move.l	d2,0(a3,d5.w)
	moveq	#0,d2
	move.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#6,d3
	add.w	d3,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#24,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	move.l	d2,0(a3,d5.w)
	moveq	#0,d2
	move.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#6,d3
	add.w	d3,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#24,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	add.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#6,d3
	add.l	d3,d2
	move.l	d2,0(a3,d5.w)
	move.l	d2,apu
	moveq	#0,d2
	move.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#6,d3
	add.w	d3,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#12,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	move.l	d2,0(a3,d5.w)
	moveq	#0,d2
	move.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#6,d3
	add.w	d3,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#12,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	move.l	d2,0(a3,d5.w)
	moveq	#0,d2
	move.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#6,d3
	add.w	d3,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#12,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	add.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#6,d3
	add.l	d3,d2
	move.l	d2,0(a3,d5.w)
	move.l	d2,apu
	moveq	#0,d2
	move.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#8,d3
	add.w	d3,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#24,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	move.l	d2,0(a3,d5.w)
	moveq	#0,d2
	move.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#8,d3
	add.w	d3,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#24,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	add.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#8,d3
	add.l	d3,d2
	move.l	d2,0(a3,d5.w)
	move.l	d2,apu
	moveq	#0,d2
	move.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#8,d3
	add.w	d3,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#8,2(a4,d5.w)
	add.l	#16,a6
	jsr	laske_indeksi
	move.l	apu,d2
	move.l	d2,0(a3,d5.w)
	moveq	#0,d2
	move.w	rivit_yht2,d2
	move.w	tasoja,d3
	mulu.w	#8,d3
	add.w	d3,d2
	lsl.w	#5,d2
	addq.w	#1,d2
	move.w	d2,0(a4,d5.w)
	move.w	#8,2(a4,d5.w)
	add.l	#16,a6
	jmp	laske_indeksi_loppu

*----------------------------------------------------------------------------
* Four y values -> index of the table.  a6 = the four values, a2 = weights.
*
*   index = (y2-y1+2) * 5*5*4 + (y3-y2+2) * 5*4 + (y4-y3+2) * 4
*
* Without a multiplication: the weights are from two tables.
*----------------------------------------------------------------------------
laske_indeksi:
	move.l	$c(a6),d1
	sub.l	8(a6),d1
	addq.l	#8,d1
	move.l	d1,d5
	move.l	8(a6),d1
	sub.l	4(a6),d1
	addq.l	#8,d1
	add.l	$14(a2,d1.w),d5
	move.l	4(a6),d1
	sub.l	(a6),d1
	addq.l	#8,d1
	add.l	0(a2,d1.w),d5
	rts

laske_indeksi_loppu:
	rts

odota_blit:
	btst.b	#14,CUSTOM+DMACONR
.loop
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop
	rts

vaihda_naytto:
	move.l	naytto_piilo,d0			; double buffer, 3 interleaved planes
	move.l	naytto_nakyva,d1
	move.l	d0,naytto_nakyva
	move.l	d1,naytto_piilo
	move.l	naytto_piilo,d0
	move.w	d0,cop_aalto_bpl1ptl
	swap	d0
	move.w	d0,cop_aalto_bpl1pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_aalto_bpl2ptl
	swap	d0
	move.w	d0,cop_aalto_bpl2pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_aalto_bpl3ptl
	swap	d0
	move.w	d0,cop_aalto_bpl3pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_aalto_bpl4ptl
	swap	d0
	move.w	d0,cop_aalto_bpl4pth
	move.w	#$3200,cop_aalto_bplcon0	; 3 bitplanes on
	rts

*----------------------------------------------------------------------------
* Clear the hidden screen, blitter and CPU together.  The blitter does the upper
* part, and at the same time the CPU goes up from the end with 13 registers: 52 bytes
* for one instruction.
*----------------------------------------------------------------------------
tyhjenna_naytto:
	move.l	naytto_nakyva,d0
	move.l	d0,CUSTOM+BLTDPT
	bsr.w	odota_blit
	move.l	#$1000000,CUSTOM+BLTCON0	; channels D, D=0 (clear)
	move.w	#0,CUSTOM+BLTDMOD
	move.w	#$4a15,CUSTOM+BLTSIZE		; 296 lines x 21 words
	movem.l	nollat,d0-d6/a0-a5		; 13 zeros
	move.l	naytto_nakyva,a6
	add.l	#$6270,a6
	move.l	#15,d7				; 16 * 16 * 52 bytes = 13312
.cpu
	movem.l	d0-d6/a0-a5,-(a6)
	movem.l	d0-d6/a0-a5,-(a6)
	movem.l	d0-d6/a0-a5,-(a6)
	movem.l	d0-d6/a0-a5,-(a6)
	movem.l	d0-d6/a0-a5,-(a6)
	movem.l	d0-d6/a0-a5,-(a6)
	movem.l	d0-d6/a0-a5,-(a6)
	movem.l	d0-d6/a0-a5,-(a6)
	movem.l	d0-d6/a0-a5,-(a6)
	movem.l	d0-d6/a0-a5,-(a6)
	movem.l	d0-d6/a0-a5,-(a6)
	movem.l	d0-d6/a0-a5,-(a6)
	movem.l	d0-d6/a0-a5,-(a6)
	movem.l	d0-d6/a0-a5,-(a6)
	movem.l	d0-d6/a0-a5,-(a6)
	movem.l	d0-d6/a0-a5,-(a6)
	dbf	d7,.cpu
	rts

lopeta:
	move.w	#1,loppu_lippu			; the text is over: tell it to the main loop
	rts
	move.l	#teksti_osoitteet,teksti_ptr	; DEAD CODE: start the text again from the beginning
	move.l	teksti_ptr,a0
	bra.w	seuraava_kirjain

*============================================================================
* THE MAIN ROUTINE / PAARUTIINI
*============================================================================
piirra_aalto:
	move.w	nopeus,d0			; scroll 2 pixels in every frame
	add.w	d0,sijainti
; The y values are a sum of two sines.  The first one is copied by the
; blitter...
	lea	CUSTOM,a5
	move.l	aalto1_ptr,a6			; it goes backwards, 2 columns for a frame
	subi.l	#4,aalto1_ptr
	cmpi.l	#aalto1,aalto1_ptr
	bne.s	.ei_alkuun
	move.l	#aalto1_loppu,aalto1_ptr
.ei_alkuun
	cmpi.l	#askel_lista+590,aalto1_ptr	; this test is never true, the pointer moves 4 bytes at a time (sic)
	bne.s	.kopioi
	move.l	#aalto1_loppu,aalto1_ptr
.kopioi
	bsr.w	odota_blit
	move.l	#0,BLTCMOD(a5)
	move.l	#0,BLTAMOD(a5)
	move.l	#$ffffffff,BLTAFWM(a5)
	move.w	#$9f0,BLTCON0(a5)		; channels AD, D=A
	move.w	#0,BLTCON1(a5)
	move.l	a6,BLTAPT(a5)
	move.l	#sini_rivi,BLTDPT(a5)
	move.w	#$ffff,BLTAFWM(a5)
	move.w	sini_koko,BLTSIZE(a5)
; ...and the second is added by the CPU, unrolled 16 times
	lea	sini_rivi,a1
	move.l	aalto2_ptr,a0			; this one goes forward, 1 column for a frame
	addi.l	#2,aalto2_ptr
	cmpi.l	#aalto2_loppu,aalto2_ptr
	bne.s	.summa
	move.l	#aalto2,aalto2_ptr
.summa
	move.l	sini_kerrat,d0
.lisaa
	move.w	(a0)+,d1
	add.w	d1,(a1)+
	move.w	(a0)+,d1
	add.w	d1,(a1)+
	move.w	(a0)+,d1
	add.w	d1,(a1)+
	move.w	(a0)+,d1
	add.w	d1,(a1)+
	move.w	(a0)+,d1
	add.w	d1,(a1)+
	move.w	(a0)+,d1
	add.w	d1,(a1)+
	move.w	(a0)+,d1
	add.w	d1,(a1)+
	move.w	(a0)+,d1
	add.w	d1,(a1)+
	move.w	(a0)+,d1
	add.w	d1,(a1)+
	move.w	(a0)+,d1
	add.w	d1,(a1)+
	move.w	(a0)+,d1
	add.w	d1,(a1)+
	move.w	(a0)+,d1
	add.w	d1,(a1)+
	move.w	(a0)+,d1
	add.w	d1,(a1)+
	move.w	(a0)+,d1
	add.w	d1,(a1)+
	move.w	(a0)+,d1
	add.w	d1,(a1)+
	move.w	(a0)+,d1
	add.w	d1,(a1)+
	dbf	d0,.lisaa
; Blitter as a calculator / blitteri laskimena: take the high byte of all the
; 352 values (mask $ff00) and move it 6 bits to the right.  This is value / 256 * 4:
; an index for a table of long words.  352 divisions with one blit!
	bsr.w	odota_blit
	move.l	#0,BLTCMOD(a5)
	move.l	#0,BLTAMOD(a5)
	move.l	#$ff00ff00,BLTAFWM(a5)
	move.w	#$69f0,BLTCON0(a5)		; channels AD, D=A A>>6
	move.w	#0,BLTCON1(a5)
	move.l	#sini_rivi,BLTAPT(a5)
	move.l	#sini_rivi,BLTDPT(a5)
	move.w	sini_koko,BLTSIZE(a5)
; start from the column where the hardware scroll starts
	moveq	#0,d0
	move.w	askel,d0
	sub.w	sijainti,d0
	asl.w	#1,d0
	lea	sini_rivi,a6
	add.w	d0,a6
	move.l	teksti_ptr,a0			; list of letters
	lea	rivi_taulu,a1			; y -> screen
	lea	painot1+8,a2			; weights of the first step (the middle: step 0)
	lea	kuva_taulu+8,a3			; pictures
	lea	koko_taulu+8,a4			; sizes
	move.w	sijainti,d0
	asr.w	#4,d0
	add.l	naytto_nakyva,d0
	move.l	palstoja,d6
	jsr	odota_blit
	lea	CUSTOM+DMACONR,a5
	jsr	piirra_kirjaimet		; draw!
	lea	CUSTOM,a5
; 16 pixels scrolled: move the list one half letter on
	move.w	sijainti,d0
	move.w	askel,d1
	cmp.w	d0,d1
	bne.w	.loppu
	move.w	#0,sijainti
	addi.l	#4,teksti_ptr
.loppu
	rts

*----------------------------------------------------------------------------
* Draw all letters.  (a5 = CUSTOM + 2: "btst #14,(a5)" is then the fastest
* blitter wait there is.)
*----------------------------------------------------------------------------
piirra_kirjaimet:
	move.w	#$28,BLTCMOD-DMACONR(a5)
	move.w	#$28,BLTBMOD-DMACONR(a5)
	move.w	#$28,BLTDMOD-DMACONR(a5)
	move.w	#0,BLTAMOD-DMACONR(a5)
	move.w	#$ffff,BLTALWM-DMACONR(a5)
	move.w	#$dfc,BLTCON0-DMACONR(a5)	; D = A or B, the mask of A cuts out the columns
	move.w	#0,BLTCON1-DMACONR(a5)		; no shift

seuraava_kirjain:
	move.l	(a0)+,d4
	cmpi.l	#255,d4
	bne.s	.ei_loppu
	bra.w	lopeta
.ei_loppu
	cmpi.l	#$ffff,d4
	beq.w	.vali
; columns 1-4
	moveq	#0,d5
	move.w	6(a6),d5
	move.w	4(a6),d7
	sub.w	d7,d5
	move.w	2(a6),d1
	sub.w	d1,d7
	add.l	$14(a2,d7.w),d5
	sub.w	(a6),d1
	add.l	0(a2,d1.w),d5
	move.w	(a6),d1				; screen address: y of the first column, corrected by the highest one
	add.w	2(a4,d5.w),d1
	move.l	0(a1,d1.w),d1
	add.l	d0,d1
	move.l	0(a3,d5.w),d7			; picture for these three steps
	add.l	d4,d7
.w1
	btst.b	#14,(a5)
	bne.s	.w1
	move.l	d7,BLTAPT-DMACONR(a5)
	move.l	d1,BLTDPT-DMACONR(a5)
	move.l	d1,BLTBPT-DMACONR(a5)
	move.w	#$f000,BLTAFWM-DMACONR(a5)
	move.w	0(a4,d5.w),BLTSIZE-DMACONR(a5)
	lea	8(a6),a6
; columns 5-8
	moveq	#0,d5
	move.w	6(a6),d5
	move.w	4(a6),d7
	sub.w	d7,d5
	move.w	2(a6),d1
	sub.w	d1,d7
	add.l	$14(a2,d7.w),d5
	sub.w	(a6),d1
	add.l	0(a2,d1.w),d5
	move.w	(a6),d1
	add.w	2(a4,d5.w),d1
	move.l	0(a1,d1.w),d1
	add.l	d0,d1
	move.l	0(a3,d5.w),d7
	add.l	d4,d7
.w2
	btst.b	#14,(a5)
	bne.s	.w2
	move.l	d7,BLTAPT-DMACONR(a5)
	move.l	d1,BLTDPT-DMACONR(a5)
	move.l	d1,BLTBPT-DMACONR(a5)
	move.w	#$f00,BLTAFWM-DMACONR(a5)
	move.w	0(a4,d5.w),BLTSIZE-DMACONR(a5)
	lea	8(a6),a6
; columns 9-12
	moveq	#0,d5
	move.w	6(a6),d5
	move.w	4(a6),d7
	sub.w	d7,d5
	move.w	2(a6),d1
	sub.w	d1,d7
	add.l	$14(a2,d7.w),d5
	sub.w	(a6),d1
	add.l	0(a2,d1.w),d5
	move.w	(a6),d1
	add.w	2(a4,d5.w),d1
	move.l	0(a1,d1.w),d1
	add.l	d0,d1
	move.l	0(a3,d5.w),d7
	add.l	d4,d7
.w3
	btst.b	#14,(a5)
	bne.s	.w3
	move.l	d7,BLTAPT-DMACONR(a5)
	move.l	d1,BLTDPT-DMACONR(a5)
	move.l	d1,BLTBPT-DMACONR(a5)
	move.w	#$f0,BLTAFWM-DMACONR(a5)
	move.w	0(a4,d5.w),BLTSIZE-DMACONR(a5)
	lea	8(a6),a6
; columns 13-16
	moveq	#0,d5
	move.w	6(a6),d5
	move.w	4(a6),d7
	sub.w	d7,d5
	move.w	2(a6),d1
	sub.w	d1,d7
	add.l	$14(a2,d7.w),d5
	sub.w	(a6),d1
	add.l	0(a2,d1.w),d5
	move.w	(a6),d1
	add.w	2(a4,d5.w),d1
	move.l	0(a1,d1.w),d1
	add.l	d0,d1
	move.l	0(a3,d5.w),d7
	add.l	d4,d7
.w4
	btst.b	#14,(a5)
	bne.s	.w4
	move.l	d7,BLTAPT-DMACONR(a5)
	move.l	d1,BLTDPT-DMACONR(a5)
	move.l	d1,BLTBPT-DMACONR(a5)
	move.w	#$f,BLTAFWM-DMACONR(a5)
	move.w	0(a4,d5.w),BLTSIZE-DMACONR(a5)
	lea	8(a6),a6
	addq.l	#2,d0
	dbf	d6,seuraava_kirjain
	rts
.vali
	lea	$20(a6),a6			; a space: only move on
	addq.l	#2,d0
	dbf	d6,seuraava_kirjain
	rts
aalto1_ptr:
	dc.l	$00000000
aalto2_ptr:
	dc.l	$00000000

*----------------------------------------------------------------------------
* The 17 shapes: y of the 16 columns.  The same 4 steps are repeated 4 times.
*----------------------------------------------------------------------------
muodot:
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0001,$0001,$0000,$0000,$0001,$0001,$0000,$0000,$0001,$0001,$0000,$0000,$0001,$0001
	dc.w	$0001,$0001,$0000,$0000,$0001,$0001,$0000,$0000,$0001,$0001,$0000,$0000,$0001,$0001,$0000,$0000
	dc.w	$0000,$0000,$0000,$0001,$0000,$0000,$0000,$0001,$0000,$0000,$0000,$0001,$0000,$0000,$0000,$0001
	dc.w	$0000,$0001,$0001,$0001,$0000,$0001,$0001,$0001,$0000,$0001,$0001,$0001,$0000,$0001,$0001,$0001
	dc.w	$0001,$0000,$0000,$0000,$0001,$0000,$0000,$0000,$0001,$0000,$0000,$0000,$0001,$0000,$0000,$0000
	dc.w	$0001,$0001,$0001,$0000,$0001,$0001,$0001,$0000,$0001,$0001,$0001,$0000,$0001,$0001,$0001,$0000
	dc.w	$0000,$0001,$0001,$0002,$0000,$0001,$0001,$0002,$0000,$0001,$0001,$0002,$0000,$0001,$0001,$0002
	dc.w	$0002,$0001,$0001,$0000,$0002,$0001,$0001,$0000,$0002,$0001,$0001,$0000,$0002,$0001,$0001,$0000
	dc.w	$0000,$0001,$0002,$0002,$0000,$0001,$0002,$0002,$0000,$0001,$0002,$0002,$0000,$0001,$0002,$0002
	dc.w	$0000,$0000,$0001,$0002,$0000,$0000,$0001,$0002,$0000,$0000,$0001,$0002,$0000,$0000,$0001,$0002
	dc.w	$0002,$0002,$0001,$0000,$0002,$0002,$0001,$0000,$0002,$0002,$0001,$0000,$0002,$0002,$0001,$0000
	dc.w	$0002,$0001,$0000,$0000,$0002,$0001,$0000,$0000,$0002,$0001,$0000,$0000,$0002,$0001,$0000,$0000
	dc.w	$0000,$0001,$0002,$0003,$0000,$0001,$0002,$0003,$0000,$0001,$0002,$0003,$0000,$0001,$0002,$0003
	dc.w	$0003,$0002,$0001,$0000,$0003,$0002,$0001,$0000,$0003,$0002,$0001,$0000,$0003,$0002,$0001,$0000
	dc.w	$0000,$0001,$0003,$0004,$0000,$0001,$0003,$0004,$0000,$0001,$0003,$0004,$0000,$0001,$0003,$0004
	dc.w	$0004,$0003,$0001,$0000,$0004,$0003,$0001,$0000,$0004,$0003,$0001,$0000,$0004,$0003,$0001,$0000

*----------------------------------------------------------------------------
* The 37 step lists that happen in the curve: y of 4 columns, as long words
*----------------------------------------------------------------------------
askel_lista:
	dc.l	$00000000,$00000000,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000001,$00000000
	dc.l	$00000001,$00000001,$00000000,$00000001
	dc.l	$00000000,$00000001,$00000000,$00000000
	dc.l	$00000001,$00000000,$00000001,$00000001
	dc.l	$00000000,$00000001,$00000001,$00000000
	dc.l	$00000001,$00000000,$00000000,$00000001
	dc.l	$00000001,$00000000,$00000001,$00000000
	dc.l	$00000000,$00000001,$00000000,$00000001
	dc.l	$00000000,$00000000,$00000001,$00000001
	dc.l	$00000001,$00000001,$00000000,$00000000
	dc.l	$00000000,$00000000,$00000000,$00000001
	dc.l	$00000000,$00000001,$00000001,$00000001
	dc.l	$00000001,$00000000,$00000000,$00000000
	dc.l	$00000001,$00000001,$00000001,$00000000
	dc.l	$00000000,$00000001,$00000001,$00000002
	dc.l	$00000002,$00000001,$00000001,$00000000
	dc.l	$00000000,$00000001,$00000002,$00000002
	dc.l	$00000000,$00000000,$00000001,$00000002
	dc.l	$00000000,$00000000,$00000000,$00000002
	dc.l	$00000000,$00000000,$00000002,$00000002
	dc.l	$00000000,$00000002,$00000002,$00000002
	dc.l	$00000002,$00000002,$00000001,$00000000
	dc.l	$00000002,$00000001,$00000000,$00000000
	dc.l	$00000002,$00000000,$00000000,$00000000
	dc.l	$00000002,$00000002,$00000000,$00000000
	dc.l	$00000002,$00000002,$00000002,$00000000
	dc.l	$00000000,$00000001,$00000002,$00000003
	dc.l	$00000000,$00000002,$00000002,$00000003
	dc.l	$00000000,$00000001,$00000001,$00000003
	dc.l	$00000003,$00000002,$00000001,$00000000
	dc.l	$00000003,$00000002,$00000002,$00000000
	dc.l	$00000003,$00000001,$00000001,$00000000
	dc.l	$00000000,$00000001,$00000003,$00000004
	dc.l	$00000000,$00000002,$00000002,$00000004
	dc.l	$00000004,$00000003,$00000001,$00000000
	dc.l	$00000004,$00000002,$00000002,$00000000

*----------------------------------------------------------------------------
* Wave 1, two periods of 352 columns, so that no end test is needed
*----------------------------------------------------------------------------
aalto1:
	dc.w	$2759,$280b,$28bd,$296f,$2a21,$2ad3,$2b84,$2c35,$2ce5,$2d95,$2e44,$2ef3,$2fa1,$304f,$30fb,$31a7
	dc.w	$3252,$32fc,$33a5,$344d,$34f4,$359a,$363f,$36e2,$3784,$3825,$38c5,$3962,$39ff,$3a9a,$3b33,$3bcb
	dc.w	$3c61,$3cf5,$3d87,$3e18,$3ea6,$3f33,$3fbe,$4047,$40cd,$4152,$41d4,$4254,$42d2,$434e,$43c8,$443f
	dc.w	$44b3,$4526,$4596,$4603,$466e,$46d6,$473c,$479f,$47ff,$485d,$48b8,$4910,$4965,$49b8,$4a07,$4a54
	dc.w	$4a9e,$4ae6,$4b2a,$4b6b,$4ba9,$4be5,$4c1d,$4c52,$4c84,$4cb3,$4ce0,$4d09,$4d2e,$4d51,$4d71,$4d8d
	dc.w	$4da7,$4dbd,$4dd0,$4de0,$4ded,$4df6,$4dfc,$4e00,$4e00,$4dfc,$4df6,$4ded,$4de0,$4dd0,$4dbd,$4da7
	dc.w	$4d8d,$4d71,$4d51,$4d2e,$4d09,$4ce0,$4cb3,$4c84,$4c52,$4c1d,$4be5,$4ba9,$4b6b,$4b2a,$4ae6,$4a9e
	dc.w	$4a54,$4a07,$49b8,$4965,$4910,$48b8,$485d,$47ff,$479f,$473c,$46d6,$466e,$4603,$4596,$4526,$44b3
	dc.w	$443f,$43c8,$434e,$42d2,$4254,$41d4,$4152,$40cd,$4047,$3fbe,$3f33,$3ea6,$3e18,$3d87,$3cf5,$3c61
	dc.w	$3bcb,$3b33,$3a9a,$39ff,$3962,$38c5,$3825,$3784,$36e2,$363f,$359a,$34f4,$344d,$33a5,$32fc,$3252
	dc.w	$31a7,$30fb,$304f,$2fa1,$2ef3,$2e44,$2d95,$2ce5,$2c35,$2b84,$2ad3,$2a21,$296f,$28bd,$280b,$2759
	dc.w	$26a7,$25f5,$2543,$2491,$23df,$232d,$227c,$21cb,$211b,$206b,$1fbc,$1f0d,$1e5f,$1db1,$1d05,$1c59
	dc.w	$1bae,$1b04,$1a5b,$19b3,$190c,$1866,$17c1,$171e,$167c,$15db,$153c,$149e,$1401,$1366,$12cd,$1235
	dc.w	$11a0,$110b,$1079,$0fe8,$0f5a,$0ecd,$0e42,$0dba,$0d33,$0cae,$0c2c,$0bac,$0b2e,$0ab2,$0a38,$09c1
	dc.w	$094d,$08da,$086a,$07fd,$0792,$072a,$06c4,$0661,$0601,$05a3,$0549,$04f0,$049b,$0448,$03f9,$03ac
	dc.w	$0362,$031a,$02d6,$0295,$0257,$021b,$01e3,$01ae,$017c,$014d,$0120,$00f8,$00d2,$00af,$008f,$0073
	dc.w	$0059,$0043,$0030,$0020,$0013,$000a,$0004,$0000,$0000,$0004,$000a,$0013,$0020,$0030,$0043,$0059
	dc.w	$0073,$008f,$00af,$00d2,$00f7,$0120,$014d,$017c,$01ae,$01e3,$021b,$0257,$0295,$02d6,$031a,$0362
	dc.w	$03ac,$03f8,$0448,$049b,$04f0,$0548,$05a3,$0601,$0661,$06c4,$072a,$0792,$07fd,$086a,$08da,$094c
	dc.w	$09c1,$0a38,$0ab2,$0b2d,$0bab,$0c2c,$0cae,$0d33,$0db9,$0e42,$0ecd,$0f5a,$0fe8,$1079,$110b,$119f
	dc.w	$1235,$12cd,$1366,$1401,$149d,$153b,$15db,$167c,$171e,$17c1,$1866,$190c,$19b2,$1a5b,$1b04,$1bae
	dc.w	$1c59,$1d05,$1db1,$1e5f,$1f0d,$1fbc,$206b,$211b,$21cb,$227c,$232d,$23df,$2491,$2543,$25f5,$26a7
aalto1_loppu:
	dc.w	$2759,$280b,$28bd,$296f,$2a21,$2ad3,$2b84,$2c35,$2ce5,$2d95,$2e44,$2ef3,$2fa1,$304f,$30fb,$31a7
	dc.w	$3252,$32fc,$33a5,$344d,$34f4,$359a,$363f,$36e2,$3784,$3825,$38c5,$3962,$39ff,$3a9a,$3b33,$3bcb
	dc.w	$3c61,$3cf5,$3d87,$3e18,$3ea6,$3f33,$3fbe,$4047,$40cd,$4152,$41d4,$4254,$42d2,$434e,$43c8,$443f
	dc.w	$44b3,$4526,$4596,$4603,$466e,$46d6,$473c,$479f,$47ff,$485d,$48b8,$4910,$4965,$49b8,$4a07,$4a54
	dc.w	$4a9e,$4ae6,$4b2a,$4b6b,$4ba9,$4be5,$4c1d,$4c52,$4c84,$4cb3,$4ce0,$4d09,$4d2e,$4d51,$4d71,$4d8d
	dc.w	$4da7,$4dbd,$4dd0,$4de0,$4ded,$4df6,$4dfc,$4e00,$4e00,$4dfc,$4df6,$4ded,$4de0,$4dd0,$4dbd,$4da7
	dc.w	$4d8d,$4d71,$4d51,$4d2e,$4d09,$4ce0,$4cb3,$4c84,$4c52,$4c1d,$4be5,$4ba9,$4b6b,$4b2a,$4ae6,$4a9e
	dc.w	$4a54,$4a07,$49b8,$4965,$4910,$48b8,$485d,$47ff,$479f,$473c,$46d6,$466e,$4603,$4596,$4526,$44b3
	dc.w	$443f,$43c8,$434e,$42d2,$4254,$41d4,$4152,$40cd,$4047,$3fbe,$3f33,$3ea6,$3e18,$3d87,$3cf5,$3c61
	dc.w	$3bcb,$3b33,$3a9a,$39ff,$3962,$38c5,$3825,$3784,$36e2,$363f,$359a,$34f4,$344d,$33a5,$32fc,$3252
	dc.w	$31a7,$30fb,$304f,$2fa1,$2ef3,$2e44,$2d95,$2ce5,$2c35,$2b84,$2ad3,$2a21,$296f,$28bd,$280b,$2759
	dc.w	$26a7,$25f5,$2543,$2491,$23df,$232d,$227c,$21cb,$211b,$206b,$1fbc,$1f0d,$1e5f,$1db1,$1d05,$1c59
	dc.w	$1bae,$1b04,$1a5b,$19b3,$190c,$1866,$17c1,$171e,$167c,$15db,$153c,$149e,$1401,$1366,$12cd,$1235
	dc.w	$11a0,$110b,$1079,$0fe8,$0f5a,$0ecd,$0e42,$0dba,$0d33,$0cae,$0c2c,$0bac,$0b2e,$0ab2,$0a38,$09c1
	dc.w	$094d,$08da,$086a,$07fd,$0792,$072a,$06c4,$0661,$0601,$05a3,$0549,$04f0,$049b,$0448,$03f9,$03ac
	dc.w	$0362,$031a,$02d6,$0295,$0257,$021b,$01e3,$01ae,$017c,$014d,$0120,$00f8,$00d2,$00af,$008f,$0073
	dc.w	$0059,$0043,$0030,$0020,$0013,$000a,$0004,$0000,$0000,$0004,$000a,$0013,$0020,$0030,$0043,$0059
	dc.w	$0073,$008f,$00af,$00d2,$00f7,$0120,$014d,$017c,$01ae,$01e3,$021b,$0257,$0295,$02d6,$031a,$0362
	dc.w	$03ac,$03f8,$0448,$049b,$04f0,$0548,$05a3,$0601,$0661,$06c4,$072a,$0792,$07fd,$086a,$08da,$094c
	dc.w	$09c1,$0a38,$0ab2,$0b2d,$0bab,$0c2c,$0cae,$0d33,$0db9,$0e42,$0ecd,$0f5a,$0fe8,$1079,$110b,$119f
	dc.w	$1235,$12cd,$1366,$1401,$149d,$153b,$15db,$167c,$171e,$17c1,$1866,$190c,$19b2,$1a5b,$1b04,$1bae
	dc.w	$1c59,$1d05,$1db1,$1e5f,$1f0d,$1fbc,$206b,$211b,$21cb,$227c,$232d,$23df,$2491,$2543,$25f5,$26a7

*----------------------------------------------------------------------------
* Wave 2, two periods of 512
*----------------------------------------------------------------------------
aalto2:
	dc.w	$141f,$145e,$149d,$14dc,$151b,$1559,$1598,$15d7,$1615,$1654,$1692,$16d0,$170e,$174c,$178a,$17c8
	dc.w	$1806,$1843,$1880,$18be,$18fb,$1937,$1974,$19b0,$19ec,$1a28,$1a64,$1a9f,$1ada,$1b15,$1b50,$1b8a
	dc.w	$1bc4,$1bfe,$1c38,$1c71,$1ca9,$1ce2,$1d1a,$1d52,$1d89,$1dc0,$1df7,$1e2d,$1e63,$1e99,$1ece,$1f02
	dc.w	$1f37,$1f6a,$1f9e,$1fd1,$2003,$2035,$2067,$2098,$20c8,$20f8,$2128,$2157,$2186,$21b4,$21e1,$220e
	dc.w	$223b,$2266,$2292,$22bc,$22e7,$2310,$2339,$2362,$238a,$23b1,$23d8,$23fe,$2423,$2448,$246c,$2490
	dc.w	$24b2,$24d5,$24f6,$2517,$2538,$2557,$2576,$2595,$25b2,$25cf,$25eb,$2607,$2622,$263c,$2655,$266e
	dc.w	$2686,$269e,$26b4,$26ca,$26df,$26f4,$2707,$271a,$272d,$273e,$274f,$275f,$276e,$277d,$278a,$2797
	dc.w	$27a4,$27af,$27ba,$27c4,$27cd,$27d6,$27dd,$27e4,$27ea,$27f0,$27f4,$27f8,$27fb,$27fe,$27ff,$2800
	dc.w	$2800,$27ff,$27fe,$27fb,$27f8,$27f4,$27f0,$27ea,$27e4,$27dd,$27d6,$27cd,$27c4,$27ba,$27af,$27a4
	dc.w	$2797,$278a,$277d,$276e,$275f,$274f,$273e,$272d,$271a,$2707,$26f4,$26df,$26ca,$26b4,$269e,$2686
	dc.w	$266e,$2655,$263c,$2622,$2607,$25eb,$25cf,$25b2,$2595,$2576,$2557,$2538,$2517,$24f6,$24d5,$24b2
	dc.w	$2490,$246c,$2448,$2423,$23fe,$23d8,$23b1,$238a,$2362,$2339,$2310,$22e7,$22bc,$2292,$2266,$223b
	dc.w	$220e,$21e1,$21b4,$2186,$2157,$2128,$20f8,$20c8,$2098,$2067,$2035,$2003,$1fd1,$1f9e,$1f6a,$1f37
	dc.w	$1f02,$1ece,$1e99,$1e63,$1e2d,$1df7,$1dc0,$1d89,$1d52,$1d1a,$1ce2,$1ca9,$1c71,$1c37,$1bfe,$1bc4
	dc.w	$1b8a,$1b50,$1b15,$1ada,$1a9f,$1a64,$1a28,$19ec,$19b0,$1974,$1937,$18fa,$18be,$1880,$1843,$1806
	dc.w	$17c8,$178a,$174c,$170e,$16d0,$1692,$1654,$1615,$15d7,$1598,$1559,$151b,$14dc,$149d,$145e,$141f
	dc.w	$13e1,$13a2,$1363,$1324,$12e5,$12a7,$1268,$1229,$11eb,$11ac,$116e,$1130,$10f2,$10b4,$1076,$1038
	dc.w	$0ffa,$0fbd,$0f80,$0f42,$0f05,$0ec9,$0e8c,$0e50,$0e14,$0dd8,$0d9c,$0d61,$0d26,$0ceb,$0cb0,$0c76
	dc.w	$0c3c,$0c02,$0bc8,$0b8f,$0b57,$0b1e,$0ae6,$0aae,$0a77,$0a40,$0a09,$09d3,$099d,$0967,$0932,$08fe
	dc.w	$08c9,$0896,$0862,$082f,$07fd,$07cb,$0799,$0768,$0738,$0708,$06d8,$06a9,$067a,$064c,$061f,$05f2
	dc.w	$05c5,$059a,$056e,$0543,$0519,$04f0,$04c7,$049e,$0476,$044f,$0428,$0402,$03dd,$03b8,$0394,$0370
	dc.w	$034d,$032b,$030a,$02e9,$02c8,$02a9,$028a,$026b,$024e,$0231,$0215,$01f9,$01de,$01c4,$01ab,$0192
	dc.w	$017a,$0162,$014c,$0136,$0121,$010c,$00f9,$00e6,$00d3,$00c2,$00b1,$00a1,$0092,$0083,$0076,$0069
	dc.w	$005c,$0051,$0046,$003c,$0033,$002a,$0023,$001c,$0016,$0010,$000c,$0008,$0005,$0002,$0001,$0000
	dc.w	$0000,$0001,$0002,$0005,$0008,$000c,$0010,$0016,$001c,$0023,$002a,$0033,$003c,$0046,$0051,$005c
	dc.w	$0069,$0076,$0083,$0092,$00a1,$00b1,$00c2,$00d3,$00e6,$00f9,$010c,$0121,$0136,$014c,$0162,$017a
	dc.w	$0192,$01ab,$01c4,$01de,$01f9,$0215,$0231,$024e,$026b,$028a,$02a9,$02c8,$02e9,$030a,$032b,$034e
	dc.w	$0370,$0394,$03b8,$03dd,$0402,$0428,$044f,$0476,$049e,$04c7,$04f0,$0519,$0544,$056e,$059a,$05c6
	dc.w	$05f2,$061f,$064c,$067a,$06a9,$06d8,$0708,$0738,$0768,$0799,$07cb,$07fd,$082f,$0862,$0896,$08c9
	dc.w	$08fe,$0932,$0967,$099d,$09d3,$0a09,$0a40,$0a77,$0aae,$0ae6,$0b1e,$0b57,$0b8f,$0bc9,$0c02,$0c3c
	dc.w	$0c76,$0cb0,$0ceb,$0d26,$0d61,$0d9c,$0dd8,$0e14,$0e50,$0e8c,$0ec9,$0f06,$0f43,$0f80,$0fbd,$0ffa
	dc.w	$1038,$1076,$10b4,$10f2,$1130,$116e,$11ad,$11eb,$1229,$1268,$12a7,$12e5,$1324,$1363,$13a2,$13e1
aalto2_loppu:
	dc.w	$141f,$145e,$149d,$14dc,$151b,$1559,$1598,$15d7,$1615,$1654,$1692,$16d0,$170e,$174c,$178a,$17c8
	dc.w	$1806,$1843,$1880,$18be,$18fb,$1937,$1974,$19b0,$19ec,$1a28,$1a64,$1a9f,$1ada,$1b15,$1b50,$1b8a
	dc.w	$1bc4,$1bfe,$1c38,$1c71,$1ca9,$1ce2,$1d1a,$1d52,$1d89,$1dc0,$1df7,$1e2d,$1e63,$1e99,$1ece,$1f02
	dc.w	$1f37,$1f6a,$1f9e,$1fd1,$2003,$2035,$2067,$2098,$20c8,$20f8,$2128,$2157,$2186,$21b4,$21e1,$220e
	dc.w	$223b,$2266,$2292,$22bc,$22e7,$2310,$2339,$2362,$238a,$23b1,$23d8,$23fe,$2423,$2448,$246c,$2490
	dc.w	$24b2,$24d5,$24f6,$2517,$2538,$2557,$2576,$2595,$25b2,$25cf,$25eb,$2607,$2622,$263c,$2655,$266e
	dc.w	$2686,$269e,$26b4,$26ca,$26df,$26f4,$2707,$271a,$272d,$273e,$274f,$275f,$276e,$277d,$278a,$2797
	dc.w	$27a4,$27af,$27ba,$27c4,$27cd,$27d6,$27dd,$27e4,$27ea,$27f0,$27f4,$27f8,$27fb,$27fe,$27ff,$2800
	dc.w	$2800,$27ff,$27fe,$27fb,$27f8,$27f4,$27f0,$27ea,$27e4,$27dd,$27d6,$27cd,$27c4,$27ba,$27af,$27a4
	dc.w	$2797,$278a,$277d,$276e,$275f,$274f,$273e,$272d,$271a,$2707,$26f4,$26df,$26ca,$26b4,$269e,$2686
	dc.w	$266e,$2655,$263c,$2622,$2607,$25eb,$25cf,$25b2,$2595,$2576,$2557,$2538,$2517,$24f6,$24d5,$24b2
	dc.w	$2490,$246c,$2448,$2423,$23fe,$23d8,$23b1,$238a,$2362,$2339,$2310,$22e7,$22bc,$2292,$2266,$223b
	dc.w	$220e,$21e1,$21b4,$2186,$2157,$2128,$20f8,$20c8,$2098,$2067,$2035,$2003,$1fd1,$1f9e,$1f6a,$1f37
	dc.w	$1f02,$1ece,$1e99,$1e63,$1e2d,$1df7,$1dc0,$1d89,$1d52,$1d1a,$1ce2,$1ca9,$1c71,$1c37,$1bfe,$1bc4
	dc.w	$1b8a,$1b50,$1b15,$1ada,$1a9f,$1a64,$1a28,$19ec,$19b0,$1974,$1937,$18fa,$18be,$1880,$1843,$1806
	dc.w	$17c8,$178a,$174c,$170e,$16d0,$1692,$1654,$1615,$15d7,$1598,$1559,$151b,$14dc,$149d,$145e,$141f
	dc.w	$13e1,$13a2,$1363,$1324,$12e5,$12a7,$1268,$1229,$11eb,$11ac,$116e,$1130,$10f2,$10b4,$1076,$1038
	dc.w	$0ffa,$0fbd,$0f80,$0f42,$0f05,$0ec9,$0e8c,$0e50,$0e14,$0dd8,$0d9c,$0d61,$0d26,$0ceb,$0cb0,$0c76
	dc.w	$0c3c,$0c02,$0bc8,$0b8f,$0b57,$0b1e,$0ae6,$0aae,$0a77,$0a40,$0a09,$09d3,$099d,$0967,$0932,$08fe
	dc.w	$08c9,$0896,$0862,$082f,$07fd,$07cb,$0799,$0768,$0738,$0708,$06d8,$06a9,$067a,$064c,$061f,$05f2
	dc.w	$05c5,$059a,$056e,$0543,$0519,$04f0,$04c7,$049e,$0476,$044f,$0428,$0402,$03dd,$03b8,$0394,$0370
	dc.w	$034d,$032b,$030a,$02e9,$02c8,$02a9,$028a,$026b,$024e,$0231,$0215,$01f9,$01de,$01c4,$01ab,$0192
	dc.w	$017a,$0162,$014c,$0136,$0121,$010c,$00f9,$00e6,$00d3,$00c2,$00b1,$00a1,$0092,$0083,$0076,$0069
	dc.w	$005c,$0051,$0046,$003c,$0033,$002a,$0023,$001c,$0016,$0010,$000c,$0008,$0005,$0002,$0001,$0000
	dc.w	$0000,$0001,$0002,$0005,$0008,$000c,$0010,$0016,$001c,$0023,$002a,$0033,$003c,$0046,$0051,$005c
	dc.w	$0069,$0076,$0083,$0092,$00a1,$00b1,$00c2,$00d3,$00e6,$00f9,$010c,$0121,$0136,$014c,$0162,$017a
	dc.w	$0192,$01ab,$01c4,$01de,$01f9,$0215,$0231,$024e,$026b,$028a,$02a9,$02c8,$02e9,$030a,$032b,$034e
	dc.w	$0370,$0394,$03b8,$03dd,$0402,$0428,$044f,$0476,$049e,$04c7,$04f0,$0519,$0544,$056e,$059a,$05c6
	dc.w	$05f2,$061f,$064c,$067a,$06a9,$06d8,$0708,$0738,$0768,$0799,$07cb,$07fd,$082f,$0862,$0896,$08c9
	dc.w	$08fe,$0932,$0967,$099d,$09d3,$0a09,$0a40,$0a77,$0aae,$0ae6,$0b1e,$0b57,$0b8f,$0bc9,$0c02,$0c3c
	dc.w	$0c76,$0cb0,$0ceb,$0d26,$0d61,$0d9c,$0dd8,$0e14,$0e50,$0e8c,$0ec9,$0f06,$0f43,$0f80,$0fbd,$0ffa
	dc.w	$1038,$1076,$10b4,$10f2,$1130,$116e,$11ad,$11eb,$1229,$1268,$12a7,$12e5,$1324,$1363,$13a2,$13e1
sijainti:					; 0-15, then the next half letter
	dc.w	$0000
	dc.w	$0000

*----------------------------------------------------------------------------
* The letters are 32 pixels wide, too wide for one piece: "F" is the left half
* and "f" the right half (vasen ja oikea puoli).
*----------------------------------------------------------------------------
kirjain_jarjestys:
	dc.b	"FfUuSsIiOoNnFfUuSsIiOoNn",$ff
	dc.b	$ff
kirjain_jarjestys2:
	dc.b	"FfUuSsIiOoNn",$ff
	dc.b	$ff
txt_fuusio:
	dc.b	"                    FfUuSsIiOoNn                       ",$ff
	dc.b	$ff,$ff,$ff,$00
txt_nussi:
	dc.b	"                    FfIiSsUuOoSsSsIiNn IiSsIi NnUuSsSsIi"
	dc.b	" NnIiSsUuNn                       ",$ff
	dc.b	$ff,$ff,$ff
loppu_lippu:					; 1 = the text is over
	dc.w	$0000
	ds.w	6
nopeus:						; pixels per frame
	dc.w	$0002
kirjaimet_ptr:
	dc.l	$00000000
palstoja:					; half letters on the screen - 1
	dc.l	$00000000
sini_koko:
	dc.w	$0000
sini_kerrat:
	dc.l	$00000000
apu:
	dc.l	$00000000
askel:						; 16 pixels
	dc.w	$0010
naytto_piilo:
	dc.l	$00000000
naytto_nakyva:
	dc.l	$00000000
teksti_ptr:
	dc.l	$00000000
teksti_lahde:
	dc.l	$00000000
korkeus:					; of a letter, lines
	dc.w	$0026
tasoja:
	dc.w	$0003
rivit_yht:					; lines * planes
	dc.w	$0000
koko:						; bytes of one half letter
	dc.l	$00000000
kirjain_askel:
	dc.l	$00000000
rivit_yht2:
	dc.w	$0000
kirjain_koko:					; bytes of all the 17 pictures of a half letter
	dc.w	$0000
kirjaimet:					; 384 x 40, 3 interleaved planes
	incbin	"data/part3/fusion_letters.raw"	; 5760 bytes
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
gfxname:					; DEAD: never used
	dc.b	"graphics.library",0
	dc.b	0
cop_aalto:
	dc.w	BPLCON0,$0000			; 0 bitplanes
	dc.w	BPL1MOD,$0078
	dc.w	BPL2MOD,$0078
	dc.w	DIWSTRT,$2191
	dc.w	DIWSTOP,$21b1
	dc.w	DDFSTRT,$0038
	dc.w	DDFSTOP,$00d0
	dc.w	SPR7PTH,$0000
	dc.w	SPR7PTL,$0000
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
	dc.w	BPLCON2,$0000
	dc.w	BPLCON1,$0000
	dc.w	BPL1MOD
cop_aalto_bpl1mod:
	dc.w	$0054
	dc.w	BPL2MOD
cop_aalto_bpl2mod:
	dc.w	$0054
	dc.w	DDFSTRT
cop_aalto_ddfstrt:
	dc.w	$0030
	dc.w	DDFSTOP
cop_aalto_ddfstop:
	dc.w	$00d0
	dc.w	COLOR00,$0205
	dc.w	COLOR01,$0b6a
	dc.w	COLOR02,$0a59
	dc.w	COLOR03,$0948
	dc.w	COLOR04,$0837
	dc.w	COLOR05,$0726
	dc.w	COLOR06,$0615
	dc.w	COLOR07,$0504
	dc.w	COLOR08,$0787
	dc.w	COLOR09,$0776
	dc.w	COLOR10,$0665
	dc.w	COLOR11,$0554
	dc.w	COLOR12,$0443
	dc.w	COLOR13,$0332
	dc.w	COLOR14,$0221
	dc.w	COLOR15,$0110
	dc.w	$1901,$fffe			; wait line 25
	dc.w	BPL1PTH
cop_aalto_bpl1pth:
	dc.w	$0000
	dc.w	BPL1PTL
cop_aalto_bpl1ptl:
	dc.w	$0000
	dc.w	BPL2PTH
cop_aalto_bpl2pth:
	dc.w	$0000
	dc.w	BPL2PTL
cop_aalto_bpl2ptl:
	dc.w	$0000
	dc.w	BPL3PTH
cop_aalto_bpl3pth:
	dc.w	$0000
	dc.w	BPL3PTL
cop_aalto_bpl3ptl:
	dc.w	$0000
	dc.w	BPL4PTH
cop_aalto_bpl4pth:
	dc.w	$0000
	dc.w	BPL4PTL
cop_aalto_bpl4ptl:
	dc.w	$0000
	dc.w	BPL5PTH,$0000
	dc.w	BPL5PTL,$0000
	dc.w	$4107,$fffe			; wait line 65
	dc.w	COLOR00,$0fff
	dc.w	$4207,$fffe			; wait line 66
	dc.w	COLOR00,$0205
	dc.w	$4c01,$fffe			; wait line 76
	dc.w	BPLCON0
cop_aalto_bplcon0:
	dc.w	$0000
	dc.w	BPLCON1
cop_aalto_bplcon1:
	dc.w	$0000
	dc.w	$ee01,$fffe			; wait line 238
	dc.w	BPLCON0,$0000			; 0 bitplanes
	dc.w	$ffe1,$fffe			; wait line 255
	dc.w	$0d07,$fffe			; wait line 13
	dc.w	COLOR00,$0fff
	dc.w	$0e07,$fffe			; wait line 14
	dc.w	COLOR00,$0205
	dc.w	$ffff,$fffe			; end of list
	dc.w	ADKCONR,$0010
	dc.w	ADKCONR,$0010
	dc.w	ADKCONR,$0010
	dc.w	ADKCONR,$0010
	dc.w	ADKCONR,$0010
	dc.w	ADKCONR,$0010
	dc.w	ADKCONR,$0010
	dc.w	ADKCONR
	dc.w	$0010,$0010,$0010,$0010,$0010,$0010,$0010,$0010
	dc.w	$0010,$0010,$0010,$0010,$0010,$0010,$0010,$0010
	dc.w	$0010,$0010,$0010,$0010,$0010,$0010,$0010,$0010
	dc.w	$0010,$0010,$0010,$0010,$0010,$0010,$0010,$0010
	dc.w	$0010,$0010,$0010,$0010,$0010,$0010,$0010,$0010
	dc.w	$0010,$0010,$0010,$0010,$0010

*----------------------------------------------------------------------------
* Weights of the steps: step * 5*5*4, step * 5*4
*----------------------------------------------------------------------------
painot1:
	dc.l	$00000000,$00000064,$000000c8,$0000012c,$00000190
painot2:
	dc.l	$00000000,$00000014,$00000028,$0000003c,$00000050
