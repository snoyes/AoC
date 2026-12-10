PRINT_LINES=50
import sys
sys.setrecursionlimit(100000)
with open(0) as f:
    data = f.read().split()

grid = dict()

neededLength = 0
for r, row in enumerate(data):
    grid[(r, -1)] = {'#'}
    grid[(r, len(data[0]))] = {'#'}
    for c, cell in enumerate(row):
        grid[(-1, c)] = {'#'}; grid[(len(data), c)] = {'#'} # wasteful to repeat for every row, but these are small grids, so who cares
        grid[(r, c)] = set('|-F7LJ') if cell == '.' else {cell, }
        neededLength += cell != '#'

universe = set('|-F7LJ')
hasRight = set('-FL')
hasLeft = set('-7J')
hasUp = set('|LJ')
hasDown = set('|F7')

def forceRepairs(grid):
    grid = {k: set(v) for k, v in grid.items() }
    changed = True
    while changed:
        changed = False
        for r in range(len(data)):
            for c in range(len(data[0])):
                if len(grid[(r, c)]) == 1:
                    continue
                allowed = {x for x in grid[(r, c)]}
                if not (grid[(r, c-1)] & hasRight): allowed -= hasLeft
                if not (grid[(r, c-1)] - hasRight): allowed &= hasLeft
                if not (grid[(r, c+1)] & hasLeft): allowed -= hasRight
                if not (grid[(r, c+1)] - hasLeft): allowed &= hasRight
                if not (grid[(r-1, c)] & hasDown): allowed -= hasUp
                if not (grid[(r-1, c)] - hasDown): allowed &= hasUp
                if not (grid[(r+1, c)] & hasUp): allowed -= hasDown
                if not (grid[(r+1, c)] - hasUp): allowed &= hasDown
                if not allowed:
                    return None
                if allowed != grid[(r, c)]:
                    changed = True
                    grid[(r, c)] = allowed
                    if len(allowed) == 1:
                        loop = followLoop(grid, r, c)
                        if loop is not None and len(loop) < neededLength:
                            return None

    return grid

T = str.maketrans('F7-|LJ', '┌┐─│└┘')
START=0
def printGrid(grid, START=0, partial=True):
    m = range(0, len(data))
    if partial:
        m = range(START, min(START+PRINT_LINES, len(data)))

    print(f"\033[1;1H", flush=True)
    for r in m:
        for c in range(len(data[0])):
            if len(grid[(r, c)]) == 1:
                cell = next(iter(grid[(r, c)]))
            else:
                cell = '.'
            cell = cell.translate(T)
            print(end=cell)
        print(flush=True)
    print()

def followLoop(grid, r, c, loop=None):
    if len(grid[(r, c)]) > 1 or '#' in grid[(r, c)]:
        return None

    if loop is None:
        loop = set()

    if (r, c) in loop:
        return loop

    loop.add((r, c))
    if grid[(r, c)] & hasUp and (r-1,c) not in loop: return followLoop(grid, r - 1, c, loop)
    if grid[(r, c)] & hasRight and (r, c+1) not in loop: return followLoop(grid, r, c + 1, loop)
    if grid[(r, c)] & hasDown and (r+1, c) not in loop: return followLoop(grid, r + 1, c, loop)
    if grid[(r, c)] & hasLeft and (r, c-1) not in loop: return followLoop(grid, r, c - 1, loop)
    return loop


COSTS = { '|': 2, '-': 3, 'F': 5, '7': 7, 'L': 11, 'J': 13, }
def calcCost(grid):
    total = 0
    for (r, c), x in grid.items():
        if len(x) > 1 or '#' in x:
            continue
        total += (1 + r + c * 1000) * COSTS[next(iter(x))]
    return total


def forceCheck(grid):
    for r in range(len(data)):
        START = max(min(r - 10, len(data) - PRINT_LINES), 0)
        for c in range(len(data)):
            cell = grid[(r, c)]
            if len(cell) > 1:
                illegal = set()
                for option in cell:
                    grid[r, c] = option
                    printGrid(grid, START)
                    result = forceRepairs(grid)
                    if result is None:
                        illegal.add(option)
                grid[r, c] = cell - illegal
                if illegal:
                    grid = forceRepairs(grid)
    return grid

printGrid(grid)
grid = forceRepairs(grid)
part1 = calcCost(grid)

while any(len(cell) > 1 for cell in grid.values()):
    grid = forceCheck(grid)
printGrid(grid, START, False)
print('part 1', part1)
print('part 2', calcCost(grid))
