def defrag(disk):
    checksum = 0
    pointer = len(disk) - 1
    for i in range(0, len(disk)):
        if disk[i] == -2:
            break
        if disk[i] == -1:
            disk[i] = disk[pointer]
            disk[pointer] = -2
            while disk[pointer] < 0:
                pointer -= 1
        checksum += disk[i] * i
    return checksum

def main():
    with open('test.txt') as f:
        for line in f:
            line = line.strip()

            disk = []
            block = 0
            for char in line:
                for i in range(0, int(char)):
                    if block % 2 == 0:
                        disk.append(int(block/2))
                    else:
                        disk.append(-1)
                block += 1
            print(defrag(disk.copy()))
            print(disk)


if __name__ == "__main__":
    main()