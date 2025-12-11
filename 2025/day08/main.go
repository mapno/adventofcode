package main

import (
	"bufio"
	"fmt"
	"math"
	"os"
	"sort"
)

func main() {
	f, _ := os.Open("day08/input-0")
	s := bufio.NewScanner(f)

	boxes := [][3]int{}
	for s.Scan() {
		var x, y, z int
		fmt.Sscanf(s.Text(), "%d,%d,%d", &x, &y, &z)
		boxes = append(boxes, [3]int{x, y, z})
	}

	type conn struct {
		a, b int
		d    float64
	}
	conns := []conn{}
	for i := range boxes {
		for j := i + 1; j < len(boxes); j++ {
			conns = append(conns, conn{i, j, math.Sqrt(
				math.Pow(float64(boxes[j][0]-boxes[i][0]), 2) +
					math.Pow(float64(boxes[j][1]-boxes[i][1]), 2) +
					math.Pow(float64(boxes[j][2]-boxes[i][2]), 2))})
		}
	}
	sort.Slice(conns, func(i, j int) bool { return conns[i].d < conns[j].d })

	p := map[int]int{}
	var find func(int) int
	find = func(x int) int {
		if p[x] == 0 {
			p[x] = x
		}
		if p[x] != x {
			p[x] = find(p[x])
		}
		return p[x]
	}

	countComponents := func() int {
		roots := map[int]bool{}
		for i := range boxes {
			roots[find(i)] = true
		}
		return len(roots)
	}

	var lastConn conn
	for _, c := range conns {
		if find(c.a) != find(c.b) {
			p[find(c.a)] = find(c.b)
			lastConn = c
			if countComponents() == 1 {
				break
			}
		}
	}

	fmt.Println(boxes[lastConn.a][0] * boxes[lastConn.b][0])
}
