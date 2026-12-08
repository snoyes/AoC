from sympy import Eq, solve, Symbol, symbols
from sympy.parsing.sympy_parser import parse_expr

equations = []

# Some of the variable names are global keywords in sympy
# Fixed by appending _ to all variable names
with open('day07.txt') as f:
    for line in f:
        lhs, detail = line.strip().split(' is ')
        lhs = lhs + '_'
        if detail.startswith('at '):
            position = map(int, detail[3:].split(','))
            rhs = f'{complex(*position)}'
        elif ' from ' in detail:
            offset, parent = detail.split(' from ')
            offset = complex(*map(int, offset.split(',')))
            rhs = f'{parent}_+{offset}'
        elif detail.startswith('between '):
            a, b = detail.split('between ')[1].split(' and ')
            lhs = f'2*{lhs}'
            rhs = f'({a}_+{b}_)'

        equations.append(Eq(parse_expr(lhs), parse_expr(rhs)))

sol = solve(equations, dict=True)[0]
print(sol[Symbol('SHOVEL_')])
print(sol[Symbol('X_')])
