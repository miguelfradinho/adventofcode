#+vet
#+vet !unused-imports
package adventofcode_26

import "core:fmt"
import "base:runtime"

@(private="file", require_results)
solution_26_day_5_part1 :: proc(lines_input : []string, allocator: runtime.Allocator) -> int
{
    return 0
}

solution_26_day_5 :: proc(lines : []string, allocator : runtime.Allocator) -> (solution_answer, solution_answer)
{
    return solution_26_day_5_part1(lines, allocator), 0
}


import "core:testing"
@(test)
solution_26_day_5_test :: proc(t : ^testing.T)
{
    examples := [?]Example {
    }

    for x in examples {
        lines, _ := read_lines_from_filename(x.example_file, context.temp_allocator)
        if(x.expected_part1 != 0){
            part1 := solution_26_day_5_part1(lines, context.temp_allocator)
            testing.expect(t, part1 == x.expected_part1)
        }
    }
}
