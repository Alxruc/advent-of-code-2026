package main

import "core:os"
import "core:strings"
import "core:fmt"
import "core:strconv"

main :: proc() {
    FILEPATH :: "./input"
    data, err := os.read_entire_file(FILEPATH, context.allocator)
    if err != nil {
        return
    }
    defer delete(data)

    it := string(data)
    line_number := 1
    seed : string
    start : int
    length : int
    for line in strings.split_lines_iterator(&it) {
        parts, err := strings.split(line, " ")
        if err != nil {
            return
        }
        defer delete(parts)

        // hardcoding this
        switch line_number {
            case 1:
                seed = parts[1]
            case 2:
                start = strconv.parse_int(parts[2]) or_continue
            case 3:
                length = strconv.parse_int(parts[2]) or_continue
            case:
                return
        }
        line_number += 1
    }

    sb := strings.builder_make()
    defer strings.builder_destroy(&sb)

    strings.write_string(&sb, seed)
    track := 0
    for {
        growing_string := strings.to_string(sb)
        // builder_destroy handles destruction

        if len(growing_string) >= start + length {
            break
        }

        string_slice := growing_string[track:track + track + 1]
        track += 1

        reversed := strings.reverse(string_slice)
        defer delete(reversed)
        strings.write_string(&sb, reversed)
    }

    final := strings.to_string(sb)
    fmt.println("The password is", final[start-1:start-1+length])
}