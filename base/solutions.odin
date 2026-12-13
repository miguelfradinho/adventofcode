package base

import "base:runtime"

solution_answer :: union
{
    int,
    string,
}

solution_type :: proc(_ : []string, _ : runtime.Allocator) -> (solution_answer, solution_answer)

Example :: struct
{
    example_file :   string,
    expected_part1 : solution_answer,
    expected_part2 : solution_answer,
}
