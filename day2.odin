//#+build ignore
package adventofcode_25_day2

import "core:c"
import pcre2 "vendor:pcre2"

import "core:log"
import "core:fmt"
import "core:strings"
import "core:strconv"

file_path :: "data/2_example.txt"

@(require_results)
part_one :: proc(ranges_input : []string) -> (result: uint)
{
    invalid_ids_sum : uint
    // find any sequence of digits that appears duplicated
    //repeating_regex, r_err := regex.create("^(\\d+)\\1$", {.Unicode})

    error : i32
    error_offset : c.size_t

    part1_regex : cstring = "^(\\d+)\\1$"
    repeating_regex := pcre2.pcre2_compile_8(
        pattern = transmute([^]u8)part1_regex,
        patlen = len(part1_regex),
        options = 0,
        errorptr = &error,
        erroroffset = &error_offset,
        ccontext = nil)


        /*
    if r_err != nil {
        fmt.println(r_err)
        log.errorf("Unable to parse regex expression %v", r_err)
        return 0, r_err
    } else {
        log.debugf("Parsed expression: %v", repeating_regex.program)
    }
        */

    for id_range in ranges_input {
        range := strings.split(id_range, "-", context.temp_allocator)

        start_range,_ := strconv.parse_uint(range[0])
        end_range,_ := strconv.parse_uint(range[1])

        // regex attrocity
        for i in start_range..=end_range{
            to_test := fmt.aprint(i)

            match_data := pcre2.pcre2_match_data_create_from_pattern_8(code= repeating_regex, gcontext = nil)
            matches := pcre2.pcre2_match_8(
                code = repeating_regex,
                subject = raw_data(to_test),
                length = len(to_test),
                start_offset = 0,
                options = 0,
                match_data = match_data,
                mcontext = nil
            )

            //capture, matched := regex.match(repeating_regex, to_test, temporary_allocator = context.allocator)

            fmt.printfln("%v : %v", to_test, matches)
            if matches > 0 {
                invalid_ids_sum += i
            }
        }
    }

    return invalid_ids_sum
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

    part_one_answer := part_one(ranges_input)
    fmt.println("Part 1:", part_one_answer)
    part_two_answer := part_two(lines)
    fmt.println("Part 2:", part_two_answer)
}