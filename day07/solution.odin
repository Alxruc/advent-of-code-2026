package main

import "core:os"
import "core:fmt"
import "core:strings"
import "core:strconv"

Expr :: union {
    [2]int,
    Between_Op,
    Shift_Op
}

Between_Op :: struct {
    lhs: string,
    rhs: string,
}

Shift_Op :: struct {
    shift: [2]int,
    rhs: string
}

eval :: proc(m: map[string]Expr, key: string) -> (res: [2]int, ok: bool) {
    expr, map_ok := m[key]
    if !map_ok {
        fmt.println("Error in eval for", key)
        return {0,0}, false
    }

    switch v in expr {
        case [2]int:
            return v, true
        case Between_Op:
            lhs := eval(m, v.lhs) or_return
            rhs := eval(m, v.rhs) or_return
            return (lhs + rhs) / 2, true
        case Shift_Op:
            shift := v.shift
            rhs := eval(m, v.rhs) or_return
            return rhs + shift, true
    }

    return {0,0}, false
}

parse_coords :: proc(s: string) -> (res: [2]int, ok: bool) {
    nums, err := strings.split(s, ",")
    if err != nil {
        fmt.println("Error in parse_coords")
        return {0,0}, false
    }
    defer delete(nums)

    a, ok_a := strconv.parse_int(nums[0])
    b, ok_b := strconv.parse_int(nums[1])

    if !ok_a || !ok_b {
        fmt.print("Error in number parsing")
        return {0,0}, false
    }

    return {a,b}, true
}

main :: proc() {
    FILEPATH :: "./input"
    data, err := os.read_entire_file(FILEPATH, context.allocator)
    if err != nil {
        return
    }
    defer delete(data)

    it := string(data)

    values := make(map[string]Expr)

    for line in strings.split_lines_iterator(&it) {
        parts, err := strings.split(line, " ")
        if err != nil {
            return
        }
        defer delete(parts)

        operator_type := parts[2] // either "at", "between" or coordinate

        e: Expr
        switch operator_type {
            case "between":
                op := Between_Op {
                    lhs = parts[3],
                    rhs = parts[5]
                }
                e = op

            case "at":
                coords := parse_coords(parts[3]) or_continue
                e = coords
                
            case: // shift
                shift := parse_coords(operator_type) or_continue
                
                op := Shift_Op {
                    shift = shift,
                    rhs = parts[4]
                }
                e = op
        }
        values[parts[0]] = e 
    }

    fmt.println("Location of SHOVEL:", eval(values, "SHOVEL"))

    // the main idea I have for part 2 is solving a linear system
    // Gaussian elim O(n^3) or Cholesky O(n^2) come to mind
    // but too lazy to implement that right now
}