#+vet
#+vet !unused-imports
package adventofcode_26

import utils "aoc:base"
import "base:runtime"
import "core:fmt"
import "core:strconv"
import "core:strings"

// TODO: move this into some string utils
parse_config :: proc(s : string, allocator : runtime.Allocator) -> string
{
    config_separator :: ":"
    values := strings.split(s, config_separator, context.temp_allocator)
    defer delete(values)

    val := strings.trim_space(values[0])
    return strings.clone(val)
}

@(require_results)
solution_26_day_8_part1 :: proc(lines_input : []string, allocator : runtime.Allocator) -> string
{
    temp := context.allocator

    seed := parse_config(lines_input[0], temp)

    password_start, start_ok := strconv.parse_int(parse_config(lines_input[1], temp))
    password_length, len_ok := strconv.parse_int(parse_config(lines_input[2], temp))
    if !start_ok || !len_ok
    {
        fmt.println("Unable to parse configs!")
        return ""
    }

    // There's 100% a way to make this without allocations, but lazy mode is always enabled :D

    le_builder := strings.builder_make()
    strings.write_string(&le_builder, seed)


    //curr_n := 0
    for
    {
        // woop woop, we found it
        if len(le_builder.buf) >= password_length
        {
            break
        }
        /*
        for i := 0;  in curr_n..<1 {

        }
        */
        break
    }

    le_final_seed := strings.to_string(le_builder)

    le_password := strings.clone(le_final_seed[password_start:password_start + password_length], allocator)
    return le_password
}


solution_26_day_8 :: proc(
    lines : []string,
    allocator : runtime.Allocator,
) -> (
    utils.solution_answer,
    utils.solution_answer,
)
{
    return solution_26_day_8_part1(lines, allocator), 0
}

import "core:testing"
@(test)
solution_26_day_8_test :: proc(t : ^testing.T)
{
    _prev := context.allocator
    context.allocator = context.temp_allocator
    examples := [?]utils.Example{}

    for x in examples
    {
        lines, _ := utils.read_lines_from_filename(x.example_file)
        if (x.expected_part1 != 0)
        {
            part1 := solution_26_day_8_part1(lines, context.allocator)
            testing.expect(t, part1 == x.expected_part1)
        }
    }

    context.allocator = _prev
}
