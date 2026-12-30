*----------------------------------------------------------------------------
* credits.s - part 3: end credits / lopputekstit
* Nerve cells (hermosolut) grow behind the text.  This is a very small life-like
* program: take a random pixel.  If it is set in the picture of the nerve cells
* and one of its neighbours is already alive, it becomes alive, too.  So the
* cells grow from a few seeds along their own branches.  120 tries per frame.
*
* The four bitplanes:
*   1  the living cells (kasvava kuva)
*   2  random half of the new pixels: gives the cells two colours
*   3  shadow of the text: same picture, 2 lines down and 2 pixels right
*   4  the text
*
* The random number is not in a variable, it is in the operand of a "move.l #x,d0":
* the program writes the new number over its own code.
*
* After the last page there is only an endless loop, so the last commands of the
* script (a "stop" and so on) will never be done.  Demo loppuu tahan!
*----------------------------------------------------------------------------

	include	"custom.i"

rivi_taulu	equ	$3669c		; y -> offset, 256 long words
varitaso	equ	$36a9c		; plane 2
varjotaso	equ	$3929c		; plane 3
tyotila_loppu	equ	$3bc7c
LEVEYS		equ	32		; pictures are 256 x 256 pixels
SIEMEN		equ	$e26a91b3	; first random number
SEKOITUS	equ	$1d872b41
SIVUN_AIKA	equ	600		; frames for one page = 12 seconds

	org	$29000


efekti_alku:
	bsr.w	odota_ruutu

alku:
	move.w	#$7ff0,CUSTOM+DMACON		; disable DISK+SPRITE+BLITTER+COPPER+BITPLANE+MASTER+BLITHOG
	move.l	#cop_loppu,d0
	move.l	d0,CUSTOM+COP1LC
	move.w	#$83c0,CUSTOM+DMACON		; enable BLITTER+COPPER+BITPLANE+MASTER
	move.l	#rivi_taulu,a0
	move.l	#tyotila_loppu,a1
	bsr.w	tyhjenna
	move.l	#$ffffffff,CUSTOM+BLTAFWM	; all pixels
; offsets of the lines
	move.l	#0,a0
	move.l	#rivi_taulu,a1
	move.l	#255,d7
.rivit
	move.l	a0,(a1)+
	lea	$20(a0),a0
	dbf	d7,.rivit
; our own VBL interrupt: only a frame counter
	move.l	#vbl_kesky,VEC_LEVEL3.w
	move.w	#$c020,CUSTOM+INTENA		; enable VERTB+INTEN
; Make the picture of the cells rough, before anybody sees it: 25 frames of
; random growing and eating (kasvu ja syonti)
	move.l	#kuvat,a2
	move.l	(a2),kasvava_ptr
	addi.l	#kuvat,kasvava_ptr
	move.l	(a2),solut_ptr			; (sic) offset without the base, but it is not needed yet
	move.w	#0,ruutulaskuri
.karhenna
	bsr.w	odota_ruutu
	bsr.w	karhenna_kuvaa
	bsr.w	karhenna_kuvaa
	bsr.w	karhenna_kuvaa
	bsr.w	karhenna_kuvaa
	bsr.w	karhenna_kuvaa
	bsr.w	karhenna_kuvaa
	bsr.w	karhenna_kuvaa
	bsr.w	karhenna_kuvaa
	bsr.w	karhenna_kuvaa
	bsr.w	karhenna_kuvaa
	bsr.w	karhenna_kuvaa
	bsr.w	karhenna_kuvaa
	bsr.w	karhenna_kuvaa
	bsr.w	karhenna_kuvaa
	bsr.w	karhenna_kuvaa
	cmpi.w	#25,ruutulaskuri
	ble.w	.karhenna
; page 1: code and gfx
	move.l	#kuvat,a2
	move.l	$10(a2),kasvava_ptr		; the seeds will grow...
	addi.l	#kuvat,kasvava_ptr
	move.l	(a2),solut_ptr			; ...inside of the cells
	addi.l	#kuvat,solut_ptr
	move.l	$10(a2),taso1_ptr		; plane 1: the growing picture
	addi.l	#kuvat,taso1_ptr
	move.l	4(a2),teksti_ptr		; plane 4: the text
	addi.l	#kuvat,teksti_ptr
	bsr.w	odota_ruutu
	bsr.w	nayta_sivu
	move.l	#kuvat,a2
	move.l	4(a2),a0
	add.l	#kuvat,a0
	bsr.w	piirra_varjo
	move.w	#0,ruutulaskuri			; new page: start the clock
	move.w	#SIVUN_AIKA,d7
	bsr.w	kasvata_sivu
; page 2: thanks
	move.l	#kuvat,a2
	move.l	$10(a2),kasvava_ptr
	addi.l	#kuvat,kasvava_ptr
	move.l	(a2),solut_ptr
	addi.l	#kuvat,solut_ptr
	move.l	$10(a2),taso1_ptr
	addi.l	#kuvat,taso1_ptr
	move.l	$14(a2),teksti_ptr
	addi.l	#kuvat,teksti_ptr
	bsr.w	odota_ruutu
	bsr.w	nayta_sivu
	move.l	#kuvat,a2
	move.l	$14(a2),a0
	add.l	#kuvat,a0
	bsr.w	piirra_varjo
	move.w	#0,ruutulaskuri
	move.w	#SIVUN_AIKA,d7
	bsr.w	kasvata_sivu
; page 3: contact addresses
	move.l	#kuvat,a2
	move.l	$10(a2),kasvava_ptr
	addi.l	#kuvat,kasvava_ptr
	move.l	(a2),solut_ptr
	addi.l	#kuvat,solut_ptr
	move.l	$10(a2),taso1_ptr
	addi.l	#kuvat,taso1_ptr
	move.l	8(a2),teksti_ptr
	addi.l	#kuvat,teksti_ptr
	bsr.w	odota_ruutu
	bsr.w	nayta_sivu
	move.l	#kuvat,a2
	move.l	8(a2),a0
	add.l	#kuvat,a0
	bsr.w	piirra_varjo
	move.w	#0,ruutulaskuri
	move.w	#SIVUN_AIKA,d7
	bsr.w	kasvata_sivu
; page 4: AQUARIUM
	move.l	#kuvat,a2
	move.l	$10(a2),kasvava_ptr
	addi.l	#kuvat,kasvava_ptr
	move.l	(a2),solut_ptr
	addi.l	#kuvat,solut_ptr
	move.l	$10(a2),taso1_ptr
	addi.l	#kuvat,taso1_ptr
	move.l	$c(a2),teksti_ptr
	addi.l	#kuvat,teksti_ptr
	bsr.w	odota_ruutu
	bsr.w	nayta_sivu
	move.l	#kuvat,a2
	move.l	$c(a2),a0
	add.l	#kuvat,a0
	bsr.w	piirra_varjo

loputon:
	move.w	#0,ruutulaskuri			; page 4 for ever, only the cells grow
	move.w	#SIVUN_AIKA,d7
	bsr.w	kasvata_sivu
	bra.s	loputon
	bra.w	lopeta				; DEAD CODE: the way out. Nobody can come here

*----------------------------------------------------------------------------
* Grow until the page has been shown d7 frames
*----------------------------------------------------------------------------
kasvata_sivu:
	bsr.w	odota_ruutu
	bsr.w	kasvata
	bsr.w	kasvata
	bsr.w	kasvata
	cmp.w	ruutulaskuri,d7
	bge.s	kasvata_sivu
	rts

lopeta:
	move.w	#$8020,CUSTOM+INTENA		; DEAD CODE
	move.w	#$7fff,CUSTOM+DMACON		; disable all
	rts

*----------------------------------------------------------------------------
* 24 random pixels to grow and 24 to eat
*----------------------------------------------------------------------------
karhenna_kuvaa:
	bsr.w	kasvata_pikseli
	bsr.w	syo_pikseli
	bsr.w	kasvata_pikseli
	bsr.w	syo_pikseli
	bsr.w	kasvata_pikseli
	bsr.w	syo_pikseli
	bsr.w	kasvata_pikseli
	bsr.w	syo_pikseli
	bsr.w	kasvata_pikseli
	bsr.w	syo_pikseli
	bsr.w	kasvata_pikseli
	bsr.w	syo_pikseli
	bsr.w	kasvata_pikseli
	bsr.w	syo_pikseli
	bsr.w	kasvata_pikseli
	bsr.w	syo_pikseli
	bsr.w	kasvata_pikseli
	bsr.w	syo_pikseli
	bsr.w	kasvata_pikseli
	bsr.w	syo_pikseli
	bsr.w	kasvata_pikseli
	bsr.w	syo_pikseli
	bsr.w	kasvata_pikseli
	bsr.w	syo_pikseli
	bsr.w	kasvata_pikseli
	bsr.w	syo_pikseli
	bsr.w	kasvata_pikseli
	bsr.w	syo_pikseli
	bsr.w	kasvata_pikseli
	bsr.w	syo_pikseli
	bsr.w	kasvata_pikseli
	bsr.w	syo_pikseli
	bsr.w	kasvata_pikseli
	bsr.w	syo_pikseli
	bsr.w	kasvata_pikseli
	bsr.w	syo_pikseli
	bsr.w	kasvata_pikseli
	bsr.w	syo_pikseli
	bsr.w	kasvata_pikseli
	bsr.w	syo_pikseli
	bsr.w	kasvata_pikseli
	bsr.w	syo_pikseli
	bsr.w	kasvata_pikseli
	bsr.w	syo_pikseli
	bsr.w	kasvata_pikseli
	bsr.w	syo_pikseli
	bsr.w	kasvata_pikseli
	bsr.w	syo_pikseli
	rts

*----------------------------------------------------------------------------
* 40 pixels, everyone has its own random number in siemenet
*----------------------------------------------------------------------------
kasvata:
	move.l	#rivi_taulu,a0
	move.l	#aseta8_taulu,a1
	move.l	kasvava_ptr,d3
	move.l	solut_ptr,d4
	move.l	#siemenet,a6
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
	bsr.w	kasvata_solua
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

vbl_kesky:
	movem.l	d0-d7/a0-a6,-(sp)		; VBL interrupt: count frames. (sic) saves all registers for one addq
	addi.w	#1,ruutulaskuri
	movem.l	(sp)+,d0-d7/a0-a6
	move.w	#$20,CUSTOM+INTREQ		; clear requests VERTB
	rte

*----------------------------------------------------------------------------
* Wait for line 256.  Two loops: if we are already there, wait for the next one
*----------------------------------------------------------------------------
odota_ruutu:
	btst.b	#0,CUSTOM+VPOSR+1
	beq.s	odota_ruutu
.loop
	btst.b	#0,CUSTOM+VPOSR+1
	bne.s	.loop
	rts

*----------------------------------------------------------------------------
* Text shadow: a0 = picture -> plane 3.  Shift 2 pixels right and start 2 lines
* lower.
*----------------------------------------------------------------------------
piirra_varjo:
; One character: d0 = x, d1 = y, d2 = offset in the font.  Cookie cut without
; a mask: the picture is its own mask, so it is a simple OR.
	lea	CUSTOM,a5
	bsr.w	odota_blit
	move.l	#$29f00000,BLTCON0(a5)		; shift 2, D = A
	move.w	#$fffe,BLTAMOD(a5)
	move.w	#$fffe,BLTBMOD(a5)
	move.w	#$fffe,BLTCMOD(a5)
	move.w	#$fffe,BLTDMOD(a5)
	move.l	#$ffff0000,BLTAFWM(a5)
	move.l	a0,BLTAPT(a5)
	move.l	#varjotaso+64,BLTDPT(a5)
	move.w	#$4015,BLTSIZE(a5)		; 256 lines x 21 words: a bit too wide, but it goes out of the picture
	rts

nayta_sivu:
	move.w	#0,cop_loppu_bpl1mod		; bitplane pointers
	move.w	#0,cop_loppu_bpl2mod
	move.l	taso1_ptr,d0
	move.w	d0,cop_loppu_bpl1ptl
	swap	d0
	move.w	d0,cop_loppu_bpl1pth
	swap	d0
	move.l	#varitaso,d0			; second plane
	move.w	d0,cop_loppu_bpl2ptl
	swap	d0
	move.w	d0,cop_loppu_bpl2pth
	swap	d0
	move.l	#varjotaso,d0
	move.w	d0,cop_loppu_bpl3ptl
	swap	d0
	move.w	d0,cop_loppu_bpl3pth
	swap	d0
	move.l	teksti_ptr,d0
	move.w	d0,cop_loppu_bpl4ptl
	swap	d0
	move.w	d0,cop_loppu_bpl4pth
	swap	d0
	move.w	#$4200,cop_loppu_bplcon0	; 4 bitplanes
	rts

*----------------------------------------------------------------------------
* Take one random pixel and set it, if a neighbour is set
*----------------------------------------------------------------------------
kasvata_pikseli:
	move.l	#rivi_taulu,a0
	move.l	#aseta8_taulu,a1
	move.w	CUSTOM+VHPOSR,d1		; the beam is a random number for the random number
luku1	equ	*+2				; here is the last random number
	move.l	#SIEMEN,d0
	ror.l	d1,d0
	eori.l	#SEKOITUS,d0
	move.l	d0,luku1
	move.l	d0,d2
	andi.w	#$3fc,d0			; 8 bits: line
	move.l	0(a0,d0.w),a2
	add.l	kasvava_ptr,a2			; + picture
	swap	d2
	move.w	d2,d0
	andi.w	#$1f,d0				; 5 bits: byte
	lea	0(a2,d0.w),a2
	lsr.w	#5,d2				; 3 bits: pixel -> 8 routines
	andi.w	#$1c,d2
	move.l	0(a1,d2.w),a3
	jsr	(a3)
	rts

*----------------------------------------------------------------------------
* Take one random pixel and clear it, if a neighbour is clear
*----------------------------------------------------------------------------
syo_pikseli:
	move.l	#rivi_taulu,a0
	move.l	#poista8_taulu,a1
	move.w	CUSTOM+VHPOSR,d1
luku2	equ	*+2				; here is the last random number
	move.l	#SIEMEN,d0
	ror.l	d1,d0
	eori.l	#SEKOITUS,d0
	move.l	d0,luku2
	move.l	d0,d2
	andi.w	#$3fc,d0
	move.l	0(a0,d0.w),a2
	add.l	kasvava_ptr,a2
	swap	d2
	move.l	d2,d0
	andi.w	#$1f,d0
	lea	0(a2,d0.w),a2
	lsr.w	#5,d2
	andi.w	#$1c,d2
	move.l	0(a1,d2.w),a3
	jsr	(a3)
	rts

*----------------------------------------------------------------------------
* The same as kasvata_pikseli, but only where the picture d4 allows it.
*
* d3 = growing picture, d4 = cells, a6 = random numbers
*----------------------------------------------------------------------------
kasvata_solua:
	move.l	(a6),luku3
.uusi
	move.w	CUSTOM+VHPOSR,d1
luku3	equ	*+2				; here is the last random number
	move.l	#SIEMEN,d0
	ror.l	d1,d0
	eori.l	#SEKOITUS,d0
	move.l	d0,luku3
	move.l	d0,d2
	andi.w	#$3fc,d0
	move.l	0(a0,d0.w),a2
	swap	d2
	move.w	d2,d0
	andi.w	#$1f,d0
	lea	0(a2,d0.w),a2
	lsr.w	#5,d2
	andi.w	#$1c,d2
	move.l	0(a1,d2.w),a3
	lea	0(a2,d4.l),a2			; is this pixel a part of a cell?
	lsr.w	#2,d2
	btst.b	d2,(a2)
	beq.s	.uusi				; no: try again
	sub.l	d4,a2
	lea	0(a2,d3.l),a2			; alive already?
	btst.b	d2,(a2)
	bne.s	.valmis
	jsr	(a3)				; grow, if a neighbour is alive
	cmp.l	#0,a2				; 0 = it was alive already. (sic) This was tested above
	beq.s	.uusi
; Colour: every second new pixel goes to plane 2, too.  The beam decides.
	btst.b	#1,CUSTOM+VHPOSR
	beq.s	.valmis
	btst.b	d2,(a2)
	beq.s	.valmis
	sub.l	d3,a2
	add.l	#varitaso,a2
	bset.b	d2,(a2)
.valmis
	move.l	luku3,(a6)+
	rts

syo_solua:
	move.l	#rivi_taulu,a0			; DEAD CODE: the opposite, never used
	move.l	#poista8_taulu,a1
	move.w	CUSTOM+VHPOSR,d1
luku4	equ	*+2				; patched by the program
	move.l	#SIEMEN,d0
	ror.l	d1,d0
	eori.l	#SEKOITUS,d0
	move.l	d0,luku4
	move.l	d0,d2
	andi.w	#$3fc,d0
	move.l	0(a0,d0.w),a2
	swap	d2
	move.l	d2,d0
	andi.w	#$1f,d0
	lea	0(a2,d0.w),a2
	lsr.w	#5,d2
	andi.w	#$1c,d2
	move.l	0(a1,d2.w),a3
	lea	0(a2,d4.l),a2
	lsr.w	#2,d2
	btst.b	d2,(a2)
	bne.s	syo_solua
	sub.l	d4,a2
	lea	0(a2,d3.l),a2
	jsr	(a3)
	rts

*----------------------------------------------------------------------------
* Eight routines, one for every bit of the byte.  Set the pixel (a2) if one of
* the 8 neighbours is set.  The bits are fixed in the code, so nothing has to be
* calculated.  If the pixel is set already, a2 = 0 comes back.
*----------------------------------------------------------------------------
aseta8_0:
	btst.b	#0,(a2)
	bne.w	.skip9
	btst.b	#0,-$20(a2)
	beq.s	.skip
	bset.b	#0,(a2)
	rts
.skip
	btst.b	#0,$20(a2)
	beq.s	.skip2
	bset.b	#0,(a2)
	rts
.skip2
	btst.b	#7,1(a2)
	beq.s	.skip3
	bset.b	#0,(a2)
	rts
.skip3
	btst.b	#7,$21(a2)
	beq.s	.skip4
	bset.b	#0,(a2)
	rts
.skip4
	btst.b	#7,-$1f(a2)
	beq.s	.skip5
	bset.b	#0,(a2)
	rts
.skip5
	btst.b	#1,-$20(a2)
	beq.s	.skip6
	bset.b	#0,(a2)
	rts
.skip6
	btst.b	#1,(a2)
	beq.s	.skip7
	bset.b	#0,(a2)
	rts
.skip7
	btst.b	#1,$20(a2)
	beq.s	.skip8
	bset.b	#0,(a2)
	rts
.skip8
	rts
.skip9
	move.l	#0,a2
	rts

aseta8_1:
	btst.b	#1,(a2)
	bne.w	.skip9
	btst.b	#1,-$20(a2)
	beq.s	.skip
	bset.b	#1,(a2)
	rts
.skip
	btst.b	#1,$20(a2)
	beq.s	.skip2
	bset.b	#1,(a2)
	rts
.skip2
	btst.b	#2,(a2)
	beq.s	.skip3
	bset.b	#1,(a2)
	rts
.skip3
	btst.b	#2,$20(a2)
	beq.s	.skip4
	bset.b	#1,(a2)
	rts
.skip4
	btst.b	#2,-$20(a2)
	beq.s	.skip5
	bset.b	#1,(a2)
	rts
.skip5
	btst.b	#0,-$20(a2)
	beq.s	.skip6
	bset.b	#1,(a2)
	rts
.skip6
	btst.b	#0,(a2)
	beq.s	.skip7
	bset.b	#1,(a2)
	rts
.skip7
	btst.b	#0,$20(a2)
	beq.s	.skip8
	bset.b	#1,(a2)
	rts
.skip8
	rts
.skip9
	move.l	#0,a2
	rts

aseta8_2:
	btst.b	#2,(a2)
	bne.w	.skip9
	btst.b	#2,-$20(a2)
	beq.s	.skip
	bset.b	#2,(a2)
	rts
.skip
	btst.b	#2,$20(a2)
	beq.s	.skip2
	bset.b	#2,(a2)
	rts
.skip2
	btst.b	#1,(a2)
	beq.s	.skip3
	bset.b	#2,(a2)
	rts
.skip3
	btst.b	#1,$20(a2)
	beq.s	.skip4
	bset.b	#2,(a2)
	rts
.skip4
	btst.b	#1,-$20(a2)
	beq.s	.skip5
	bset.b	#2,(a2)
	rts
.skip5
	btst.b	#3,-$20(a2)
	beq.s	.skip6
	bset.b	#2,(a2)
	rts
.skip6
	btst.b	#3,(a2)
	beq.s	.skip7
	bset.b	#2,(a2)
	rts
.skip7
	btst.b	#3,$20(a2)
	beq.s	.skip8
	bset.b	#2,(a2)
	rts
.skip8
	rts
.skip9
	move.l	#0,a2
	rts

aseta8_3:
	btst.b	#3,(a2)
	bne.w	.skip9
	btst.b	#3,-$20(a2)
	beq.s	.skip
	bset.b	#3,(a2)
	rts
.skip
	btst.b	#3,$20(a2)
	beq.s	.skip2
	bset.b	#3,(a2)
	rts
.skip2
	btst.b	#2,(a2)
	beq.s	.skip3
	bset.b	#3,(a2)
	rts
.skip3
	btst.b	#2,$20(a2)
	beq.s	.skip4
	bset.b	#3,(a2)
	rts
.skip4
	btst.b	#2,-$20(a2)
	beq.s	.skip5
	bset.b	#3,(a2)
	rts
.skip5
	btst.b	#4,-$20(a2)
	beq.s	.skip6
	bset.b	#3,(a2)
	rts
.skip6
	btst.b	#4,(a2)
	beq.s	.skip7
	bset.b	#3,(a2)
	rts
.skip7
	btst.b	#4,$20(a2)
	beq.s	.skip8
	bset.b	#3,(a2)
	rts
.skip8
	rts
.skip9
	move.l	#0,a2
	rts

aseta8_4:
	btst.b	#4,(a2)
	bne.w	.skip9
	btst.b	#4,-$20(a2)
	beq.s	.skip
	bset.b	#4,(a2)
	rts
.skip
	btst.b	#4,$20(a2)
	beq.s	.skip2
	bset.b	#4,(a2)
	rts
.skip2
	btst.b	#3,(a2)
	beq.s	.skip3
	bset.b	#4,(a2)
	rts
.skip3
	btst.b	#3,$20(a2)
	beq.s	.skip4
	bset.b	#4,(a2)
	rts
.skip4
	btst.b	#3,-$20(a2)
	beq.s	.skip5
	bset.b	#4,(a2)
	rts
.skip5
	btst.b	#5,-$20(a2)
	beq.s	.skip6
	bset.b	#4,(a2)
	rts
.skip6
	btst.b	#5,(a2)
	beq.s	.skip7
	bset.b	#4,(a2)
	rts
.skip7
	btst.b	#5,$20(a2)
	beq.s	.skip8
	bset.b	#4,(a2)
	rts
.skip8
	rts
.skip9
	move.l	#0,a2
	rts

aseta8_5:
	btst.b	#5,(a2)
	bne.w	.skip9
	btst.b	#5,-$20(a2)
	beq.s	.skip
	bset.b	#5,(a2)
	rts
.skip
	btst.b	#5,$20(a2)
	beq.s	.skip2
	bset.b	#5,(a2)
	rts
.skip2
	btst.b	#4,(a2)
	beq.s	.skip3
	bset.b	#5,(a2)
	rts
.skip3
	btst.b	#4,$20(a2)
	beq.s	.skip4
	bset.b	#5,(a2)
	rts
.skip4
	btst.b	#4,-$20(a2)
	beq.s	.skip5
	bset.b	#5,(a2)
	rts
.skip5
	btst.b	#6,-$20(a2)
	beq.s	.skip6
	bset.b	#5,(a2)
	rts
.skip6
	btst.b	#6,(a2)
	beq.s	.skip7
	bset.b	#5,(a2)
	rts
.skip7
	btst.b	#6,$20(a2)
	beq.s	.skip8
	bset.b	#5,(a2)
	rts
.skip8
	rts
.skip9
	move.l	#0,a2
	rts

aseta8_6:
	btst.b	#6,(a2)
	bne.w	.skip9
	btst.b	#6,-$20(a2)
	beq.s	.skip
	bset.b	#6,(a2)
	rts
.skip
	btst.b	#6,$20(a2)
	beq.s	.skip2
	bset.b	#6,(a2)
	rts
.skip2
	btst.b	#5,(a2)
	beq.s	.skip3
	bset.b	#6,(a2)
	rts
.skip3
	btst.b	#5,$20(a2)
	beq.s	.skip4
	bset.b	#6,(a2)
	rts
.skip4
	btst.b	#5,-$20(a2)
	beq.s	.skip5
	bset.b	#6,(a2)
	rts
.skip5
	btst.b	#7,-$20(a2)
	beq.s	.skip6
	bset.b	#6,(a2)
	rts
.skip6
	btst.b	#7,(a2)
	beq.s	.skip7
	bset.b	#6,(a2)
	rts
.skip7
	btst.b	#7,$20(a2)
	beq.s	.skip8
	bset.b	#6,(a2)
	rts
.skip8
	rts
.skip9
	move.l	#0,a2
	rts

aseta8_7:
	btst.b	#7,(a2)
	bne.w	.skip9
	btst.b	#7,-$20(a2)
	beq.s	.skip
	bset.b	#7,(a2)
	rts
.skip
	btst.b	#7,$20(a2)
	beq.s	.skip2
	bset.b	#7,(a2)
	rts
.skip2
	btst.b	#0,-1(a2)
	beq.s	.skip3
	bset.b	#7,(a2)
	rts
.skip3
	btst.b	#0,$1f(a2)
	beq.s	.skip4
	bset.b	#7,(a2)
	rts
.skip4
	btst.b	#0,-$21(a2)
	beq.s	.skip5
	bset.b	#7,(a2)
	rts
.skip5
	btst.b	#6,-$20(a2)
	beq.s	.skip6
	bset.b	#7,(a2)
	rts
.skip6
	btst.b	#6,(a2)
	beq.s	.skip7
	bset.b	#7,(a2)
	rts
.skip7
	btst.b	#6,$20(a2)
	beq.s	.skip8
	bset.b	#7,(a2)
	rts
.skip8
	rts
.skip9
	move.l	#0,a2
	rts

*----------------------------------------------------------------------------
* The same, but clear the pixel if one of the 8 neighbours is clear
*----------------------------------------------------------------------------
poista8_0:
	btst.b	#0,(a2)
	beq.w	.skip8
	btst.b	#0,-$20(a2)
	bne.s	.skip
	bclr.b	#0,(a2)
	rts
.skip
	btst.b	#0,$20(a2)
	bne.s	.skip2
	bclr.b	#0,(a2)
	rts
.skip2
	btst.b	#7,1(a2)
	bne.s	.skip3
	bclr.b	#0,(a2)
	rts
.skip3
	btst.b	#7,$21(a2)
	bne.s	.skip4
	bclr.b	#0,(a2)
	rts
.skip4
	btst.b	#7,-$1f(a2)
	bne.s	.skip5
	bclr.b	#0,(a2)
	rts
.skip5
	btst.b	#1,-$20(a2)
	bne.s	.skip6
	bclr.b	#0,(a2)
	rts
.skip6
	btst.b	#1,(a2)
	bne.s	.skip7
	bclr.b	#0,(a2)
	rts
.skip7
	btst.b	#1,$20(a2)
	bne.s	.skip8
	bclr.b	#0,(a2)
	rts
.skip8
	rts
	move.l	#0,a2
	rts

poista8_1:
	btst.b	#1,(a2)
	beq.w	.skip8
	btst.b	#1,-$20(a2)
	bne.s	.skip
	bclr.b	#1,(a2)
	rts
.skip
	btst.b	#1,$20(a2)
	bne.s	.skip2
	bclr.b	#1,(a2)
	rts
.skip2
	btst.b	#2,(a2)
	bne.s	.skip3
	bclr.b	#1,(a2)
	rts
.skip3
	btst.b	#2,$20(a2)
	bne.s	.skip4
	bclr.b	#1,(a2)
	rts
.skip4
	btst.b	#2,-$20(a2)
	bne.s	.skip5
	bclr.b	#1,(a2)
	rts
.skip5
	btst.b	#0,-$20(a2)
	bne.s	.skip6
	bclr.b	#1,(a2)
	rts
.skip6
	btst.b	#0,(a2)
	bne.s	.skip7
	bclr.b	#1,(a2)
	rts
.skip7
	btst.b	#0,$20(a2)
	bne.s	.skip8
	bclr.b	#1,(a2)
	rts
.skip8
	rts
	move.l	#0,a2
	rts

poista8_2:
	btst.b	#2,(a2)
	beq.w	.skip8
	btst.b	#2,-$20(a2)
	bne.s	.skip
	bclr.b	#2,(a2)
	rts
.skip
	btst.b	#2,$20(a2)
	bne.s	.skip2
	bclr.b	#2,(a2)
	rts
.skip2
	btst.b	#1,(a2)
	bne.s	.skip3
	bclr.b	#2,(a2)
	rts
.skip3
	btst.b	#1,$20(a2)
	bne.s	.skip4
	bclr.b	#2,(a2)
	rts
.skip4
	btst.b	#1,-$20(a2)
	bne.s	.skip5
	bclr.b	#2,(a2)
	rts
.skip5
	btst.b	#3,-$20(a2)
	bne.s	.skip6
	bclr.b	#2,(a2)
	rts
.skip6
	btst.b	#3,(a2)
	bne.s	.skip7
	bclr.b	#2,(a2)
	rts
.skip7
	btst.b	#3,$20(a2)
	bne.s	.skip8
	bclr.b	#2,(a2)
	rts
.skip8
	rts
	move.l	#0,a2
	rts

poista8_3:
	btst.b	#3,(a2)
	beq.w	.skip8
	btst.b	#3,-$20(a2)
	bne.s	.skip
	bclr.b	#3,(a2)
	rts
.skip
	btst.b	#3,$20(a2)
	bne.s	.skip2
	bclr.b	#3,(a2)
	rts
.skip2
	btst.b	#2,(a2)
	bne.s	.skip3
	bclr.b	#3,(a2)
	rts
.skip3
	btst.b	#2,$20(a2)
	bne.s	.skip4
	bclr.b	#3,(a2)
	rts
.skip4
	btst.b	#2,-$20(a2)
	bne.s	.skip5
	bclr.b	#3,(a2)
	rts
.skip5
	btst.b	#4,-$20(a2)
	bne.s	.skip6
	bclr.b	#3,(a2)
	rts
.skip6
	btst.b	#4,(a2)
	bne.s	.skip7
	bclr.b	#3,(a2)
	rts
.skip7
	btst.b	#4,$20(a2)
	bne.s	.skip8
	bclr.b	#3,(a2)
	rts
.skip8
	rts

poista8_4:
	btst.b	#4,(a2)
	beq.w	.skip8
	btst.b	#4,-$20(a2)
	bne.s	.skip
	bclr.b	#4,(a2)
	rts
.skip
	btst.b	#4,$20(a2)
	bne.s	.skip2
	bclr.b	#4,(a2)
	rts
.skip2
	btst.b	#3,(a2)
	bne.s	.skip3
	bclr.b	#4,(a2)
	rts
.skip3
	btst.b	#3,$20(a2)
	bne.s	.skip4
	bclr.b	#4,(a2)
	rts
.skip4
	btst.b	#3,-$20(a2)
	bne.s	.skip5
	bclr.b	#4,(a2)
	rts
.skip5
	btst.b	#5,-$20(a2)
	bne.s	.skip6
	bclr.b	#4,(a2)
	rts
.skip6
	btst.b	#5,(a2)
	bne.s	.skip7
	bclr.b	#4,(a2)
	rts
.skip7
	btst.b	#5,$20(a2)
	bne.s	.skip8
	bclr.b	#4,(a2)
	rts
.skip8
	rts

poista8_5:
	btst.b	#5,(a2)
	beq.w	.skip8
	btst.b	#5,-$20(a2)
	bne.s	.skip
	bclr.b	#5,(a2)
	rts
.skip
	btst.b	#5,$20(a2)
	bne.s	.skip2
	bclr.b	#5,(a2)
	rts
.skip2
	btst.b	#4,(a2)
	bne.s	.skip3
	bclr.b	#5,(a2)
	rts
.skip3
	btst.b	#4,$20(a2)
	bne.s	.skip4
	bclr.b	#5,(a2)
	rts
.skip4
	btst.b	#4,-$20(a2)
	bne.s	.skip5
	bclr.b	#5,(a2)
	rts
.skip5
	btst.b	#6,-$20(a2)
	bne.s	.skip6
	bclr.b	#5,(a2)
	rts
.skip6
	btst.b	#6,(a2)
	bne.s	.skip7
	bclr.b	#5,(a2)
	rts
.skip7
	btst.b	#6,$20(a2)
	bne.s	.skip8
	bclr.b	#5,(a2)
	rts
.skip8
	rts

poista8_6:
	btst.b	#6,(a2)
	beq.w	.skip8
	btst.b	#6,-$20(a2)
	bne.s	.skip
	bclr.b	#6,(a2)
	rts
.skip
	btst.b	#6,$20(a2)
	bne.s	.skip2
	bclr.b	#6,(a2)
	rts
.skip2
	btst.b	#5,(a2)
	bne.s	.skip3
	bclr.b	#6,(a2)
	rts
.skip3
	btst.b	#5,$20(a2)
	bne.s	.skip4
	bclr.b	#6,(a2)
	rts
.skip4
	btst.b	#5,-$20(a2)
	bne.s	.skip5
	bclr.b	#6,(a2)
	rts
.skip5
	btst.b	#7,-$20(a2)
	bne.s	.skip6
	bclr.b	#6,(a2)
	rts
.skip6
	btst.b	#7,(a2)
	bne.s	.skip7
	bclr.b	#6,(a2)
	rts
.skip7
	btst.b	#7,$20(a2)
	bne.s	.skip8
	bclr.b	#6,(a2)
	rts
.skip8
	rts

poista8_7:
	btst.b	#7,(a2)
	beq.w	.skip8
	btst.b	#7,-$20(a2)
	bne.s	.skip
	bclr.b	#7,(a2)
	rts
.skip
	btst.b	#7,$20(a2)
	bne.s	.skip2
	bclr.b	#7,(a2)
	rts
.skip2
	btst.b	#0,-1(a2)
	bne.s	.skip3
	bclr.b	#7,(a2)
	rts
.skip3
	btst.b	#0,$1f(a2)
	bne.s	.skip4
	bclr.b	#7,(a2)
	rts
.skip4
	btst.b	#0,-$21(a2)
	bne.s	.skip5
	bclr.b	#7,(a2)
	rts
.skip5
	btst.b	#6,-$20(a2)
	bne.s	.skip6
	bclr.b	#7,(a2)
	rts
.skip6
	btst.b	#6,(a2)
	bne.s	.skip7
	bclr.b	#7,(a2)
	rts
.skip7
	btst.b	#6,$20(a2)
	bne.s	.skip8
	bclr.b	#7,(a2)
	rts
.skip8
	rts

*----------------------------------------------------------------------------
* DEAD CODE: first version with only 4 neighbours, up, down, left, right.  The
* cells were too much like squares, I think.
*----------------------------------------------------------------------------
aseta4_0:
	btst.b	#0,(a2)
	bne.w	.skip4
	btst.b	#0,-$20(a2)
	beq.s	.skip
	bset.b	#0,(a2)
	rts
.skip
	btst.b	#0,$20(a2)
	beq.s	.skip2
	bset.b	#0,(a2)
	rts
.skip2
	btst.b	#7,1(a2)
	beq.s	.skip3
	bset.b	#0,(a2)
	rts
.skip3
	btst.b	#1,(a2)
	beq.s	.skip4
	bset.b	#0,(a2)
	rts
.skip4
	rts

aseta4_1:
	btst.b	#1,(a2)
	bne.w	.skip4
	btst.b	#1,-$20(a2)
	beq.s	.skip
	bset.b	#1,(a2)
	rts
.skip
	btst.b	#1,$20(a2)
	beq.s	.skip2
	bset.b	#1,(a2)
	rts
.skip2
	btst.b	#2,(a2)
	beq.s	.skip3
	bset.b	#1,(a2)
	rts
.skip3
	btst.b	#0,(a2)
	beq.s	.skip4
	bset.b	#1,(a2)
	rts
.skip4
	rts

aseta4_2:
	btst.b	#2,(a2)
	bne.w	.skip4
	btst.b	#2,-$20(a2)
	beq.s	.skip
	bset.b	#2,(a2)
	rts
.skip
	btst.b	#2,$20(a2)
	beq.s	.skip2
	bset.b	#2,(a2)
	rts
.skip2
	btst.b	#1,(a2)
	beq.s	.skip3
	bset.b	#2,(a2)
	rts
.skip3
	btst.b	#3,(a2)
	beq.s	.skip4
	bset.b	#2,(a2)
	rts
.skip4
	rts

aseta4_3:
	btst.b	#3,(a2)
	bne.w	.skip4
	btst.b	#3,-$20(a2)
	beq.s	.skip
	bset.b	#3,(a2)
	rts
.skip
	btst.b	#3,$20(a2)
	beq.s	.skip2
	bset.b	#3,(a2)
	rts
.skip2
	btst.b	#2,(a2)
	beq.s	.skip3
	bset.b	#3,(a2)
	rts
.skip3
	btst.b	#4,(a2)
	beq.s	.skip4
	bset.b	#3,(a2)
	rts
.skip4
	rts

aseta4_4:
	btst.b	#4,(a2)
	bne.w	.skip4
	btst.b	#4,-$20(a2)
	beq.s	.skip
	bset.b	#4,(a2)
	rts
.skip
	btst.b	#4,$20(a2)
	beq.s	.skip2
	bset.b	#4,(a2)
	rts
.skip2
	btst.b	#3,(a2)
	beq.s	.skip3
	bset.b	#4,(a2)
	rts
.skip3
	btst.b	#5,(a2)
	beq.s	.skip4
	bset.b	#4,(a2)
	rts
.skip4
	rts

aseta4_5:
	btst.b	#5,(a2)
	bne.w	.skip4
	btst.b	#5,-$20(a2)
	beq.s	.skip
	bset.b	#5,(a2)
	rts
.skip
	btst.b	#5,$20(a2)
	beq.s	.skip2
	bset.b	#5,(a2)
	rts
.skip2
	btst.b	#4,(a2)
	beq.s	.skip3
	bset.b	#5,(a2)
	rts
.skip3
	btst.b	#6,(a2)
	beq.s	.skip4
	bset.b	#5,(a2)
	rts
.skip4
	rts

aseta4_6:
	btst.b	#6,(a2)
	bne.w	.skip4
	btst.b	#6,-$20(a2)
	beq.s	.skip
	bset.b	#6,(a2)
	rts
.skip
	btst.b	#6,$20(a2)
	beq.s	.skip2
	bset.b	#6,(a2)
	rts
.skip2
	btst.b	#5,(a2)
	beq.s	.skip3
	bset.b	#6,(a2)
	rts
.skip3
	btst.b	#7,(a2)
	beq.s	.skip4
	bset.b	#6,(a2)
	rts
.skip4
	rts

aseta4_7:
	btst.b	#7,(a2)
	bne.w	.skip4
	btst.b	#7,-$20(a2)
	beq.s	.skip
	bset.b	#7,(a2)
	rts
.skip
	btst.b	#7,$20(a2)
	beq.s	.skip2
	bset.b	#7,(a2)
	rts
.skip2
	btst.b	#0,-1(a2)
	beq.s	.skip3
	bset.b	#7,(a2)
	rts
.skip3
	btst.b	#6,(a2)
	beq.s	.skip4
	bset.b	#7,(a2)
	rts
.skip4
	rts

*----------------------------------------------------------------------------
* DEAD CODE: and the same for clearing
*----------------------------------------------------------------------------
poista4_0:
	btst.b	#0,(a2)
	beq.w	.skip4
	btst.b	#0,-$20(a2)
	bne.s	.skip
	bclr.b	#0,(a2)
	rts
.skip
	btst.b	#0,$20(a2)
	bne.s	.skip2
	bclr.b	#0,(a2)
	rts
.skip2
	btst.b	#7,1(a2)
	bne.s	.skip3
	bclr.b	#0,(a2)
	rts
.skip3
	btst.b	#1,(a2)
	bne.s	.skip4
	bclr.b	#0,(a2)
	rts
.skip4
	rts

poista4_1:
	btst.b	#1,(a2)
	beq.w	.skip4
	btst.b	#1,-$20(a2)
	bne.s	.skip
	bclr.b	#1,(a2)
	rts
.skip
	btst.b	#1,$20(a2)
	bne.s	.skip2
	bclr.b	#1,(a2)
	rts
.skip2
	btst.b	#2,(a2)
	bne.s	.skip3
	bclr.b	#1,(a2)
	rts
.skip3
	btst.b	#0,(a2)
	bne.s	.skip4
	bclr.b	#1,(a2)
	rts
.skip4
	rts

poista4_2:
	btst.b	#2,(a2)
	beq.w	.skip4
	btst.b	#2,-$20(a2)
	bne.s	.skip
	bclr.b	#2,(a2)
	rts
.skip
	btst.b	#2,$20(a2)
	bne.s	.skip2
	bclr.b	#2,(a2)
	rts
.skip2
	btst.b	#1,(a2)
	bne.s	.skip3
	bclr.b	#2,(a2)
	rts
.skip3
	btst.b	#3,(a2)
	bne.s	.skip4
	bclr.b	#2,(a2)
	rts
.skip4
	rts

poista4_3:
	btst.b	#3,(a2)
	beq.w	.skip4
	btst.b	#3,-$20(a2)
	bne.s	.skip
	bclr.b	#3,(a2)
	rts
.skip
	btst.b	#3,$20(a2)
	bne.s	.skip2
	bclr.b	#3,(a2)
	rts
.skip2
	btst.b	#2,(a2)
	bne.s	.skip3
	bclr.b	#3,(a2)
	rts
.skip3
	btst.b	#4,(a2)
	bne.s	.skip4
	bclr.b	#3,(a2)
	rts
.skip4
	rts

poista4_4:
	btst.b	#4,(a2)
	beq.w	.skip4
	btst.b	#4,-$20(a2)
	bne.s	.skip
	bclr.b	#4,(a2)
	rts
.skip
	btst.b	#4,$20(a2)
	bne.s	.skip2
	bclr.b	#4,(a2)
	rts
.skip2
	btst.b	#3,(a2)
	bne.s	.skip3
	bclr.b	#4,(a2)
	rts
.skip3
	btst.b	#5,(a2)
	bne.s	.skip4
	bclr.b	#4,(a2)
	rts
.skip4
	rts

poista4_5:
	btst.b	#5,(a2)
	beq.w	.skip4
	btst.b	#5,-$20(a2)
	bne.s	.skip
	bclr.b	#5,(a2)
	rts
.skip
	btst.b	#5,$20(a2)
	bne.s	.skip2
	bclr.b	#5,(a2)
	rts
.skip2
	btst.b	#4,(a2)
	bne.s	.skip3
	bclr.b	#5,(a2)
	rts
.skip3
	btst.b	#6,(a2)
	bne.s	.skip4
	bclr.b	#5,(a2)
	rts
.skip4
	rts

poista4_6:
	btst.b	#6,(a2)
	beq.w	.skip4
	btst.b	#6,-$20(a2)
	bne.s	.skip
	bclr.b	#6,(a2)
	rts
.skip
	btst.b	#6,$20(a2)
	bne.s	.skip2
	bclr.b	#6,(a2)
	rts
.skip2
	btst.b	#5,(a2)
	bne.s	.skip3
	bclr.b	#6,(a2)
	rts
.skip3
	btst.b	#7,(a2)
	bne.s	.skip4
	bclr.b	#6,(a2)
	rts
.skip4
	rts

poista4_7:
	btst.b	#7,(a2)
	beq.w	.skip4
	btst.b	#7,-$20(a2)
	bne.s	.skip
	bclr.b	#7,(a2)
	rts
.skip
	btst.b	#7,$20(a2)
	bne.s	.skip2
	bclr.b	#7,(a2)
	rts
.skip2
	btst.b	#0,-1(a2)
	bne.s	.skip3
	bclr.b	#7,(a2)
	rts
.skip3
	btst.b	#6,(a2)
	bne.s	.skip4
	bclr.b	#7,(a2)
	rts
.skip4
	rts

odota_blit:
	btst.b	#14,CUSTOM+DMACONR
.loop
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop
	rts
kasvava_ptr:					; picture that grows
	dc.l	$00000000
solut_ptr:					; picture of the cells
	dc.l	$00000000
taso1_ptr:
	dc.l	$00000000
teksti_ptr:
	dc.l	$00000000
	dc.w	$ffff,$ffff
ruutulaskuri:
	dc.w	$0000
	dc.w	$0000
siemenet:					; 40 random numbers. They all start from the same one!
	dc.l	$e26a91b3,$e26a91b3,$e26a91b3,$e26a91b3
	dc.l	$e26a91b3,$e26a91b3,$e26a91b3,$e26a91b3
	dc.l	$e26a91b3,$e26a91b3,$e26a91b3,$e26a91b3
	dc.l	$e26a91b3,$e26a91b3,$e26a91b3,$e26a91b3
	dc.l	$e26a91b3,$e26a91b3,$e26a91b3,$e26a91b3
	dc.l	$e26a91b3,$e26a91b3,$e26a91b3,$e26a91b3
	dc.l	$e26a91b3,$e26a91b3,$e26a91b3,$e26a91b3
	dc.l	$e26a91b3,$e26a91b3,$e26a91b3,$e26a91b3
	dc.l	$e26a91b3,$e26a91b3,$e26a91b3,$e26a91b3
	dc.l	$e26a91b3,$e26a91b3,$e26a91b3,$e26a91b3
	dc.w	$e26a,$91b3,$e26a,$91b3,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000
gfxname:					; DEAD: never used
	dc.b	"graphics.library",0
	dc.b	0
aseta4_taulu:					; DEAD
	dc.l	aseta4_0,aseta4_1,aseta4_2,aseta4_3
	dc.l	aseta4_4,aseta4_5,aseta4_6,aseta4_7
aseta8_taulu:
	dc.l	aseta8_0,aseta8_1,aseta8_2,aseta8_3
	dc.l	aseta8_4,aseta8_5,aseta8_6,aseta8_7
poista4_taulu:					; DEAD
	dc.l	poista4_0,poista4_1,poista4_2,poista4_3
	dc.l	poista4_4,poista4_5,poista4_6,poista4_7
poista8_taulu:
	dc.l	poista8_0,poista8_1,poista8_2,poista8_3
	dc.l	poista8_4,poista8_5,poista8_6,poista8_7
cop_loppu:
	dc.w	DIWSTRT,$2081
	dc.w	DIWSTOP,$20c1
	dc.w	DDFSTRT,$0048
	dc.w	DDFSTOP,$00c0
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
cop_loppu_bpl1mod:
	dc.w	$0000
	dc.w	BPL2MOD
cop_loppu_bpl2mod:
	dc.w	$0000
	dc.w	$2001,$fffe			; wait line 32
	dc.w	BPL1PTH
cop_loppu_bpl1pth:
	dc.w	$0000
	dc.w	BPL1PTL
cop_loppu_bpl1ptl:
	dc.w	$0000
	dc.w	BPL2PTH
cop_loppu_bpl2pth:
	dc.w	$0000
	dc.w	BPL2PTL
cop_loppu_bpl2ptl:
	dc.w	$0000
	dc.w	BPL3PTH
cop_loppu_bpl3pth:
	dc.w	$0000
	dc.w	BPL3PTL
cop_loppu_bpl3ptl:
	dc.w	$0000
	dc.w	BPL4PTH
cop_loppu_bpl4pth:
	dc.w	$0000
	dc.w	BPL4PTL
cop_loppu_bpl4ptl:
	dc.w	$0000
	dc.w	BPL5PTH,$0000
	dc.w	BPL5PTL,$0000
	dc.w	BPL6PTH,$0000
	dc.w	BPL6PTL,$0000
	dc.w	$2101,$fffe			; wait line 33
	dc.w	BPLCON0
cop_loppu_bplcon0:
	dc.w	$0000
	dc.w	COLOR00,$0205
	dc.w	COLOR01,$0519
	dc.w	COLOR02,$0715
	dc.w	COLOR03,$0803
	dc.w	COLOR04,$0000
	dc.w	COLOR05,$0000
	dc.w	COLOR06,$0006
	dc.w	COLOR07,$0000
	dc.w	COLOR08,$0fb5
	dc.w	COLOR09,$0fb5
	dc.w	COLOR10,$0984
	dc.w	COLOR11,$0fb5
	dc.w	COLOR12,$0fb5
	dc.w	COLOR13,$0fb5
	dc.w	COLOR14,$0f0f
	dc.w	COLOR15,$0fb5
	dc.w	COLOR16,$0000
	dc.w	COLOR17,$0000
	dc.w	COLOR18,$0000
	dc.w	COLOR19,$0000
	dc.w	COLOR20,$0000
	dc.w	COLOR21,$0000
	dc.w	COLOR22,$0000
	dc.w	COLOR23,$0000
	dc.w	COLOR24,$0000
	dc.w	COLOR25,$0000
	dc.w	COLOR26,$0000
	dc.w	COLOR27,$0000
	dc.w	COLOR28,$0000
	dc.w	COLOR29,$0000
	dc.w	COLOR30,$0000
	dc.w	COLOR31,$0000
	dc.w	$ffff,$fffe			; end of list

*----------------------------------------------------------------------------
* Six pictures of 256 x 256 pixels in one file, first the offsets
*----------------------------------------------------------------------------
kuvat:
	incbin	"data/part3/credits.raw"	; 49432 bytes
