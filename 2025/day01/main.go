package main

import (
	"bufio"
	"fmt"
	"os"
	"strconv"
)

func main() {
	f, err := os.Open("day01/input-0")
	if err != nil {
		panic(err)
	}
	defer func() { _ = f.Close() }()

	inst := make([]string, 0)

	s := bufio.NewScanner(f)
	var str string
	for s.Scan() {
		_, _ = fmt.Sscanf(s.Text(), "%s", &str)
		inst = append(inst, str)
	}
	solve(inst)
}

func solve(inst []string) {
	pos, count1, count2 := 50, 0, 0
	for _, str := range inst {
		n, _ := strconv.Atoi(str[1:])
		for i := 0; i < n; i++ {
			switch str[0] {
			case 'L':
				pos--
			case 'R':
				pos++
			}
			pos = ((pos % 100) + 100) % 100
			if pos == 0 {
				count2++
			}
		}
		if pos == 0 {
			count1++
		}
	}
	fmt.Println(count1, count2)
}
