package day5

import "base:runtime"
import "core:container/queue"
import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"
import "../utils/set"


Mult :: struct {
	value: int,
}

Div :: struct {
	value: int,
}

Octal :: struct {}

Bksp :: struct {}

Swap :: struct {
	from, to: string,
}

Button :: union {
	Mult,
	Div,
	Bksp,
	Swap,
	Octal,
	int,
}

main :: proc() {
	solve()
}

solve :: proc(input: Maybe(string) = nil) -> (int, int) {
	raw, ok := input.?
	if !ok {
		data, file_err := os.read_entire_file("day5/input.txt", context.temp_allocator)
		raw = strings.trim_space(string(data))
	}

	buttons := parse(raw)
	p1 := part1(buttons)
	p2 := part2(buttons)

	free_all(context.temp_allocator)
	return p1, p2
}

parse :: proc(input: string) -> []Button {
	buttons := make([dynamic]Button, context.temp_allocator)

	raw_buttons := strings.split(input, " ", context.temp_allocator)
	for raw_button in raw_buttons {
		trimmed := strings.trim(raw_button, "[]")
		switch {
		case strings.contains_rune(trimmed, '*'):
			value, _ := strconv.parse_int(trimmed[1:], 10)
			append(&buttons, Mult{value = value})
		case strings.contains_rune(trimmed, '/'):
			value, _ := strconv.parse_int(trimmed[1:], 10)
			append(&buttons, Div{value = value})
		case strings.contains(trimmed, "->"):
			values := strings.split(trimmed, "->", context.temp_allocator)
			append(&buttons, Swap{from = values[0], to = values[1]})
		case strings.contains(trimmed, "oct"):
			append(&buttons, Octal{})
		case strings.contains(trimmed, "bksp"):
			append(&buttons, Bksp{})
		case:
			integer, _ := strconv.parse_int(trimmed, 10)
			append(&buttons, integer)
		}
	}
	return buttons[:]
}

to_octal_int :: proc(n: int) -> int {
	val := n
	result := 0
	place := 1

	for val != 0 {
		digit := val % 8
		result += digit * place
		val /= 8
		place *= 10
	}

	return result
}

part1 :: proc(buttons: []Button) -> int {
	permutations := make([dynamic][]Button, context.temp_allocator)
	for presses in 1 ..= 3 {
		get_button_permutations(&permutations, buttons, presses)
	}
	nums := press_buttons(permutations[:])

	sum := 0
	for num in nums.data {
		sum += num
	}
	return sum
}

get_button_permutations :: proc(permutations: ^[dynamic][]Button, buttons: []Button, k: int) {
	current := make([dynamic]Button, context.temp_allocator)

	State :: struct {
		buttons:      []Button,
		permutations: ^[dynamic][]Button,
		current:      [dynamic]Button,
		k:            int,
	}

	state := State {
		buttons      = buttons,
		current      = make([dynamic]Button, context.temp_allocator),
		permutations = permutations,
		k            = k,
	}

	backtrack :: proc(s: ^State) {
		if len(s.current) == s.k {
			append(s.permutations, slice.clone(s.current[:], context.temp_allocator))
			return
		}
		for button, i in s.buttons {
			append(&s.current, button)
			backtrack(s)
			pop(&s.current)
		}
	}

	backtrack(&state)
}

press_buttons :: proc(permutations: [][]Button) -> set.Set(int) {
    available_nums: set.Set(int)
    set.init(&available_nums, context.temp_allocator)
    set.add(&available_nums, 0)

	for buttons in permutations {
        state := 0
        for button in buttons do state = press_button(state, button)
        set.add(&available_nums, state)
	}
	return available_nums
}

part2 :: proc(buttons: []Button) -> int {
    results := bfs(buttons, 0)

    sum := 0
    for num in results do sum += num
    return sum
}

bfs :: proc(buttons: []Button, start: int) -> []int {
    visited: set.Set(int)
    set.init(&visited)
    defer set.destroy(&visited)

	q: queue.Queue(int)
	queue.init(&q)
    defer queue.destroy(&q)
	queue.push_back(&q, start)
    result := make([dynamic]int, context.temp_allocator)

	for queue.len(q) > 0 {
		node := queue.pop_front(&q)
        append(&result, node)

		for button in buttons {
			value := press_button(node, button)

            if value < 10000 && !set.has(visited, value) {
                set.add(&visited, value)
                queue.push_back(&q, value)
            }
		}
	}
    return result[:]
}


press_button :: proc(value: int, button: Button) -> int {
	switch b in button {
	case int:
		return value * 10 + b
	case Mult:
		return value * b.value
	case Div:
		return value / b.value
	case Bksp:
		if value < 10 do return 0
		else do return value / 10
	case Octal:
		return to_octal_int(value)
	case Swap:
		value_str := fmt.tprint(value)
		new_value_str, _ := strings.replace_all(value_str, b.from, b.to, context.temp_allocator)
		new_value, _ := strconv.parse_int(new_value_str)
		return new_value
	}
    return value
}
