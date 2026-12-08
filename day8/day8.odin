package day8

import "core:os"
import "core:strconv"
import "core:strings"

Guidelines :: struct {
	seed:          string,
	start, length: uint,
}

solve :: proc(input: Maybe(string) = nil) -> (string, string) {
	raw, ok := input.?
	if !ok {
		data, file_err := os.read_entire_file("day8/input.txt", context.temp_allocator)
		raw = strings.trim_space(string(data))
	}
	guidelines := parse(raw)
	p1 := part1(guidelines)
	p2 := part2(guidelines)

	return p1, p2
}

parse :: proc(input: string) -> Guidelines {
	password: Guidelines
	lines := input
	for line in strings.split_lines_iterator(&lines) {
		parts := strings.split(line, ": ")
		defer delete(parts)

		switch {
		case strings.contains(parts[0], "Seed"):
			password.seed = parts[1]
		case strings.contains(parts[0], "start"):
			start, _ := strconv.parse_uint(parts[1], 10)
			password.start = start
		case strings.contains(parts[0], "length"):
			length, _ := strconv.parse_uint(parts[1], 10)
			password.length = length
		}
	}
	return password
}

part1 :: proc(guidelines: Guidelines) -> string {
    password := make([dynamic]byte, context.temp_allocator)

    // Zero indexed
    for start in guidelines.start - 1 ..< guidelines.start - 1 + guidelines.length {
        pos := int(start)
        for pos >= len(guidelines.seed) {
            count := len(guidelines.seed)
            step := 1
            for count + step <= pos {
                count += step
                step += 1
            }
            offset := pos - count
            // Because zero indexed
            pos = 2*step - 2 - offset
        }
        append(&password, guidelines.seed[pos])
    }
	return string(password[:])
}

part2 :: proc(guidelines: Guidelines) -> string {
    return part1(Guidelines{ seed = guidelines.seed, start = guidelines.start +  100000000000000, length = guidelines.length})
}
