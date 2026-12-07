package day6

import "core:testing"

@(test)
test_part_1 :: proc(t: ^testing.T) {
    input := `7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3`

    p1, _ := solve(input)
    testing.expect_value(t, p1, 6)
}

@(test)
solve_part_1 :: proc(t: ^ testing.T) {
    p1, _ := solve()
    testing.expect_value(t, p1, 246)
}

@(test)
solve_part_2 :: proc(t: ^testing.T) {
    _, p2 := solve()
    testing.expect_value(t, p2, {0, 0})
}
