*----------------------------------------------------------------------------
* kernel.s - the script player and trackloader / ydin
* The kernel lives at $1000 for the whole show.  It loads a "part" (osa), a
* block of tracks that starts with a header and a little script, and then plays
* the script.  See diskmacros.i for the header and the script language.
*
* Memory map while the demo runs / muistikartta:
*
*   $001000  this kernel, ending with the raw MFM track buffer
*   $006000  music (soittorutiinin moduli)
*   $012000- effects, copied or decrunched there by the script
*   kernel_base  the part itself, exactly as it was on the disk
*----------------------------------------------------------------------------

	include	"custom.i"

MAGIC		equ	$12345678	; every part starts with this
LOPPU		equ	-1		; end marker of every list / listan loppu
SYNC		equ	$4489		; MFM sync word
RAITA		equ	$1600		; bytes in one track side: 11 sectors x 512
MFM_LEN		equ	$1a00		; words to read: a bit more than a turn of the disk
VIRHERAJA	equ	4		; how many times a bad track is tried again

	org	$1000


kernel_start:
	move.l	a0,kernel_base			; a0 = base of the extra memory
; Very tidy: clear all registers.  This comes back at every part change.
	move.l	#0,d0
	move.l	#0,d1
	move.l	#0,d2
	move.l	#0,d3
	move.l	#0,d4
	move.l	#0,d5
	move.l	#0,d6
	move.l	#0,d7
	move.l	#0,a0
	move.l	#0,a1
	move.l	#0,a2
	move.l	#0,a3
	move.l	#0,a4
	move.l	#0,a5
	lea	CUSTOM,a6			; a6 = custom chips from now on (almost)
	move.l	kernel_base,load_ptr		; load address
	move.w	#1,tracks_left			; first we only want one track, just for its header...
	move.w	#2,track			; ...track 2, right behind bootblock and kernel
	move.w	#$8210,DMACON(a6)		; enable disk DMA
	jsr	lataa_raidat			; load it
	move.w	#6,CUSTOM+COLOR00		; hint of blue: the part is coming / pikkuisen sinista

*----------------------------------------------------------------------------
* Load a part and run its script.  The first track of the part is already in
* memory: its header tells the first track and the number of tracks.  So the
* first track is always read twice.
*----------------------------------------------------------------------------
aloita_osa:
	move.l	kernel_base,a0
	cmpi.l	#MAGIC,(a0)
	bne.w	kaikki_loppui			; not our disk or the script has ended: stop here
	lea	4(a0),a0
	move.w	(a0)+,track
	move.w	(a0)+,tracks_left		; first track and number of tracks from the header
	move.l	kernel_base,load_ptr		; load it again from the beginning, this time everything
	move.l	#0,d0
	move.l	#0,d1
	move.l	#0,d2
	move.l	#0,d3
	move.l	#0,d4
	move.l	#0,d5
	move.l	#0,d6
	move.l	#0,d7
	move.l	#0,a0
	move.l	#0,a1
	move.l	#0,a2
	move.l	#0,a3
	move.l	#0,a4
	move.l	#0,a5
	lea	CUSTOM,a6
	move.w	#$8210,DMACON(a6)		; enable DISK+MASTER
	jsr	lataa_raidat			; load the whole part / lataa koko osa
	move.l	#LOPPU,player			; no player in this part, unless...
	move.l	kernel_base,a0
	lea	8(a0),a0
	cmpi.l	#-1,(a0)
	beq.s	.tiedostot
	move.l	(a0)+,player			; ...there is one: offset -> address
	move.l	kernel_base,d0
	add.l	d0,player
.tiedostot
	lea	4(a0),a0			; file table (tiedostotaulukko)
	cmpi.l	#-1,(a0)
	beq.s	.skripti
	move.l	#file_table,a1
	move.l	kernel_base,d0
.loop
	move.l	(a0)+,(a1)			; start of the file, offset -> address
	add.l	d0,(a1)+
	move.l	(a0)+,(a1)			; end of the file
	add.l	d0,(a1)+
	cmpi.l	#-1,(a0)
	bne.s	.loop
.skripti
	lea	4(a0),a0			; what follows is the script
	move.l	a0,script_ptr			; script pointer / kohta skriptissa

*----------------------------------------------------------------------------
* The script interpreter.  A command is four ASCII letters followed by its
* parameters as long words.  Every command routine steps script_ptr forward.
*----------------------------------------------------------------------------
lue_komento:
	move.l	script_ptr,a0
	cmpi.l	#LOPPU,(a0)
	beq.s	.osa_loppui			; end of script
	cmpi.l	#'move',(a0)
	bne.s	.skip
	jsr	cmd_move
	bra.s	lue_komento
.skip
	cmpi.l	#'play',(a0)
	bne.s	.skip2
	jsr	cmd_play
	bra.s	lue_komento
.skip2
	cmpi.l	#'stop',(a0)
	bne.s	.skip3
	jsr	cmd_stop
	bra.s	lue_komento
.skip3
	cmpi.l	#'paus',(a0)
	bne.s	.skip4
	jsr	cmd_paus
	bra.s	lue_komento
.skip4
	cmpi.l	#'hypp',(a0)
	bne.s	.skip5
	jsr	cmd_hypp
	bra.s	lue_komento
.skip5
	cmpi.l	#'stc',(a0)
	bne.s	.skip6
	jsr	cmd_stc
	bra.s	lue_komento
; unknown command = end of the script / tuntematon komento lopettaa
.skip6
	cmpi.l	#'hyp2',(a0)
	bne.s	.osa_loppui
	jsr	cmd_hyp2
	bra.s	lue_komento
.osa_loppui
	lea	4(a0),a0			; next part: first track and number of tracks
	cmpi.l	#-1,(a0)
	beq.w	kaikki_loppui			; -1: the show is over / esitys on ohi
	move.l	kernel_base,a1
	move.l	#$12345678,(a1)+		; pretend that its first track is already here
	move.w	(a0)+,(a1)+			; first track
	move.w	(a0)+,(a1)+			; number of tracks
	jmp	aloita_osa			; and round we go / uusi kierros

kaikki_loppui:
	move.w	#$205,CUSTOM+COLOR00		; the end: a dark blue-violet screen for ever
	bra.s	kaikki_loppui

*----------------------------------------------------------------------------
* DEAD CODE / kuollutta koodia: a clean way out that nobody uses.  Stops the
* drive and restarts the machine through the ROM.  The same few lines
* without the first one hang behind almost every effect of this demo.
*----------------------------------------------------------------------------
reset_kone:
	bsr.w	moottori_pois
	move.l	$4.w,a6				; exec
	clr.l	$26(a6)				; cold reset, please
	move.l	#$fc00d2,VEC_TRAP0.w		; ROM reset entry of Kickstart 1.x
	trap	#0
	move.l	#0,d0				; never reached
	rts

*----------------------------------------------------------------------------
* move n,dest: copy file n of this part to its place.  One byte at a time,
* there is no hurry / tavu kerrallaan, ei ole kiire
*----------------------------------------------------------------------------
cmd_move:
	lea	4(a0),a0
	move.l	(a0)+,d0			; file number
	asl.l	#3,d0				; 8 bytes per entry
	move.l	#file_table,a1
	move.l	0(a1,d0.l),a2			; start
	addi.l	#4,d0				; + 4 = end
	move.l	0(a1,d0.l),a3			; end
	move.l	(a0)+,a4			; destination
	move.l	a0,script_ptr
.kopioi
	move.b	(a2)+,(a4)+
	cmp.l	a2,a3
	bne.s	.kopioi
	rts

*----------------------------------------------------------------------------
* play song: start the music.  The player is The Player 5.0A, the parameter is
* the address of a packed module.
*----------------------------------------------------------------------------
cmd_play:
	lea	4(a0),a0
	move.l	(a0)+,d0
	move.l	a0,script_ptr
	move.l	d0,a0				; a0 = song
	sub.l	a1,a1				; a1 = 0: the samples follow the song data
	moveq	#0,d0				; d0 = 0: let the player find out PAL or NTSC
	lea	CUSTOM,a6
	move.l	player,a2
	move.l	(a2),d1				; first long word of the player: offset of its init
	add.l	d1,a2
	lea	8(a2),a2			; the offsets are counted from behind the two long words
	jsr	(a2)
	rts

*----------------------------------------------------------------------------
* stop: end of the music
*----------------------------------------------------------------------------
cmd_stop:
	lea	4(a0),a0
	move.l	a0,script_ptr
	lea	CUSTOM,a6
	move.l	player,a2
	move.l	4(a2),d1			; second long word: offset of the end routine
	add.l	d1,a2
	lea	8(a2),a2
	jsr	(a2)
	rts

*----------------------------------------------------------------------------
* paus n: wait n frames
*----------------------------------------------------------------------------
cmd_paus:
	lea	4(a0),a0
	move.l	(a0)+,d7
	move.l	a0,script_ptr
	subq.l	#1,d7
.loop
	bsr.w	odota_ruutu
	dbf	d7,.loop
	rts

*----------------------------------------------------------------------------
* hypp address: "hyppaa", jump to an effect.  It comes back with rts when it
* is done.  Effects that want to play with the music get the player in d0.
*----------------------------------------------------------------------------
cmd_hypp:
	lea	4(a0),a0
	move.l	(a0)+,a1
	move.l	a0,script_ptr
	move.l	player,d0			; player address, for the explosion / soittorutiini
	jsr	(a1)
	rts

*----------------------------------------------------------------------------
* hyp2 address: jump through a pointer.  Some files start with a jump table,
* so the script can pick one of several routines.
*----------------------------------------------------------------------------
cmd_hyp2:
	lea	4(a0),a0
	move.l	(a0)+,a1
	move.l	a0,script_ptr
	move.l	(a1),a1				; read the real address
	jsr	(a1)
	rts

*----------------------------------------------------------------------------
* stc n,dest: "stonecracker", decrunch file n to its place
*----------------------------------------------------------------------------
cmd_stc:
	lea	4(a0),a0
	move.l	(a0)+,d0
	lsl.l	#3,d0
	move.l	#file_table,a1
	move.l	0(a1,d0.w),a2
	move.l	(a0)+,a1
	move.l	a0,script_ptr
	move.l	a1,a0				; a0 = destination, a2 = crunched file
	jsr	purku
	rts

*----------------------------------------------------------------------------
* StoneCracker 4.01 decruncher / purkurutiini.
*
*   a2 = crunched data, a0 = destination, returns d0 = 0 or -1
*
* Bits are read from the top of d0; when the word is empty the marker bit
* falls out and the next word is fetched.
*----------------------------------------------------------------------------
purku:
	cmpi.l	#'S401',(a2)+
	beq.s	.alku
	moveq	#-1,d0
	rts					; not crunched / ei ole pakattu
.alku
	moveq	#2,d5				; smallest length code that needs more bits
	moveq	#15,d6				; 15, becomes 7 below
	move.l	a0,a3
	add.l	(a2)+,a3			; decrunched size -> end address
	move.l	(a2)+,d0			; security length, not used
	lea	CUSTOM+$1fe,a4			; $dff1fe = no-op register: the colour flash is switched off
	move.w	(a2)+,d0
	lsr.w	#1,d6
	addx.w	d0,d0
	bra.s	purku_tarkista

purku_seuraava_bitti:
	add.w	d0,d0

purku_tarkista:
	bne.s	.komento_bitti
	move.w	(a2)+,d0
	move.w	a2,(a4)				; would be the decrunch flash with a4 = COLOR00 / valkytys
	addx.w	d0,d0
.komento_bitti
	bcs.s	offset_bitit_kopio		; 1 = copy something old, 0 = new bytes
	moveq	#0,d3
.montako
	moveq	#0,d2				; how many new bytes: 3 bits, 7 means there is more
	moveq	#2,d4
.loop
	add.w	d0,d0
	bne.s	.skip
	move.w	(a2)+,d0
	addx.w	d0,d0
.skip
	addx.w	d2,d2
	dbf	d4,.loop
	add.w	d2,d3
	cmp.w	d6,d2
	beq.s	.montako
.tavu
	moveq	#7,d4				; then the bytes, 8 bits each
.loop2
	add.w	d0,d0
	bne.s	.skip2
	move.w	(a2)+,d0
	addx.w	d0,d0
.skip2
	addx.b	d2,d2
	dbf	d4,.loop2
	move.b	d2,(a0)+
	dbf	d3,.tavu
	bra.s	offset_bitit_valmis
offset_bitit:					; extra offset bits of the four length codes
	dc.b	$01,$02,$03,$ff

offset_bitit_kopio:
	moveq	#0,d2				; two bits: length code
	moveq	#1,d4
.loop2
	add.w	d0,d0
	bne.s	.skip
	move.w	(a2)+,d0
	addx.w	d0,d0
.skip
	addx.w	d2,d2
	dbf	d4,.loop2
	moveq	#0,d3				; how many offset bits on top of 8
	moveq	#0,d1
	move.b	offset_bitit(pc,d2.w),d3
	bmi.s	.offset_ala
.offset
	add.w	d0,d0
	bne.s	.skip2
	move.w	(a2)+,d0
	addx.w	d0,d0
.skip2
	addx.w	d1,d1
	dbf	d3,.offset
.offset_ala
	moveq	#7,d4				; the low 8 bits of the offset
.loop3
	add.w	d0,d0
	bne.s	.skip3
	move.w	(a2)+,d0
	addx.w	d0,d0
.skip3
	addx.w	d1,d1
	dbf	d4,.loop3
	cmp.w	d5,d2
	bcs.s	.kopioi
	moveq	#0,d2
.pituus
	moveq	#0,d3				; longest code: add 3 bits at a time, 7 means there is more
	moveq	#2,d4
.loop4
	add.w	d0,d0
	bne.s	.skip4
	move.w	(a2)+,d0
	addx.w	d0,d0
.skip4
	addx.w	d3,d3
	dbf	d4,.loop4
	add.l	d3,d2
	cmp.w	d6,d3
	beq.s	.pituus
.kopioi
	addq.l	#2,d2
	move.l	a0,a1
	sub.w	d1,a1				; look back / katso taaksepain
.loop
	move.b	(a1)+,(a0)+
	subq.l	#1,d2
	bpl.s	.loop

offset_bitit_valmis:
	cmp.l	a3,a0
	bcs.w	purku_seuraava_bitti
	moveq	#0,d0				; 0 = ok
	rts

*----------------------------------------------------------------------------
* Wait for the next frame / odota ruutua.  Bit 0 of VPOSR is line bit 8: wait
* until the beam is past line 256 and then until it is back on top.
*----------------------------------------------------------------------------
odota_ruutu:
	btst.b	#0,CUSTOM+VPOSR+1
	beq.s	odota_ruutu
.ylos
	btst.b	#0,CUSTOM+VPOSR+1
	bne.s	.ylos
	rts

*============================================================================
* TRACKLOADER / LEVYNLUKU
*
* Straight to the hardware, one whole raw track at a time.  A "track" here is
* one side of a cylinder: even numbers are the lower side, odd ones the upper.
*============================================================================
lataa_raidat:
	moveq	#1,d0				; DF0:
	bsr.w	valitse_asema
	bsr.w	moottori_paalle
	moveq	#0,d0				; first back to cylinder 0, so that we know where we are
	bsr.w	hae_raita
	bsr.w	alusta_levy

lataa_raidat_seuraava:
	move.w	#0,retries

lue_raita:
	move.w	track(pc),d0			; where to go / minne
	bsr.w	hae_raita
	bsr.w	levy_tallella			; is there still a disk in the drive?
	bsr.w	lue_mfm				; read raw MFM
	bsr.w	pura_raita			; decode it, with checksums

lue_raita_ok:
	addq.w	#1,track
	subq.w	#1,tracks_left
	bne.s	lataa_raidat_seuraava
	bsr.w	moottori_pois
	rts

*----------------------------------------------------------------------------
* DEAD CODE: the older loader.  No recalibration, and it calls its own copy of
* the MFM decoder below.  The author forgot to change the branch at the end of
* the loop: it goes to the loop of the NEW loader.
*----------------------------------------------------------------------------
vanha_lataus:
	move.w	#$8210,DMACON(a6)		; enable DISK+MASTER
	moveq	#1,d0
	bsr.w	valitse_asema
	bsr.w	moottori_paalle
	bsr.w	alusta_levy
	move.w	#0,retries

vanha_lataus_raita:
	move.w	track(pc),d0
	bsr.w	hae_raita
	bsr.w	levy_tallella
	bsr.w	lue_mfm
	bsr.w	vanha_purku

vanha_lataus_ok:
	addq.w	#1,track
	subq.w	#1,tracks_left
	bne.s	lataa_raidat_seuraava		; oops: should be .raita in here
	bsr.w	moottori_pois
	rts

*----------------------------------------------------------------------------
* Leftover: nobody ever opens a library.
*----------------------------------------------------------------------------
dosname:
	dc.b	"dos.library",0
track:						; next track to load / seuraava raita
	dc.w	$0000
	dc.w	0
tracks_left:					; how many still to go / jaljella
	dc.w	$0000
	ds.w	3
head_track:					; where the head is now / lukupaan paikka
	dc.w	$0000
	dc.w	0
drive_bits:					; shadow of CIABPRB: motor off, this drive
	dc.b	$00
	ds.b	3
motor_bits:					; the same with the motor on
	dc.b	$00
	ds.b	11
load_ptr:					; where the next track goes / latausosoite
	dc.l	$00000000
retries:					; attempts so far / yritykset
	dc.w	$0000
	dc.w	0

alusta_levy:
	move.w	#0,DSKLEN(a6)			; prepare the disk hardware
	move.w	#$4489,DSKSYNC(a6)		; look for this word by itself
	move.w	#$7f00,ADKCON(a6)		; precompensation and so on off...
	move.w	#$9500,ADKCON(a6)		; ...MFM and word sync on
	move.w	#2,INTREQ(a6)			; forget old disk interrupts
.odota_levy
	btst.b	#2,CIAAPRA			; no disk in the drive: wait
	beq.s	.odota_levy
	rts

*----------------------------------------------------------------------------
* Read one raw track into the MFM buffer / lue raaka raita
*----------------------------------------------------------------------------
lue_mfm:
	move.w	#0,DSKLEN(a6)
	lea	mfm_buffer,a0
	move.l	a0,DSKPT(a6)
	move.w	#$9a00,DSKLEN(a6)
	move.w	#$9a00,DSKLEN(a6)		; writing DSKLEN twice starts the DMA
.odota
	btst.b	#1,$1f(a6)			; DSKBLK ready?
	beq.s	.odota				; stop the DMA
	move.w	#0,DSKLEN(a6)
	move.w	#2,INTREQ(a6)			; clear requests DSKBLK
	rts

*----------------------------------------------------------------------------
* Short delay with CIA-B timer A: $2000 ticks = 11 ms, step pulses and head
* settling need it.  (The music has the same timer: no music while loading!)
*----------------------------------------------------------------------------
viive:
	move.b	#0,$bfde00
	move.b	#0,CIABICR
	move.b	#0,$bfd400			; count = $2000
	move.b	#$20,$bfd500
	move.b	#9,$bfde00			; one shot, start
.odota
	btst.b	#0,CIABICR
	beq.s	.odota
	rts

odota_asema:
	btst.b	#5,CIAAPRA			; wait until the drive is ready
	bne.s	odota_asema
	rts

*----------------------------------------------------------------------------
* If the disk has been taken out: a colour bar made of the beam position,
* for ever.  Putting the disk back does not help / ei auta itku markkinoilla
*----------------------------------------------------------------------------
levy_tallella:
	btst.b	#2,CIAAPRA
	beq.s	.levy_poissa
	rts
.levy_poissa
	move.w	CUSTOM+VHPOSR,CUSTOM+COLOR00
	bra.s	.levy_poissa

valitse_asema:
	lea	drive_bits(pc),a0		; d0 = drive number
	lea	motor_bits(pc),a1
	moveq	#-1,d1
	lsl.w	#3,d0				; bit for the select line
	eor.b	d0,d1				; everything high except our drive
	move.b	d1,(a0)
	eori.b	#$80,d1				; same with the motor bit low
	move.b	d1,(a1)
	rts

moottori_paalle:
	move.b	#$7f,CIABPRB			; release all: the motor bit is latched by the select edge
	nop
	nop
	move.b	motor_bits(pc),d0
	move.b	d0,CIABPRB			; select with motor on
	bsr.w	odota_asema			; and wait
	rts

moottori_pois:
	move.b	#$ff,CIABPRB
	nop
	nop
	move.b	motor_bits(pc),d0
	ori.b	#$80,d0				; motor bit high = off
	move.b	d0,CIABPRB
	rts

*----------------------------------------------------------------------------
* Move the head to track d0 / siirra lukupaata
*----------------------------------------------------------------------------
hae_raita:
	lea	CIABPRB,a0
	tst.w	d0
	beq.w	hae_raita_nollaan		; track 0: use the track 0 sensor
	move.w	head_track(pc),d2
	cmp.w	d2,d0
	beq.s	hae_raita_perilla		; already there
	move.w	d0,d3
	move.b	drive_bits(pc),d1
	bset.l	#2,d1				; assume the lower side (side bit high)...
	btst.l	#0,d3
	beq.s	.puoli
	bclr.l	#2,d1				; ...odd track: upper side
.puoli
	move.b	d1,drive_bits
	move.b	d1,(a0)

hae_raita_sylinteri:
	move.w	d3,head_track
	lsr.w	#1,d2				; two tracks per cylinder
	lsr.w	#1,d3
	sub.w	d3,d2
	bmi.s	.sisaan
	beq.s	hae_raita_perilla		; inwards or outwards?
	bra.s	.ulos
.sisaan
	bclr.l	#1,d1
	move.b	d1,drive_bits
	neg.w	d2
	bra.s	.montako
.ulos
	bset.l	#1,d1
	move.b	d1,drive_bits
	bra.s	.montako
.askel
	move.b	drive_bits(pc),d0		; one step pulse
	move.b	d0,d1
	bclr.l	#0,d0
	move.b	d0,(a0)
	nop
	nop
	move.b	d1,(a0)
	bsr.w	viive
.montako
	dbf	d2,.askel

hae_raita_perilla:
	rts

hae_raita_nollaan:
	move.b	drive_bits(pc),d1		; recalibrate: step out until the sensor says stop
	bset.l	#2,d1
	bset.l	#1,d1
	move.b	d1,drive_bits
	clr.w	head_track
.loop
	btst.b	#4,CIAAPRA
	beq.s	.nollassa
	move.b	drive_bits(pc),d0
	move.b	d0,d1
	bclr.l	#0,d0
	move.b	d0,(a0)
	nop
	nop
	move.b	d1,(a0)
	bsr.w	viive
	bra.s	.loop

*----------------------------------------------------------------------------
* Behind track 0: one step in and one step out again.  Then the head has come
* to its place from the right side / klappi pois
*----------------------------------------------------------------------------
.nollassa
	bclr.b	#1,drive_bits
	move.b	drive_bits(pc),d0
	move.b	d0,d1
	bclr.l	#0,d0
	move.b	d0,(a0)
	nop
	nop
	move.b	d1,(a0)
	bsr.w	viive
	bset.b	#1,drive_bits
	move.b	drive_bits(pc),d0
	move.b	d0,d1
	bclr.l	#0,d0
	move.b	d0,(a0)
	nop
	nop
	move.b	d1,(a0)
	bsr.w	viive
	bra.s	hae_raita_perilla

*----------------------------------------------------------------------------
* Decode one MFM track / pura raita.
*
* The sectors come in any order: the header tells the number, and the data goes
* straight to its place.  Data checksums are verified, header checksums are not.
* A sector looks like this after the sync words:
*
*    8 bytes  $ff, track, sector, sectors to the gap (odd bits, even bits)
*   32 bytes  sector label, not used
*    8 bytes  header checksum, not used
*    8 bytes  data checksum
* 1024 bytes  data: first all odd bits, then all even bits
*----------------------------------------------------------------------------
pura_raita:
	move.l	load_ptr(pc),a0
	lea	mfm_buffer,a1
	moveq	#10,d5				; 11 sectors
	move.l	#$55555555,d3			; the even bits
.etsi_sync
	cmpi.w	#$4489,(a1)+			; find a sync word...
	bne.s	.etsi_sync
.ohita_sync
	cmpi.w	#$4489,(a1)			; ...and skip the others
	bne.s	.otsikko
	addq.w	#2,a1
	bra.s	.ohita_sync
.otsikko
	move.l	(a1)+,d0
	move.l	(a1)+,d1
	and.l	d3,d0				; put odd and even bits together
	and.l	d3,d1
	add.l	d0,d0
	or.l	d1,d0
	swap	d0
	andi.w	#$ff00,d0			; $ff = Amiga format
	cmpi.w	#$ff00,d0
	bne.w	virhe_otsikko			; not one of ours
	swap	d0
	andi.w	#$ff00,d0
	add.w	d0,d0				; sector number * 512
	move.l	a0,a2
	add.w	d0,a2				; the place of this sector
	add.l	#40,a1				; over label and header checksum
	move.l	(a1)+,d4			; data checksum
	move.l	(a1)+,d1
	and.l	d3,d4
	and.l	d3,d1
	add.l	d4,d4
	or.l	d1,d4
	moveq	#127,d6				; 128 long words
	moveq	#0,d2				; checksum
.loop
	move.l	$200(a1),d1			; even bits
	move.l	(a1)+,d0			; odd bits
	eor.l	d0,d2				; the sum is taken from the raw MFM data
	eor.l	d1,d2
	and.l	d3,d0
	and.l	d3,d1
	add.l	d0,d0
	or.l	d1,d0
	move.l	d0,(a2)+
	dbf	d6,.loop
	and.l	d3,d2
	cmp.l	d4,d2
	bne.w	virhe_data			; bad sum: read again
	add.l	#$200,a1
	dbf	d5,.etsi_sync			; next sector
	add.l	#hae_raita_sylinteri,a0		; next track / seuraava raita
	move.l	a0,load_ptr			; keep it for the next time
	rts

*----------------------------------------------------------------------------
* DEAD CODE: exact copy of the decoder for the old loader
*----------------------------------------------------------------------------
vanha_purku:
	move.l	load_ptr(pc),a0
	lea	mfm_buffer,a1
	moveq	#10,d5
	move.l	#$55555555,d3
.etsi_sync
	cmpi.w	#$4489,(a1)+
	bne.s	.etsi_sync
.ohita_sync
	cmpi.w	#$4489,(a1)
	bne.s	.otsikko
	addq.w	#2,a1
	bra.s	.ohita_sync
.otsikko
	move.l	(a1)+,d0
	move.l	(a1)+,d1
	and.l	d3,d0
	and.l	d3,d1
	add.l	d0,d0
	or.l	d1,d0
	swap	d0
	andi.w	#$ff00,d0
	cmpi.w	#$ff00,d0
	bne.w	virhe_otsikko2
	swap	d0
	andi.w	#$ff00,d0
	add.w	d0,d0
	move.l	a0,a2
	add.w	d0,a2
	add.l	#40,a1
	move.l	(a1)+,d4
	move.l	(a1)+,d1
	and.l	d3,d4
	and.l	d3,d1
	add.l	d4,d4
	or.l	d1,d4
	moveq	#127,d6
	moveq	#0,d2
.loop
	move.l	$200(a1),d1
	move.l	(a1)+,d0
	eor.l	d0,d2
	eor.l	d1,d2
	and.l	d3,d0
	and.l	d3,d1
	add.l	d0,d0
	or.l	d1,d0
	move.l	d0,(a2)+
	dbf	d6,.loop
	and.l	d3,d2
	cmp.l	d4,d2
	bne.s	virhe_data2
	add.l	#$200,a1
	dbf	d5,.etsi_sync
	add.l	#hae_raita_sylinteri,a0
	move.l	a0,load_ptr
	rts

*----------------------------------------------------------------------------
* What to do with a bad track.  Four new tries, then a red screen for ever.
* Behind every red screen there are three lines that nothing can reach: once
* upon a time the loader skipped the bad track and went on.  The same code is
* here four times: two loaders, two kinds of errors.
*----------------------------------------------------------------------------
virhe_data:
	cmpi.w	#4,retries
	bne.w	virhe_uusi
.punainen
	move.w	#$f00,CUSTOM+COLOR00
	bra.s	.punainen
.ohita_raita
	add.l	#hae_raita_sylinteri,a0		; DEAD CODE: skip it / hypataan yli
	move.l	a0,load_ptr
	bra.w	lue_raita_ok

virhe_uusi:
	addi.w	#1,retries			; try again / yrita uudelleen
	bra.w	lue_raita

virhe_data2:
	cmpi.w	#4,retries
	bne.w	virhe_uusi2
.punainen
	move.w	#$f00,CUSTOM+COLOR00
	bra.s	.punainen
.ohita_raita
	add.l	#hae_raita_sylinteri,a0
	move.l	a0,load_ptr
	bra.w	vanha_lataus_ok

virhe_uusi2:
	addi.w	#1,retries
	bra.w	vanha_lataus_raita

virhe_otsikko:
	cmpi.w	#4,retries
	bne.w	virhe_uusi3
.punainen
	move.w	#$f00,CUSTOM+COLOR00
	bra.s	.punainen
.ohita_raita
	add.l	#hae_raita_sylinteri,a0
	move.l	a0,load_ptr
	bra.w	lue_raita_ok

virhe_uusi3:
	addi.w	#1,retries
	bra.w	lue_raita

virhe_otsikko2:
	cmpi.w	#4,retries
	bne.w	virhe_uusi4
.punainen
	move.w	#$f00,CUSTOM+COLOR00
	bra.s	.punainen
.ohita_raita
	add.l	#hae_raita_sylinteri,a0
	move.l	a0,load_ptr
	bra.w	vanha_lataus_ok

virhe_uusi4:
	addi.w	#1,retries
	bra.w	vanha_lataus_raita

*----------------------------------------------------------------------------
* DEAD CODE: blitter wait and an empty interrupt handler, from the coder's
* standard startup file.  The kernel never uses the blitter.
*----------------------------------------------------------------------------
odota_blit:
	btst.b	#14,CUSTOM+DMACONR
.loop
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop
	rts

tyhja_irq:
	movem.l	d0-d7/a0-a6,-(sp)
	movem.l	(sp)+,d0-d7/a0-a6		; there was something in here once / tassa oli joskus jotain
	move.w	#$20,CUSTOM+INTREQ		; VBL done
	rte
file_table:					; start and end address of every file of this part
	ds.w	200
script_ptr:					; next script command
	dc.l	$00000000
player:						; music player of this part, -1 if none
	dc.l	$00000000
kernel_base:					; base of the extra memory
	dc.l	$00000000
mfm_buffer:					; raw track; it goes on far behind the end of the file
	ds.w	3732
