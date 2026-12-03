package main

import "core:fmt"
import "core:os"
import "core:strings"
import "core:slice"

//assumes only roygbv
letter_to_idx :: proc(letter : rune) -> int {
    switch letter {
        case 'r':
            return 0
        case 'o':
            return 1
        case 'y':
            return 2
        case 'g':
            return 3
        case 'b':
            return 4
        case 'v':
            return 5
    }
    return 999999
}

//assumes only roygbv
letter_comparator :: proc(letter : u8) -> int {
    switch letter {
        case 'r':
            return 0
        case 'v':
            return 1
        case 'b':
            return 2
        case 'g':
            return 3
        case 'y':
            return 4
        case 'o':
            return 5
    }
    return 999999
}

distance_of_program :: proc(program : string) -> int {
    current_letter_idx := 0 // we start at r
    distance := 0
    for char in program {
        future_letter_idx := letter_to_idx(char)
        // if out future idx is behind us we have to potentially fully loop
        // (example r to r) so there we substract down from 6
        diff := future_letter_idx - current_letter_idx
        if diff <= 0 {
            diff = 6 + diff // o to r diff = -1 -> 5
        }
        distance += diff
        current_letter_idx = future_letter_idx
    }
    return distance
}

max_distance_of_program :: proc(program : string) -> string {
    mutable_copy := transmute([]u8)strings.clone(program)
    slice.sort_by(mutable_copy, proc(a : u8, b : u8) -> bool {
        return letter_comparator(a) < letter_comparator(b) 
    })
    return string(mutable_copy)
}

main :: proc() {
    FILEPATH :: "./input"
    data, err := os.read_entire_file(FILEPATH, context.allocator)
    if err != nil {
        return
    }
    defer delete(data, context.allocator)
    
    program := strings.trim_right(string(data), "\r\n")

    distance := distance_of_program(program)

    fmt.println("Distance of the program:")
    fmt.println(distance)

    max_length_program := max_distance_of_program(program)

    fmt.println("Maximum length configuration of program:")
    fmt.println(distance_of_program(max_length_program))
}