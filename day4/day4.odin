package day4

import "core:os"
import "core:slice"
import "core:strings"

main :: proc() {
	solve()
}

solve :: proc(input: Maybe(string) = nil) -> (int, int) {
	raw, ok := input.?
	if !ok {
		data, file_err := os.read_entire_file("day4/input.txt", context.temp_allocator)
		raw = strings.trim_space(string(data))
	}

	barcodes := parse(raw)
	p1 := part1(barcodes)
    p2 := part2(barcodes)

	free_all(context.temp_allocator)
	return p1, p2
}

parse :: proc(input: string) -> []string {
	return strings.split_lines(input, context.temp_allocator)
}

part1 :: proc(barcodes: []string) -> int {
	total := 0
	for barcode in barcodes {
		for cost in 1 ..= len(barcode) {
			found := find_instructions(barcode, cost)
			if found {
				total += cost
				break
			}
		}
	}
	return total
}

find_instructions :: proc(barcode: string, cost: int) -> bool {
	instructions := make([]rune, cost, context.temp_allocator)
	slice.fill(instructions, '?')

	for i := 0; i < len(barcode); i += cost {
		for j in 0 ..< cost {
			if i + j >= len(barcode) do break
			if instructions[j] == '?' {
				if rune(barcode[i + j]) != '?' do instructions[j] = rune(barcode[i + j])
			} else {
				if rune(barcode[i + j]) != '?' && (rune(barcode[i + j]) != instructions[j]) do return false
			}
		}
	}
	return true
}

part2 :: proc(barcodes: []string) -> int {
    barcode := strings.join(barcodes, "", context.temp_allocator)
	total := 0
	for cost in 1 ..= len(barcode) {
		found := find_instructions(barcode, cost)
		if found {
			total += cost
			break
		}
	}
	return total
}
