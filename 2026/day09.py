import sys
sys.setrecursionlimit(100000)
from copy import deepcopy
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

    return grid

T = str.maketrans('F7-|LJ', '┌┐─│└┘')
START=0
def printGrid(grid, START=0):
    print(f"\033[1;1H", flush=True)
    for r in range(START,min(START+50, len(data))):
        for c in range(len(data[0])):
            if len(grid[(r, c)]) == 1:
                cell = next(iter(grid[(r, c)]))
            else:
                cell = '.'
            cell = cell.translate(T)
            print(end=cell)
        print(flush=True)
    print()

def followLoop(grid, r, c, loop):
    if len(grid[(r, c)]) > 1 or '#' in grid[(r, c)]:
        return None

    if (r, c) in loop:
        return loop

    loop.add((r, c))
    if grid[(r, c)] & hasUp and (r-1,c) not in loop: return followLoop(grid, r - 1, c, loop)
    if grid[(r, c)] & hasRight and (r, c+1) not in loop: return followLoop(grid, r, c + 1, loop)
    if grid[(r, c)] & hasDown and (r+1, c) not in loop: return followLoop(grid, r + 1, c, loop)
    if grid[(r, c)] & hasLeft and (r, c-1) not in loop: return followLoop(grid, r, c - 1, loop)
    return loop

def findLoops(grid):
    loops = []
    for (r, c), cell in grid.items():
        if len(cell) > 1 or '#' in cell:
            continue
        if any((r, c) in s for s in loops):
            continue
        loop = followLoop(grid, r, c, set())
        if loop is not None:
            loops.append(loop)
            if len([loop for loop in loops if isinstance(loop, set)]) > 1:
                return loops

    return [len(loop) for loop in loops if isinstance(loop, set)]

COSTS = { '|': 2, '-': 3, 'F': 5, '7': 7, 'L': 11, 'J': 13, }
def calcCost(grid):
    total = 0
    for (r, c), x in grid.items():
        if len(x) > 1 or '#' in x:
            continue
        total += (1 + r + c * 1000) * COSTS[next(iter(x))]
    return total

grid = forceRepairs(grid)
#printGrid(grid)
#print('part 1', calcCost(grid))

def solve(grid, depth=0):
    global START
    check = forceRepairs(grid)
    if check is None:
        return None
    printGrid(grid, START)
    loops = findLoops(check)
    if len(loops) > 1:
        return None
    if len(loops) == 1:
        if loops[0] < neededLength:
            return None
        # solution found
        return check
    for (r, c), cell in check.items():
        if len(cell) == 1 or '#' in cell:
            continue
        START = max(r - 10, 0)
        for option in cell:
            if option in hasLeft and not (check[(r, c-1)] & hasRight): continue
            if option not in hasLeft and not (check[(r, c-1)] - hasRight): continue
            if option in hasRight and not (check[(r, c + 1)] & hasLeft): continue
            if option not in hasRight and not (check[(r, c + 1)] - hasLeft): continue
            if option in hasUp and not (check[(r-1, c)] & hasDown): continue
            if option not in hasUp and not (check[(r-1, c)] - hasDown): continue
            if option in hasDown and not (check[(r+1, c)] & hasUp): continue
            if option not in hasDown and not (check[(r+1, c)] - hasUp): continue
            #print('trying it')
            check[(r, c)] = set(option)
            n = solve(check, depth + 1)
            if n is not None:
                return n

        check[(r, c)] = cell
        return None

grid = solve(grid)
printGrid(grid)
print('part 2', calcCost(grid))
