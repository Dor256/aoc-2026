package day6

import "../utils"
import "core:container/queue"
import "core:log"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"


main :: proc() {
	solve()
}

solve :: proc(input: Maybe(string) = nil) -> (int, [2]int) {
	raw, ok := input.?
	if !ok {
		data, file_err := os.read_entire_file("day6/input.txt", context.temp_allocator)
		raw = strings.trim_space(string(data))
	}

	adj_map := parse(raw)

	p1 := part1(&adj_map)
    p2 := part2(&adj_map)

	free_all(context.temp_allocator)
	return p1, p2
}

parse :: proc(input: string) -> map[int][dynamic]int {
	adj_map := make(map[int][dynamic]int, context.temp_allocator)
	lines := strings.split_lines(input, context.temp_allocator)
	for line in lines {
		instruction := strings.split(line, "-")
		defer delete(instruction)
		src, _ := strconv.parse_int(instruction[0], 10)
		vertices, _ := strings.split(instruction[1], ",")
		defer delete(vertices)
		int_vertices := make([dynamic]int, context.temp_allocator)
		for vertex in vertices {
			int_vertex, _ := strconv.parse_int(vertex, 10)
			append(&int_vertices, int_vertex)
		}
		if src not_in adj_map do adj_map[src] = int_vertices
		else do for v in int_vertices do append(&adj_map[src], v)

		for v in int_vertices {
			if v not_in adj_map {
				tmp := make([dynamic]int, context.temp_allocator)
				append(&tmp, src)
				adj_map[v] = tmp
			} else {
				append(&adj_map[v], src)
			}
		}
	}
	return adj_map
}

bfs :: proc {
	bfs_all,
	bfs_start,
}

bfs_start :: proc(adj: ^map[int][dynamic]int, start: int) -> map[int]int {
	distances := make(map[int]int)
	for node in adj do distances[node] = -1

	q: queue.Queue(int)
	queue.init(&q)
	defer queue.destroy(&q)

	distances[start] = 0
	queue.push_back(&q, start)

	for queue.len(q) > 0 {
		curr := queue.pop_front(&q)
		for neighbor in adj[curr] {
			if distances[neighbor] == -1 {
				distances[neighbor] = distances[curr] + 1
				queue.push_back(&q, neighbor)
			}
		}
	}
	return distances
}

bfs_all :: proc(adj_map: ^map[int][dynamic]int) -> int {
	eccentricities := make(map[int]int, context.temp_allocator)
	distances := make(map[int]int)
	defer delete(distances)
	q: queue.Queue(int)
	queue.init(&q)
	defer queue.destroy(&q)

	for start in adj_map {
		clear(&distances)
		queue.clear(&q)

		for node in adj_map do distances[node] = -1
		distances[start] = 0
		queue.push_back(&q, start)


		for queue.len(q) > 0 {
			curr := queue.pop_front(&q)
			for neighbor in adj_map[curr] {
				if distances[neighbor] == -1 {
					distances[neighbor] = distances[curr] + 1
					queue.push_back(&q, neighbor)
				}
			}
		}
		values, _ := slice.map_values(distances)
		eccentricities[start] = slice.max(values)
		delete(values)
	}
	ecc_vals, _ := slice.map_values(eccentricities)

	radius := slice.min(ecc_vals)
	delete(ecc_vals)

	center: int
	for node, ecc in eccentricities {
		if ecc == radius do center = node
	}

	return center
}

part1 :: proc(adj: ^map[int][dynamic]int) -> int {
	return bfs(adj)
}

part2 :: proc(adj: ^map[int][dynamic]int) -> [2]int {
	distances := bfs(adj, 2026)
	defer delete(distances)

	d1 := distances[1]
	d2 := distances[2]
	d3 := distances[3]

	x1, y1 := 47, 30
	x2, y2 := 29, 59
	x3, y3 := 56, 35

	for x in (x1 - d1) ..= (x1 + d1) {
		for y in (y1 - d1) ..= (y1 + d1) {
			if utils.manhattan_distance({x, y}, {x1, y1}) == d1 &&
			   utils.manhattan_distance({x, y}, {x2, y2}) == d2 &&
			   utils.manhattan_distance({x, y}, {x3, y3}) == d3 {
                // multiple candidates tried one by one :D
                log.info(x, y)
			}
		}
	}
    return {0, 0}
}
