#+vet
#+vet !unused-imports
package adventofcode_26

import utils "aoc:base"
import "base:runtime"
import "core:fmt"

@(require_results)
solution_26_day_5_part1 :: proc(lines_input : []string, allocator : runtime.Allocator) -> int
{
    return 0
}

solution_26_day_5 :: proc(
    lines : []string,
    allocator : runtime.Allocator,
) -> (
    utils.solution_answer,
    utils.solution_answer,
)
{
    return solution_26_day_5_part1(lines, allocator), 0
}


import "core:testing"
@(test)
solution_26_day_5_test :: proc(t : ^testing.T)
{
    examples := [?]utils.Example{}

    for x in examples
    {
        lines, _ := utils.read_lines_from_filename(x.example_file, context.temp_allocator)
        if (x.expected_part1 != 0)
        {
            part1 := solution_26_day_5_part1(lines, context.temp_allocator)
            testing.expect(t, part1 == x.expected_part1)
        }
    }
}
