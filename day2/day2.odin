package day2

import "core:fmt"
import "core:log"
import "core:os"
import "core:slice"
import "core:strings"
import "core:unicode/utf8"

WAYPOINT_LEN :: 6
WAYPOINTS: [WAYPOINT_LEN]rune = {'r', 'o', 'y', 'g', 'b', 'v'}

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
		for cmd != WAYPOINTS[robot_pos % WAYPOINT_LEN] do robot_pos += 1
	}
	return robot_pos
}

sort_instructions_by_distance :: proc(program: string) -> string {
	runes := slice.to_dynamic(utf8.string_to_runes(program, context.temp_allocator))
	defer delete(runes)
	res := make([dynamic]rune, context.temp_allocator)

	// Robot must start at red waypoint
	red_waypoint, _ := slice.linear_search(runes[:], 'r')

	append(&res, runes[red_waypoint])
	ordered_remove(&runes, red_waypoint)
	for len(runes) > 0 {
		init_idx, _ := slice.linear_search(WAYPOINTS[:], res[len(res) - 1])
		for {
			waypoint := WAYPOINTS[init_idx %% WAYPOINT_LEN]
			idx, found := slice.linear_search(runes[:], waypoint)
			init_idx -= 1

			if found {
				append(&res, waypoint)
				ordered_remove(&runes, idx)
				break
			}
		}
	}
	return utf8.runes_to_string(res[:])
}

part2 :: proc(program: string) -> int {
	new_instructions := sort_instructions_by_distance(program)
	defer delete(new_instructions)

	return part1(new_instructions)
}
