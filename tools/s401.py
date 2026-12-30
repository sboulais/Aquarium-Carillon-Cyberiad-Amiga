#!/usr/bin/env python3
"""StoneCracker 4.01 ("S401") cruncher and decruncher, bit exact.

Two files of the disk are crunched.  This is a re-implementation of the
original cruncher: given the same raw data it writes the same bytes, so the
disk can be rebuilt from the uncrunched sources.

The algorithm is LZRW1 (Ross Williams, 1991) with a better bit coding: a greedy
search with a single candidate per position, found through a hash table of 4096
entries indexed by the next three bytes.  Bytes inside of a match are never
entered in the table.  Two quirks of the original have to be reproduced:

  * a table entry of 0 means "empty": the start of the file is never a source;
  * a match stops one byte before the end of the data.  The very last byte is
    then coded on its own, and if it can be coded as a match the comparison
    runs into whatever was in memory behind the buffer (see --after).

Coding:  0 nnn.. bytes            literals     (nnn: count-1, 3 bits at a time,
         1 00 d10                 3 bytes       111 means that more follows)
         1 01 d11                 4 bytes
         1 10 d12 nnn..           n+3 bytes
         1 11 d8  nnn..           n+3 bytes

usage: s401.py c <raw> <crunched> [--after HEX]
       s401.py d <crunched> <raw>
"""
import struct
import sys


def crunch(raw, after=b""):
    size, d = len(raw), raw + after + b"\xA5"       # a byte that ends every match
    table, out, lit, pos = [0] * 4096, [], [], 0

    def put(value, width):
        out.append(format(value, "0%db" % width))

    def count(n):
        while n >= 7:
            put(7, 3)
            n -= 7
        put(n, 3)

    def flush():
        if lit:
            put(0, 1)
            count(len(lit) - 1)
            for b in lit:
                put(b, 8)
            lit.clear()

    while pos < size:
        n = 0
        if pos + 3 <= len(d):
            h = 40543 * ((d[pos] << 4 ^ d[pos + 1]) << 4 ^ d[pos + 2]) >> 4 & 0xFFF
            src, table[h] = table[h], pos
            if src and pos - src < 4096:
                end = size - 1 if pos < size - 1 else len(d) - 1
                while pos + n < end and d[src + n] == d[pos + n]:
                    n += 1
        if n < 3:
            lit.append(d[pos])
            pos += 1
            continue
        flush()
        dist = pos - src
        put(1, 1)
        if n == 3 and dist < 1024:
            put(dist, 12)
        elif n == 4 and dist < 2048:
            put(1 << 11 | dist, 13)
        elif dist < 256:
            put(3 << 8 | dist, 10)
            count(n - 3)
        else:
            put(2 << 12 | dist, 14)
            count(n - 3)
        pos += n
    flush()
    bits = "".join(out)
    words = len(bits) // 16 + 1                     # an empty last word is written too
    body = int(bits.ljust(words * 16, "0"), 2).to_bytes(words * 2, "big")
    return b"S401" + struct.pack(">II", size, len(body)) + body


def decrunch(p):
    if p[:4] != b"S401":
        raise SystemExit("not a StoneCracker 4.01 file")
    size, length = struct.unpack(">II", p[4:12])
    bits = bin(int.from_bytes(b"\1" + p[12:12 + length], "big"))[3:]
    pos, out = 0, bytearray()

    def get(n):
        nonlocal pos
        pos += n
        return int(bits[pos - n:pos], 2)

    def count():
        n = k = get(3)
        while k == 7:
            k = get(3)
            n += k
        return n

    while len(out) < size:
        if not get(1):
            for _ in range(count() + 1):
                out.append(get(8))
            continue
        kind = get(2)
        dist = get((10, 11, 12, 8)[kind])
        for _ in range(kind + 3 if kind < 2 else count() + 3):
            out.append(out[-dist])
    return bytes(out[:size])


def main(a):
    if len(a) not in (4, 6) or a[1] not in "cd":
        raise SystemExit(__doc__)
    data = open(a[2], "rb").read()
    after = bytes.fromhex(a[5]) if len(a) == 6 and a[4] == "--after" else b""
    out = crunch(data, after) if a[1] == "c" else decrunch(data)
    open(a[3], "wb").write(out)
    print("%s: %d -> %d bytes" % (a[3], len(data), len(out)))


if __name__ == "__main__":
    main(sys.argv)
