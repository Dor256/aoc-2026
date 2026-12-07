package day7

import "../utils"
import "core:math"
import "core:os"
import "core:strconv"
import "core:strings"
import "core:text/regex"

At :: struct {
	pos: [2]int,
}

Relative :: struct {
	from: string,
	rel:  [2]int,
}

Between :: struct {
	point_a, point_b: string,
}

Descriptor :: union {
	At,
	Relative,
	Between,
}

solve :: proc(input: Maybe(string) = nil) -> ([2]int, [2]int) {
	raw, ok := input.?
	if !ok {
		data, file_err := os.read_entire_file("day7/input.txt", context.temp_allocator)
		raw = strings.trim_space(string(data))
	}

	instructions := parse(raw)
	p1 := part1(&instructions)

	part2_instructions := parse_part2(raw)
	p2 := part2(&part2_instructions)

	return p1, p2
}


parse :: proc(input: string) -> map[string]Descriptor {
	instructions := make(map[string]Descriptor, context.temp_allocator)
	at_r, _ := regex.create(`([A-Z]+) is at (\d+),(\d+)`)
	defer regex.destroy(at_r)

	from_r, _ := regex.create(`([A-Z]+) is ([-+]\d+),([-+]\d+) from ([A-Z]+)`)
	defer regex.destroy(from_r)

	between_r, _ := regex.create(`([A-Z]+) is between ([A-Z]+) and ([A-Z]+)`)
	defer regex.destroy(between_r)

	lines := strings.split_lines(input, context.temp_allocator)

	for line in lines {
		if cap, ok := regex.match(at_r, line); ok {
			defer regex.destroy_capture(cap)
			target := cap.groups[1]
			x_s := cap.groups[2]
			y_s := cap.groups[3]
			x, _ := strconv.parse_int(x_s, 10)
			y, _ := strconv.parse_int(y_s, 10)
			instructions[target] = At {
				pos = {x, y},
			}
		} else if cap, ok := regex.match(from_r, line); ok {
			defer regex.destroy_capture(cap)
			target := cap.groups[1]
			x_s := cap.groups[2]
			y_s := cap.groups[3]
			from := cap.groups[4]
			x, _ := strconv.parse_int(x_s, 10)
			y, _ := strconv.parse_int(y_s, 10)
			instructions[target] = Relative {
				rel  = {x, y},
				from = from,
			}
		} else if cap, ok := regex.match(between_r, line); ok {
			defer regex.destroy_capture(cap)
			target := cap.groups[1]
			point_a := cap.groups[2]
			point_b := cap.groups[3]
			instructions[target] = Between {
				point_a = point_a,
				point_b = point_b,
			}
		} else {
			panic("Error!!!!")
		}
	}
	return instructions
}

Rule :: struct {
	target: string,
	desc:   Descriptor,
}

parse_part2 :: proc(input: string) -> [dynamic]Rule {
	rules := make([dynamic]Rule, context.temp_allocator)
	for line in strings.split_lines(input, context.temp_allocator) {
		if len(line) == 0 do continue
		parts := strings.fields(line, context.temp_allocator)
		target := parts[0]

		if parts[2] == "at" {
			coords := strings.split(parts[3], ",", context.temp_allocator)
			x, _ := strconv.parse_int(coords[0], 10)
			y, _ := strconv.parse_int(coords[1], 10)
			append(&rules, Rule{target, At{pos = {x, y}}})
		} else if parts[2] == "between" {
			append(&rules, Rule{target, Between{point_a = parts[3], point_b = parts[5]}})
		} else {
			coords := strings.split(parts[2], ",", context.temp_allocator)
			x, _ := strconv.parse_int(coords[0], 10)
			y, _ := strconv.parse_int(coords[1], 10)
			append(&rules, Rule{target, Relative{from = parts[4], rel = {x, y}}})
		}
	}
	return rules
}

shovel_found :: proc(instructions: ^map[string]Descriptor) -> bool {
	_, ok := instructions["SHOVEL"].(At)
	return ok
}

part1 :: proc(instructions: ^map[string]Descriptor) -> [2]int {
	for !shovel_found(instructions) {
		for instruction, desc in instructions {
			switch d in desc {
			case At:
				continue
			case Relative:
				from, ok := instructions[d.from].(At)
				if ok do instructions[instruction] = At {
					pos = {from.pos.x + d.rel.x, from.pos.y + d.rel.y},
				}
			case Between:
				a, ok_a := instructions[d.point_a].(At)
				b, ok_b := instructions[d.point_b].(At)

				if ok_a && ok_b do instructions[instruction] = At {
					pos = {(a.pos.x + b.pos.x) / 2, (a.pos.y + b.pos.y) / 2},
				}
			}
		}
	}
	return instructions["SHOVEL"].(At).pos
}

part2 :: proc(rules: ^[dynamic]Rule) -> [2]int {
	idx := make(map[string]int, context.temp_allocator)
	add_name :: proc(idx: ^map[string]int, name: string) {
		if name not_in idx {
			idx[name] = len(idx)
		}
	}

	for r in rules {
		add_name(&idx, r.target)
		switch d in r.desc {
		case At:
		case Relative:
			add_name(&idx, d.from)
		case Between:
			add_name(&idx, d.point_a)
			add_name(&idx, d.point_b)
		}
	}

	res: [2]int
	for axis in 0 ..< 2 {
		sys := utils.linear_system_make(len(idx))
		for rule in rules {
			switch desc in rule.desc {
			case At:
				utils.linear_system_add(
					&sys,
					{utils.Term{var = idx[rule.target], coeff = 1.0}},
					f64(desc.pos[axis]),
				)
			case Between:
				utils.linear_system_add(
					&sys,
					{
						utils.Term{var = idx[rule.target], coeff = 2.0},
						utils.Term{var = idx[desc.point_a], coeff = -1.0},
						utils.Term{var = idx[desc.point_b], coeff = -1.0},
					},
					0,
				)
			case Relative:
				utils.linear_system_add(
					&sys,
					{
						utils.Term{var = idx[rule.target], coeff = 1.0},
						utils.Term{var = idx[desc.from], coeff = -1.0},
					},
					f64(desc.rel[axis]),
				)
			}
		}
		vals, det, ok := utils.linear_system_solve(&sys)
		assert(ok && det[idx["X"]], "System could not uniquely solve for X")
		res[axis] = int(math.round(vals[idx["X"]]))

    }
    return res
}
