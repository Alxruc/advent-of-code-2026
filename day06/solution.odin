package main

import "core:bytes"
import "core:fmt"
import "core:os"
import "core:slice"
import "core:strings"
import "core:strconv"
import "core:math"

// writer's note: not my finest work

update_distance_array :: proc(distance_array: ^[]int, idx_count : int) {
    for k := 0; k < idx_count; k += 1 {
        for i := 0; i < idx_count; i += 1 {
            for j := 0; j < idx_count; j += 1 {
                if distance_array[i * idx_count + j] > distance_array[i * idx_count + k] + distance_array[k * idx_count + j] {
                    distance_array[i * idx_count + j] = distance_array[i * idx_count + k] + distance_array[k * idx_count + j]
                }
            }
        }
    }
}

find_corner_point :: proc(distance_array: ^[]int, idx_count: int) -> [3]int {
    corners: [4]int
    corner_count := 0
    for i := 0; i < idx_count; i += 1 {
        dist_1_counter := 0
        for j := 0; j < idx_count; j += 1 {
            if distance_array[i * idx_count + j] == 1 {
                dist_1_counter += 1
            }
        }
        if dist_1_counter == 2 {
            corners[corner_count] = i
            corner_count += 1
            if corner_count == 4 {
                break
            }
        }
    }

    c0 := corners[0]
    c1, c2 := corners[1], corners[2]
    d1 := distance_array[c0 * idx_count + corners[1]]
    d2 := distance_array[c0 * idx_count + corners[2]]
    d3 := distance_array[c0 * idx_count + corners[3]]

    // Drop the diagonally opposite corner (which has distance W + H from c0)
    // (since its not needed)
    if d1 >= d2 && d1 >= d3 {
        c1, c2 = corners[2], corners[3]
    } else if d2 >= d1 && d2 >= d3 {
        c1, c2 = corners[1], corners[3]
    }

    return {c0, c1, c2}
}

orient :: proc(x, y: $T, dir: int) -> (T, T) {
    switch dir {
    case 0: return  x,  y
    case 1: return -y,  x
    case 2: return -x, -y
    case 3: return  y, -x
    case 4: return -x,  y
    case 5: return  x, -y
    case 6: return  y,  x
    case 7: return -y, -x
    }
    return x, y
}

find_coords :: proc(distance_array: ^[]int, id_to_idx: map[int]int, id_to_find: int = 2026, idx_count: int) -> [2]int {
    // Idea of this mess below is that we find corner points and create our own local coordinate space
    // and then check the orientations
    
    corner_and_adj := find_corner_point(distance_array, idx_count)
    idx_1 := id_to_idx[1] // first anchor
    idx_2 := id_to_idx[2] // second
    idx_3 := id_to_idx[3] // third
    idx_2026 := id_to_idx[id_to_find] // goal

    w := distance_array[corner_and_adj[0] * idx_count + corner_and_adj[1]]
    h := distance_array[corner_and_adj[0] * idx_count + corner_and_adj[2]]

    // local coords of first anchor
    lx := (w + distance_array[corner_and_adj[0] * idx_count + idx_1] -
        distance_array[corner_and_adj[1] * idx_count + idx_1]) / 2

    ly := (h + distance_array[corner_and_adj[0] * idx_count + idx_1] -
        distance_array[corner_and_adj[2] * idx_count + idx_1]) / 2

    // local coords of second anchor
    lx_2 := (w + distance_array[corner_and_adj[0] * idx_count + idx_2] -
        distance_array[corner_and_adj[1] * idx_count + idx_2]) / 2

    ly_2 := (h + distance_array[corner_and_adj[0] * idx_count + idx_2] -
        distance_array[corner_and_adj[2] * idx_count + idx_2]) / 2

    // local coords of third anchor
    lx_3 := (w + distance_array[corner_and_adj[0] * idx_count + idx_3] -
        distance_array[corner_and_adj[1] * idx_count + idx_3]) / 2

    ly_3 := (h + distance_array[corner_and_adj[0] * idx_count + idx_3] -
        distance_array[corner_and_adj[2] * idx_count + idx_3]) / 2

    real_2_x, real_2_y := 29, 59
    real_3_x, real_3_y := 56, 35

    goal_x, goal_y := 0, 0

    for dir in 0..<8 {
        ox_1, oy_1 := orient(lx, ly, dir)
        dx := 47 - ox_1 // real 1 coords
        dy := 30 - oy_1

        ox_2, oy_2 := orient(lx_2, ly_2, dir)
        ox_3, oy_3 := orient(lx_3, ly_3, dir)

        if ox_2 + dx == real_2_x && oy_2 + dy == real_2_y &&
        ox_3 + dx == real_3_x && oy_3 + dy == real_3_y {
            // local coords of goal
            lx_goal := (w + distance_array[corner_and_adj[0] * idx_count + idx_2026] -
                distance_array[corner_and_adj[1] * idx_count + idx_2026]) / 2

            ly_goal := (h + distance_array[corner_and_adj[0] * idx_count + idx_2026] -
                distance_array[corner_and_adj[2] * idx_count + idx_2026]) / 2

            ox_goal, oy_goal := orient(lx_goal, ly_goal, dir)
            goal_x = ox_goal + dx
            goal_y = oy_goal + dy
            break
        }
    }

    return {goal_x, goal_y}
}

main :: proc() {
    FILEPATH :: "./input"

    data, err := os.read_entire_file(FILEPATH, context.allocator)
    if err != nil {
        return
    }
    defer delete(data)

    // I do this weird looking stuff because the input replaced the final ID with 2026 (1681 to 2026)
    // which would lead to a bunch of empty entries in the table
    id_to_idx := make(map[int]int)
    defer delete(id_to_idx)

    idx_to_id: [dynamic]int
    defer delete(idx_to_id)

    edges: [dynamic][]int
    defer delete(edges)

    it := string(data)
    for line in strings.split_lines_iterator(&it) {
        if len(line) == 0 { continue }

        parts := strings.split_multi(line, {"-", ","}, context.temp_allocator)
        nums := make([]int, len(parts), context.temp_allocator)
        for s, i in parts {
            raw_id, ok := strconv.parse_int(s)
            if !ok { continue }

            dense_idx, exists := id_to_idx[raw_id]
            if !exists {
                dense_idx = len(idx_to_id)
                id_to_idx[raw_id] = dense_idx
                append(&idx_to_id, raw_id)
            }
            nums[i] = dense_idx
        }
        append(&edges, nums)
    }

    idx_count := len(idx_to_id)

    distance_array := make([]int, idx_count * idx_count)
    defer delete(distance_array)
    slice.fill(distance_array, 999999) 

    for nums in edges {
        first := nums[0]
        distance_array[first * idx_count + first] = 0 // distance to itself
        for i := 1; i < len(nums); i += 1 {
            other := nums[i]
            distance_array[other * idx_count + other] = 0
            distance_array[first * idx_count + other] = 1 // distance to its neighbors
            distance_array[other * idx_count + first] = 1
        }
    }

    update_distance_array(&distance_array, idx_count)

    lowest_sum := max(int)
    center_index := 0
    for i := 0; i < idx_count; i += 1 {
        sum : int
        for j := 0; j < idx_count; j += 1 {
            sum += distance_array[i * idx_count + j]
        }
        if sum < lowest_sum {
            lowest_sum = sum
            center_index = i
        }
    }

    fmt.println("ID of the center lamp:", idx_to_id[center_index])

    
    coords := find_coords(&distance_array, id_to_idx, 2026, idx_count)

    fmt.println("Coords for 2026:", coords)

}