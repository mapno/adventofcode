def main():
    with open("input-0") as f:
        max_area = 0
        seats = []

        for line in f:
            parts = line.strip().split(',')
            new_seat = [int(parts[0]), int(parts[1])]

            for seat in seats:
                area = (abs(new_seat[0] - seat[0]) + 1) * (abs(new_seat[1] - seat[1]) + 1)
                max_area = max(max_area, area)

            seats.append(new_seat)

        print(max_area)


if __name__ == "__main__":
    main()