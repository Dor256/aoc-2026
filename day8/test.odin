package day8

import "core:testing"

@(test)
test_part_1 :: proc(t: ^testing.T) {
    input := `Seed: abcde
Password start: 60
Password length: 8`

    p1, _ := solve(input)
    testing.expect_value(t, p1, "dceacbed")
}

@(test)
solve_part_1 :: proc(t: ^testing.T) {
    p1, _ := solve()
    testing.expect_value(t, p1, "mdjtkvmdqwdjwvmd")
}

@(test)
test_part_2 :: proc(t: ^testing.T) {
    input := `Seed: abcde
Password start: 60
Password length: 8`

    _, p2 := solve(input)
    testing.expect_value(t, p2, "edebcaac")
}

@(test)
solve_part_2 :: proc(t: ^testing.T) {
    _, p2 := solve()
    testing.expect_value(t, p2, "wtkvvwjdqwtkdmvw")
}

