"""AES-128 golden model (encrypt only). Column-major state, as in FIPS-197."""

def xtime(a):
    a <<= 1
    return (a ^ 0x11B) & 0xFF if a & 0x100 else a

def gmul(a, b):
    r = 0
    while b:
        if b & 1:
            r ^= a
        a = xtime(a)
        b >>= 1
    return r

def _make_sbox():
    sbox = []
    for x in range(256):
        inv = 0 if x == 0 else next(y for y in range(1, 256) if gmul(x, y) == 1)
        s = inv
        for i in range(1, 5):
            s ^= ((inv << i) | (inv >> (8 - i))) & 0xFF
        sbox.append(s ^ 0x63)
    return sbox

SBOX = _make_sbox()
RCON = [0x01, 0x02, 0x04, 0x08, 0x10, 0x20, 0x40, 0x80, 0x1B, 0x36]

def sub_bytes(s):
    return [SBOX[b] for b in s]

def shift_rows(s):
    # byte index = row + 4*col
    return [s[r + 4 * ((c + r) % 4)] for c in range(4) for r in range(4)]

def mix_columns(s):
    out = []
    for c in range(4):
        a = s[4 * c:4 * c + 4]
        out += [
            gmul(a[0], 2) ^ gmul(a[1], 3) ^ a[2] ^ a[3],
            a[0] ^ gmul(a[1], 2) ^ gmul(a[2], 3) ^ a[3],
            a[0] ^ a[1] ^ gmul(a[2], 2) ^ gmul(a[3], 3),
            gmul(a[0], 3) ^ a[1] ^ a[2] ^ gmul(a[3], 2),
        ]
    return out

def add_round_key(s, k):
    return [a ^ b for a, b in zip(s, k)]

def key_expansion(key):
    w = [list(key[4 * i:4 * i + 4]) for i in range(4)]
    for i in range(4, 44):
        t = w[i - 1][:]
        if i % 4 == 0:
            t = t[1:] + t[:1]                    # RotWord
            t = [SBOX[b] for b in t]             # SubWord
            t[0] ^= RCON[i // 4 - 1]
        w.append([a ^ b for a, b in zip(w[i - 4], t)])
    return [sum(w[4 * r:4 * r + 4], []) for r in range(11)]

def encrypt(pt, key, verbose=False):
    rk = key_expansion(key)
    s = add_round_key(list(pt), rk[0])
    if verbose: print("round 0 :", bytes(s).hex())
    for r in range(1, 10):
        s = add_round_key(mix_columns(shift_rows(sub_bytes(s))), rk[r])
        if verbose: print(f"round {r} :", bytes(s).hex())
    s = add_round_key(shift_rows(sub_bytes(s)), rk[10])
    if verbose: print("round 10:", bytes(s).hex())
    return bytes(s)

if __name__ == "__main__":
    tests = [
        # FIPS-197 Appendix B
        ("2b7e151628aed2a6abf7158809cf4f3c",
         "3243f6a8885a308d313198a2e0370734",
         "3925841d02dc09fbdc118597196a0b32"),
        # FIPS-197 Appendix C.1
        ("000102030405060708090a0b0c0d0e0f",
         "00112233445566778899aabbccddeeff",
         "69c4e0d86a7b0430d8cdb78070b4c55a"),
    ]
    assert SBOX[0x00] == 0x63 and SBOX[0x53] == 0xED
    for key, pt, ct in tests:
        out = encrypt(bytes.fromhex(pt), bytes.fromhex(key), verbose=True).hex()
        print("expected:", ct)
        print("got     :", out, "PASS" if out == ct else "FAIL")
        print()
