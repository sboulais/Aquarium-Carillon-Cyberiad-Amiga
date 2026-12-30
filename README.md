# Aquarium, by Carillon & Cyberiad: reconstructed source code

68000 source of the Amiga (OCS) trackmo *Aquarium*, rebuilt from the disk image.
It assembles with **vasm** in Devpac mode, and the result is the original disk,
**byte for byte**:

```
$ make check
build/aquarium.adf is identical to the original disk
```

`901120 bytes, MD5 bb97d42e3fcee99784d3a40e7b47a84d`

## Contents

1. [Building](#building)
2. [What is original here, and what is not](#what-is-original-here-and-what-is-not)
3. [How the demo works](#how-the-demo-works)
4. [The effects and their tricks](#the-effects-and-their-tricks)
5. [General tricks](#general-tricks)
6. [Hidden routines and dead code](#hidden-routines-and-dead-code)
7. [Bugs](#bugs)
8. [Forgotten files on the disk](#forgotten-files-on-the-disk)

## Building

You need `vasmm68k_mot`, `make` and Python 3 (standard library only).

| Command | Result |
|---|---|
| `make` | `build/aquarium.adf` |
| `make check` | builds, then compares the MD5 with the original disk |
| `make clean` | removes `build/` |

Every program is assembled separately at its own address with
`vasmm68k_mot -devpac -Fbin`. Two of them are then crunched with
`tools/s401.py`, and `src/aquarium.s` puts the pieces together. The original
`Aquarium.adf` is **not** needed for the build. All offsets in the file tables
come from labels, but the tracks of a part must still add up: if an effect
changes size, adjust the leftover data at the end of its part.

| File | Contents |
|---|---|
| `src/aquarium.s` | the disk: headers, scripts, file order, leftovers |
| `src/diskmacros.i` | part header and script language as macros |
| `src/custom.i` | hardware registers |
| `src/boot.s`, `kernel_reloc.s`, `kernel.s` | bootblock, relocator, kernel |
| `src/player.s` | The Player 5.0A |
| `src/part1/`, `part2/`, `part3/` | one source per effect |
| `src/data/` | pictures, fonts, songs, leftovers (raw bytes) |
| `tools/s401.py` | StoneCracker 4.01 cruncher and decruncher, bit exact |

## What is original here, and what is not

The code, the data and their order are original. The machine code says nothing
about names and comments, so **all labels, comments and file names are mine**,
written in the mix of English and Finnish that a Finnish coder might have used.
Finnish words are written without umlauts (`a`, `o` for `ä`, `ö`), as was usual
in sources of the time. `(sic)` marks something strange that really is in the
original. Remarks about *why* something was done are interpretation.

**About the author.** The credits on the disk are: *code* **Fraction**, *gfx + sfx*
**Dean**, *explosion* **Drifter**; thanks to Konnu, Wedge, Golem, Tsunami, Prime
Premium and Janne Kuusinen; "lyrics by Prime". The name *Slammer* is not there,
neither as text nor in the credit pictures, so this document credits the code to
Fraction. The music replayer is by Jarno Paananen (Guru / Sahara Surfers).

## How the demo works

### Disk

There is no file system. The disk is read as raw tracks (one side = 11 sectors
= 5632 bytes).

| Tracks | Offset | Contents |
|---|---|---|
| 0-1 | `$00000` | bootblock, relocator, kernel |
| 2-15 | `$02C00` | part 1: the head |
| 16-41 | `$16000` | part 2: plus/minus, explosion |
| 42-125 | `$39C00` | part 3: everything else |
| 126-159 | `$AD400` | never read, see [below](#forgotten-files-on-the-disk) |

### Boot

1. The bootblock reads the kernel to `$30000` with `trackdisk.device`, turns the
   motor off and shuts down the system.
2. It looks for 512 KB of extra memory: chip memory above `$80000`, or anything
   that remembers a value between `$200000` and `$EFFFFF`. Without it, the machine
   is reset through the ROM.
3. The relocator moves both stacks to the extra memory, using `trap #0` to get
   into supervisor mode for a moment, and copies the kernel to `$1000`. From here
   the demo runs in **user mode**.

### Kernel and script language

The kernel loads a *part* to the extra memory, exactly as it is on the disk, and
runs its script. Commands are four readable letters followed by long words:

| Command | Meaning |
|---|---|
| `move` n, address | copy file n |
| `\0stc` n, address | decrunch file n (StoneCracker 4.01) |
| `play` address | start a song |
| `stop` | stop the song |
| `paus` n | wait n frames |
| `hypp` address | *hyppää* ("jump"): call an effect |
| `hyp2` address | call an effect through a pointer |

`hyp2` lets one file have several entry points: the text file has nine. The
script only knows the pointer table, so routines can move freely.

Each part ends with the first track and length of the next one, so parts are
chained and loaded one after the other. **This hides the loading**: part 1 ends
by returning with its picture still on the screen, and part 2 loads behind it.

Part 2 has only preparation in its script. It decrunches the explosion and puts
the +/- effect and its song in place, then part 3 is loaded while they wait in
chip memory. Part 3's script then starts them.

The trackloader drives the hardware directly, decodes MFM with the CPU, checks
the data checksums, and tries a bad track again four times before it stops at a
red screen.

### Memory

| Address | Contents |
|---|---|
| `$001000` | kernel and MFM track buffer |
| `$006000`, `$008000` | songs |
| `$012000`, `$019000`, `$024000` | +/-, head, explosion |
| `$029000` | all the effects of part 3 |
| extra 512 KB | the part as loaded, player, stacks at the top |

### Order of the show

| # | Source | On the screen |
|---|---|---|
| 1 | `part1/head.s` | title, head with tentacles, bubbles |
| 2 | `part2/plusminus.s` | plus and minus balls |
| 3 | `part2/explosion.s` | explosion |
| 4 | `part3/lizard.s` | lizard, falls to pieces that become C N C D |
| 5 | `part3/texts.s` | "design my ass!" |
| 6 | `part3/hand.s` | hand |
| 7 | `part3/halftone.s` | turning head made of dots |
| 8 | `part3/spikeball.s` | spiky ball |
| 9 | `part3/halftone.s` | opening flower made of dots |
| 10 | `part3/aeroplane.s` | aeroplane |
| 11 | `part3/fusion.s` | FUSION, waving letters |
| 12 | `part3/cells.s` | red cells melt together and divide |
| 13 | `part3/texts.s` | "exercising in time and space" |
| 14 | `part3/runner.s`, `texts.s` | running man, "surr! hopp! nax! rai!", running man again |
| 15 | `part3/texts.s` | "hypothesis:" |
| 16 | `part3/logo.s` | "contrary to popular belief we are 5 times better than Melon", "proof:", CN&CO logo with mirror balls |
| 17 | `part3/cubes.s` | cube, broken glass, THE END |
| 18 | `part3/credits.s` | credits, for ever |

## The effects and their tricks

### Head and bubbles

* The copper cuts the screen in three. Only the top and the bottom are double
  buffered. Bubbles are never visible on the face, so the middle always shows the
  original picture and costs nothing.
* Bubbles are drawn first, and the head is pasted **over** them with a mask made
  of all five planes OR'ed together. No sorting, no sprites.
* The planes are interleaved, so one blit does five planes.

### Morph engine: plus/minus, lizard, hand, spiky ball, aeroplane, cells, runner

Seven effects are copies of one source, each a little different.

* A shape is a list of points. Before the show, both shapes of a morph get the
  same number of points; the missing ones are spread along the lines.
* Some points are **key points**: key n of one shape always becomes key n of the
  other. That is why the shapes change naturally and do not crumple.
* All frames between two shapes are calculated in advance. A frame is then only
  rotate, perspective, draw lines, fill.
* Only the bounding box is cleared and filled.
* The sign on a ball and the hand in its square are **holes**: the lines are XOR'ed
  into the same bitplane, and the area filler does the rest.

### Lizard: motion blur with binary counters

Every pixel is a 5 bit counter, spread over five bitplanes. A ring buffer holds
the last 14 drawings (one plane each). In every frame:

1. draw the new picture in one plane,
2. **add** it to the counters with the blitter: `carry = plane AND new`,
   `plane = plane XOR new`, for all five planes,
3. **subtract** an old picture the same way.

The counter then tells in how many recent pictures the pixel was set, and the
palette is a plain ramp. A longer blur would need more memory, but not more time.

### Halftone head and flower

* Pictures of 64 x 32 or 64 x 43 dots, 8 sizes of dots. A dot is exactly one byte
  wide in hires, so it is drawn with `move.b`, by one of 8 routines.
* The pictures are changed to brightness values and then to **differences** between
  neighbour pictures, already multiplied by 16 so they are table offsets.
* The table splits a difference into 3 or 5 steps: 7 = 2+3+2, 2 = 1+0+1. The sum is
  always exact, so only small whole numbers are ever added and no error grows.
* It runs at 12.5 steps per second and still looks smooth.

### FUSION: a sine wave for every pixel column

* Each column has its own height, but the blitter copies **4 columns at a time**.
  Between 4 neighbour columns a smooth curve makes only a few combinations of
  steps: 37 were needed, and these need only 17 different "bent" pictures of each
  letter. They are drawn in advance, one column at a time.
* The right picture is found with three subtractions and a table with precalculated
  weights, without a multiplication.
* **The blitter as a calculator.** The heights are a sum of two sines. One is copied
  by the blitter and one added by the CPU; then a single blit with mask `$ff00` and
  a shift of 6 divides 352 values and makes them ready table offsets.
* A letter is 32 pixels wide and stored as two halves: capital and small letter.
  The text is typed as `FfUuSsIiOoNn`.
* The screen is cleared from both ends at once: blitter from the start, CPU with
  `movem.l` and 13 registers from the end.

### Red cells

* Two circles never really melt. At the right moment two objects are replaced by
  one shape which looks like two circles, and that one is morphed.
* The wall of "carillon & cyberiad" is drawn once on the other bitplane. Each row
  starts 8 pixels further on.

### Logo with mirror balls

The reflections of the logo in the balls depend on where each ball is.

* The logo is scaled to 18 heights, and each is stored with 16 shifts, so any
  column can be copied without shifting.
* For each of 128 y positions there is a list of 64 columns with start and height,
  made by rotating a half circle in 3D. The height of the ball selects the list, and
  its x position moves the logo inside the ball.
* One reflection is 64 blits, one pixel wide, fully unrolled (9 KB of code for
  three). Three balls are updated per frame, in turns.
* Dual playfield, and two of the balls are sprites (four sprites each).

### Cube behind broken glass

* A picture with three colours tells which *sort* of glass every pixel is, and is
  changed to three masks. The cube is drawn on a hidden screen and copied through
  each mask from a different line (5 lines, 10 lines, no shift). Three blits give the
  bent light.
* **Free lighting.** The test for hidden sides gives a cross product, which is the
  size of the side on the screen. A side facing us is big, so this number also
  gives its brightness.
* Opposite sides share a colour, because only one of them can be visible.
* When the cube hits the camera, the hidden side test is turned off and all sides
  are red: we are "inside".

### Explosion

Sixteen full-screen pictures in 16 colours, 364 KB, crunched to 119 KB. Empty lines
are not stored; the copper list is changed to show each picture at its place. Nothing
is drawn, only pointers change. The effect plays its own sound module.

### Credits

* The nerve cells grow like this: take a random pixel; if it belongs to the picture
  of the cells and one of its neighbours is alive, it lives too. 120 tries per frame.
* The random number has no variable: it is kept **in the operand of the instruction
  that loads it** (`move.l #x,d0`), and mixed with the position of the beam.
* 8 routines, one for each bit of a byte, so no bit number is calculated.
* The shadow of the text is the same picture shifted by the blitter to another plane.

## General tricks

* **Music without calls.** The player runs from a CIA-B timer interrupt (level 6).
  Effects never call it and can be as slow as they want. The trackloader uses the same
  timer, so there is no music while a part loads.
* The wave tables of `fusion.s` are written twice, one after the other, so a pointer never
  needs a test for the end in the middle of a loop.
* A sine table with 5/4 periods is sine and cosine in one.
* *Blitter nasty* is turned off while the CPU calculates and on when it only waits.
* The code reads `DMACONR` once before testing it, for the bug of the old Agnus.
* The decruncher's colour flash was switched off by changing its address to the
  no-op register `$DFF1FE`, which leaves the code size unchanged.
* StoneCracker 4.01 turned out to use the LZRW1 method with other bit codes.
  `tools/s401.py` repeats its hash table, including two small quirks, to get the same
  bytes.

## Hidden routines and dead code

None of this can run in the finished demo. It is marked `DEAD CODE` or `DEAD DATA`
in the sources.

| Where | What |
|---|---|
| `kernel.s` | a complete older trackloader with its own MFM decoder. Its loop ends with a branch to the **new** loader |
| `kernel.s` | after each of the four red screens: code to skip the bad track and go on |
| `kernel.s` | a clean exit; blitter wait and an empty VBL interrupt from a standard startup file |
| all effects | the same reset routine behind the `rts`; "graphics.library" or "dos.library" that nobody opens |
| `explosion.s` | test loop: right mouse button plays it again, left one exits |
| morph effects | loop until the left mouse button, from when each effect was a program of its own; blitter copy; full screen fill |
| `spikeball.s` | a second morph (to a plain ball) that is never shown |
| `aeroplane.s`, `hand.s`, `runner.s` | all morph frames are calculated, only the first shape is shown |
| `cubes.s` | an older rotation routine: three angles one by one, 12 multiplications per point instead of 9 |
| `cubes.s` | `BLTCON` tables for a cookie cut object that was left out; three delay routines |
| `fusion.s` | an older letter table with one pointer per letter; a restart of the text |
| `fusion.s` | second entry point: a second wave text with a rude Finnish joke. It works, but the script never calls it |
| `logo.s` | a **sixth ball**: position and reflection are calculated, but it is never drawn |
| `credits.s` | first version of the growth with 4 neighbours, 16 routines; a pixel "eater"; a clean exit |
| `lizard.s` | movement curves that are not used here (`cells.s` uses the same ones) |
| `head.s` | clearing of the whole screen; skipping of a bubble |

The end of the script is dead, too. The credits never return, so the last `stop`
is never reached, and neither is the "next part": track 58, where there is no part.

## Bugs

* Morph effects: the y position of an object is added to x. It is always 0, so nobody
  saw it. The lizard has it right.
* `fusion.s`: a register is not cleared and still holds `$8000`, but it is multiplied
  by 6, and `$8000 * 6` is 0 in 16 bits. Pure luck.
* `fusion.s`: a test for the end of a table can never be true.
* `cubes.s`: the line routine writes to `d5` instead of `d6` in one octant. That
  octant is never used.
* The clear routine clears one 8 KB block a second time with the CPU, wherever it was copied.
* The kernel reads the first track of part 1 twice.
* If the disk is taken out, a colour bar is shown for ever, even when it is put back.
* Part 2's header says 26 tracks, part 1 asks for 25. Only leftovers are missed.
* The bootblock ends with a lonely `$000003F2`: `HUNK_END`, from the executable it was
  cut out of.

## Forgotten files on the disk

The parts were written as whole tracks, so whatever was in memory behind the last
file came along. All of it is in `src/data/disk/`.

| Offset | Bytes | File | What it is |
|---|---|---|---|
| `$14D58` | 4776 | `leftover_part1.raw` | compiled C code, calls to `$25xxxx` and `$26xxxx` |
| `$38108` | 6904 | `leftover_part2.raw` | more of it, with the string `sysiclass` |
| `$AA648` | 11704 | `leftover_part3.raw` | samples: exactly bytes `$4940`-`$76F7` of the ending song |
| `$AD400` | 191488 | `leftover_track0.raw` | 34 identical tracks, see below |

**Parts 1 and 2: a Kickstart in RAM?** `sysiclass` is a class name of Intuition 2.0,
and the code calls absolute addresses between `$250000` and `$27FFFF`. Most likely this is
a piece of the Intuition library from a Kickstart 2.0 loaded at `$200000`. That is a
deduction, not a proof.

**Tracks 126-159: a piece of another disk.** Sectors 0 and 1 are filled with
`(W)XCOPY`, the signature of the X-Copy program, which also wrote over the first 8 bytes
of sector 2. But sectors 2-10 are real AmigaDOS (OFS) blocks: seven of the eight data blocks
still have correct checksums, and sector 7 is a file extension block. It says:

* its own block number is 7: this is **track 0 of some other disk**;
* the file's header is block 1692, and its next extension is block 80, so the file
  has more than 144 data blocks (over 70 KB);
* these are its data blocks 68 to 75.

The contents are samples of the ending song. As the file is bigger than the packed song
on this disk (59 KB), it is probably the **original, unpacked module**. The name of the file
is not there: it was in block 1692.

The texts in the credits include postal addresses. They are in the picture data
(`src/data/part3/credits.raw`), as in the original, but are not repeated here.
