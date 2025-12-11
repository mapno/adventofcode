package main

import (
	"bufio"
	"fmt"
	"os"
	"strconv"
	"strings"
)

func main() {
	f, _ := os.Open("day06/input-0")
	scanner := bufio.NewScanner(f)

	var seqs [][]int
	var ops []string
	var strs []string
	for scanner.Scan() {
		l := scanner.Text()
		strs = append(strs, l)
		fields := strings.Fields(l)
		if len(seqs) == 0 { // init seqs
			seqs = make([][]int, len(fields))
			ops = make([]string, len(fields))
		}

		for i, field := range fields {
			num, err := strconv.Atoi(field)
			if err != nil {
				ops[i] = field
			} else {
				seqs[i] = append(seqs[i], num)
			}
		}
	}

	var total int
	for i, seq := range seqs {
		var sum int
		if ops[i] == "*" {
			sum = 1
		}
		for _, num := range seq {
			switch ops[i] {
			case "+":
				sum += num
			case "*":
				sum *= num
			}
		}
		total += sum
	}
	fmt.Println(total)

	maxL := 0
	for _, str := range strs {
		maxL = max(maxL, len(str))
	}
	for i := range strs {
		for j := 0; j < maxL-len(strs[i]); j++ {
			strs[i] += " "
		}
	}

	reverseSeqs := make([][]int, 0)
	nums := make([]int, 0)
	for x := len(strs[0]) - 1; x >= 0; x-- {
		num := 0
		for y := 0; y < len(strs)-1; y++ {
			n := int(strs[y][x] - '0')
			if n == 240 {
				continue
			}
			if num == 0 {
				num = n
				continue
			}
			num *= 10
			num += n
		}
		if num == 0 {
			reverseSeqs = append(reverseSeqs, nums)
			nums = make([]int, 0)
			continue
		}
		nums = append(nums, num)
	}
	reverseSeqs = append(reverseSeqs, nums)

	total = 0
	for i, seq := range reverseSeqs {
		var sum int
		if ops[len(reverseSeqs)-1-i] == "*" {
			sum = 1
		}
		for _, num := range seq {
			switch ops[len(reverseSeqs)-1-i] {
			case "+":
				sum += num
			case "*":
				sum *= num
			}
		}
		total += sum
	}
	fmt.Println(total)
}
