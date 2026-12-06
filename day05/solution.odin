package main

import "core:os"
import "core:strings"
import "core:fmt"
import "core:strconv"
import "core:container/queue"
 

// thought process:
// the boring way: simply iterate through the possibilities
// and actually create each number. we do unnecessary
// steps like first button [bksp] and what not.
// solution then takes O((n+1)^3) where n is number of buttons.
// (since we can also choose the option of no button press)
// a bit more efficient would be to realise that the first button
// always has to be [A] or [0->B] and that the second button can also
// never be [bksp]. also if we choose to do nothing on the second option
// then the program ends eliminating the option choosing of the third turn

// for part 2:
// BFS all possibilities


void :: struct{}

append_number :: proc(start: int, number: int) -> int {
    return start * 10 + number
}

replace_number :: proc(start: int, to_replace: u8, with: u8) -> int {
    string_number := fmt.aprintf("%d", start)
    defer delete(string_number)

    bytes := transmute([]u8)string_number
    for i := 0; i < len(bytes); i += 1 {
        if bytes[i] == to_replace {
            bytes[i] = with
        }
    }

    res, ok := strconv.parse_int(string_number)
    return ok ? res : 0
}

to_octal :: proc(start: int) -> int {
    stack : [dynamic]int
    defer delete(stack)
    running := start
    for running > 0 {
        octal := running % 8
        append(&stack, octal)
        running = int(running / 8)
    }

    res : int
    nums := len(stack)
    for _ in 0..<nums {
        octal := pop(&stack)
        res = append_number(res, octal)
    }
    return res
}

backspace :: proc(start: int) -> int {
    return int(start / 10)
}

execute_program :: proc(current_number: int, step: string) -> int {
    if len(step) == 1 { // [A]
        res, ok := strconv.parse_int(step[0:1])
        return ok ? append_number(current_number, res) : 0
    }

    if step[0] == '*' { // mult
        res, ok := strconv.parse_int(step[1:2])
        return ok ? current_number * res : 0
    }

    if step[0] == '/' { // div
        res, ok := strconv.parse_int(step[1:2])
        return ok ? int(current_number / res) : 0
    }

    if step[0] == 'o' { // octal
        return to_octal(current_number)
    }

    if step[0] == 'b' { // bksp
        return backspace(current_number)
    }

    // A -> B
    return replace_number(current_number, step[0], step[3])
}

sum_distinct_microwave_programs :: proc(sequence: string) -> int {
    int_set: map[int]void // map with which we check if we saw a number already (set)
    no_right, alloc1 := strings.replace_all(sequence, "]", "")
    defer if alloc1 { delete(no_right) }

    clean, alloc2 := strings.replace_all(no_right, "[", "")
    defer if alloc2 { delete(clean) }

    steps, err := strings.split(clean, " ")
    if err != nil {
        return -1
    }
    defer delete(steps)

    for i := 0; i < len(steps); i += 1 {
        for j := 0; j < len(steps); j += 1 {
            for k := 0; k < len(steps); k += 1 {
                current_number := 0
                current_number = execute_program(current_number, steps[i])
                current_number = execute_program(current_number, steps[j])
                current_number = execute_program(current_number, steps[k])

                if current_number not_in int_set {
                    int_set[current_number] = {}
                }
            }
        }
    }

    sum : int
    for num in int_set {
        sum += num
    }
    return sum
}

sum_all_possibilities :: proc(sequence: string) -> int {
    int_set : map[int]void
    no_right, alloc1 := strings.replace_all(sequence, "]", "")
    defer if alloc1 { delete(no_right) }

    clean, alloc2 := strings.replace_all(no_right, "[", "")
    defer if alloc2 { delete(clean) }

    steps, err := strings.split(clean, " ")
    if err != nil {
        return -1
    }
    defer delete(steps)

    // BFS
    q: queue.Queue(int)
	queue.init(&q)
    int_set[0] = {}
    queue.push_back(&q, 0)
    for queue.len(q) != 0 {
        v : int = queue.pop_front(&q)
        for s := 0; s < len(steps); s += 1 {
            next_number : int = execute_program(v, steps[s])
            if next_number not_in int_set && next_number < 10_000 {
                int_set[next_number] = {}
                queue.push_back(&q, next_number)
            }
        }
    }

    sum : int
    for num in int_set {
        sum += num
    }
    return sum
}

main :: proc() {
    FILEPATH :: "./input"
    data, err := os.read_entire_file(FILEPATH, context.allocator)
    if err != nil {
        return
    }
    defer delete(data)

    sequence := string(data) // only one line so now need to iterate

    count := sum_distinct_microwave_programs(sequence)

    fmt.println("Sum of distinct numbers reachable in 3 steps:", count)

    count = sum_all_possibilities(sequence)

    fmt.println("Sum of distinct numbers (4 digits or less) reachable in infinite steps:", count)
}