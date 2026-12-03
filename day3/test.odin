package day3

import "core:testing"

@(test)
test_part_1 :: proc(t: ^testing.T) {
    input := `#..#
.##.
.##.
#..#`

    p1, _ := solve(input)
    testing.expect_value(t, p1, 2)
}


@(test)
test_part_1_2 :: proc(t: ^testing.T) {
    input := `#.#.#
.....
#.#.#
.....
#.#.#`

    p1, _ := solve(input)
    testing.expect_value(t, p1, 5)
}

@(test)
test_part_1_3 :: proc(t: ^testing.T) {
    input := `#####
#####
#####
#####
#####`

    p1, _ := solve(input)
    testing.expect_value(t, p1, 30)
}

@(test)
solve_part_1 :: proc(t: ^testing.T) {
    p1, _ := solve()
    testing.expect_value(t, p1, 387)

}

@(test)
test_part_2 :: proc(t: ^testing.T) {
    input := `#...#
.....
.....
.....
#...#`
    _, p2 := solve(input)
    testing.expect_value(t, p2, 1)
}

@(test)
test_part_2_2 :: proc(t: ^testing.T) {
    input := `.#...
....#
.....
#....
...#.`
    _, p2 := solve(input)
    testing.expect_value(t, p2, 1)
}

@(test)
test_part_2_3 :: proc(t: ^testing.T) {
    input := `#.###
.##.#
##.##
.#.#.
.##.#`
    _, p2 := solve(input)
    testing.expect_value(t, p2, 5)
}

@(test)
test_part_2_4 :: proc(t: ^testing.T) {
    input := `#######
#######
#######
#######
#######
#######
#######`

    _, p2 := solve(input)
    testing.expect_value(t, p2, 196)
}


@(test)
solve_part_2 :: proc(t: ^testing.T) {
    _, p2 := solve()
    testing.expect_value(t, p2, 1916)
}

