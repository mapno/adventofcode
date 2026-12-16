import re

from z3 import *

def main():
    with open("input-0") as f:
        s = Solver()

        for line in f:
            line = line.strip()
            if not line:
                continue

            words = line.split()

            # print(words)

            if 'at' in words:
                x, y = (int(z) for z in words[3].split(','))
                s.add(Real(f'x_{words[0]}') == x)
                s.add(Real(f'y_{words[0]}') == y)
            elif 'between' in words:
                s.add(2*Real(f'x_{words[0]}') == Real(f'x_{words[3]}') + Real(f'x_{words[5]}'))
                s.add(2*Real(f'y_{words[0]}') == Real(f'y_{words[3]}') + Real(f'y_{words[5]}'))
            elif 'from' in words:
                vx, vy = (int(z) for z in words[2].split(','))
                s.add(Real(f'x_{words[0]}') == Real(f'x_{words[4]}') + vx)
                s.add(Real(f'y_{words[0]}') == Real(f'y_{words[4]}') + vy)

        if s.check() == sat:
            model = s.model()
            # print(model)
            print(f'SHOVEL at {model[Real(f"x_SHOVEL")]},{model[Real(f"y_SHOVEL")]}')
            print(f'X at {model[Real(f"x_X")]},{model[Real(f"y_X")]}')
        else:
            print("No solution found")

if __name__ == "__main__":
    main()