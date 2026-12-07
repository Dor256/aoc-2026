package set

Set :: struct($T: typeid) {
	data: map[T]struct{},
	len:  uint,
}

init :: proc {
	init_empty,
	init_from_slice,
}

init_empty :: proc(set: ^$S/Set($T), allocator := context.allocator) {
	set.data = make(map[T]struct{}, allocator)
	set.len = 0
}

init_from_slice :: proc(set: ^$S/Set($T), slice: []T, allocator := context.allocator) {
	for item in slice {
		if !has(set, item) {
			set.len += 1
			set.data[item] = {}
		}
	}
}

destroy :: proc(set: ^$S/Set($T)) {
    delete(set.data)
}

has :: proc(set: Set($T), item: T) -> bool {
	return item in set.data
}

add :: proc(set: ^$S/Set($T), item: T) {
    set.data[item] = {}
}

remove :: proc(set: ^$S/Set($T), item: T) {
    delete_key(set.data, item)
}

len :: proc(set: Set($T)) -> uint {
    return set.len
}

