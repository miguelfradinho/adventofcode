package adventofcode_25

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"


file_name :: "day1_example.txt"
MAX_VALUE :: 100

read_file :: proc(file : string ) -> string
{
    f, _ := os.read_entire_file(file, context.allocator)
    defer delete(f, context.allocator)
    return string(f)
}

part_one :: proc(lines_input : ^string) -> int
{
    counter : int = 50
    is_zero_times : int

    for line in strings.split_lines_iterator(lines_input)
    {
        rotation, _ := strings.substring_to(line, 1)
        rotate_times, _ := strconv.parse_uint(line[1:])

        counter = rotation == "L" ? counter - int(rotate_times) : counter + int(rotate_times)

        if (counter % MAX_VALUE == 0)
        {
            is_zero_times += 1
        }
    }
    return is_zero_times
}

main :: proc()
{
    lines := read_file(file_name)
    part_one_answer := part_one(&lines)

    fmt.println("Part 1:", part_one_answer)
}
