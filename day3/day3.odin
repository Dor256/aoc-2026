package day3

import "core:strings"
import "core:os"
import "core:log"

main :: proc() {
	data, file_err := os.read_entire_file("day3/input.txt", context.temp_allocator)
	program := strings.trim_space(string(data))

	p1 := part1(program)
	p2 := part2(program)

	log.info(p1)
	log.info(p2)
	free_all(context.temp_allocator)
}
