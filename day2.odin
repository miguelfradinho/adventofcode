//#+build ignore
package adventofcode_25_day2

import "core:c"
import pcre2 "vendor:pcre2"

import "core:log"
import "core:fmt"
import "core:strings"
import "core:strconv"

file_path :: "data/2_input.txt"

@(require_results)
part_one :: proc(ranges_input : []string) -> (result: uint, result_2:uint)
{
    invalid_ids_sum_part_1 : uint
    invalid_ids_sum_part_2 : uint

    // find any sequence of digits that appears duplicated
    pattern_regex_part1 : cstring = "^(\\d+)\\1$"
    pattern_regex_part2 : cstring = "^(\\d+)\\1+$"

    error : i32
    error_offset : c.size_t

    regex_part1 := pcre2.pcre2_compile_8(
        pattern = transmute([^]u8)pattern_regex_part1,
        patlen = len(pattern_regex_part1),
        options = 0,
        errorptr = &error,
        erroroffset = &error_offset,
        ccontext = nil)
    // overwriting erros cuz ideally these'd be in their own utils functions anyways
    regex_part2 := pcre2.pcre2_compile_8(
        pattern = transmute([^]u8)pattern_regex_part2,
        patlen = len(pattern_regex_part2),
        options = 0,
        errorptr = &error,
        erroroffset = &error_offset,
        ccontext = nil)

    for id_range in ranges_input {
        range := strings.split(id_range, "-", context.temp_allocator)

        start_range,_ := strconv.parse_uint(range[0])
        end_range,_ := strconv.parse_uint(range[1])

        // regex attrocity
        for i in start_range..=end_range{
            to_test := fmt.aprint(i)

            match_data_part1 := pcre2.pcre2_match_data_create_from_pattern_8(code= regex_part1, gcontext = nil)
            match_1 := pcre2.pcre2_match_8(
                code = regex_part1,
                subject = raw_data(to_test),
                length = len(to_test),
                start_offset = 0,
                options = 0,
                match_data = match_data_part1,
                mcontext = nil
            )

            //fmt.printfln("%v : %v : %v", to_test, match_1, match_2)
            if match_1 > 0 {
                invalid_ids_sum_part_1 += i
            }

            match_data_part2 := pcre2.pcre2_match_data_create_from_pattern_8(code= regex_part2, gcontext = nil)
            match_2 := pcre2.pcre2_match_8(
                code = regex_part2,
                subject = raw_data(to_test),
                length = len(to_test),
                start_offset = 0,
                options = 0,
                match_data = match_data_part2,
                mcontext = nil
            )

            if match_2 > 0 {
                invalid_ids_sum_part_2 += i
            }

            // Note: If we don't free, we'll eventually run OOM and likely crash because we're calling this like cavemen :^)
            pcre2.pcre2_match_data_free_8(match_data_part1)
            pcre2.pcre2_match_data_free_8(match_data_part2)
        }
    }

    return invalid_ids_sum_part_1, invalid_ids_sum_part_2
}

@(require_results)
part_two :: proc(lines_input : []string) -> int
{
    return 0
}

main :: proc()
{
    context.logger = log.create_console_logger()
    defer log.destroy_console_logger(context.logger)

    lines, err := read_file_as_lines(file_path)
    free_all(context.temp_allocator)
    //defer delete(lines)
    if err != nil {
        return
    }

    // Day 2 is single line input, separated by commas
    ranges_input := strings.split(lines[0], sep=",")

    part_one_answer, part_two_answer := part_one(ranges_input)
    fmt.println("Part 1:", part_one_answer)
    //part_two_answer := part_two(lines)
    fmt.println("Part 2:", part_two_answer)
}