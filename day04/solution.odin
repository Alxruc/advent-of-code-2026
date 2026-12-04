package main

import "core:os"
import "core:fmt"
import "core:strings"


// this is just to make it easier
letter_to_num :: proc(letter : u8) -> int {
    switch letter {
        case 'r':
            return 1
        case 'o':
            return 2
        case 'y':
            return 3
        case 'g':
            return 4
        case 'b':
            return 5
        case 'v':
            return 6
    }
    return 0
}

get_min_print :: proc(line: string) -> int {
    color_count := 1
    // assign every letter from [1, ..., n] a color, starting with 1 color
    // in a color only the same letters and question marks can live together
    for i := 0; i < len(line); i += 1 {
        colors : [dynamic]int = make([dynamic]int, len(line))
        defer delete(colors)
        size_enough := true
        for letter := 0; letter < color_count; letter += 1 {
            colors[letter] = letter_to_num(line[letter])
            for rest := letter + color_count; rest < len(line); rest += color_count {
                // overwrite in case our first letter of the group was a '?'
                if colors[letter] == 0 && letter_to_num(line[rest]) != 0 {
                    colors[letter] = letter_to_num(line[rest])
                }
                if  colors[letter] != letter_to_num(line[rest]) && letter_to_num(line[rest]) != 0 {
                    size_enough = false
                    break
                }
            }
        }
        if size_enough {
            break
        }
        color_count += 1
    }

    return color_count
}


main :: proc() {
    FILEPATH :: "./input"
    data, err := os.read_entire_file(FILEPATH, context.allocator)
    if err != nil {
        return
    }
    defer delete(data)

    it := string(data)

    count : int = 0
    for line in strings.split_lines_iterator(&it) {
        count += get_min_print(line)
    }

    removed_newlines, was_alloc := strings.replace_all(string(data), "\n", "")
    removed_count := get_min_print(removed_newlines)

    fmt.println("Minimum Print Cost:", count)
    fmt.println("When new lines removed:", removed_count)
}