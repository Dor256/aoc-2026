package day2

import "core:fmt"
import "core:log"
import "core:os"
import "core:strings"
import "core:mem"

WAYPOINTS_LEN :: 6
WAYPOINTS: [WAYPOINTS_LEN]rune = {'r', 'o', 'y', 'g', 'b', 'v'}

main :: proc() {
	context.logger = log.create_console_logger()
	defer log.destroy_console_logger(context.logger)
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

	data, file_err := os.read_entire_file("day2/input.txt", context.temp_allocator)
	program := strings.trim_space(string(data))

	p1 := part1(program)
	p2 := part2(program)

	log.info(p1)
	log.info(p2)
	free_all(context.temp_allocator)
}


part1 :: proc(program: string) -> int {
	robot_pos := 0
	for cmd in program {
		robot_pos += 1
		for cmd != WAYPOINTS[robot_pos % WAYPOINTS_LEN] do robot_pos += 1
	}
	return robot_pos
}


sort_instructions_by_distance :: proc(program: string) -> string {
    frequency_buckets: [128]int
    for instruction in program {
        frequency_buckets[instruction] += 1
    }
    result := strings.builder_make_len_cap(0, len(program), context.temp_allocator)

    for i in 0 ..< WAYPOINTS_LEN {
        // Start with 0 (r) and walk backwards
        waypoint := WAYPOINTS[-i %% WAYPOINTS_LEN]
        for _ in 0 ..< frequency_buckets[waypoint] {
            strings.write_rune(&result, waypoint)
        }
    }
    return strings.to_string(result)
}

part2 :: proc(program: string) -> int {
	new_instructions := sort_instructions_by_distance(program)
	return part1(new_instructions)
}
