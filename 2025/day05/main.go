package main

import (
	"bufio"
	"fmt"
	"os"
	"sort"
	"strconv"
)

func main() {
	f, _ := os.Open("day05/input-0")
	s := bufio.NewScanner(f)

	fresh := make([][2]int, 0)
	for s.Scan() {
		line := s.Text()
		if line == "" {
			break
		}
		l, r := 0, 0
		_, _ = fmt.Sscanf(line, "%d-%d", &l, &r)
		fresh = append(fresh, [2]int{l, r})
	}
	sort.Slice(fresh, func(i, j int) bool { return fresh[i][0] < fresh[j][0] })

	// Merge overlapping ranges
	dedup := make([][2]int, 0)

	current := fresh[0]
	for i := 1; i < len(fresh); i++ {
		if current[1] >= fresh[i][0] {
			current[1] = max(current[1], fresh[i][1])
		} else {
			dedup = append(dedup, current)
			current = fresh[i]
		}
	}
	dedup = append(dedup, current)

	totalFresh := 0
	for _, d := range dedup {
		totalFresh += d[1] - d[0] + 1
	}

	available := 0
	for s.Scan() {
		n, _ := strconv.Atoi(s.Text())
		for _, r := range dedup {
			if n >= r[0] && n <= r[1] {
				available++
				break
			}
		}
	}
	fmt.Println(available)
	fmt.Println(totalFresh)
}
