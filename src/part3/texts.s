*----------------------------------------------------------------------------
* texts.s - part 3: texts / valitekstit
* Part 3: short texts between the effects / valitekstit
*
* One binary, nine entry points.  The script calls them through the table of
* pointers in the beginning with "hyp2", so the addresses of the routines may
* change and nobody has to touch the script.
*
* It is called with "hyp2" and it returns at once: the text stays on the screen
* while the script waits with "paus" or loads the next effect.
*----------------------------------------------------------------------------

	include	"custom.i"

merkkitaulu	equ	$29b6a		; ASCII -> offset, written behind the program
naytto		equ	$29f7a
tyotila_loppu	equ	$2c77a
LEVEYS		equ	40		; the screen, 320 pixels
VIOLETTI	equ	$205		; the colour of the background in the whole demo
TEKSTI_VARI	equ	$fb5

	org	$29000

aseta_taulu:					; the script knows only this table
	dc.l	teksti_hypoteesi
	dc.l	teksti_tyhja
	dc.l	teksti_design
	dc.l	teksti_harjoitus
	dc.l	teksti_surr
	dc.l	teksti_hopp
	dc.l	teksti_nax
	dc.l	teksti_rai
	dc.l	teksti_sanat

teksti_hypoteesi:
	move.l	#txt_hypoteesi,teksti_ptr
	move.l	#3,d0
	move.w	#VIOLETTI,d1
	move.w	#TEKSTI_VARI,d2
	bsr.w	nayta_teksti
	rts

teksti_design:
	move.l	#txt_design,teksti_ptr
	move.l	#1,d0
	move.w	#VIOLETTI,d1
	move.w	#TEKSTI_VARI,d2
	bsr.w	nayta_teksti
	rts

teksti_harjoitus:
	move.l	#txt_harjoitus,teksti_ptr
	move.l	#2,d0
	move.w	#VIOLETTI,d1
	move.w	#TEKSTI_VARI,d2
	bsr.w	nayta_teksti
	rts

teksti_surr:
	move.l	#txt_surr,teksti_ptr
	move.l	#1,d0
	move.w	#VIOLETTI,d1
	move.w	#TEKSTI_VARI,d2
	bsr.w	nayta_teksti
	rts

teksti_hopp:
	move.l	#txt_hopp,teksti_ptr
	move.l	#1,d0
	move.w	#VIOLETTI,d1
	move.w	#TEKSTI_VARI,d2
	bsr.w	nayta_teksti
	rts

teksti_nax:
	move.l	#txt_nax,teksti_ptr
	move.l	#1,d0
	move.w	#VIOLETTI,d1
	move.w	#TEKSTI_VARI,d2
	bsr.w	nayta_teksti
	rts

teksti_rai:
	move.l	#txt_rai,teksti_ptr
	move.l	#1,d0
	move.w	#VIOLETTI,d1
	move.w	#TEKSTI_VARI,d2
	bsr.w	nayta_teksti
	rts

teksti_sanat:
	move.l	#txt_sanat,teksti_ptr
	move.l	#1,d0
	move.w	#VIOLETTI,d1
	move.w	#TEKSTI_VARI,d2
	bsr.w	nayta_teksti
	rts

teksti_tyhja:
	move.l	#0,d0				; no text: same colour for both, and planes off
	move.w	#VIOLETTI,d1
	move.w	#VIOLETTI,d2
	bsr.w	nayta_teksti
	move.w	#$100,CUSTOM+DMACON		; disable BITPLANE
	rts

nayta_teksti:
; Show a text.  d0 = number of lines, d1 = background, d2 = colour.
	move.w	d1,cop_teksti_color00
	move.w	d2,cop_teksti_color01
	bsr.w	odota_vbl
	cmpi.l	#0,d0
	bne.s	.rivit
	rts
.rivit
	muls.w	#11,d0				; 11 pixels per line
	move.l	#255,d1				; the display window is opened only for the lines of the text,
	sub.l	d0,d1
	asr.l	#1,d1
	addi.l	#32,d1
	move.l	d1,d2				; and it is in the middle of the screen
	add.l	d0,d2
	asl.l	#8,d1
	asl.l	#8,d2
	addi.l	#1,d1
	addi.l	#1,d2
	move.w	d1,cop_teksti_bltddat
	move.w	d2,cop_teksti_bltddat2
	move.l	#cop_teksti,d0
	move.l	d0,CUSTOM+COP1LC
	move.w	#$87c0,CUSTOM+DMACON		; enable BLITTER+COPPER+BITPLANE+MASTER+BLITHOG
	move.l	#$ffffffff,CUSTOM+BLTAFWM
	move.l	#merkkitaulu,a0
	move.l	#tyotila_loppu,a1
	bsr.w	tyhjenna
	move.l	#20,d1
	move.l	#fontti_jarjestys,a0		; make the table: ASCII -> place in the font
	move.l	#merkkitaulu,merkki_ptr		; the table is written over the free memory behind the program
	bsr.w	tee_merkkitaulu
	move.l	teksti_ptr,a0
	move.l	#naytto,naytto_ptr
	bsr.w	kirjoita
	jsr	nayta_teksti_cop
	bsr.w	odota_vbl
; (sic) right mouse button: does nothing, both ways end here
	btst.b	#2,CUSTOM+POTGOR
	beq.s	.loppu
.oikea_nappi
	nop
.loppu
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

kirjoita:
	move.l	#fontti,fontti_ptr		; set up the parameters of the writer
	move.l	#0,kayttamaton
	move.l	#merkkitaulu,merkki_ptr
	move.w	#36,modulo			; modulo: 40 - 4
	move.w	#$282,koko			; 10 lines x 2 words
	move.l	#leveydet,leveys_ptr
	bsr.w	kirjoita_rivit
	rts

tee_merkkitaulu:
; Table for the characters.  a0 = characters in the order of the font, d1 = bytes
; per character.
	moveq	#0,d0
.merkki
	moveq	#0,d4
	move.b	(a0)+,d4
	cmpi.w	#255,d4
	beq.s	.loppu
	asl.l	#1,d4
	move.l	merkki_ptr,a1
	add.w	d4,a1
	move.w	d0,(a1)
	add.w	d1,d0
	bra.s	.merkki
.loppu
	rts

kirjoita_rivit:
; Write lines, everyone centred, characters with their own width.
	move.l	#0,d0
	move.l	#0,d1
	move.l	#0,d2
	move.l	#0,d4
	move.l	#0,d5
	move.l	a0,a1
.rivi
	move.l	#0,d3
.mittaa
	move.l	#0,d2				; first measure the line
	move.b	(a1)+,d2
	cmpi.w	#255,d2
	beq.s	.keskita
	asl.l	#1,d2
	move.l	leveys_ptr,a3
	add.l	d2,a3
	add.w	(a3),d3
	addq.l	#1,d3
	bra.s	.mittaa
.keskita
	move.l	#$142,d4			; (322 - width) / 2
	sub.l	d3,d4
	move.l	d4,d3
	lsr.l	#1,d3
.merkki
	moveq	#0,d2
	move.b	(a0)+,d2
	cmpi.w	#255,d2
	beq.s	.rivi_loppu
	asl.l	#1,d2
	move.l	merkki_ptr,a3
	add.l	d2,a3
	move.w	(a3),d2
	move.l	d1,d4
	move.w	d3,d0
	bsr.w	piirra_merkki
	move.l	d4,d1
	move.l	#0,d2
	move.b	-1(a0),d2
	asl.l	#1,d2
	move.l	leveys_ptr,a3
	add.l	d2,a3
	add.w	(a3),d3
	addq.l	#1,d3
	bra.s	.merkki
.rivi_loppu
	addi.l	#11,d1				; $ff = end of line, $ff $ff = end of txt
	moveq	#0,d2
	move.b	(a0),d2
	cmpi.w	#255,d2
	bne.s	.rivi
	rts

piirra_merkki:
; One character: d0 = x, d1 = y, d2 = offset in the font.  Cookie cut without
; a mask: the picture is its own mask, so it is a simple OR.
	lea	CUSTOM,a5
	bsr.w	odota_blit
	move.w	d0,d5
	andi.w	#$f,d5
	lsl.l	#2,d5
	lea	siirrot,a3			; BLTCON0 and 1 from a table, 16 shifts
	move.l	0(a3,d5.w),BLTCON0(a5)
	andi.w	#$fff0,d5
	lsr.l	#3,d0
	muls.w	#LEVEYS,d1
	add.l	d0,d1
	add.l	naytto_ptr,d1
	move.l	d1,BLTCPT(a5)
	move.l	d1,BLTDPT(a5)
	add.l	fontti_ptr,d2
	move.l	d2,BLTBPT(a5)
	move.l	d2,BLTAPT(a5)
	move.w	#$fffe,BLTAMOD(a5)		; two bytes back: the second word is empty and is there for the shift
	move.w	#$fffe,BLTBMOD(a5)
	move.w	modulo,BLTCMOD(a5)
	move.w	modulo,BLTDMOD(a5)
	move.l	#$ffff0000,BLTAFWM(a5)
	move.w	koko,BLTSIZE(a5)
	jsr	odota_blit
	rts

odota_vbl:
	btst.b	#5,CUSTOM+INTREQR+1
	beq.w	odota_vbl
	move.w	#$20,CUSTOM+INTREQ		; clear requests VERTB
	rts

nayta_teksti_cop:
	move.w	#0,cop_teksti_bpl1mod		; show the screen, after it is ready
	move.w	#0,cop_teksti_bpl2mod
	move.l	#naytto,d0
	move.w	d0,cop_teksti_bpl1ptl
	swap	d0
	move.w	d0,cop_teksti_bpl1pth
	swap	d0
	move.w	#$1200,cop_teksti_bplcon0
	rts

odota_blit:
	btst.b	#14,CUSTOM+DMACONR
.loop
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop
	rts
teksti_ptr:
	dc.l	$00000000
fontti_ptr:
	dc.l	$00000000
merkki_ptr:
	dc.l	$00000000
kayttamaton:					; cleared, but never used
	dc.l	$00000000
modulo:
	dc.w	$0000,$0000
koko:
	dc.w	$0000,$0000
leveys_ptr:
	dc.l	$00000000
naytto_ptr:
	dc.l	$00000000
	ds.w	4
leveydet:					; width of the characters, by ASCII code
	dc.w	$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e
	dc.w	$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e
	dc.w	$000e,$0008,$000e,$0010,$0010,$0014,$000e,$000e,$000a,$000a,$000c,$000c,$000e,$000e,$0008,$000e
	dc.w	$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$0008,$0008,$000e,$000e,$000e,$000c
	dc.w	$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e
	dc.w	$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e
	dc.w	$000e,$000e,$000e,$000e,$000e,$000c,$000c,$000e,$000e,$0008,$000e,$000e,$000c,$0010,$000e,$000e
	dc.w	$000e,$000e,$000e,$000e,$000c,$000e,$0010,$0010,$000e,$000c,$000e,$000e,$000e,$000e,$000e,$000e
	dc.w	$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e
	dc.w	$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e
	dc.w	$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e
	dc.w	$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e
	dc.w	$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e
	dc.w	$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e
	dc.w	$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e
	dc.w	$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e
	dc.w	$000e,$000e,$000e,$000e,$000e,$000e
siirrot:					; BLTCON0 + BLTCON1 for 16 shifts
	dc.l	$0fca0000,$1fca1000,$2fca2000,$3fca3000
	dc.l	$4fca4000,$5fca5000,$6fca6000,$7fca7000
	dc.l	$8fca8000,$9fca9000,$afcaa000,$bfcab000
	dc.l	$cfcac000,$dfcad000,$efcae000,$ffcaf000
cop_teksti:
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
cop_teksti_bpl1mod:
	dc.w	$0000
	dc.w	BPL2MOD
cop_teksti_bpl2mod:
	dc.w	$0000
	dc.w	COLOR00
cop_teksti_color00:
	dc.w	$0205
	dc.w	COLOR01
cop_teksti_color01:
	dc.w	$0fb5
	dc.w	COLOR02,$0337
	dc.w	COLOR03,$0013
	dc.w	$1901,$fffe			; wait line 25
	dc.w	BPL1PTH
cop_teksti_bpl1pth:
	dc.w	$0000
	dc.w	BPL1PTL
cop_teksti_bpl1ptl:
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
cop_teksti_bltddat:
	dc.w	$2101,$fffe			; wait line 33
	dc.w	BPLCON0
cop_teksti_bplcon0:
	dc.w	$0000
cop_teksti_bltddat2:
	dc.w	$2101,$fffe			; wait line 33
	dc.w	BPLCON0,$0000			; 0 bitplanes
	dc.w	$ffff,$fffe			; end of list
	dc.w	$ffe1,$fffe			; wait line 255
	dc.w	$1b07,$fffe
fontti:						; 16 x 10 pixels, 42 characters
	incbin	"data/part3/font10.raw"		; 844 bytes
txt_hypoteesi:
	dc.b	"hypothesis:",$ff
	dc.b	$ff
txt_design:
	dc.b	"design my ass!",$ff
	dc.b	$ff
txt_harjoitus:
	dc.b	"exercising in",$ff
	dc.b	"time and space",$ff
	dc.b	$ff
txt_sanat:
	dc.b	"(lyrics by prime)",$ff
	dc.b	$ff
txt_surr:
	dc.b	"surr!",$ff
	dc.b	$ff
txt_hopp:
	dc.b	"hopp!",$ff
	dc.b	$ff
txt_nax:
	dc.b	"nax!",$ff
	dc.b	$ff
txt_rai:
	dc.b	"rai!",$ff
	dc.b	$ff
fontti_jarjestys:				; "qr" is there twice: a mistake that does not matter
	dc.b	":()abcdefghijklmnopqrqrstuvwxyz.*!+?/#>$% ",$ff
	dc.b	$ff,$ff,$00
