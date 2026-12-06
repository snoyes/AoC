with open(0) as f:
    data = f.read().split()

from collections import defaultdict
net = defaultdict(set)
for line in data:
    a, b = line.split('-')
    a = int(a)
    b = map(int, b.split(','))
    for x in b:
        net[a].add(x)
        net[x].add(a)

corners = {x for x in net if len(net[x]) == 2}
size = int(len(net) ** .5)

grid = [[None] * size for _ in range(2)]

corner = corners.pop()
right, down = net[corner]
net[corner].remove(right)
net[corner].remove(down)
net[right].remove(corner)
net[down].remove(corner)

grid[0][0] = corner
grid[0][1] = right
grid[1][0] = down

for i in range(1, size):
    this = grid[-2][i]
    downleft = grid[-1][i-1]
    intersect = (net[this] & net[downleft]).pop()
    net[this].remove(intersect)
    net[downleft].remove(intersect)
    net[intersect].remove(this)
    net[intersect].remove(downleft)
    grid[-1][i] = intersect
    if i < size - 1:
        right = net[this].pop()
        grid[-2][i+1] = right
        net[right].remove(this)

for row in range(size - 2):
    grid.append([None] * size)
    for i in range(size):
        above = grid[-2][i]
        this = net[above].pop()
        grid[-1][i] = this
        net[this].remove(above)
        if i > 0:
            left = grid[-1][i-1]
            net[left].remove(this)
            net[this].remove(left)

print(grid[size//2][size//2])

locations = {grid[r][c]: [r, c] for r in range(size) for c in range(size)}
start = locations[1]
goal = locations[2026]
if locations[1][0] < locations[2][0]:
    start[0] = size - start[0]
    goal[0] = size - goal[0]
if locations[1][1] > locations[2][1]:
    start[1] = size - start[1]
    goal[1] = size - goal[1]

print(47 + goal[0] - start[0], 30 + goal[1] - start[1])
