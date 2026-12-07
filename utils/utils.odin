package utils

import "core:math"

manhattan_distance :: proc(p1: [2]int, p2: [2]int) -> int {
    return math.abs(p1.x - p2.x) + math.abs(p1.y - p2.y)
}

