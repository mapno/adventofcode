package main

import (
	"bufio"
	"fmt"
	"os"
)

var (
	cache = map[[2]int]bool{}
)

func abs(x int) int {
	if x < 0 {
		return -x
	}
	return x
}

func main() {
	f, _ := os.Open("day09/input-0")
	s := bufio.NewScanner(f)

	maxArea := 0
	seats := make([][2]int, 0)
	for s.Scan() {
		newSeat := [2]int{}
		fmt.Sscanf(s.Text(), "%d,%d", &newSeat[0], &newSeat[1])
		for _, seat := range seats {
			maxArea = max(maxArea, (abs(newSeat[0]-seat[0])+1)*(abs(newSeat[1]-seat[1])+1))
		}
		seats = append(seats, newSeat)
	}
	fmt.Println(maxArea)

	maxArea = 0
	n := len(seats)
	for i := 0; i < n; i++ {
		for j := i + 1; j < n; j++ {
			v1, v2 := seats[i], seats[j]
			vv1, vv2, vv3, vv4 := [2]int{v1[0], v1[1]}, [2]int{v2[0], v1[1]}, [2]int{v2[0], v2[1]}, [2]int{v1[0], v2[1]}
			if checkEdgeInside(vv1, vv2, seats) &&
				checkEdgeInside(vv2, vv3, seats) &&
				checkEdgeInside(vv3, vv4, seats) &&
				checkEdgeInside(vv4, vv1, seats) {
				area := (abs(v1[0]-v2[0]) + 1) * (abs(v1[1]-v2[1]) + 1)
				maxArea = max(maxArea, area)
			}
		}
	}
	fmt.Println(maxArea)
}

func isOnEdge(point, v1, v2 [2]int) bool {
	px, py := point[0], point[1]
	x1, y1 := v1[0], v1[1]
	x2, y2 := v2[0], v2[1]

	// Check if point is in bounding box
	if px < min(x1, x2) || px > max(x1, x2) ||
		py < min(y1, y2) || py > max(y1, y2) {
		return false
	}

	// Check collinearity: cross product = 0
	cross := (px-x1)*(y2-y1) - (py-y1)*(x2-x1)
	return cross == 0
}

func intersects(point, vertex1, vertex2 [2]int) bool {
	px, py := point[0], point[1]
	x1, y1 := vertex1[0], vertex1[1]
	x2, y2 := vertex2[0], vertex2[1]

	if y1 <= y2 {
		if py < y1 || py >= y2 {
			return false
		}
	} else {
		if py < y2 || py >= y1 {
			return false
		}
	}

	// Calculate X coordinate where edge crosses the horizontal line at py
	// Using line equation: x = x1 + (py - y1) * (x2 - x1) / (y2 - y1)
	if y1 != y2 {
		xIntersect := x1 + (py-y1)*(x2-x1)/(y2-y1)
		return px < xIntersect // ray goes right, so check if crossing is to the right
	}

	return false // horizontal edge, ignore
}

func isInside(point [2]int, polygon [][2]int) bool {
	if cached, ok := cache[point]; ok {
		return cached
	}
	for _, vertex := range polygon {
		if point[0] == vertex[0] && point[1] == vertex[1] {
			cache[point] = true
			return true // vertices are "inside"
		}
	}

	for i := 0; i < len(polygon); i++ {
		if isOnEdge(point, polygon[i], polygon[(i+1)%len(polygon)]) {
			cache[point] = true
			return true // edges are "inside"
		}
	}

	count := 0
	n := len(polygon)

	for i := 0; i < n; i++ {
		vertex1 := polygon[i]
		vertex2 := polygon[(i+1)%n]

		if intersects(point, vertex1, vertex2) {
			count++
		}
	}

	inside := count%2 == 1
	cache[point] = inside
	return inside
}

func checkEdgeInside(v1, v2 [2]int, polygon [][2]int) bool {
	x1, x2 := min(v1[0], v2[0]), max(v1[0], v2[0])
	y1, y2 := min(v1[1], v2[1]), max(v1[1], v2[1])
	if x1 == x2 {
		for i := y1; i <= y2; i++ {
			if !isInside([2]int{x1, i}, polygon) {
				return false
			}
		}
	}
	if y1 == y2 {
		for i := x1; i <= x2; i++ {
			if !isInside([2]int{i, y1}, polygon) {
				return false
			}
		}
	}
	return true
}
