package day1

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"
import "core:mem"

Entry :: struct {
	val, count: int,
}

Sort :: enum {
    ASC,
    DESC,
}

main :: proc() {
	when ODIN_DEBUG {
		track: mem.Tracking_Allocator
		mem.tracking_allocator_init(&track, context.allocator)
		context.allocator = mem.tracking_allocator(&track)

		defer {
			if len(track.allocation_map) > 0 {
				fmt.eprintf("=== %v allocations not freed: ===\n", len(track.allocation_map))
				for _, entry in track.allocation_map {
					fmt.eprintf("- %v bytes @ %v\n", entry.size, entry.location)
				}
			}
			mem.tracking_allocator_destroy(&track)
		}
	}

    data, file_err := os.read_entire_file("day1/input.txt", context.temp_allocator)
    if file_err != nil {
        fmt.println("Error", file_err)
        return
	}

	entries, _ := parse(string(data))
	defer delete(entries)

	p1 := solve(entries[:], .DESC)
	p2 := solve(entries[:], .ASC)

	fmt.println(p1)
	fmt.println(p2)
	free_all(context.temp_allocator)
}

parse :: proc(input: string) -> ([dynamic]Entry, bool) {
	lines := strings.split_lines(strings.trim_space(input), context.temp_allocator)
	entries := sorted_entries(lines[:])

	return entries, true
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

solve :: proc(entries: []Entry, sort_order: Sort) -> int {
    switch sort_order {
    case .DESC:
        slice.sort_by(entries[:], proc(a, b: Entry) -> bool {
                return a.count > b.count
	    })
    case .ASC:
        slice.sort_by(entries[:], proc(a, b: Entry) -> bool {
                return a.count < b.count
        })
    }

	result := 1
	for i in 0 ..< 3 {
		result *= entries[i].val
	}
	return result
}

