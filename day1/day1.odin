package day1

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"

Entry :: struct {
	val, count: int,
}

Sort :: enum {
	ASC,
	DESC,
}

main :: proc() {
    solve()
}

solve :: proc(input: Maybe(string) = nil) -> (int, int) {
	raw, ok := input.?
	if !ok {
		data, file_err := os.read_entire_file("day1/input.txt", context.temp_allocator)
		raw = string(data)
	}
    entries := parse(raw)
    defer delete(entries)

	p1 := solve_parts(entries[:], .DESC)
	p2 := solve_parts(entries[:], .ASC)

	free_all(context.temp_allocator)
    return p1, p2
}

parse :: proc(input: string) -> [dynamic]Entry {
	lines := strings.split_lines(strings.trim_space(input), context.temp_allocator)
	entries := sorted_entries(lines)

	return entries
}

sorted_entries :: proc(lines: []string) -> [dynamic]Entry {
	freq := make(map[string]int)
	defer delete(freq)

	for line, i in lines {
		freq[line] += 1
	}

	entries := make([dynamic]Entry, 0, len(freq))

	for val, count in freq {
		int_val, parsed := strconv.parse_int(val, 10)
		if !parsed {
			fmt.println("No parse", val)
			continue
		}
		append(&entries, Entry{val = int_val, count = count})
	}
	return entries
}

solve_parts :: proc(entries: []Entry, sort_order: Sort) -> int {
	switch sort_order {
	case .DESC:
		slice.sort_by(entries, proc(a, b: Entry) -> bool {
			return a.count > b.count
		})
	case .ASC:
		slice.sort_by(entries, proc(a, b: Entry) -> bool {
			return a.count < b.count
		})
	}

	result := 1
	for i in 0 ..< 3 {
		result *= entries[i].val
	}
	return result
}
