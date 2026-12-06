package day4

import "core:testing"

@(test)
test_part_1 :: proc(t: ^testing.T) {
	input := `rgbrgbrgbr
?rv
o??v???y
??bg?v??
??b?????
??????y`

	p1, _ := solve(input)
	testing.expect_value(t, p1, 16)
}

@(test)
solve_part_1 :: proc(t: ^testing.T) {
    p1, _ := solve()
    testing.expect_value(t, p1, 7954)
}


@(test)
solve_part_2 :: proc(t: ^testing.T) {
    _, p2 := solve()
    testing.expect_value(t, p2, 1755)
}

