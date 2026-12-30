*----------------------------------------------------------------------------
* player.s - The Player 5.0A, music replayer / soittorutiini
* This one is not Fraction's work: it is The Player 5.0A by Jarno Paananen, alias
* Guru of Sahara Surfers, the music replayer everybody used in 1993.  The three
* parts of the demo carry the same 6276 bytes, so it is assembled only once and
* included three times (see aquarium.s).
*
* How the kernel uses it (all offsets count from behind the two long words):
*
*   jsr player+8+P50_Init    a0 = packed song, a1 = samples or 0,
*                            d0 = 0 auto, 1 PAL, 2 NTSC, a6 = CUSTOM
*   jsr player+8+P50_End     a6 = CUSTOM
*
* After the init the music lives alone in the level 6 interrupt of CIA-B timer
* A.  The effects never call it, and they can be late as much as they want.
*
* The code is fully relocatable (pc relative).  Packed songs start with 'P50A'.
*----------------------------------------------------------------------------

	include	"custom.i"

TIMER_PAL	equ	1773447		; CIA clock, PAL * 5/2, by the tempo = timer value
TIMER_NTSC	equ	1789773
DMA_VIIVE	equ	$14a		; short timer value: wait for the audio DMA to stop
MINPER		equ	$71		; highest note, period 113
MAXPER		equ	$358		; lowest note, period 856
MAXVOL		equ	64

CH_NOTE		equ	0		; sample * 16 + note * 2 + command, packed (nuotti)
CH_PARAM	equ	2		; command parameter
CH_PACK		equ	3		; rows to repeat or to skip (toisto)
CH_SAMPLE	equ	4		; sample table entry
CH_NOTEPTR	equ	8		; offset in the period table
CH_PERIOD	equ	$a
CH_VOLUME	equ	$c		; word, low byte used
CH_FINETUNE	equ	$e		; offset of the finetuned period table
CH_OFFSET	equ	$10		; last sample offset (command 9)
CH_TOPERIOD	equ	$12		; target of tone portamento (liukuma)
CH_TOSPEED	equ	$14
CH_VIBCMD	equ	$16
CH_VIBPOS	equ	$17
CH_TRECMD	equ	$18
CH_TREPOS	equ	$19
CH_RETRIG	equ	$1a
CH_ONOFF	equ	$1c		; something to do on this row?
CH_PACKPTR	equ	$1e		; position in the packed track
CH_REPPTR	equ	$22		; position in an older piece of track that is repeated
CH_REPCNT	equ	$26		; rows left in it
CH_OLD		equ	$28		; copies of the fields above for the pattern loop command
CH_DMABIT	equ	$36
CH_SIZE		equ	$38

PL_TICK		equ	0
PL_DMA		equ	2		; $8200 + channels to start
PL_ROW		equ	4		; rows left in the pattern
PL_SPEED	equ	6
PL_SPEED1	equ	8		; speed - 1: here the next row is unpacked in advance
PL_FAST		equ	$a		; speed 1: no time to unpack in advance
PL_POSPTR	equ	$c		; position list
PL_VBR		equ	$10
PL_IRQ		equ	$14		; timer interrupt
PL_TIMER2	equ	$18		; timer value without the DMA delay
PL_TIMER	equ	$1a
PL_CLOCK	equ	$1c
PL_LOOPCNT	equ	$20		; pattern loop
PL_LOOPON	equ	$22
PL_LOOPNOW	equ	$23
PL_LOOPROW	equ	$26
PL_PATDELAY	equ	$60
PL_PATTERNS	equ	$252
PL_POSITIONS	equ	$256
PL_TRACKS	equ	$25a
PL_IRQ2		equ	$25e
PL_OLDIRQ	equ	$262

	org	$0

player_start:					; offset of P50_Init for the kernel
	dc.l	$00000000
player_end_offset:				; offset of P50_End
	dc.l	$00000008

P50_Init:
	bra.w	do_init

P50_Music:
	rts					; nothing to call from the VBL: the timer does the work
	rts

P50_End:
	bra.w	do_end

P50_SetRepeat:
	rts
	rts
P50_master:					; master volume, not supported in this version
	dc.w	$0040
P50_tempo:					; 1 = command F changes the tempo (>= $20)
	dc.w	$0001
P50_play:					; 0 = pause / tauko
	dc.w	$0001
P50_channels:					; offsets of the four channel structures
	dc.l	$00001536
	dc.l	$0000156e
	dc.l	$000015a6
	dc.l	$000015de

*----------------------------------------------------------------------------
* Level 6 interrupt, once per tick
*----------------------------------------------------------------------------
soitto_irq:
	movem.l	d0-d7/a0-a6,-(sp)
	tst.b	CIABICR				; acknowledge
	move.b	#$7e,CIABICR			; only timer B may interrupt us... in theory
	lea	CUSTOM,a6
	bsr.w	soita_tikki
	move.w	#$2000,INTREQ(a6)		; clear requests EXTER
	movem.l	(sp)+,d0-d7/a0-a6
	rte

do_init:
	cmpi.l	#'P50A',(a0)+
	beq.s	.ei_magic
	subq.l	#player_end_offset,a0		; the magic is optional / tunniste ei ole pakollinen
.ei_magic
	lea	pl_vars(pc),a3
	move.w	d0,-(sp)
	move.l	a1,d0				; no separate samples: they follow the song
	bne.s	.samplet
	moveq	#0,d0
	move.w	(a0),d0
	lea	0(a0,d0.l),a1
.samplet
	lea	4(a0),a2
	lea	sample_osoitteet+16(pc),a4
	moveq	#0,d1
	move.b	3(a0),d1			; number of samples
	subq.w	#1,d1
	moveq	#0,d4

*----------------------------------------------------------------------------
* Sample headers: length, finetune, volume, repeat.  A negative length is an
* older sample used again (sama aani uudelleen).
*----------------------------------------------------------------------------
.sample
	move.l	a1,(a4)+
	move.w	(a2)+,d4
	bpl.s	.uusi
	neg.w	d4
	asl.w	#4,d4
	lea	sample_osoitteet(pc),a5
	move.l	0(a5,d4.w),d6
	move.l	d6,-4(a4)
	move.w	4(a5,d4.w),d4
	sub.l	d4,a1
	sub.l	d4,a1
	bra.s	.toisto
.uusi
	move.l	a1,d6
.toisto
	move.w	d4,(a4)+
	moveq	#0,d2
	move.b	(a2)+,d2
	moveq	#0,d3
	move.b	(a2)+,d3			; volume
	moveq	#0,d0
	move.w	(a2)+,d0			; repeat start, -1 = no repeat
	bmi.s	.ei_toistoa
	move.w	d4,d5
	sub.w	d0,d5
	add.l	d0,d0
	move.l	d6,a5
	lea	0(a5,d0.l),a5
	move.l	a5,(a4)+
	move.w	d5,(a4)+
	bra.s	.volume
.ei_toistoa
	move.l	d6,(a4)+
	move.w	#1,(a4)+			; one word of silence, for ever
.volume
	move.w	d3,(a4)+
	mulu.w	#74,d2				; finetune * size of a period table (37 words)
	move.w	d2,(a4)+
	add.l	d4,a1
	add.l	d4,a1
	dbf	d1,.sample
	lea	kanava0(pc),a1
	lea	kanava1(pc),a2
	lea	kanava2(pc),a4
	lea	kanava3(pc),a5
	moveq	#26,d0
	moveq	#0,d1
.nollaa
	move.w	d1,(a1)+			; clear the four channel structures
	move.w	d1,(a2)+
	move.w	d1,(a4)+
	move.w	d1,(a5)+
	dbf	d0,.nollaa
	moveq	#0,d0
	move.b	3(a0),d0
	mulu.w	#6,d0
	lea	4(a0,d0.l),a1			; patterns: four track offsets each
	move.l	a1,PL_PATTERNS(a3)
	move.b	2(a0),d1
	lsl.w	#3,d1
	lea	0(a1,d1.l),a4			; position list, ends with -1
	move.l	a4,PL_POSITIONS(a3)
	move.l	a4,a2
	moveq	#-1,d0
.etsi_loppu
	cmp.b	(a2)+,d0
	bne.s	.etsi_loppu
	move.l	a2,PL_TRACKS(a3)		; the packed tracks follow it
	moveq	#0,d0
	move.b	(a4)+,d0
	move.l	a4,PL_POSPTR(a3)
	lsl.w	#2,d0
	add.l	d0,a1
	move.l	a2,a4
	moveq	#0,d0
; pointers to the first four tracks
	move.w	(a1)+,d0
	lea	0(a4,d0.l),a2
	move.l	a2,-$c2(a3)
	move.w	(a1)+,d0
	lea	0(a4,d0.l),a2
	move.l	a2,-$8a(a3)
	move.w	(a1)+,d0
	lea	0(a4,d0.l),a2
	move.l	a2,-$52(a3)
	move.w	(a1)+,d0
	lea	0(a4,d0.l),a2
	move.l	a2,-$1a(a3)
	lea	soitto_irq2(pc),a0		; second half of the interrupt
	move.l	a0,PL_IRQ2(a3)
	move.w	#63,PL_ROW(a3)
	move.w	#6,PL_SPEED(a3)
	move.w	#5,PL_SPEED1(a3)
	clr.w	PL_FAST(a3)
	clr.w	PL_LOOPON(a3)
	clr.w	PL_LOOPCNT(a3)
	clr.w	PL_PATDELAY(a3)
	clr.w	(a3)
	bset.b	#1,CIAAPRA			; audio filter off / suodin pois
	move.l	player_end_offset.w,a6		; exec
	moveq	#0,d0
	btst.b	d0,$129(a6)			; 68010 or better?
	beq.s	.vbr
	lea	lue_vbr(pc),a5
	jsr	-$1e(a6)			; Supervisor(): read VBR
.vbr
	move.l	d0,PL_VBR(a3)
	move.l	d0,a0
	move.l	$78(a0),PL_OLDIRQ(a3)		; keep the old level 6 vector
	moveq	#0,d0
	lea	CUSTOM,a6
	move.w	d0,AUD0VOL(a6)
	move.w	d0,AUD1VOL(a6)
	move.w	d0,AUD2VOL(a6)
	move.w	d0,AUD3VOL(a6)
	move.w	#$f,DMACON(a6)			; disable AUD0+AUD1+AUD2+AUD3
	move.w	#$2000,INTENA(a6)		; EXTER off
	lea	CIABPRA,a0
	move.b	#127,$d00(a0)
	move.b	#8,$e00(a0)
	move.w	(sp)+,d0			; PAL or NTSC?
	subq.w	#1,d0
	beq.s	.pal
	subq.w	#1,d0
	beq.s	.ntsc
	move.l	player_end_offset.w,a1
	cmpi.b	#60,$212(a1)			; ask exec: VBlankFrequency = 60?
	beq.s	.ntsc
.pal
	move.l	#$1b0f87,d0
	bra.s	.ajastin
.ntsc
	move.l	#$1b4f4d,d0
.ajastin
	move.l	d0,PL_CLOCK(a3)
	divu.w	#125,d0				; 125 BPM = 50 ticks per second
	move.w	d0,PL_TIMER(a3)
	subi.w	#$390,d0			; the DMA delay eats $390 of every tick... see soitto_irq2
	move.w	d0,PL_TIMER2(a3)
	move.b	d0,$400(a0)
	lsr.w	#8,d0
	move.b	d0,$500(a0)
	lea	soitto_irq(pc),a1
	move.l	a1,PL_IRQ(a3)
	move.l	pl_vbr(pc),a2
	move.l	a1,$78(a2)			; our interrupt
	move.b	#$81,$d00(a0)
	move.b	#25,$e00(a0)
	moveq	#0,d0
	move.w	#$e000,INTENA(a6)		; enable EXTER+INTEN
	rts
lue_vbr:					; movec vbr,d0 / rte, by hand: the assembler was set to 68000
	dc.w	$4e7a,$0801,$4e73

do_end:
	moveq	#0,d0
	move.w	d0,AUD0VOL(a6)
	move.w	d0,AUD1VOL(a6)
	move.w	d0,AUD2VOL(a6)
	move.w	d0,AUD3VOL(a6)
	bclr.b	#1,CIAAPRA			; filter on
	move.w	#$f,DMACON(a6)			; disable AUD0+AUD1+AUD2+AUD3
	move.w	#$2000,INTENA(a6)		; interrupts EXTER
	move.l	pl_vbr(pc),a0			; old vector back
	move.l	pl_oldirq(pc),$78(a0)
	rts

*----------------------------------------------------------------------------
* One tick / yksi tikki
*----------------------------------------------------------------------------
soita_tikki:
	lea	pl_vars(pc),a3
	tst.w	-$1602(a3)			; paused?
	bne.s	.soi
	move.l	pl_vbr(pc),a5
	move.l	pl_irq(pc),$78(a5)
	move.b	pl_timer+1(pc),$bfd400
	move.b	pl_timer(pc),$bfd500
	rts
.soi
	moveq	#56,d6				; d6 = CH_SIZE, d7 = size of the audio registers
	moveq	#16,d7
	move.w	(a3),d4
	addq.w	#1,d4
	cmp.w	pl_speed(pc),d4			; new row?
	beq.w	uusi_rivi
	move.w	d4,(a3)

soita_tikki_komennot:
	move.l	pl_vbr(pc),a5
	move.l	pl_irq(pc),$78(a5)
	move.b	pl_timer+1(pc),$bfd400
	move.b	pl_timer(pc),$bfd500
	lea	kanava0(pc),a5
	lea	AUD0LC(a6),a4
	moveq	#3,d5

soita_tikki_kanava:
	tst.w	CH_ONOFF(a5)			; commands that work on every tick
	beq.w	seuraava_kanava
	moveq	#15,d0
	and.w	(a5),d0
	add.w	d0,d0
	move.w	tikki_taulu(pc,d0.w),d0
	jmp	tikki_taulu(pc,d0.w)
tikki_taulu:					; one offset for each command 0-F
	dc.w	$072a,$073a,$075e,$06ea,$0d00,$06c4,$0cda,$0d3e
	dc.w	$01bc,$072a,$0694,$072a,$072a,$072a,$0020,$072a

tikki_e:
	move.b	CH_PARAM(a5),d0			; command E has its own table
	andi.b	#$f0,d0
	lsr.w	#3,d0
	move.w	tikki_e_taulu(pc,d0.w),d0
	jmp	tikki_e_taulu(pc,d0.w)
tikki_e_taulu:
	dc.w	$06f8,$0020,$0048,$06f8,$06f8,$06f8,$06f8,$06f8
	dc.w	$06f8,$0120,$0072,$0098,$00b8,$00d0,$06f8,$06f8

e1_nousu:
	tst.w	(a3)				; E1: fine slide up, only on tick 0
	bne.w	seuraava_kanava
	moveq	#15,d0
	and.b	CH_PARAM(a5),d0
	sub.w	d0,CH_PERIOD(a5)
	moveq	#113,d0
	cmp.w	CH_PERIOD(a5),d0
	ble.w	.ok
	move.w	d0,CH_PERIOD(a5)
.ok
	move.w	CH_PERIOD(a5),6(a4)
	bra.w	seuraava_kanava

e2_lasku:
	tst.w	(a3)				; E2: fine slide down
	bne.w	seuraava_kanava
	moveq	#15,d0
	and.b	CH_PARAM(a5),d0
	add.w	d0,CH_PERIOD(a5)
	cmpi.w	#$358,CH_PERIOD(a5)
	ble.w	.ok
	move.w	#$358,CH_PERIOD(a5)
.ok
	move.w	CH_PERIOD(a5),6(a4)
	bra.w	seuraava_kanava

ea_kovempaa:
	tst.w	(a3)				; EA: volume up
	bne.w	seuraava_kanava
	moveq	#15,d0
	and.b	CH_PARAM(a5),d0
	add.w	d0,CH_VOLUME(a5)
	moveq	#64,d0
	cmp.w	CH_VOLUME(a5),d0
	bge.s	.ok
	move.w	d0,CH_VOLUME(a5)
.ok
	move.w	CH_VOLUME(a5),8(a4)
	bra.w	seuraava_kanava

eb_hiljempaa:
	tst.w	(a3)				; EB: volume down
	bne.w	seuraava_kanava
	moveq	#15,d0
	and.b	CH_PARAM(a5),d0
	sub.w	d0,CH_VOLUME(a5)
	bpl.s	.ok
	clr.w	CH_VOLUME(a5)
.ok
	move.w	CH_VOLUME(a5),8(a4)
	bra.w	seuraava_kanava

ec_katkaise:
	moveq	#15,d0				; EC: cut the note / katkaise nuotti
	and.b	CH_PARAM(a5),d0
	cmp.w	(a3),d0
	bne.w	seuraava_kanava
	clr.w	8(a4)
	clr.w	CH_VOLUME(a5)
	bra.w	seuraava_kanava

ed_viive:
	moveq	#15,d0				; ED: start the note later
	and.b	CH_PARAM(a5),d0
	cmp.w	(a3),d0
	bne.w	seuraava_kanava
	moveq	#126,d0
	and.b	(a5),d0
	beq.w	seuraava_kanava
	move.w	CH_DMABIT(a5),d0		; DMA off now, on again in soitto_irq1
	move.w	d0,DMACON(a6)
	or.w	d0,PL_DMA(a3)
	move.l	CH_SAMPLE(a5),a1
	move.l	(a1)+,(a4)+
	move.w	(a1),(a4)+
	move.w	CH_PERIOD(a5),(a4)
	subq.l	#player_end_offset+2,a4
	lea	soitto_irq1(pc),a1
	move.l	a1,d0
	move.l	pl_vbr(pc),a1
	move.l	d0,$78(a1)
	move.b	#$4a,$bfd400
	move.b	#1,$bfd500
	bra.w	seuraava_kanava

e9_uudelleen:
	subq.w	#1,CH_RETRIG(a5)		; E9: retrigger
	bne.w	seuraava_kanava
	move.w	CH_DMABIT(a5),d0
	move.w	d0,DMACON(a6)
	or.w	d0,PL_DMA(a3)
	move.l	CH_SAMPLE(a5),a1
	move.l	(a1)+,(a4)
	move.w	(a1),4(a4)
	lea	soitto_irq1(pc),a1
	move.l	a1,d0
	move.l	pl_vbr(pc),a1
	move.l	d0,$78(a1)
	move.b	#$4a,$bfd400
	move.b	#1,$bfd500
	moveq	#15,d0
	and.b	CH_PARAM(a5),d0
	move.w	d0,CH_RETRIG(a5)
	bra.w	seuraava_kanava
arpeggio_vaihe:					; tick modulo 3 without a division
	dc.b	$00,$01,$02,$00,$01,$02,$00,$01,$02,$00,$01,$02,$00,$01,$02,$00
	dc.b	$01,$02,$00,$01,$02,$00,$01,$02,$00,$01,$02,$00,$01,$02,$00,$01

arpeggio:
	move.w	(a3),d0				; moved to command 8, 0 means "no command"
	move.b	arpeggio_vaihe(pc,d0.w),d0
	beq.s	.perus
	ror.b	#1,d0
	bcc.s	.eka
	moveq	#15,d0
	and.b	CH_PARAM(a5),d0
	bra.s	.nuotti
.perus
	move.w	CH_NOTEPTR(a5),d0
	move.w	periodit(pc,d0.w),6(a4)
	bra.w	seuraava_kanava
.eka
	move.b	CH_PARAM(a5),d0
	lsr.w	#4,d0
.nuotti
	add.w	d0,d0
	add.w	CH_NOTEPTR(a5),d0
	move.w	periodit(pc,d0.w),6(a4)
	bra.w	seuraava_kanava

*----------------------------------------------------------------------------
* Note periods: 16 finetunes, 37 words each.  Starts with the lowest octave.
*----------------------------------------------------------------------------
periodit:
	dc.w	$0358,$0358,$0328,$02fa,$02d0,$02a6,$0280,$025c,$023a,$021a,$01fc,$01e0
	dc.w	$01c5,$01ac,$0194,$017d,$0168,$0153,$0140,$012e,$011d,$010d,$00fe,$00f0
	dc.w	$00e2,$00d6,$00ca,$00be,$00b4,$00aa,$00a0,$0097,$008f,$0087,$007f,$0078
	dc.w	$0071,$0352,$0352,$0322,$02f5,$02cb,$02a2,$027d,$0259,$0237,$0217,$01f9
	dc.w	$01dd,$01c2,$01a9,$0191,$017b,$0165,$0151,$013e,$012c,$011c,$010c,$00fd
	dc.w	$00ef,$00e1,$00d5,$00c9,$00bd,$00b3,$00a9,$009f,$0096,$008e,$0086,$007e
	dc.w	$0077,$0071,$034c,$034c,$031c,$02f0,$02c5,$029e,$0278,$0255,$0233,$0214
	dc.w	$01f6,$01da,$01bf,$01a6,$018e,$0178,$0163,$014f,$013c,$012a,$011a,$010a
	dc.w	$00fb,$00ed,$00e0,$00d3,$00c7,$00bc,$00b1,$00a7,$009e,$0095,$008d,$0085
	dc.w	$007d,$0076,$0070,$0346,$0346,$0317,$02ea,$02c0,$0299,$0274,$0250,$022f
	dc.w	$0210,$01f2,$01d6,$01bc,$01a3,$018b,$0175,$0160,$014c,$013a,$0128,$0118
	dc.w	$0108,$00f9,$00eb,$00de,$00d1,$00c6,$00bb,$00b0,$00a6,$009d,$0094,$008c
	dc.w	$0084,$007d,$0076,$006f,$0340,$0340,$0311,$02e5,$02bb,$0294,$026f,$024c
	dc.w	$022b,$020c,$01ef,$01d3,$01b9,$01a0,$0188,$0172,$015e,$014a,$0138,$0126
	dc.w	$0116,$0106,$00f7,$00e9,$00dc,$00d0,$00c4,$00b9,$00af,$00a5,$009c,$0093
	dc.w	$008b,$0083,$007c,$0075,$006e,$033a,$033a,$030b,$02e0,$02b6,$028f,$026b
	dc.w	$0248,$0227,$0208,$01eb,$01cf,$01b5,$019d,$0186,$0170,$015b,$0148,$0135
	dc.w	$0124,$0114,$0104,$00f5,$00e8,$00db,$00ce,$00c3,$00b8,$00ae,$00a4,$009b
	dc.w	$0092,$008a,$0082,$007b,$0074,$006d,$0334,$0334,$0306,$02da,$02b1,$028b
	dc.w	$0266,$0244,$0223,$0204,$01e7,$01cc,$01b2,$019a,$0183,$016d,$0159,$0145
	dc.w	$0133,$0122,$0112,$0102,$00f4,$00e6,$00d9,$00cd,$00c1,$00b7,$00ac,$00a3
	dc.w	$009a,$0091,$0089,$0081,$007a,$0073,$006d,$032e,$032e,$0300,$02d5,$02ac
	dc.w	$0286,$0262,$023f,$021f,$0201,$01e4,$01c9,$01af,$0197,$0180,$016b,$0156
	dc.w	$0143,$0131,$0120,$0110,$0100,$00f2,$00e4,$00d8,$00cc,$00c0,$00b5,$00ab
	dc.w	$00a1,$0098,$0090,$0088,$0080,$0079,$0072,$006c,$038b,$038b,$0358,$0328
	dc.w	$02fa,$02d0,$02a6,$0280,$025c,$023a,$021a,$01fc,$01e0,$01c5,$01ac,$0194
	dc.w	$017d,$0168,$0153,$0140,$012e,$011d,$010d,$00fe,$00f0,$00e2,$00d6,$00ca
	dc.w	$00be,$00b4,$00aa,$00a0,$0097,$008f,$0087,$007f,$0078,$0384,$0384,$0352
	dc.w	$0322,$02f5,$02cb,$02a3,$027c,$0259,$0237,$0217,$01f9,$01dd,$01c2,$01a9
	dc.w	$0191,$017b,$0165,$0151,$013e,$012c,$011c,$010c,$00fd,$00ee,$00e1,$00d4
	dc.w	$00c8,$00bd,$00b3,$00a9,$009f,$0096,$008e,$0086,$007e,$0077,$037e,$037e
	dc.w	$034c,$031c,$02f0,$02c5,$029e,$0278,$0255,$0233,$0214,$01f6,$01da,$01bf
	dc.w	$01a6,$018e,$0178,$0163,$014f,$013c,$012a,$011a,$010a,$00fb,$00ed,$00df
	dc.w	$00d3,$00c7,$00bc,$00b1,$00a7,$009e,$0095,$008d,$0085,$007d,$0076,$0377
	dc.w	$0377,$0346,$0317,$02ea,$02c0,$0299,$0274,$0250,$022f,$0210,$01f2,$01d6
	dc.w	$01bc,$01a3,$018b,$0175,$0160,$014c,$013a,$0128,$0118,$0108,$00f9,$00eb
	dc.w	$00de,$00d1,$00c6,$00bb,$00b0,$00a6,$009d,$0094,$008c,$0084,$007d,$0076
	dc.w	$0371,$0371,$0340,$0311,$02e5,$02bb,$0294,$026f,$024c,$022b,$020c,$01ee
	dc.w	$01d3,$01b9,$01a0,$0188,$0172,$015e,$014a,$0138,$0126,$0116,$0106,$00f7
	dc.w	$00e9,$00dc,$00d0,$00c4,$00b9,$00af,$00a5,$009c,$0093,$008b,$0083,$007b
	dc.w	$0075,$036b,$036b,$033a,$030b,$02e0,$02b6,$028f,$026b,$0248,$0227,$0208
	dc.w	$01eb,$01cf,$01b5,$019d,$0186,$0170,$015b,$0148,$0135,$0124,$0114,$0104
	dc.w	$00f5,$00e8,$00db,$00ce,$00c3,$00b8,$00ae,$00a4,$009b,$0092,$008a,$0082
	dc.w	$007b,$0074,$0364,$0364,$0334,$0306,$02da,$02b1,$028b,$0266,$0244,$0223
	dc.w	$0204,$01e7,$01cc,$01b2,$019a,$0183,$016d,$0159,$0145,$0133,$0122,$0112
	dc.w	$0102,$00f4,$00e6,$00d9,$00cd,$00c1,$00b7,$00ac,$00a3,$009a,$0091,$0089
	dc.w	$0081,$007a,$0073,$035e,$035e,$032e,$0300,$02d5,$02ac,$0286,$0262,$023f
	dc.w	$021f,$0201,$01e4,$01c9,$01af,$0197,$0180,$016b,$0156,$0143,$0131,$0120
	dc.w	$0110,$0100,$00f2,$00e4,$00d8,$00cb,$00c0,$00b5,$00ab,$00a1,$0098,$0090
	dc.w	$0088,$0080,$0079,$0072

a_volume:
	move.b	CH_PARAM(a5),d0			; A: volume slide
	sub.b	d0,CH_VOLUME+1(a5)
	bpl.s	.ylos
	clr.w	CH_VOLUME(a5)
	clr.w	8(a4)
	bra.w	seuraava_kanava
.ylos
	moveq	#64,d0
	cmp.w	CH_VOLUME(a5),d0
	bge.s	.ok
	move.w	d0,CH_VOLUME(a5)
	move.w	d0,8(a4)
	bra.s	seuraava_kanava
.ok
	move.w	CH_VOLUME(a5),8(a4)
	bra.s	seuraava_kanava

komento5:
	move.b	CH_PARAM(a5),d0			; 5: tone portamento + volume slide
	sub.b	d0,CH_VOLUME+1(a5)
	bpl.s	.ylos
	clr.w	CH_VOLUME(a5)
	clr.w	8(a4)
	bra.s	liukuma
.ylos
	moveq	#64,d0
	cmp.w	CH_VOLUME(a5),d0
	bge.s	.ok
	move.w	d0,CH_VOLUME(a5)
.ok
	move.w	CH_VOLUME(a5),8(a4)

liukuma:
	move.w	CH_TOPERIOD(a5),d0		; 3: tone portamento
	beq.s	seuraava_kanava
	move.w	CH_TOSPEED(a5),d1
	cmp.w	CH_PERIOD(a5),d0
	blt.s	.alas
	add.w	d1,CH_PERIOD(a5)
	cmp.w	CH_PERIOD(a5),d0
	bgt.s	.ok
	move.w	d0,CH_PERIOD(a5)
	clr.w	CH_TOPERIOD(a5)
	move.w	d0,6(a4)
	bra.s	seuraava_kanava
.alas
	sub.w	d1,CH_PERIOD(a5)
	cmp.w	CH_PERIOD(a5),d0
	blt.s	.ok
	move.w	d0,CH_PERIOD(a5)
	clr.w	CH_TOPERIOD(a5)
.ok
	move.w	CH_PERIOD(a5),6(a4)

seuraava_kanava:
	add.l	d6,a5
	add.l	d7,a4
	dbf	d5,soita_tikki_kanava
	cmp.w	pl_speed1(pc),d4		; last tick of the row: unpack the next one already now
	beq.s	pura_rivi
	rts

nousu:
	moveq	#0,d0				; 1: slide up
	move.b	CH_PARAM(a5),d0
	sub.w	d0,CH_PERIOD(a5)
	moveq	#113,d0
	cmp.w	CH_PERIOD(a5),d0
	ble.s	.ok
	move.w	d0,CH_PERIOD(a5)
	move.w	d0,6(a4)
	bra.s	seuraava_kanava
.ok
	move.w	CH_PERIOD(a5),6(a4)
	bra.s	seuraava_kanava

lasku:
	moveq	#0,d0				; 2: slide down
	move.b	CH_PARAM(a5),d0
	add.w	d0,CH_PERIOD(a5)
	cmpi.w	#$358,CH_PERIOD(a5)
	ble.s	.ok
	move.w	#$358,d0
	move.w	d0,CH_PERIOD(a5)
	move.w	d0,6(a4)
	bra.s	seuraava_kanava
.ok
	move.w	CH_PERIOD(a5),6(a4)
	bra.s	seuraava_kanava

*----------------------------------------------------------------------------
* Unpack one row for every channel / pura seuraava rivi.
*
* A track is a stream of 3-byte rows.  Bit 7 in the first byte: a fourth byte
* follows, telling how many times the row repeats (+) or how many empty rows
* come after it (-).  $80 is a jump: play n+1 rows from an older place.
*----------------------------------------------------------------------------
pura_rivi:
	tst.w	PL_PATDELAY(a3)
	beq.s	.pura
	rts
.pura
	lea	kanava0(pc),a5
	lea	sample_osoitteet(pc),a0
	moveq	#3,d5				; four channels
.kanava
; keep the state for the pattern loop command (E6)
	move.l	(a5),CH_OLD(a5)
	move.l	CH_PACKPTR(a5),CH_OLD+4(a5)
	move.l	CH_REPPTR(a5),CH_OLD+8(a5)
	move.w	CH_REPCNT(a5),CH_OLD+12(a5)
	tst.b	CH_PACK(a5)
	beq.s	.uusi
	bmi.s	.toista
	subq.b	#1,CH_PACK(a5)
	clr.w	CH_ONOFF(a5)
	add.l	d6,a5
	dbf	d5,.kanava
	rts
.toista
	addq.b	#1,CH_PACK(a5)			; same row again
	bra.s	.valmis
.uusi
	tst.b	CH_REPCNT+1(a5)
	beq.s	.pakattu
	subq.b	#1,CH_REPCNT+1(a5)
	move.l	CH_REPPTR(a5),a2
.vanhasta
	move.l	(a5),CH_OLD(a5)
	move.b	(a2)+,(a5)
	bpl.s	.lyhyt
	not.b	(a5)+
	move.b	(a2)+,(a5)+
	move.b	(a2)+,(a5)+
	move.b	(a2)+,(a5)+
	subq.l	#player_end_offset,a5
	move.l	a2,CH_REPPTR(a5)
	bra.s	.valmis
.lyhyt
	move.b	(a2)+,1(a5)
	move.b	(a2)+,CH_PARAM(a5)
	move.l	a2,CH_REPPTR(a5)
	bra.s	.valmis
.pakattu
	move.l	CH_PACKPTR(a5),a2
	move.b	(a2)+,(a5)
	bmi.s	.pitka
	move.b	(a2)+,1(a5)
	move.b	(a2)+,CH_PARAM(a5)
	move.l	a2,CH_PACKPTR(a5)
	bra.s	.valmis
.hyppy
	move.b	(a2)+,CH_REPCNT+1(a5)
	moveq	#0,d0				; distance backwards
	move.b	(a2)+,d0
	lsl.w	#8,d0
	move.b	(a2)+,d0
	move.l	a2,CH_PACKPTR(a5)
	sub.l	d0,a2
	bra.s	.vanhasta
.pitka
	cmpi.b	#$80,(a5)
	beq.s	.hyppy
	not.b	(a5)+
	move.b	(a2)+,(a5)+
	move.b	(a2)+,(a5)+
	move.b	(a2)+,(a5)+
	subq.l	#player_end_offset,a5
	move.l	a2,CH_PACKPTR(a5)
.valmis
	st	CH_ONOFF(a5)
	move.w	(a5),d0
	andi.w	#$1f0,d0			; is there a sample number?
	beq.s	.seuraava
	lea	0(a0,d0.w),a1
	move.l	a1,CH_SAMPLE(a5)
	move.l	$c(a1),CH_VOLUME(a5)		; volume and finetune of the sample
.seuraava
	add.l	d6,a5
	dbf	d5,.kanava
	rts

uusi_rivi:
	clr.w	(a3)				; tick 0
	tst.w	PL_PATDELAY(a3)
	beq.s	.soita
	subq.w	#1,PL_PATDELAY(a3)
	bra.w	soita_tikki_komennot
.soita
	tst.w	PL_FAST(a3)
	beq.s	.aloita
	bsr.w	pura_rivi			; speed 1: unpack it now

*----------------------------------------------------------------------------
* The audio DMA must be off for a few lines before a new sample can start.
* Instead of waiting in a loop, set the timer to a short time and come back.
*----------------------------------------------------------------------------
.aloita
	lea	kanava0(pc),a5
	lea	AUD0LC(a6),a4
	lea	soitto_irq1(pc),a1
	move.l	pl_vbr(pc),a2
	move.l	a1,$78(a2)			; next interrupt: soitto_irq1
	move.b	#$4a,$bfd400
	move.b	#1,$bfd500
	lea	periodit(pc),a2
	moveq	#0,d4
	moveq	#3,d5

uusi_rivi_kanava:
	tst.w	CH_ONOFF(a5)
	beq.w	aseta_periodi
	moveq	#15,d0
	and.w	(a5),d0
	lea	rivi_taulu(pc),a1
	add.w	d0,d0
	add.l	d0,a1
	add.w	(a1),a1
	jmp	(a1)

uusi_nuotti:
	moveq	#126,d0				; default: just play the note
	and.b	(a5),d0
	beq.s	aseta_periodi
	clr.b	CH_VIBPOS(a5)			; no note on this row
	add.w	CH_FINETUNE(a5),d0
	move.w	d0,CH_NOTEPTR(a5)
	move.w	0(a2,d0.w),CH_PERIOD(a5)

dma_pois:
	or.w	CH_DMABIT(a5),d4
	move.w	d4,DMACON(a6)			; stop the old sample
	move.l	CH_SAMPLE(a5),a1
	move.l	(a1)+,(a4)			; address and length of the new one
	move.w	(a1),4(a4)

aseta_periodi:
	move.l	CH_PERIOD(a5),6(a4)

kanava_valmis:
	add.l	d6,a5
	add.l	d7,a4
	dbf	d5,uusi_rivi_kanava
	move.b	d4,3(a3)			; these channels will be started
	tst.b	PL_LOOPNOW(a3)			; pattern loop: go back now?
	beq.s	rivilaskuri
	lea	kanava0(pc),a1
	lea	pl_talteen(pc),a0
	moveq	#3,d0
.palauta
	move.b	3(a0),3(a1)
	addq.l	#player_end_offset,a0
	move.l	(a0)+,$1e(a1)
	move.l	(a0)+,$22(a1)
	move.w	(a0)+,$26(a1)
	add.l	d6,a1
	dbf	d0,.palauta
	move.w	pl_talteen_rivi(pc),PL_ROW(a3)
	clr.b	PL_LOOPNOW(a3)
	rts

rivilaskuri:
	subq.w	#1,PL_ROW(a3)
	bmi.s	seuraava_pattern
	rts

seuraava_pattern:
	clr.w	PL_LOOPON(a3)
	move.l	pl_tracks(pc),a4
	moveq	#63,d0
	move.w	d0,PL_ROW(a3)
	move.l	PL_POSPTR(a3),a1
	move.b	(a1)+,d0
	bpl.s	.positio
	move.l	pl_positions(pc),a1		; end of the list: from the beginning
	move.b	(a1)+,d0
.positio
	move.l	a1,PL_POSPTR(a3)
	lsl.w	#2,d0
	move.l	pl_patterns(pc),a1
	add.l	d0,a1
	move.w	(a1)+,d0
	lea	0(a4,d0.l),a2
	move.w	(a1)+,d0
	move.l	a2,-$c2(a3)
	lea	0(a4,d0.l),a2
	move.l	a2,-$8a(a3)
	move.w	(a1)+,d0
	lea	0(a4,d0.l),a2
	move.l	a2,-$52(a3)
	move.w	(a1),d0
	add.l	d0,a4
	move.l	a4,-$1a(a3)
	rts

aloita_liukuma:
	move.b	CH_PARAM(a5),d0			; 3: remember the target, do not play
	beq.s	aloita_liukuma5
	move.b	d0,CH_TOSPEED+1(a5)

aloita_liukuma5:
	moveq	#126,d0
	and.b	(a5),d0
	beq.w	aseta_periodi
	add.w	CH_FINETUNE(a5),d0
	move.w	d0,CH_NOTEPTR(a5)
	move.w	0(a2,d0.w),CH_TOPERIOD(a5)
	bra.w	aseta_periodi

sample_offset:
	moveq	#126,d0				; 9: start in the middle of the sample
	and.b	(a5),d0
	beq.w	aseta_periodi
	clr.b	CH_VIBPOS(a5)
	add.w	CH_FINETUNE(a5),d0
	move.w	d0,CH_NOTEPTR(a5)
	move.w	0(a2,d0.w),CH_PERIOD(a5)
	or.w	CH_DMABIT(a5),d4
	move.w	d4,DMACON(a6)
	moveq	#0,d1
	move.w	#$ff00,d1
	and.w	CH_PARAM(a5),d1
	bne.s	.ok
	move.w	CH_OFFSET(a5),d1		; parameter 0: same as last time
.ok
	move.w	d1,CH_OFFSET(a5)
	move.l	CH_SAMPLE(a5),a1
	move.l	(a1)+,d0
	add.l	d1,d0
	move.l	d0,(a4)
	lsr.w	#1,d1
	move.w	(a1),d0
	sub.w	d1,d0
	bpl.s	.pituus
	move.l	-4(a1),(a4)			; too far: play one word
	moveq	#1,d0
.pituus
	move.w	d0,4(a4)
	bra.w	aseta_periodi

c_volume:
	move.b	CH_PARAM(a5),CH_VOLUME+1(a5)	; C: set volume
	bra.w	uusi_nuotti

b_hyppy:
	moveq	#0,d0				; B: position jump (hyppy)
	move.b	CH_PARAM(a5),d0
	add.l	pl_positions(pc),d0
	move.l	d0,PL_POSPTR(a3)
	moveq	#64,d0
	move.w	d0,PL_ROW(a3)
	move.l	pl_posptr(pc),a1
	move.l	pl_tracks(pc),a0
	move.b	(a1)+,d0
	bpl.s	.ok
	move.l	pl_positions(pc),a1
	move.b	(a1)+,d0
.ok
	move.l	a1,PL_POSPTR(a3)
	move.l	pl_patterns(pc),a1
	lsl.w	#2,d0
	add.l	d0,a1
	movem.w	(a1)+,d0-d3
	lea	0(a0,d0.l),a1
	move.w	d1,d0
	move.l	a1,-$c2(a3)
	lea	0(a0,d0.l),a1
	move.l	a1,-$8a(a3)
	move.w	d2,d0
	lea	0(a0,d0.l),a1
	move.l	a1,-$52(a3)
	move.w	d3,d0
	add.l	d0,a0
	move.l	a0,-$1a(a3)
	bra.w	uusi_nuotti

aloita_vibrato:
	move.b	CH_PARAM(a5),d0			; 4: vibrato, zero nibbles keep the old value
	beq.w	uusi_nuotti
	move.b	d0,d1
	move.b	CH_VIBCMD(a5),d2
	andi.b	#$f,d0
	beq.s	.nopeus
	andi.b	#$f0,d2
	or.b	d0,d2
.nopeus
	andi.b	#$f0,d1
	beq.s	.syvyys
	andi.b	#$f,d2
	or.b	d1,d2
.syvyys
	move.b	d2,CH_VIBCMD(a5)
	bra.w	uusi_nuotti

aloita_tremolo:
	move.b	CH_PARAM(a5),d0			; 7: tremolo
	beq.w	uusi_nuotti
	move.b	d0,d1
	move.b	CH_TRECMD(a5),d2
	moveq	#15,d3
	and.b	d3,d0
	beq.s	.nopeus
	andi.b	#$f0,d2
	or.b	d0,d2
.nopeus
	andi.b	#$f0,d1
	beq.s	.syvyys
	and.b	d3,d2
	or.b	d1,d2
.syvyys
	move.b	d2,CH_TRECMD(a5)
	bra.w	uusi_nuotti

komento_e:
	move.b	CH_PARAM(a5),d0
	andi.b	#$f0,d0
	lsr.w	#3,d0
	move.w	komento_e_taulu(pc,d0.w),d0
	jmp	komento_e_taulu(pc,d0.w)
komento_e_taulu:
	dc.w	$0020,$0036,$0072,$fde8,$fde8,$00b0,$00e2,$fde8
	dc.w	$fde8,$0176,$0144,$0160,$fde8,$0184,$01a8,$fde8

e0_suodin:
	move.b	CH_PARAM(a5),d0			; E0: audio filter / suodin
	andi.b	#$fd,CIAAPRA
	or.b	d0,CIAAPRA
	bra.w	uusi_nuotti

e1_alku:
	moveq	#126,d0
	and.b	(a5),d0
	beq.s	.liuku
	clr.b	CH_VIBPOS(a5)
	add.w	CH_FINETUNE(a5),d0
	move.w	d0,CH_NOTEPTR(a5)
	move.w	0(a2,d0.w),CH_PERIOD(a5)
.liuku
	moveq	#15,d0
	and.b	CH_PARAM(a5),d0
	sub.w	d0,CH_PERIOD(a5)
	moveq	#113,d0
	cmp.w	CH_PERIOD(a5),d0
	ble.w	.ok
	move.w	d0,CH_PERIOD(a5)
.ok
	moveq	#126,d0
	and.b	(a5),d0
	bne.w	dma_pois
	bra.w	aseta_periodi

e2_alku:
	moveq	#126,d0
	and.b	(a5),d0
	beq.s	.liuku
	clr.b	CH_VIBPOS(a5)
	add.w	CH_FINETUNE(a5),d0
	move.w	d0,CH_NOTEPTR(a5)
	move.w	0(a2,d0.w),CH_PERIOD(a5)
.liuku
	moveq	#15,d0
	and.b	CH_PARAM(a5),d0
	add.w	d0,CH_PERIOD(a5)
	cmpi.w	#$358,CH_PERIOD(a5)
	ble.w	.ok
	move.w	#$358,CH_PERIOD(a5)
.ok
	moveq	#126,d0
	and.b	(a5),d0
	bne.w	dma_pois
	bra.w	aseta_periodi

e5_viritys:
	moveq	#15,d0				; E5: finetune
	and.b	CH_PARAM(a5),d0
	add.w	d0,d0
	move.w	finetunet(pc,d0.w),CH_FINETUNE(a5)
	bra.w	uusi_nuotti
finetunet:					; n * 74
	dc.w	$0000,$004a,$0094,$00de,$0128,$0172,$01bc,$0206
	dc.w	$0250,$029a,$02e4,$032e,$0378,$03c2,$040c,$0456

e6_silmukka:
	moveq	#15,d0				; E6: pattern loop / silmukka
	and.b	CH_PARAM(a5),d0
	beq.s	.alku
	tst.b	PL_LOOPON(a3)
	bne.s	.kierros
	move.w	d0,PL_LOOPCNT(a3)
	st	PL_LOOPON(a3)
.kierros
	tst.w	PL_LOOPCNT(a3)
	bne.s	.takaisin
	clr.b	PL_LOOPON(a3)
	bra.w	uusi_nuotti
.takaisin
	st	PL_LOOPNOW(a3)
	subq.w	#1,PL_LOOPCNT(a3)
	bra.w	uusi_nuotti
.alku
	tst.b	PL_LOOPON(a3)
	bne.w	uusi_nuotti
	move.w	pl_rivi(pc),PL_LOOPROW(a3)
	lea	kanava0(pc),a1
	lea	pl_talteen(pc),a0
	moveq	#3,d0
.talleta
	move.l	$28(a1),(a0)+
	move.l	$2c(a1),(a0)+
	move.l	$30(a1),(a0)+
	move.w	$34(a1),(a0)+
	add.l	d6,a1
	dbf	d0,.talleta
	bra.w	uusi_nuotti

ea_alku:
	moveq	#15,d0
	and.b	CH_PARAM(a5),d0
	add.w	d0,CH_VOLUME(a5)
	moveq	#64,d0
	cmp.w	CH_VOLUME(a5),d0
	bge.w	uusi_nuotti
	move.w	d0,CH_VOLUME(a5)
	bra.w	uusi_nuotti

eb_alku:
	moveq	#15,d0
	and.b	CH_PARAM(a5),d0
	sub.w	d0,CH_VOLUME(a5)
	bpl.w	uusi_nuotti
	clr.w	CH_VOLUME(a5)
	bra.w	uusi_nuotti

e9_alku:
	moveq	#15,d0
	and.b	CH_PARAM(a5),d0
	move.w	d0,CH_RETRIG(a5)
	bra.w	uusi_nuotti

ed_alku:
	moveq	#126,d0
	and.b	(a5),d0
	beq.w	kanava_valmis
	clr.b	CH_VIBPOS(a5)
	add.w	CH_FINETUNE(a5),d0
	move.w	d0,CH_NOTEPTR(a5)
	move.w	0(a2,d0.w),CH_PERIOD(a5)
	move.w	CH_VOLUME(a5),8(a4)
	bra.w	kanava_valmis

ee_viive:
	moveq	#15,d0				; EE: pattern delay
	and.b	CH_PARAM(a5),d0
	move.w	d0,PL_PATDELAY(a3)
	bra.w	uusi_nuotti

f_nopeus:
	move.b	CH_PARAM(a5),d0			; F: speed or tempo
	tst.w	-$1604(a3)
	beq.s	.nopeus
	cmpi.b	#32,d0
	bcc.s	.tempo
.nopeus
	cmpi.b	#1,d0
	bne.s	.normaali
	move.b	d0,7(a3)
	move.b	d0,9(a3)
	st	PL_FAST(a3)
	bra.w	uusi_nuotti
.normaali
	move.b	d0,7(a3)
	subq.b	#1,d0
	move.b	d0,9(a3)
	clr.w	PL_FAST(a3)
	bra.w	uusi_nuotti
.tempo
	move.l	pl_clock(pc),d1
	divu.w	d0,d1				; timer = clock / BPM
	move.w	d1,PL_TIMER(a3)
	subi.w	#$390,d1
	move.w	d1,PL_TIMER2(a3)
	bra.w	uusi_nuotti

vibrato_ja_volume:
	move.b	CH_PARAM(a5),d0			; 6: vibrato + volume slide
	sub.b	d0,CH_VOLUME+1(a5)
	bpl.s	.ylos
	clr.w	CH_VOLUME(a5)
	clr.w	8(a4)
	bra.s	vibrato
.ylos
	moveq	#64,d0
	cmp.w	CH_VOLUME(a5),d0
	bge.s	.ok
	move.w	d0,CH_VOLUME(a5)
.ok
	move.w	CH_VOLUME(a5),8(a4)

vibrato:
	move.w	#$f00,d0
	move.w	CH_VIBCMD(a5),d1
	and.w	d1,d0
	lsr.w	#2,d0
	lsr.w	#1,d1
	andi.w	#$3e,d1
	add.w	d1,d0
	move.w	CH_PERIOD(a5),d1
	tst.b	CH_VIBPOS(a5)
	bmi.s	.miinus
	add.w	vibrato_taulu(pc,d0.w),d1
	bra.s	.ok
.miinus
	sub.w	vibrato_taulu(pc,d0.w),d1
.ok
	move.w	d1,6(a4)
	move.b	CH_VIBCMD(a5),d0
	lsr.b	#2,d0
	andi.w	#$3c,d0
	add.b	d0,CH_VIBPOS(a5)
	bra.w	seuraava_kanava

tremolo:
	move.w	#$f00,d0
	move.w	CH_TRECMD(a5),d1
	and.w	d1,d0
	lsr.w	#2,d0
	lsr.w	#1,d1
	andi.w	#$3e,d1
	add.w	d1,d0
	move.w	CH_VOLUME(a5),d1
	tst.b	CH_TREPOS(a5)
	bmi.s	.miinus
	add.w	vibrato_taulu(pc,d0.w),d1
	cmpi.w	#64,d1
	ble.s	.ok
	moveq	#64,d1
	bra.s	.ok
.miinus
	sub.w	vibrato_taulu(pc,d0.w),d1
	bpl.s	.ok
	moveq	#0,d1
.ok
	move.w	d1,8(a4)
	move.b	CH_TRECMD(a5),d0
	lsr.b	#2,d0
	andi.w	#$3c,d0
	add.b	d0,CH_TREPOS(a5)
	bra.w	seuraava_kanava

*----------------------------------------------------------------------------
* Vibrato waves: 16 depths x 32 steps, the sine already multiplied
*----------------------------------------------------------------------------
vibrato_taulu:
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0001,$0001,$0001,$0001,$0001,$0001,$0001,$0001,$0001,$0001
	dc.w	$0001,$0001,$0001,$0001,$0001,$0001,$0001,$0001,$0001,$0001,$0001,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0001,$0001,$0001,$0002,$0002,$0002,$0003,$0003,$0003,$0003,$0003,$0003,$0003
	dc.w	$0003,$0003,$0003,$0003,$0003,$0003,$0003,$0003,$0002,$0002,$0002,$0001,$0001,$0001,$0000,$0000
	dc.w	$0000,$0000,$0001,$0001,$0002,$0002,$0003,$0003,$0004,$0004,$0004,$0005,$0005,$0005,$0005,$0005
	dc.w	$0005,$0005,$0005,$0005,$0005,$0005,$0004,$0004,$0004,$0003,$0003,$0002,$0002,$0001,$0001,$0000
	dc.w	$0000,$0000,$0001,$0002,$0003,$0003,$0004,$0005,$0005,$0006,$0006,$0007,$0007,$0007,$0007,$0007
	dc.w	$0007,$0007,$0007,$0007,$0007,$0007,$0006,$0006,$0005,$0005,$0004,$0003,$0003,$0002,$0001,$0000
	dc.w	$0000,$0000,$0001,$0002,$0003,$0004,$0005,$0006,$0007,$0007,$0008,$0008,$0009,$0009,$0009,$0009
	dc.w	$0009,$0009,$0009,$0009,$0009,$0008,$0008,$0007,$0007,$0006,$0005,$0004,$0003,$0002,$0001,$0000
	dc.w	$0000,$0001,$0002,$0003,$0004,$0005,$0006,$0007,$0008,$0009,$0009,$000a,$000b,$000b,$000b,$000b
	dc.w	$000b,$000b,$000b,$000b,$000b,$000a,$0009,$0009,$0008,$0007,$0006,$0005,$0004,$0003,$0002,$0001
	dc.w	$0000,$0001,$0002,$0004,$0005,$0006,$0007,$0008,$0009,$000a,$000b,$000c,$000c,$000d,$000d,$000d
	dc.w	$000d,$000d,$000d,$000d,$000c,$000c,$000b,$000a,$0009,$0008,$0007,$0006,$0005,$0004,$0002,$0001
	dc.w	$0000,$0001,$0003,$0004,$0006,$0007,$0008,$000a,$000b,$000c,$000d,$000e,$000e,$000f,$000f,$000f
	dc.w	$000f,$000f,$000f,$000f,$000e,$000e,$000d,$000c,$000b,$000a,$0008,$0007,$0006,$0004,$0003,$0001
	dc.w	$0000,$0001,$0003,$0005,$0006,$0008,$0009,$000b,$000c,$000d,$000e,$000f,$0010,$0011,$0011,$0011
	dc.w	$0011,$0011,$0011,$0011,$0010,$000f,$000e,$000d,$000c,$000b,$0009,$0008,$0006,$0005,$0003,$0001
	dc.w	$0000,$0001,$0003,$0005,$0007,$0009,$000b,$000c,$000e,$000f,$0010,$0011,$0012,$0013,$0013,$0013
	dc.w	$0013,$0013,$0013,$0013,$0012,$0011,$0010,$000f,$000e,$000c,$000b,$0009,$0007,$0005,$0003,$0001
	dc.w	$0000,$0002,$0004,$0006,$0008,$000a,$000c,$000d,$000f,$0010,$0012,$0013,$0014,$0014,$0015,$0015
	dc.w	$0015,$0015,$0015,$0014,$0014,$0013,$0012,$0010,$000f,$000d,$000c,$000a,$0008,$0006,$0004,$0002
	dc.w	$0000,$0002,$0004,$0006,$0009,$000b,$000d,$000f,$0010,$0012,$0013,$0015,$0016,$0016,$0017,$0017
	dc.w	$0017,$0017,$0017,$0016,$0016,$0015,$0013,$0012,$0010,$000f,$000d,$000b,$0009,$0006,$0004,$0002
	dc.w	$0000,$0002,$0004,$0007,$0009,$000c,$000e,$0010,$0012,$0014,$0015,$0016,$0017,$0018,$0019,$0019
	dc.w	$0019,$0019,$0019,$0018,$0017,$0016,$0015,$0014,$0012,$0010,$000e,$000c,$0009,$0007,$0004,$0002
	dc.w	$0000,$0002,$0005,$0008,$000a,$000d,$000f,$0011,$0013,$0015,$0017,$0018,$0019,$001a,$001b,$001b
	dc.w	$001b,$001b,$001b,$001a,$0019,$0018,$0017,$0015,$0013,$0011,$000f,$000d,$000a,$0008,$0005,$0002
	dc.w	$0000,$0002,$0005,$0008,$000b,$000e,$0010,$0012,$0015,$0017,$0018,$001a,$001b,$001c,$001d,$001d
	dc.w	$001d,$001d,$001d,$001c,$001b,$001a,$0018,$0017,$0015,$0012,$0010,$000e,$000b,$0008,$0005,$0002

*----------------------------------------------------------------------------
* Commands on tick 0
*----------------------------------------------------------------------------
rivi_taulu:
	dc.w	$f736,$f734,$f732,$f7fa,$f8da,$f800,$f72a,$f902
	dc.w	$f726,$f812,$f722,$f86e,$f862,$f878,$f920,$fae6

*----------------------------------------------------------------------------
* Second half, part 1: the old samples have stopped, start the new ones
*----------------------------------------------------------------------------
soitto_irq1:
	tst.b	CIABICR
	move.l	a0,-(sp)
	move.l	pl_vbr(pc),a0
	move.l	pl_irq2(pc),$78(a0)
	move.l	(sp)+,a0
	move.w	pl_dmacon(pc),CUSTOM+DMACON	; DMA on
	move.w	#$2000,CUSTOM+INTREQ		; clear requests EXTER
	move.b	#$19,$bfde00
	rte

*----------------------------------------------------------------------------
* Part 2: the samples are playing, now tell Paula where to go when they end
*----------------------------------------------------------------------------
soitto_irq2:
	tst.b	CIABICR
	movem.l	a0-a1,-(sp)
	lea	CUSTOM+AUD0LC,a1		; first channel: AUD0LCH
	move.l	kanava0+4(pc),a0
	addq.l	#player_end_offset+2,a0
	move.l	(a0)+,(a1)+
	move.w	(a0),(a1)
	move.l	kanava1+4(pc),a0
	addq.l	#player_end_offset+2,a0
	move.l	(a0)+,$c(a1)
	move.w	(a0),$10(a1)
	move.l	kanava2+4(pc),a0
	addq.l	#player_end_offset+2,a0
	move.l	(a0)+,$1c(a1)
	move.w	(a0),$20(a1)
	move.l	kanava3+4(pc),a0
	addq.l	#player_end_offset+2,a0
	move.l	(a0)+,$2c(a1)
	move.w	(a0),$30(a1)
	move.w	#$2000,-8(a1)
	move.l	pl_vbr(pc),a0
	move.l	pl_irq(pc),$78(a0)		; back to the normal tick
	move.b	pl_timer2+1(pc),$bfd400
	move.b	pl_timer2(pc),$bfd500
	movem.l	(sp)+,a0-a1
	rte
kanava0:					; the four channel structures (kanavat)
	ds.w	27
	dc.w	$0001
kanava1:
	ds.w	27
	dc.w	$0002
kanava2:
	ds.w	27
	dc.w	$0004
kanava3:
	ds.w	27
	dc.w	$0008
pl_vars:					; tick
	dc.w	$0000
pl_dmacon:
	dc.w	$8200
pl_rivi:					; rows left - 1
	dc.w	$003f
pl_speed:
	dc.w	$0006
pl_speed1:
	dc.w	$0005
	dc.w	$0000
pl_posptr:
	dc.l	$00000000
pl_vbr:
	dc.l	$00000000
pl_irq:
	dc.l	$00000000
pl_timer2:
	dc.w	$0000
pl_timer:
	dc.w	$0000
pl_clock:
	dc.l	$00000000
	ds.w	3
pl_talteen_rivi:				; saved for the pattern loop
	dc.w	$0000
pl_talteen:
	ds.w	21
sample_osoitteet:				; 16 bytes for each of the 31 samples
	ds.w	256
pl_patterns:
	dc.l	$00000000
pl_positions:
	dc.l	$00000000
pl_tracks:
	dc.l	$00000000
pl_irq2:
	dc.l	$00000000
pl_oldirq:
	dc.l	$00000000
