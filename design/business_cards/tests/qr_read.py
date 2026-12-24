"""Read back the one QR code on a rendered page, for the tests.

A small decoder for clean renders, not for photographs: it finds the code by the page's leftmost
ink, which is the code's own edge, samples each module at its centre, and reads the data codewords
without correcting errors. It reads any version and error correction level M, the level the cards
kit draws.
"""

import numpy as np
from PIL import Image

# (EC codewords per block, [(blocks, data codewords per block), ...]) at level M, by version.
BLOCKS_M = {
    1: (10, [(1, 16)]), 2: (16, [(1, 28)]), 3: (26, [(1, 44)]), 4: (18, [(2, 32)]),
    5: (24, [(2, 43)]), 6: (16, [(4, 27)]), 7: (18, [(4, 31)]), 8: (22, [(2, 38), (2, 39)]),
    9: (22, [(3, 36), (2, 37)]), 10: (26, [(4, 43), (1, 44)]), 11: (30, [(1, 50), (4, 51)]),
    12: (22, [(6, 36), (2, 37)]), 13: (22, [(8, 37), (1, 38)]), 14: (24, [(4, 40), (5, 41)]),
    15: (24, [(5, 41), (5, 42)]), 16: (28, [(7, 45), (3, 46)]), 17: (28, [(10, 46), (1, 47)]),
    18: (26, [(9, 43), (4, 44)]), 19: (26, [(3, 44), (11, 45)]), 20: (26, [(3, 41), (13, 42)]),
    21: (26, [(17, 42)]), 22: (28, [(17, 46)]), 23: (28, [(4, 47), (14, 48)]),
    24: (28, [(6, 45), (14, 46)]), 25: (28, [(8, 47), (13, 48)]),
}

MASKS = [
    lambda x, y: (x + y) % 2 == 0,
    lambda x, y: y % 2 == 0,
    lambda x, y: x % 3 == 0,
    lambda x, y: (x + y) % 3 == 0,
    lambda x, y: (x // 3 + y // 2) % 2 == 0,
    lambda x, y: x * y % 2 + x * y % 3 == 0,
    lambda x, y: (x * y % 2 + x * y % 3) % 2 == 0,
    lambda x, y: ((x + y) % 2 + x * y % 3) % 2 == 0,
]

LEVELS = {1: "L", 0: "M", 3: "Q", 2: "H"}


def format_codes():
    codes = {}
    for level in range(4):
        for mask in range(8):
            data = level << 3 | mask
            rem = data
            for _ in range(10):
                rem = (rem << 1) ^ ((rem >> 9) * 0x537)
            codes[(data << 10 | rem) ^ 0x5412] = (LEVELS[level], mask)
    return codes


def alignment_positions(version):
    if version == 1:
        return []
    count = version // 7 + 2
    size = version * 4 + 17
    step = 26 if version == 32 else -(-(version * 4 + 4) // (count * 2 - 2)) * 2
    return [6] + sorted(size - 7 - i * step for i in range(count - 1))


def function_modules(version):
    size = version * 4 + 17
    used = np.zeros((size, size), dtype=bool)
    used[:9, :9] = True
    used[:9, size - 8:] = True
    used[size - 8:, :9] = True
    used[6, :] = True
    used[:, 6] = True
    positions = alignment_positions(version)
    last = len(positions) - 1
    for i, cy in enumerate(positions):
        for j, cx in enumerate(positions):
            if (i, j) in ((0, 0), (0, last), (last, 0)):
                continue
            used[cy - 2:cy + 3, cx - 2:cx + 3] = True
    if version >= 7:
        used[size - 11:size - 8, :6] = True
        used[:6, size - 11:size - 8] = True
    return used


def sample(path):
    image = np.asarray(Image.open(path).convert("L")) < 128
    edge = np.where(image.any(axis=0))[0][0]
    top = np.where(image[:, edge + 2])[0][0]
    line = np.where(image[top + 2])[0]
    left, right = line[0], line[-1]
    run = 0
    while image[top + 2, left + run]:
        run += 1
    width = right - left + 1
    modules = 4 * round((width / (run / 7) - 17) / 4) + 17
    pitch = width / modules
    grid = np.zeros((modules, modules), dtype=bool)
    for y in range(modules):
        for x in range(modules):
            grid[y, x] = image[int(top + (y + 0.5) * pitch), int(left + (x + 0.5) * pitch)]
    return grid


def read_format(grid):
    size = grid.shape[0]
    bits = 0
    spots = [(8, i) for i in range(6)] + [(8, 7), (8, 8), (7, 8)] + [(14 - i, 8) for i in range(9, 15)]
    for i, (x, y) in enumerate(spots):
        bits |= int(grid[y, x]) << i
    codes = format_codes()
    best = min(codes, key=lambda code: bin(code ^ bits).count("1"))
    if bin(best ^ bits).count("1") > 3:
        raise ValueError("unreadable format bits")
    return codes[best]


def codewords(grid, version, mask):
    size = grid.shape[0]
    used = function_modules(version)
    bits = []
    right = size - 1
    while right >= 1:
        if right == 6:
            right = 5
        for vertical in range(size):
            for j in range(2):
                x = right - j
                upward = ((right + 1) & 2) == 0
                y = size - 1 - vertical if upward else vertical
                if not used[y, x]:
                    bits.append(int(grid[y, x]) ^ int(MASKS[mask](x, y)))
        right -= 2
    total = len(bits) // 8
    return [int("".join(map(str, bits[i * 8:i * 8 + 8])), 2) for i in range(total)]


def data_codewords(words, version):
    ec, groups = BLOCKS_M[version]
    lengths = [length for count, length in groups for _ in range(count)]
    if sum(lengths) + ec * len(lengths) != len(words):
        raise ValueError("the block table does not match the code")
    blocks = [[] for _ in lengths]
    i = 0
    for k in range(max(lengths)):
        for b, length in enumerate(lengths):
            if k < length:
                blocks[b].append(words[i])
                i += 1
    return [word for block in blocks for word in block]


ALNUM = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ $%*+-./:"


def segments(data, version):
    bits = "".join(f"{word:08b}" for word in data)
    at = 0
    out = bytearray()

    def take(n):
        nonlocal at
        value = int(bits[at:at + n], 2)
        at += n
        return value

    while at + 4 <= len(bits):
        mode = take(4)
        if mode == 0:
            break
        if mode == 0b0111:
            take(8)
            continue
        if mode == 0b0100:
            count = take(8 if version < 10 else 16)
            out += bytes(take(8) for _ in range(count))
        elif mode == 0b0001:
            count = take(10 if version < 10 else 12 if version < 27 else 14)
            digits = ""
            while len(digits) + 3 <= count:
                digits += f"{take(10):03d}"
            rest = count - len(digits)
            if rest:
                digits += f"{take(4 if rest == 1 else 7):0{rest}d}"
            out += digits.encode()
        elif mode == 0b0010:
            count = take(9 if version < 10 else 11 if version < 27 else 13)
            chars = ""
            while len(chars) + 2 <= count:
                pair = take(11)
                chars += ALNUM[pair // 45] + ALNUM[pair % 45]
            if count % 2:
                chars += ALNUM[take(6)]
            out += chars.encode()
        else:
            raise ValueError(f"mode {mode:04b} is not read here")
    return bytes(out)


def read_qr(path):
    """The bytes of the QR code on the page at `path`, and nothing else on the page above it."""
    grid = sample(path)
    version = (grid.shape[0] - 17) // 4
    level, mask = read_format(grid)
    if level != "M":
        raise ValueError(f"level {level} is not read here")
    return segments(data_codewords(codewords(grid, version, mask), version), version)


def version_of(path):
    return (sample(path).shape[0] - 17) // 4


if __name__ == "__main__":
    import sys

    for page in sys.argv[1:]:
        print(page, f"version {version_of(page)}")
        print(read_qr(page).decode("utf-8"))
