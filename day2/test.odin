package day2

import "core:testing"

@(test)
test_part_1 :: proc(t: ^testing.T) {
    input := `obbvb`
    p1 := part1(input)

    testing.expect_value(t, p1, 16)
}

@(test)
test_part_1_2 :: proc(t: ^testing.T) {
    input := `roygbv`
    p1 := part1(input)

    testing.expect_value(t, p1, 11)
}

@(test)
test_part_2 :: proc(t: ^testing.T) {
    input := `rybryb`
    p2 := part2(input)

    testing.expect_value(t, p2, 32)
}

@(test)
test_part_2_2 :: proc(t: ^testing.T) {
    input := `vrvbvg`
    p2 := part2(input)

    testing.expect_value(t, p2, 33)
}

@(test)
test_part_2_3 :: proc(t: ^testing.T) {
    input := `groovyyoyo`
    p2 := part2(input)

    testing.expect_value(t, p2, 55)
}
