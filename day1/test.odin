package day1

import "core:testing"

@(test)
test_part_1 :: proc(t: ^testing.T) {
	input := `
57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76
`
	entries, _ := parse(input)
	defer delete(entries)
	res := solve(entries[:], .DESC)

	testing.expect(t, res == 186276)
}

@(test)
test_part_2 :: proc(t: ^testing.T) {
	input := `
57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76
`
	entries, _ := parse(input)
	defer delete(entries)
	res := solve(entries[:], .ASC)

	testing.expect(t, res == 193050)
}
