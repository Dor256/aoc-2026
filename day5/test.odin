package day5

import "core:testing"


@(test)
test_part_1 :: proc(t: ^testing.T) {
    input := `[9] [*9] [/2] [1->9] [oct] [bksp]`
    p1, _ := solve(input)
    testing.expect_value(t, p1, 4268)
}


@(test)
solve_part_1 :: proc(t: ^testing.T) {
    p1, _ := solve()
    testing.expect_value(t, p1, 18997)
}

@(test)
test_part_2 :: proc(t: ^testing.T) {
    input := `[9] [*9] [/2] [1->9] [oct] [bksp]`
    _, p2 := solve(input)
    testing.expect_value(t, p2, 35332647)
}

@(test)
solve_part_2 :: proc(t: ^testing.T) {
    _, p2 := solve()
    testing.expect_value(t, p2, 41593922)
}

