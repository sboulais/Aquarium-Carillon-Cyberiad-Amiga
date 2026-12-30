# Aquarium by Carillon & Cyberiad - rebuild the disk
#
#	make		builds build/aquarium.adf
#	make check	builds it and compares it with the original
#	make clean

VASM	= vasmm68k_mot
VFLAGS	= -devpac -Fbin -quiet -Isrc -I.
S401	= python3 tools/s401.py
MD5	= bb97d42e3fcee99784d3a40e7b47a84d

PART3	= halftone cubes logo credits texts fusion cells spikeball aeroplane \
	  lizard hand runner
BINS	= $(addprefix build/,$(addsuffix .bin,boot kernel_reloc kernel player \
	  head explosion plusminus $(PART3)))
DATA	= $(shell find src/data -type f)
COMMON	= src/custom.i $(DATA) | build

all: build/aquarium.adf

build:
	mkdir -p build

build/%.bin: src/%.s $(COMMON)
	$(VASM) $(VFLAGS) -o $@ $<
build/%.bin: src/part1/%.s $(COMMON)
	$(VASM) $(VFLAGS) -o $@ $<
build/%.bin: src/part2/%.s $(COMMON)
	$(VASM) $(VFLAGS) -o $@ $<
build/%.bin: src/part3/%.s $(COMMON)
	$(VASM) $(VFLAGS) -o $@ $<

# the two crunched files.  The very last byte of the credits depends on what
# was in the memory of the coder behind the file: zeros.
build/explosion.s401: build/explosion.bin tools/s401.py
	$(S401) c $< $@
build/credits.s401: build/credits.bin tools/s401.py
	$(S401) c $< $@ --after 000000000000000000

build/aquarium.adf: src/aquarium.s src/diskmacros.i $(BINS) \
		build/explosion.s401 build/credits.s401
	$(VASM) $(VFLAGS) -o $@ $<

check: build/aquarium.adf
	@test "`md5sum < build/aquarium.adf`" = "$(MD5)  -" \
		&& echo "build/aquarium.adf is identical to the original disk" \
		|| { echo "build/aquarium.adf is DIFFERENT"; exit 1; }

clean:
	rm -rf build

.PHONY: all check clean
.DELETE_ON_ERROR:
