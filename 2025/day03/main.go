package main

import (
	"bufio"
	"fmt"
	"os"
)

func main() {
	f, _ := os.Open("day03/input-0")
	scanner := bufio.NewScanner(f)

	batteries := make([][]int, 0)
	for scanner.Scan() {
		l := scanner.Text()
		b := make([]int, 0, len(l))
		for _, char := range l {
			b = append(b, int(char-'0'))
		}
		batteries = append(batteries, b)
	}

	part1(batteries)
	part2(batteries)
}

func part1(batteries [][]int) {
	var total int
	for _, b := range batteries {
		total += maxJoltage(b, 2)
	}
	fmt.Println(total)
}

func part2(batteries [][]int) {
	total := 0
	for _, b := range batteries {
		total += maxJoltage(b, 12)
	}
	fmt.Println(total)
}

func maxJoltage(batteries []int, width int) int {
	maxJoltage, maxIdx := 0, -1

	for i := 0; i < width; i++ {
		maxIdx++
		m := batteries[maxIdx]
		offset := width - i - 1
		for j := maxIdx + 1; j < len(batteries)-offset; j++ {
			if batteries[j] > m {
				m = batteries[j]
				maxIdx = j
			}
		}
		maxJoltage = 10*maxJoltage + m
	}

	return maxJoltage
}
