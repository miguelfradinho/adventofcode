package adventofcode_25

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"



file_name :: "day1_input.txt"
MAX_VALUE :: 100

counter : int = 50
is_zero_times : int
main :: proc()
{
    file, _ := os.read_entire_file(file_name, context.allocator)

    lines_input := string(file)

    for line in strings.split_lines_iterator(&lines_input)
    {
        rotation, _ := strings.substring_to(line, 1)
        rotate_times, _ := strconv.parse_uint(line[1:])

        counter = rotation == "L" ? counter - int(rotate_times) : counter + int(rotate_times)

        if (counter % MAX_VALUE == 0)
        {
            is_zero_times += 1
        }
    }

    fmt.println(is_zero_times)

    // This could be placed right after reading, but placing it here just to get used to it for now
    defer delete(file, context.allocator)
}
