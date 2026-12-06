package day3

import "core:log"
import "core:os"
import "core:slice"
import "core:strings"

Point :: [2]int

Square :: [4]Point

Grid :: struct {
	points:     map[Point]rune,
	rows, cols: int,
}

main :: proc() {
	solve()
}

solve :: proc(input: Maybe(string) = nil) -> (int, int) {
	tree_map, ok := input.?
	if !ok {
		data, file_err := os.read_entire_file("day3/input.txt", context.temp_allocator)
		tree_map = strings.trim_space(string(data))
	}

	grid := parse(tree_map)
	defer delete_grid(grid)

	p1 := part1(&grid)
	p2 := part2(&grid)

	free_all(context.temp_allocator)
	return p1, p2
}

delete_grid :: proc(grid: Grid) {
	delete(grid.points)
}

parse :: proc(input: string) -> Grid {
	points := make(map[[2]int]rune, context.temp_allocator)
	lines := strings.split_lines(input)
	defer delete(lines)

	rows := len(lines)
	cols := len(lines[0])

	for line, x in lines {
		for rune, y in line {
			points[{x, y}] = rune
		}
	}
	return Grid{points = points, rows = rows, cols = cols}
}

print_grid :: proc(grid: ^Grid) {
	sb := strings.builder_make()
	defer strings.builder_destroy(&sb)

	for x in 0 ..< grid.cols {
		for y in 0 ..< grid.rows {
			strings.write_rune(&sb, grid.points[{x, y}])
		}
		log.info(strings.to_string(sb))
		strings.builder_reset(&sb)
	}
}

scan_right :: proc(grid: ^Grid, loc: Point) -> (distances: []int, found: bool) {
	candidates := make([dynamic]int, context.temp_allocator)

	for x in loc.x + 1 ..< grid.cols {
		if grid.points[{x, loc.y}] == '#' do append(&candidates, x - loc.x)
	}
	return candidates[:], len(candidates) > 0
}

scan_left :: proc(grid: ^Grid, loc: Point) -> (distances: []int, found: bool) {
	candidates := make([dynamic]int, context.temp_allocator)

	for x in loc.x - 1 ..= 0 {
		if grid.points[{x, loc.y}] == '#' do append(&candidates, x + loc.x)
	}
	return candidates[:], len(candidates) > 0
}

scan_down :: proc(grid: ^Grid, loc: Point) -> (distances: []int, found: bool) {
	candidates := make([dynamic]int, context.temp_allocator)

	for y in loc.y + 1 ..< grid.rows {
		if grid.points[{loc.x, y}] == '#' do append(&candidates, y - loc.y)
	}
	return candidates[:], len(candidates) > 0
}

detect_square :: proc(grid: ^Grid, loc: Point) -> (sqaures: []Square, detected: bool) {
	squares := make([dynamic]Square, context.temp_allocator)

	required_distances: []int
	found_left, found_right: bool
	required_distances, found_right = scan_right(grid, loc)
	if !found_right {
		required_distances, found_left = scan_left(grid, loc)
		if !found_left do return {}, false
	}

	down, found_down := scan_down(grid, loc)
	if !found_down do return {}, false
	for distance in required_distances {
		if slice.contains(down, distance) {
			pivot_point := Point{loc.x + distance if found_right else loc.x - distance, loc.y}
			//Scan down the pivot point to finish up the square
			down_pivot, found_down_pivot := scan_down(grid, pivot_point)
			if !found_down_pivot do continue
			if slice.contains(down_pivot, distance) {
				square := Square {
					loc,
					pivot_point,
					{pivot_point.x, pivot_point.y + distance},
					{loc.x, loc.y + distance},
				}
				append(&squares, square)
			}
		}
	}

	return squares[:], len(squares) > 0
}

find_distinct_squares :: proc(grid: ^Grid, square_set: ^map[Square]struct{}) {
	for x in 0 ..< grid.cols {
		for y in 0 ..< grid.rows {
			if grid.points[{x, y}] == '#' {
				squares, detected := detect_square(grid, {x, y})
				if detected {
					for square in squares do square_set[square] = {}
				}
			}
		}
	}
}

part1 :: proc(grid: ^Grid) -> int {
    count := 0
	for x in 0 ..< grid.cols {
		for y in 0 ..< grid.rows {
			if grid.points[{x, y}] == '#' {
				squares, detected := detect_square(grid, {x, y})
				if detected {
					for square in squares do count += 1
				}
			}
		}
	}
	return count
}

part2 :: proc(grid: ^Grid) -> int {
    hashes := make([dynamic]Point, context.temp_allocator)
    count := 0

	for x in 0 ..< grid.cols {
		for y in 0 ..< grid.rows {
			if grid.points[{x, y}] == '#' {
                append(&hashes, {x, y})
			}
		}
	}

    for i in 0 ..< len(hashes) {
        for j in i + 1 ..< len(hashes) {
            a := hashes[i]
            b := hashes[j]

            dx := b.x - a.x
            dy := b.y - a.y

            side1_v1 := Point{b.x - dy, b.y + dx}
            side1_v2 := Point{a.x - dy, a.y + dx}

            side2_v1 := Point{b.x + dy, b.y - dx}
            side2_v2 := Point{a.x + dy, a.y - dx}

            if grid.points[side1_v1 ] == '#' && grid.points[side1_v2] == '#'{
                count += 1
            }

            if grid.points[side2_v1] == '#' && grid.points[side2_v2] == '#' {
                count += 1
            }
        }
    }
    return count / 4
}

