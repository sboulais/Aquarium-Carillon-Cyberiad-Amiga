*----------------------------------------------------------------------------
* explosion.s - part 2: the explosion / rajahdys
* Part 2: the explosion / rajahdys.  Animation by Drifter.
*
* 16 full pictures, 320 pixels wide in 16 colours, planes interleaved.  The
* file is 364 KB; StoneCracker makes it 119 KB, and it only fits in the chip
* memory because nothing else is there at that moment.
*
* TRICK: every picture is stored without its empty lines on top and below.  The
* copper list is told by hand where the picture starts and ends, so the early
* frames of the blast are small files, and there is nothing to draw at all: the
* whole effect is just changing four bitplane pointers.
*
* The bang has its own module, played at exactly the right moment.  This is why
* the kernel gives the address of the player to every effect in d0.
*----------------------------------------------------------------------------

	include	"custom.i"

LEVEYS		equ	40		; bytes per line and plane
MODULO		equ	120		; skip the other three planes

	org	$24000


rajahdys_alku:
	move.l	d0,player_ptr			; from the kernel / soittimen osoite
; stop whatever was playing / musiikki seis
	move.w	#$6000,CUSTOM+INTENA		; interrupts EXTER+INTEN
	lea	CUSTOM,a6
	move.l	player_ptr,a2
	move.l	4(a2),d1			; long word 2: P50_End
	add.l	d1,a2
	lea	8(a2),a2			; offsets are counted from behind the two longs
	jsr	(a2)
	move.w	#0,CUSTOM+COLOR00
	lea	CUSTOM,a5
	move.l	#$ffffffff,BLTAFWM(a5)
	move.w	#0,CUSTOM+COLOR00
	move.w	#0,CUSTOM+COLOR01

nayta:
	move.l	#cop_tyhja,d0			; first an empty screen
	move.l	d0,CUSTOM+COP1LC
.rivi_ff
	cmpi.b	#$ff,CUSTOM+VHPOSR		; wait for the bottom of the screen...
	bne.s	.rivi_ff
.rivi_40
	cmpi.b	#$40,CUSTOM+VHPOSR
	bne.s	.rivi_40
	move.w	#$83c0,CUSTOM+DMACON		; ...so that nothing flickers when the DMA goes on
	move.w	#$200,cop_tyhja_bplcon0		; no bitplanes
	jsr	odota_ruutu
	move.l	#cop_pommi,d0			; now the copper list of the blast
	move.l	d0,CUSTOM+COP1LC
; Picture 1.  The three words are copper waits: first line of the picture,
; last line, and the line after that.
	jsr	odota_ruutu
	move.l	#kuva_01,kuva_ptr
	move.w	#$9101,cop_pommi_alku
	move.w	#$aa01,cop_pommi_loppu
	move.w	#$ab01,cop_pommi_ohi
	jsr	aseta_kuva			; to the copper list
; BOOM: init the player with the explosion module
	move.l	#boom_moduli,a0
	sub.l	a1,a1				; samples are in the module
	moveq	#0,d0				; PAL or NTSC, find out yourself
	lea	CUSTOM,a6
	move.l	player_ptr,a2
	move.l	(a2),d1
	add.l	d1,a2
	lea	8(a2),a2
	move.w	#$6000,CUSTOM+INTENA		; no interrupts while the player is starting
	jsr	(a2)
	move.w	#$e000,CUSTOM+INTENA		; enable EXTER+INTEN
	move.w	#4,viive			; keep it for 4 frames
	bsr.w	odota_kuvaa
	move.w	#$8f01,cop_pommi_alku		; picture 2, a bit bigger
	move.w	#$ae01,cop_pommi_loppu
	move.w	#$af01,cop_pommi_ohi
	move.l	#kuva_02,kuva_ptr
	jsr	aseta_kuva
	move.w	#5,viive
	bsr.w	odota_kuvaa
	move.w	#$7601,cop_pommi_alku		; 3
	move.w	#$bb01,cop_pommi_loppu
	move.w	#$bc01,cop_pommi_ohi
	move.l	#kuva_03,kuva_ptr
	jsr	aseta_kuva
	move.w	#5,viive
	bsr.w	odota_kuvaa
	move.w	#$5d01,cop_pommi_alku		; 4
	move.w	#$c101,cop_pommi_loppu
	move.w	#$c201,cop_pommi_ohi
	move.l	#kuva_04,kuva_ptr
	jsr	aseta_kuva
	move.w	#6,viive
	bsr.w	odota_kuvaa
	move.w	#$5101,cop_pommi_alku		; 5
	move.w	#$cc01,cop_pommi_loppu
	move.w	#$cd01,cop_pommi_ohi
	move.l	#kuva_05,kuva_ptr
	jsr	aseta_kuva
	move.w	#6,viive
	bsr.w	odota_kuvaa
	move.w	#$4e01,cop_pommi_alku		; 6
	move.w	#$d101,cop_pommi_loppu
	move.w	#$d201,cop_pommi_ohi
	move.l	#kuva_06,kuva_ptr
	jsr	aseta_kuva
	move.w	#7,viive
	bsr.w	odota_kuvaa
	move.w	#$4d01,cop_pommi_alku		; 7
	move.w	#$d301,cop_pommi_loppu
	move.w	#$d401,cop_pommi_ohi
	move.l	#kuva_07,kuva_ptr
	jsr	aseta_kuva
	move.w	#6,viive
	bsr.w	odota_kuvaa
	move.w	#$4d01,cop_pommi_alku		; 8
	move.w	#$d601,cop_pommi_loppu
	move.w	#$d701,cop_pommi_ohi
	move.l	#kuva_08,kuva_ptr
	jsr	aseta_kuva
	move.w	#6,viive
	bsr.w	odota_kuvaa
	move.w	#$4d01,cop_pommi_alku		; 9
	move.w	#$d801,cop_pommi_loppu
	move.w	#$d901,cop_pommi_ohi
	move.l	#kuva_09,kuva_ptr
	jsr	aseta_kuva
	move.w	#6,viive
	bsr.w	odota_kuvaa
	move.w	#$4a01,cop_pommi_alku		; 10
	move.w	#$db01,cop_pommi_loppu
	move.w	#$dc01,cop_pommi_ohi
	move.l	#kuva_10,kuva_ptr
	jsr	aseta_kuva
	move.w	#5,viive
	bsr.w	odota_kuvaa
	move.w	#$4801,cop_pommi_alku		; 11
	move.w	#$dd01,cop_pommi_loppu
	move.w	#$de01,cop_pommi_ohi
	move.l	#kuva_11,kuva_ptr
	jsr	aseta_kuva
	move.w	#5,viive
	bsr.w	odota_kuvaa
	move.w	#$4801,cop_pommi_alku		; 12
	move.w	#$df01,cop_pommi_loppu
	move.w	#$e001,cop_pommi_ohi
	move.l	#kuva_12,kuva_ptr
	jsr	aseta_kuva
	move.w	#5,viive
	bsr.w	odota_kuvaa
	move.w	#$4801,cop_pommi_alku		; 13
	move.w	#$e401,cop_pommi_loppu
	move.w	#$e501,cop_pommi_ohi
	move.l	#kuva_13,kuva_ptr
	jsr	aseta_kuva
	move.w	#5,viive
	bsr.w	odota_kuvaa
	move.w	#$2601,cop_pommi_alku		; 14
	move.w	#$fb01,cop_pommi_loppu
	move.w	#$fc01,cop_pommi_ohi
	move.l	#kuva_14,kuva_ptr
	jsr	aseta_kuva
	move.w	#5,viive
	bsr.w	odota_kuvaa
	move.w	#$300,CUSTOM+COLOR00		; 15: the background starts to glow
	move.w	#$2101,cop_pommi_alku
	move.w	#-31,cop_pommi_loppu		; this one goes over line 255...
	move.w	#$1e01,cop_pommi_ohi		; ...so the end line is 256 + 30
	move.l	#kuva_15,kuva_ptr
	jsr	aseta_kuva
	move.w	#5,viive
	bsr.w	odota_kuvaa
	move.w	#$500,CUSTOM+COLOR00		; 16, the last one
	move.w	#$2101,cop_pommi_alku
	move.w	#-31,cop_pommi_loppu
	move.w	#$2101,cop_pommi_ohi
	move.l	#kuva_16,kuva_ptr
	jsr	aseta_kuva
	move.w	#5,viive
	bsr.w	odota_kuvaa
; White screen for 60 frames, then white - yellow - red - black.  A colour
; table and a loop would have been 100 bytes, but copy and paste is fun:
; kopioi, liita, kopioi, liita...
	move.w	#$fff,CUSTOM+COLOR00
	move.w	#0,cop_pommi_alku_bplcon0	; bitplanes off
	move.l	#59,d7
.valkoinen
	jsr	odota_ruutu
	dbf	d7,.valkoinen
	move.w	#$ffe,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$ffd,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	jsr	odota_ruutu
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$ffc,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$ffb,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$ffa,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$ff9,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$ff8,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$ff7,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$ff6,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$ff5,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$fe4,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$fd3,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$fc2,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$fb1,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$fa1,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$f91,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$f81,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$f70,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$f60,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$f50,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$f40,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$f20,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$f20,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$e10,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$d00,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$c00,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$b00,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$a00,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$900,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$800,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$700,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$600,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$500,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$400,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$300,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$300,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#$200,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
	move.w	#0,CUSTOM+COLOR00
	jsr	odota_ruutu
	jsr	odota_ruutu
; and the sound off
	move.w	#$6000,CUSTOM+INTENA		; interrupts EXTER+INTEN
	lea	CUSTOM,a6
	move.l	player_ptr,a2
	move.l	4(a2),d1
	add.l	d1,a2
	lea	8(a2),a2
	jsr	(a2)
	jmp	testi_ulos			; over the test loop, to the rts

*----------------------------------------------------------------------------
* DEAD CODE: a test loop.  Right mouse button: play it again.  Left button: exit.
* Together with the white flash it also measured the time of one frame.
*----------------------------------------------------------------------------
testi:
	btst.b	#0,CUSTOM+VPOSR+1
	beq.s	testi
.ylos
	btst.b	#0,CUSTOM+VPOSR+1
	bne.s	.ylos
	move.w	#$fff,CUSTOM+COLOR00
	btst.b	#2,CUSTOM+POTGOR		; right button / oikea nappi
	beq.w	nayta
	jsr	aseta_kuva
	move.w	#0,CUSTOM+COLOR00
	btst.b	#6,CIAAPRA			; left button / vasen nappi
	bne.w	testi

testi_ulos:
	rts

reset_kone:
	move.l	$4.w,a6				; DEAD CODE: the usual reset
	clr.l	$26(a6)
	move.l	#$fc00d2,VEC_TRAP0.w
	trap	#0
	move.l	#0,d0
	rts

odota_kuvaa:
	bsr.w	odota_ruutu			; wait viive frames
	subi.w	#1,viive
	bne.s	odota_kuvaa
	rts

*----------------------------------------------------------------------------
* Put picture kuva_ptr to the copper list
*----------------------------------------------------------------------------
aseta_kuva:
	move.w	#MODULO,cop_pommi_bpl1mod
	move.w	#MODULO,cop_pommi_bpl2mod
	move.l	kuva_ptr,d0
	move.w	d0,cop_pommi_bpl1ptl
	swap	d0
	move.w	d0,cop_pommi_bpl1pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_pommi_bpl2ptl
	swap	d0
	move.w	d0,cop_pommi_bpl2pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_pommi_bpl3ptl
	swap	d0
	move.w	d0,cop_pommi_bpl3pth
	swap	d0
	addi.l	#LEVEYS,d0
	move.w	d0,cop_pommi_bpl4ptl
	swap	d0
	move.w	d0,cop_pommi_bpl4pth
	swap	d0
	move.w	#$4200,cop_pommi_alku_bplcon0	; four planes on
	rts

*----------------------------------------------------------------------------
* DEAD CODE: the same for the empty 1 plane screen
*----------------------------------------------------------------------------
aseta_tyhja:
	move.l	kuva_ptr,d0
	move.w	d0,cop_tyhja_bpl1ptl
	swap	d0
	move.w	d0,cop_tyhja_bpl1pth
	swap	d0
	move.w	#$1200,cop_tyhja_bplcon0
	rts

*----------------------------------------------------------------------------
* DEAD CODE: clear a screen
*----------------------------------------------------------------------------
tyhjenna_ruutu:
	jsr	odota_blit
	move.l	#0,BLTCMOD(a5)
	move.l	#0,BLTAMOD(a5)
	move.l	#$1000000,BLTCON0(a5)		; channels D, D=0 (clear)
	move.l	kuva_ptr,d0
	move.l	d0,BLTDPT(a5)
	move.w	#$4014,BLTSIZE(a5)		; 256 lines x 20 words
	jsr	odota_blit
	rts

odota_blit:
	btst.b	#14,CUSTOM+DMACONR
.loop
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop
	rts

odota_ruutu:
	btst.b	#0,CUSTOM+VPOSR+1
	beq.s	odota_ruutu
.ylos
	btst.b	#0,CUSTOM+VPOSR+1
	bne.s	.ylos
	rts

*----------------------------------------------------------------------------
* The bang: a packed P50A module without the magic word
*----------------------------------------------------------------------------
boom_moduli:
	incbin	"data/part2/boom.p50"		; 5294 bytes
player_ptr:
	dc.l	$00000000
viive:						; frames to show this picture
	dc.w	$0000
	ds.w	3
kuva_ptr:
	dc.l	$00000000
	ds.w	10

*----------------------------------------------------------------------------
* One more library name without a user
*----------------------------------------------------------------------------
gfxname:
	dc.b	"graphics.library",0
	dc.b	0
cop_tyhja:					; empty screen
	dc.w	DIWSTRT,$2081
	dc.w	DIWSTOP,$20c1
	dc.w	DDFSTRT,$0038
	dc.w	DDFSTOP,$00d0
	dc.w	SPR7PTH,$0000
	dc.w	SPR7PTL,$0000
	dc.w	BPL1MOD,$0000
	dc.w	BPL2MOD,$0000
	dc.w	$1901,$fffe			; wait line 25
	dc.w	BPL1PTH
cop_tyhja_bpl1pth:
	dc.w	$0000
	dc.w	BPL1PTL
cop_tyhja_bpl1ptl:
	dc.w	$0000
	dc.w	$8001,$fffe			; wait line 128
	dc.w	BPLCON0
cop_tyhja_bplcon0:
	dc.w	$0000
	dc.w	$8a01,$fffe			; wait line 138
	dc.w	BPLCON0,$0000			; 0 bitplanes
	dc.w	$ffff,$fffe			; end of list
cop_pommi:					; the blast
	dc.w	DIWSTRT,$2081
	dc.w	DIWSTOP,$20c1
	dc.w	DDFSTRT,$0038
	dc.w	DDFSTOP,$00d0
	dc.w	SPR7PTH,$0000
	dc.w	SPR7PTL,$0000
	dc.w	BPLCON0,$0000			; 0 bitplanes
	dc.w	COLOR01,$0400
	dc.w	COLOR02,$0600
	dc.w	COLOR03,$0800
	dc.w	COLOR04,$0900
	dc.w	COLOR05,$0b00
	dc.w	COLOR06,$0d00
	dc.w	COLOR07,$0f00
	dc.w	COLOR08,$0f20
	dc.w	COLOR09,$0f50
	dc.w	COLOR10,$0f81
	dc.w	COLOR11,$0fa1
	dc.w	COLOR12,$0fd2
	dc.w	COLOR13,$0ff2
	dc.w	COLOR14,$0ff8
	dc.w	COLOR15,$0ffd
	dc.w	COLOR16,$0000
	dc.w	COLOR01,$0100
	dc.w	COLOR18,$0200
	dc.w	COLOR19,$0400
	dc.w	COLOR20,$0500
	dc.w	COLOR21,$0700
	dc.w	COLOR22,$0900
	dc.w	COLOR23,$0a00
	dc.w	COLOR24,$0a00
	dc.w	COLOR25,$0a10
	dc.w	COLOR26,$0a20
	dc.w	COLOR27,$0a40
	dc.w	COLOR28,$0a80
	dc.w	COLOR29,$0aa0
	dc.w	COLOR30,$0aa3
	dc.w	COLOR31,$0aa8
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
cop_pommi_bpl1mod:
	dc.w	$0000
	dc.w	BPL2MOD
cop_pommi_bpl2mod:
	dc.w	$0000
	dc.w	$1901,$fffe			; wait line 25
	dc.w	BPL1PTH
cop_pommi_bpl1pth:
	dc.w	$0000
	dc.w	BPL1PTL
cop_pommi_bpl1ptl:
	dc.w	$0000
	dc.w	BPL2PTH
cop_pommi_bpl2pth:
	dc.w	$0000
	dc.w	BPL2PTL
cop_pommi_bpl2ptl:
	dc.w	$0000
	dc.w	BPL3PTH
cop_pommi_bpl3pth:
	dc.w	$0000
	dc.w	BPL3PTL
cop_pommi_bpl3ptl:
	dc.w	$0000
	dc.w	BPL4PTH
cop_pommi_bpl4pth:
	dc.w	$0000
	dc.w	BPL4PTL
cop_pommi_bpl4ptl:
	dc.w	$0000
	dc.w	BPL5PTH,$0000
	dc.w	BPL5PTL,$0000
	dc.w	BPL6PTH,$0000
	dc.w	BPL6PTL,$0000
cop_pommi_alku:					; first line of the picture
	dc.w	$2001,$fffe			; wait line 32
	dc.w	BPLCON0
cop_pommi_alku_bplcon0:
	dc.w	$0000
cop_pommi_loppu:				; last line
	dc.w	$fe01,$fffe			; wait line 254
	dc.w	DIWSTOP,$23c1
cop_pommi_ohi:					; the line after it: bitplanes off, all black
	dc.w	$ff01,$fffe			; wait line 255
	dc.w	BPLCON0,$0000			; 0 bitplanes
	dc.w	COLOR01,$0000
	dc.w	COLOR02,$0000
	dc.w	COLOR03,$0000
	dc.w	COLOR04,$0000
	dc.w	COLOR05,$0000
	dc.w	COLOR06,$0000
	dc.w	COLOR07,$0000
	dc.w	COLOR08,$0000
	dc.w	COLOR09,$0000
	dc.w	COLOR10,$0000
	dc.w	COLOR11,$0000
	dc.w	COLOR12,$0000
	dc.w	COLOR13,$0000
	dc.w	COLOR14,$0000
	dc.w	COLOR15,$0000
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
kuva_01:
	incbin	"data/part2/boom01.raw"		; 4160 bytes
kuva_02:
	incbin	"data/part2/boom02.raw"		; 5120 bytes
kuva_03:
	incbin	"data/part2/boom03.raw"		; 11200 bytes
kuva_04:
	incbin	"data/part2/boom04.raw"		; 16160 bytes
kuva_05:
	incbin	"data/part2/boom05.raw"		; 19840 bytes
kuva_06:
	incbin	"data/part2/boom06.raw"		; 21120 bytes
kuva_07:
	incbin	"data/part2/boom07.raw"		; 21600 bytes
kuva_08:
	incbin	"data/part2/boom08.raw"		; 22080 bytes
kuva_09:
	incbin	"data/part2/boom09.raw"		; 22400 bytes
kuva_10:
	incbin	"data/part2/boom10.raw"		; 23360 bytes
kuva_11:
	incbin	"data/part2/boom11.raw"		; 24000 bytes
kuva_12:
	incbin	"data/part2/boom12.raw"		; 24320 bytes
kuva_13:
	incbin	"data/part2/boom13.raw"		; 25120 bytes
kuva_14:
	incbin	"data/part2/boom14.raw"		; 34240 bytes
kuva_15:
	incbin	"data/part2/boom15.raw"		; 40480 bytes
kuva_16:
	incbin	"data/part2/boom16.raw"		; 40960 bytes
