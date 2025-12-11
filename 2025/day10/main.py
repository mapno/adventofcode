import re
from z3 import *

def main():
    with open("0.txt") as f:
        total_presses = 0
        for line in f:
            line = line.strip()
            if not line:
                continue

            end_state = []
            for char in re.search(r'\[(.*?)]', line).group(1):
                if char == '.':
                    end_state.append(False)
                elif char == '#':
                    end_state.append(True)

            buttons_raw = re.findall(r'\(([^)]*)\)', line)
            buttons = [[int(x) for x in b.split(',')] for b in buttons_raw]

            joltages_raw = re.findall(r'\{(.*?)}', line)
            joltages = [int(x) for x in joltages_raw[0].split(',')]

            # print(end_state)
            # print(buttons)
            # print(joltages)

            button_presses = [Int(f'button_{i}') for i in range(len(buttons))]

            optimizer = Optimize()

            # buttons can be pressed 0 or 1 times
            for bp in button_presses:
                optimizer.add(bp >= 0)
                # optimizer.add(bp <= 1)

            # Part 1
            # for pos in range(len(end_state)):
            #     toggles = []
            #     for btn_idx, button in enumerate(buttons):
            #         if pos in button:
            #             toggles.append(button_presses[btn_idx])
            #
            #     if toggles:
            #         # Sum of toggles mod 2 should equal end_state[pos]
            #         optimizer.add(Sum(toggles) % 2 == (1 if end_state[pos] else 0))
            #     else:
            #         # If no button affects this position, it must be 0 in end_state
            #         if end_state[pos]:
            #             return None  # Impossible

            # Part 2
            for pos in range(len(joltages)):
                presses_at_pos = []
                for btn_idx, button in enumerate(buttons):
                    if pos in button:
                        presses_at_pos.append(button_presses[btn_idx])

                if presses_at_pos:
                    optimizer.add(Sum(presses_at_pos) == joltages[pos])

            # Minimize total button presses
            optimizer.minimize(Sum(button_presses))

            if optimizer.check() == sat:
                model = optimizer.model()
                result = [model.evaluate(bp).as_long() for bp in button_presses]
                total_presses += sum(result)

        print(total_presses)
        return None


if __name__ == "__main__":
    main()