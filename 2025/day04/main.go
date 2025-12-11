package main

import (
	"bufio"
	"fmt"
	"os"
)

const (
	empty = 46
	roll  = 64
)

func main() {
	f, _ := os.Open("day04/input-0")
	scanner := bufio.NewScanner(f)
	grid := make([][]int32, 0)
	for scanner.Scan() {
		row := make([]int32, 0)
		for _, ch := range scanner.Text() {
			row = append(row, ch)
		}
		grid = append(grid, row)
	}

	total := 0
	for y, row := range grid {
		for x, ch := range row {
			if ch == empty {
				continue
			}
			if countAdjacent(y, x, grid) < 4 {
				total++
			}
		}
	}
	fmt.Println("Part 1:", total)

	total2 := 0
	for {
		removable := make([][2]int, 0)
		for y, row := range grid {
			for x, ch := range row {
				if ch == empty {
					continue
				}
				if countAdjacent(y, x, grid) < 4 {
					removable = append(removable, [2]int{y, x})
				}
			}
		}
		if len(removable) == 0 {
			break
		}
		total2 += len(removable)
		for _, row := range removable {
			grid[row[0]][row[1]] = empty
		}
	}
	fmt.Println("Part 2:", total2)
}

func countAdjacent(y, x int, grid [][]int32) int {
	directions := [][2]int{
		{-1, 0}, {1, 0}, {0, -1}, {0, 1}, // cardinal
		{-1, -1}, {1, -1}, {-1, 1}, {1, 1}, // diagonal
	}
	count := 0
	for _, d := range directions {
		if checkTile(y+d[1], x+d[0], grid) {
			count++
		}
	}
	return count
}

func checkTile(y, x int, grid [][]int32) bool {
	if y < 0 || y >= len(grid) || x < 0 || x >= len(grid[0]) {
		return false
	}
	return grid[y][x] == roll
}
