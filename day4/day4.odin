package day4

import "core:os"
import "core:strings"

main :: proc() {
	solve()
}

solve :: proc(input: Maybe(string) = nil) {
	tree_map, ok := input.?
	if !ok {
		data, file_err := os.read_entire_file("day4/input.txt", context.temp_allocator)
		tree_map = strings.trim_space(string(data))
	}
}

