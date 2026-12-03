package main

import "core:fmt"
import "core:os"
import "core:strings"

import "core:math"

@require_results
read_file_convert_to_array :: proc(filepath : string, allocator := context.allocator) -> [dynamic]bool {
    forest := make([dynamic]bool, allocator) 
    // could define the size as we know the input and could therefore
    // prevent unnecessary allocs but it's just for fun; caller is responsible for deleting

    data, err := os.read_entire_file(filepath, context.allocator)
    if err != nil {
        return nil
    }
    defer delete(data)

    it := string(data)

    // the given forest is n x n so we only carry one index for row and column limit
    index := 0
    for line in strings.split_lines_iterator(&it) {
        for char in line {
            if char == '#' {
                append(&forest, true)
            }
            else {
                append(&forest, false)
            }
        }
    }

    return forest;
}

check_for_squares :: proc(forest : [dynamic]bool, curr_h : int, curr_w : int, height : int, width : int) -> int {
    count : int = 0

    for r in curr_w+1..<width {
        if forest[curr_h*height + r] {
            dist := r-curr_w
            if (curr_h+dist) < height {
                is_square := forest[(curr_h+dist) * height + curr_w] && forest[(curr_h+dist) * height + (curr_w+dist)]
                count = is_square ? count + 1 : count
            }
        }
    }

    return count
}




check_for_squares_diagonal :: proc(forest : [dynamic]bool, curr_idx : int, total_length : int , height : int, width : int) -> int {
    count : int = 0
    curr_h := int(curr_idx / height) // could pass this in but dont want a million args
    curr_w := curr_idx % width

    for idx in curr_idx+1..<total_length {
        if forest[idx] {
            // if we find something x tiles over y tiles down, a square
            // is made with the continously turning by 90 degrees and going
            // x tiles over y tiles down (when looking from this orientation)
            // meaning x tiles right turns to x tiles down and y tiles down
            // turns to y tiles left

            second_h := int(idx / height)
            second_w := idx % width

            horizontal_dist := second_w - curr_w
            vertical_dist := second_h - curr_h

            third_h := second_h + horizontal_dist
            third_w := second_w - vertical_dist

            if third_h < 0 || third_h >= height || third_w < 0 || third_w >= width {
                continue
            }

            fourth_h := third_h - vertical_dist
            fourth_w := third_w - horizontal_dist

            if fourth_h < 0 || fourth_h >= height || fourth_w < 0 || fourth_w >= width {
                continue
            }

            is_square := forest[third_h * height + third_w] && forest[fourth_h * height + fourth_w]
            count = is_square ? count + 1 : count
        }
    }

    return count
}


count_squares :: proc(forest : [dynamic]bool, with_rotation := false) -> int {
    total_length := len(forest) // our forests are nxn
    height := int(math.sqrt(f32(total_length)))
    width := height // simply for readability

    count : int = 0

    // iterate until we find a tree
    // then iterate from there until we find a second in the same line (distance X if found)
    // then check X below and X over + X below to see if there are trees there
    // if yes -> square
    for h in 0..<height {
        for w in 0..<width {
            if forest[h * height + w] {
                // diagonals
                if with_rotation {
                    count = count + check_for_squares_diagonal(forest, h * height + w, total_length, height, width)
                } else {
                    count = count + check_for_squares(forest, h, w, height, width)
                }
            }
        }
    }

    // with the iterating method we count every square twice since we have no "true" orientation
    // meaning the upper most left corner and the clockwise next corner both always cause one count.
    // kind of ugly I admit, but good enough
    return with_rotation ? count / 2 : count
}


main :: proc() {
    FILEPATH :: "./input"
    forest := read_file_convert_to_array(FILEPATH, context.allocator)
    defer delete(forest)

    num_of_squares := count_squares(forest, true)

    fmt.println("Number of squares in the forest:")
    fmt.println(num_of_squares)
}