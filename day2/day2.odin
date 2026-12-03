package day2

import "core:os"
import "core:strings"

WAYPOINTS_LEN :: 6
WAYPOINTS: [WAYPOINTS_LEN]rune = {'r', 'o', 'y', 'g', 'b', 'v'}

main :: proc() {
    solve()
}

solve :: proc(input: Maybe(string) = nil) -> (int, int) {
    program, ok := input.?
    if !ok {
        data, file_err := os.read_entire_file("day2/input.txt", context.temp_allocator)
        program = strings.trim_space(string(data))
    }

	p1 := part1(program)
	p2 := part2(program)

	free_all(context.temp_allocator)
    return p1, p2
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
