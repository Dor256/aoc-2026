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
	p1, _ := solve(input)

	testing.expect(t, p1 == 186276)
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
	_, p2 := solve(input)

	testing.expect(t, p2 == 193050)
}
