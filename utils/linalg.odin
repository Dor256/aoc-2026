package utils

import "core:math"

Term :: struct {
	var:   int,
	coeff: f64,
}

Linear_System :: struct {
	n_vars: int,
	cols:   int,
	rows:   [dynamic]f64,
}

linear_system_make :: proc(n_vars: int, allocator := context.temp_allocator) -> Linear_System {
	return Linear_System {
		n_vars = n_vars,
		cols   = n_vars + 1,
		rows   = make([dynamic]f64, allocator),
	}
}

linear_system_add :: proc{linear_system_add_dense, linear_system_add_terms}

linear_system_add_dense :: proc(sys: ^Linear_System, coeffs: []f64, rhs: f64) {
	assert(len(coeffs) == sys.n_vars, "coeffs length must match n_vars")
	for c in coeffs {
		append(&sys.rows, c)
	}
	append(&sys.rows, rhs)
}

linear_system_add_terms :: proc(sys: ^Linear_System, terms: []Term, rhs: f64) {
	start := len(sys.rows)
	resize(&sys.rows, start + sys.cols)
	for t in terms {
		assert(t.var >= 0 && t.var < sys.n_vars, "variable index out of bounds")
		sys.rows[start + t.var] += t.coeff
	}
	sys.rows[start + sys.n_vars] = rhs
}

// Gauss-Jordan elimination
linear_system_solve :: proc(
	sys: ^Linear_System,
	allocator := context.temp_allocator,
) -> (
	values: []f64,
	determined: []bool,
	ok: bool,
) {
	n_vars := sys.n_vars
	cols := sys.cols
	n_rows := len(sys.rows) / cols

	aug := make([]f64, len(sys.rows), allocator)
	copy(aug, sys.rows[:])

	pivot_row := 0
	for col in 0 ..< n_vars {
		best := -1
		best_val := 1e-9
		for r in pivot_row ..< n_rows {
			v := math.abs(aug[r * cols + col])
			if v > best_val {
				best_val = v
				best = r
			}
		}
		if best == -1 do continue

		if best != pivot_row {
			for c in 0 ..< cols {
				aug[pivot_row * cols + c], aug[best * cols + c] =
					aug[best * cols + c], aug[pivot_row * cols + c]
			}
		}

		piv := aug[pivot_row * cols + col]
		for c in col ..< cols {
			aug[pivot_row * cols + c] /= piv
		}

		for r in 0 ..< n_rows {
			if r != pivot_row {
				factor := aug[r * cols + col]
				if math.abs(factor) > 1e-9 {
					for c in col ..< cols {
						aug[r * cols + c] -= factor * aug[pivot_row * cols + c]
					}
				}
			}
		}

		pivot_row += 1
		if pivot_row == n_rows do break
	}

	for row in pivot_row ..< n_rows {
		if math.abs(aug[row * cols + n_vars]) > 1e-6 {
			return nil, nil, false
		}
	}

	values = make([]f64, n_vars, allocator)
	determined = make([]bool, n_vars, allocator)

	for r in 0 ..< pivot_row {
		lead_col := -1
		for c in 0 ..< n_vars {
			if math.abs(aug[r * cols + c]) > 1e-9 {
				lead_col = c
				break
			}
		}
		if lead_col != -1 {
			has_free := false
			for c in (lead_col + 1) ..< n_vars {
				if math.abs(aug[r * cols + c]) > 1e-9 {
					has_free = true
					break
				}
			}
			if !has_free {
				values[lead_col] = aug[r * cols + n_vars]
				determined[lead_col] = true
			}
		}
	}

	return values, determined, true
}
