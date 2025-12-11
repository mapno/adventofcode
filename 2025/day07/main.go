package main

import (
	"bufio"
	"fmt"
	"os"
)

const (
	empty    int8 = -2
	start    int8 = 35
	splitter int8 = 46
)

func main() {
	f, _ := os.Open("day07/input-0")
	s := bufio.NewScanner(f)

	s.Scan()
	txt := s.Text()
	l := len(txt)
	rays := make(map[int]int, l)
	for i, char := range txt {
		if int8(char-48) == start {
			rays[i]++
		}
	}

	splits := 0
	newRays := make(map[int]int, l)
	for s.Scan() {
		for ray, sum := range rays {
			switch int8(s.Text()[ray] - 48) {
			case empty:
				newRays[ray] += sum
			case splitter:
				newRays[ray+1] += sum
				newRays[ray-1] += sum
				splits++
			}
		}
		rays = newRays
		clear(newRays)
	}

	fmt.Println("Part 1:", splits)
	sum := 0
	for _, count := range rays {
		sum += count
	}
	fmt.Println("Part 2:", sum)
}
