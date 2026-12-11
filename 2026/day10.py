from functools import cache
from itertools import pairwise
import networkx as nx
import heapq

regions = []
with open(0) as f:
    data = [paragraph.split('\n') for paragraph in f.read().strip().split('\n\n')]

part1 = 1
for region in data:
    t = 0
    boundaries = [i for i in range(len(region[0])) if all(region[r][i] == '#' for r in range(len(region)))]
    for s, e in pairwise(boundaries):
        section = [line[s:e+1] for line in region]
        g = nx.Graph()
        for r in range(0, len(section)):
            g.add_edges_from(((r, c-1), (r, c)) for c in range(1, len(section[0])))
            if r > 1:
                g.add_edges_from(((r-1, c), (r, c)) for c in range(0, len(section[0])))
        for r, line in enumerate(section):
            for c, cell in enumerate(line):
                if cell == '#':
                    g.remove_node((r, c))
                if cell == '@':
                    start = (r, c)
                if cell == 'S':
                    goal = (r, c)

        path = nx.shortest_path(g, start, goal)
        t += len(path) - 1
    part1 *= t

print(f'{part1=}')

import heapq
@cache
def heuristic(a, b):
    return max(
            abs(a[i] - b[i]) + abs(a[i+1] - b[i+1])
            for i in range(0, len(a), 2)
            )


def astar(blockers, goal):
    start = len(blockers) * (1, 1)
    goal = len(blockers) * goal
    open_set = []

    # Priority queue stores tuples: (f_score, g_score, current_node)
    heapq.heappush(open_set, (0 + heuristic(start, goal), 0, start))
    came_from = {}
    g_score = {start: 0}

    while open_set:
        _, current_g, current = heapq.heappop(open_set)

        # Reconstruct path if goal is reached
        if current == goal:
            path = []
            while current in came_from:
                path.append(current)
                current = came_from[current]
            #path.append(start)
            return path[::-1]

        # Skip outdated entries in the priority queue
        if current_g > g_score.get(current, float('inf')):
            continue

        # Check 4 cardinal neighbors (Up, Down, Left, Right)
        for dx, dy in [(-1, 0), (1, 0), (0, -1), (0, 1)]:
            neighbors = tuple()
            for r in range(len(blockers)):
                block = blockers[r]
                c = current[2*r:2*r+2]
                neighbor = c[0] + dx, c[1] + dy
                if neighbor in block:
                    neighbor = c
                neighbors += neighbor

            tentative_g = current_g + 1
            
            if tentative_g < g_score.get(neighbors, float('inf')):
                came_from[neighbors] = current
                g_score[neighbors] = tentative_g
                f_score = tentative_g + heuristic(neighbors, goal)
                heapq.heappush(open_set, (f_score, tentative_g, neighbors))

    return None  # No path exists

part2 = 1
for region in data:
    boundaries = [i for i in range(len(region[0])) if all(region[r][i] == '#' for r in range(len(region)))]
    numSections = len(boundaries) - 1
    sectionWidth = boundaries[1] - boundaries[0] - 1

    blocks = []
    for s, e in pairwise(boundaries):
        section = [line[s:e+1] for line in region]
        block = set()
        for r, line in enumerate(section):
            for c, cell in enumerate(line):
                if cell == '#':
                    block.add((r, c))
        blocks.append(frozenset(block))
    p = astar(blocks, (len(section) - 2, boundaries[1] - 1) )
    print(len(p))
    part2 *= len(p)

print(f'{part2=}')
