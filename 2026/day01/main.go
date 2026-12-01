package main

import (
	"bufio"
	"fmt"
	"os"
	"sort"
	"strconv"
)

func main() {
	f, err := os.Open("day01/input-test")
	if err != nil {
		panic(err)
	}
	defer func() { _ = f.Close() }()

	freqs := make(map[int]int)
	s := bufio.NewScanner(f)
	for s.Scan() {
		n, err := strconv.Atoi(s.Text())
		if err != nil {
			panic(err)
		}
		freqs[n]++
	}

	nums := make([]int, 0, len(freqs))
	for k := range freqs {
		nums = append(nums, k)
	}

	sort.SliceStable(nums, func(i, j int) bool {
		return freqs[nums[i]] > freqs[nums[j]]
	})

	highest, lowest := 1, 1
	for i := range 3 {
		highest *= nums[i]
		lowest *= nums[len(nums)-1-i]
	}
	fmt.Println(highest, lowest)
}
