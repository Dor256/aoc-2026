package day3

import "core:strings"
import "core:os"
import "core:log"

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
