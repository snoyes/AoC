from math import isqrt

seed = input()[len('Seed: '):]
start = int(input()[len('Password start: '):])
length = int(input()[len('Password length: '):])

# Could cache this function, but it's fast enough for the lengths given
def getLetterAtPosition(n, seed):
    if n < len(seed):
        return seed[n]
    m = n - len(seed)
    b = (isqrt(8 * m + 1) + 1) // 2 - 1 # Base of the largest triangular number smaller than m
    t = b * (b + 1) // 2 # The triangular number
    delta = m - t # Distance from that triangular number
    r = 2 * b - delta # Each row of the triangle starts at 2 * t and runs backward
    return getLetterAtPosition(r, seed)

# Adjust the ranges from 1-based to 0-based indexing
print(''.join(getLetterAtPosition(i, seed) for i in range(start - 1, start - 1 + length)))
start += 100000000000000
print(''.join(getLetterAtPosition(i, seed) for i in range(start - 1, start - 1 + length)))
