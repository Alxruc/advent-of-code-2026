package main

import "core:fmt"
import "core:os"
import "core:strings"
import "core:strconv"
import ba "core:container/bit_array"

// Assumes each line to be an integer
read_file_return_most_common_ids :: proc(filepath: string) -> [3]int {
    ids := [3]int{-1,-1,-1}
    all_counts := make(map[int]int)
    all_counts[-1] = 0 // initialize so the lower comparison doesnt do weird things (since map is nil initialized)
    defer delete(all_counts)

    data, err := os.read_entire_file(filepath, context.allocator)
    if err != nil {
        // read error
        return ids
    }
    defer delete(data, context.allocator)

    it := string(data)


    for line in strings.split_lines_iterator(&it) {
        // increments hash map counter (indexed by number found in line)
        // checks if new highest element
        val, ok := strconv.parse_int(line)
        if !ok {
            break
        }

        counts_exists := val in all_counts

        new_count: int
        if counts_exists {
            new_count = all_counts[val] + 1
            all_counts[val] = new_count
        }
        else {
            new_count = 1
            all_counts[val] = new_count
        }

        // check if already in use so we dont have it twice
        next: bool
        for num in ids {
            if num == val {
                next = true
                break
            }
        }
        if next { continue }

        // ugly but basically create hierarchy where ids[2] >= ids[1] >= ids[0]
        if new_count > all_counts[ids[0]] {
            if new_count > all_counts[ids[1]] {
                if new_count > all_counts[ids[2]] {
                    ids[2] = val
                }
                else {
                    ids[1] = val
                }    
            }
            else {
                ids[0] = val
            }  
        }
    }
    
    return ids
}

// Assumes each line to be an integer
read_file_return_least_common_ids :: proc(filepath: string) -> [3]int {
    ids := [3]int{-1,-1,-1}
    all_counts := make(map[int]int)
    all_counts[-1] = 999999 // initialize so the lower comparison doesnt do weird things (since map is nil initialized)
    defer delete(all_counts)

    data, err := os.read_entire_file(filepath, context.allocator)
    if err != nil {
        // read error
        return ids
    }
    defer delete(data, context.allocator)

    it := string(data)

    // since we need to keep track of all equally lower ones I just decided
    // to iterate through everything twice and writing into set makes it easier
    // than rereading file
    set := ba.create(900) // all numbers are 3 digits so can only have this many different ones
    defer ba.destroy(set)


    for line in strings.split_lines_iterator(&it) {
        // increments hash map counter (indexed by number found in line)
        // checks if new highest element
        val, ok := strconv.parse_int(line)
        if !ok {
            break
        }

        counts_exists := val in all_counts

        new_count: int
        if counts_exists {
            new_count = all_counts[val] + 1
            all_counts[val] = new_count
        }
        else {
            new_count = 1
            all_counts[val] = new_count
            ba.set(set, val)
        }
    }

    iter := ba.make_iterator(set)
    
    // similarly ugly hierarchy building as in the other proc
    // but if it works it works
    for member in ba.iterate_by_set(&iter) {
        count := all_counts[member]
        max_id_count : int
        to_replace : int = -1
        for index := 0 ; index < 3 ; index += 1 {
            if all_counts[ids[index]] > max_id_count {
                to_replace = index
                max_id_count = all_counts[ids[index]]
            }
        }
        if all_counts[member] < all_counts[ids[to_replace]] {
            ids[to_replace] = member
        }
    }
    
    return ids
}

main :: proc() {
    ids := read_file_return_most_common_ids("./input")

    if ids[0] == -1 || ids[1] == -1 || ids[2] == -1 {
        fmt.printf("Something went wrong!")
    }

    fmt.printf("The 3 most common ids: \n")
    msg := fmt.tprint(ids[0], ", ", ids[1], ", ", ids[2])
    fmt.println(msg)

    fmt.printf("Their product: \n")
    msg = fmt.tprint(ids[0] * ids[1] * ids[2])
    fmt.println(msg)


    ids = read_file_return_least_common_ids("./input")

    if ids[0] == -1 || ids[1] == -1 || ids[2] == -1 {
        fmt.printf("Something went wrong!")
    }

    fmt.printf("The 3 least common ids: \n")
    msg = fmt.tprint(ids[0], ", ", ids[1], ", ", ids[2])
    fmt.println(msg)

    fmt.printf("Their product: \n")
    msg = fmt.tprint(ids[0] * ids[1] * ids[2])
    fmt.println(msg)
}