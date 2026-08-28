package main

import "core:os"

// Current Odin promoted the former `core:os/os2` to be `core:os`, dropping the
// legacy API this program was written against. These shims bridge the gap:
//
//   * The new `os.read_at` returns an `.EOF` error alongside the bytes it did
//     manage to read whenever the request reaches past the end of the file. The
//     old API treated that as an ordinary short read, and the parsers here rely
//     on that behaviour (they routinely ask for a 4 MiB chunk of a smaller
//     file), so `os_read_at` swallows the trailing `.EOF`.
//
//   * `os.read_entire_file_from_filename` became
//     `os.read_entire_file_from_path`, now requires an explicit allocator and
//     reports failure through an `Error` rather than a boolean.

os_read_at :: proc(fd: ^os.File, buf: []u8, offset: i64) -> (int, os.Error) {
	n, err := os.read_at(fd, buf, offset)
	if err == .EOF {
		err = nil
	}
	return n, err
}

read_entire_file_from_filename :: proc(name: string, allocator := context.allocator) -> ([]u8, bool) {
	data, err := os.read_entire_file_from_path(name, allocator)
	return data, err == nil
}
