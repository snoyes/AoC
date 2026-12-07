from collections import defaultdict

net = defaultdict(set)

with open(0) as f:
    for line in f:
        a, b = line.strip().split('-')
        a = int(a)
        b = map(int, b.split(','))
        for x in b:
            net[a].add(x)
            net[x].add(a)

size = int(len(net) ** .5)

grid = [[None] * size for _ in range(size)]

# Pick any corner to begin
grid[0][0] = next(x for x in net if len(net[x]) == 2)
placed = {grid[0][0],}

# Top edge is composed of edge/corner pieces, which have only 2 or 3 neighbors
for i in range(1, size):
    grid[0][i] = next(x for x in net[grid[0][i-1]] - placed if len(net[x]) < 4)
    placed.add(grid[0][i])

# Remainder of rows are made of the only remaining unplaced neighbor of the row above
for row in range(1, size):
    for col in range(size):
        grid[row][col] = (net[grid[row-1][col]] - placed).pop()
        placed.add(grid[row][col])

# No need to orient the whole grid, just a few key locations
# Don't even need 3, but included just as an extra sanity check
locations = {grid[r][c]: [r, c] for r in range(size) for c in range(size) if grid[r][c] in (1, 2, 3, 2026)}
# Rotate until 2 is proper distance above 1
while locations[1][0] - locations[2][0] != 47 - 29:
    locations = {k: (v[1], -v[0]) for k, v in locations.items()}
# Horizontal flip if necessary
if locations[1][1] > locations[2][1]:
    locations = {k: (-v[0], v[1]) for k, v in locations.items()}
# Translate so node 1 is at (47, 30)
locations = {k: (v[0] + 47 - locations[1][0], v[1] + 30 - locations[1][1]) for k, v in locations.items()}

assert locations[1] == (47, 30)
assert locations[2] == (29, 59)
assert locations[3] == (56, 35)

print(grid[size//2][size//2])
print(locations[2026])
