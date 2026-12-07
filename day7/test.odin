package day7

import "core:testing"

@(test)
test_part_1 :: proc(t: ^testing.T) {
	input := `A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B`

	p1, _ := solve(input)
	testing.expect_value(t, p1, {10185, 13797})
}

@(test)
solve_part_1 :: proc(t: ^testing.T) {
    p1, _ := solve()
    testing.expect_value(t, p1, {16570, 19483})
}

@(test)
solve_part_2 :: proc(t: ^testing.T) {
    _, p2 := solve()
    testing.expect_value(t, p2, {19764, 17662})
}

