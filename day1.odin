package adventofcode_26

import "base:runtime"
import "core:fmt"
import "core:math"
import "core:mem"
import "core:os"
import "core:strconv"
import "core:strings"
import "core:simd"

// D for dictionary, kek
find_max_min_by_value :: proc(d : map[int]int) -> (int, int)
{
    // Proper way would be to handle the nil values, but let's just be lazy
    assert(len(d) >= 0)
    curr_max : int
    curr_max_count : int

    curr_min : int
    // god bless odin
    curr_min_count := max(int)

    #no_bounds_check for key, val in d
    {
        {
            if (val > curr_max_count)
            {
                curr_max = key
                curr_max_count = val
            }
            // note: Given short enough input, the min and max can be identical!
            if (val < curr_min_count)
            {
                curr_min = key
                curr_min_count = val
            }
        }

    }
    return curr_max, curr_min
}

@(private = "file", require_results)
solution_26_day_1_both_parts :: proc(lines_input : []string, allocator : runtime.Allocator) -> (int, int)
{
    /*
        Note: Over provision the map since we _don't know_ beforehand the actual size, to ensure we don't trigger re-sizes
        On default optimization level (non-debug), this reduces time from 500-800us to 500-600us
    */
    // Allocate using the provided allocator so we can more accurately measure the allocations
    // (otherwise, if everything happens on the temp_allocator, we aren't actually tracking it)
    le_counts := make(map[int]int, capacity = len(lines_input), allocator = allocator)
    for i in lines_input
    {
        // pain and suffering, sanity check for any stray lines
        if i == ""
        {
            continue
        }
        val, _ := strconv.parse_int(i)
        // bless odin 0 initialization
        le_counts[val] = le_counts[val] + 1
    }

    most_common_count :: 3
    total_entries_for_mult :: most_common_count + 1
    top_x : [total_entries_for_mult]int
    bot_x : [total_entries_for_mult]int

    top_x[0] = 1
    bot_x[0] = 1

    for id in 1 ..< total_entries_for_mult
    {
        le_max, le_min := find_max_min_by_value(le_counts)
        // implies allocating the int from the string
        top_x[id] = le_max
        bot_x[id] = le_min
        // delete from map so we can keep finding the remainder
        delete_key(&le_counts, le_max)
        delete_key(&le_counts, le_min)
    }

    // We're done with the map, yeet it
    delete(le_counts)

    le_max := simd.reduce_mul_pairs(simd.from_array(top_x))
    le_min := simd.reduce_mul_pairs(simd.from_array(bot_x))
    return le_max, le_min
}

solution_26_day_1 :: proc(lines : []string, allocator : runtime.Allocator)
{
    part_one_answer, part_two_answer := solution_26_day_1_both_parts(lines, allocator)
    fmt.println("Part 1:", part_one_answer)
    fmt.println("Part 2:", part_two_answer)
}

import "core:testing"
@(test)
solution_26_day_1_test :: proc(t : ^testing.T)
{

    day_1_example := Example{"./test/1_example.txt", 186276, 193050}

    lines, _ := read_lines_from_filename(day_1_example.example_file, context.temp_allocator)

    part1, part2 := solution_26_day_1_both_parts(lines, context.temp_allocator)
    testing.expect(t, part1 == day_1_example.expected_part1)
    testing.expect(t, part2 == day_1_example.expected_part2)
}
