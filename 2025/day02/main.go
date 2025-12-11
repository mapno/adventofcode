package main

import (
	"bufio"
	"bytes"
	"fmt"
	"os"
	"strconv"
	"strings"
)

func main() {
	f, _ := os.Open("day02/input-0")
	s := bufio.NewScanner(f)
	s.Split(splitComma)

	ranges := make([][2]int, 0)
	var l, r int
	for s.Scan() {
		_, _ = fmt.Sscanf(s.Text(), "%d-%d", &l, &r)
		ranges = append(ranges, [2]int{l, r})
	}

	sum1, sum2 := 0, 0
	for _, rng := range ranges {
		for i := rng[0]; i <= rng[1]; i++ {
			s := strconv.Itoa(i)
			if isInvalid(s) {
				sum1 += i
			}
			if isRepeatedSubstring(s) {
				sum2 += i
			}
		}
	}
	fmt.Println(sum1, sum2)

}

func isInvalid(s string) bool {
	l := len(s)
	if l%2 != 0 {
		return false
	}
	for i := 0; i < l/2; i += 1 {
		if s[i] != s[l/2+i] {
			return false
		}
	}
	return true
}

func isRepeatedSubstring(s string) bool {
	n := len(s)
	for length := 1; length <= n/2; length++ {
		if n%length == 0 {
			pattern := s[:length]
			if strings.Repeat(pattern, n/length) == s {
				return true
			}
		}
	}
	return false
}

func splitComma(data []byte, atEOF bool) (advance int, token []byte, err error) {
	if atEOF && len(data) == 0 {
		return 0, nil, nil
	}

	if i := bytes.IndexByte(data, ','); i >= 0 {
		return i + 1, data[0:i], nil
	}

	if atEOF {
		return len(data), data, nil
	}

	return 0, nil, nil
}
