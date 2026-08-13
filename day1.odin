package adventofcode_25

import "base:runtime"
import "core:fmt"
import "core:math"
import "core:mem"
import "core:os"
import "core:strconv"
import "core:strings"

when ODIN_DEBUG
{
    track : mem.Tracking_Allocator

    @(init)
    startup :: proc "contextless" ()
    {
        context = runtime.default_context()
        mem.tracking_allocator_init(&track, context.allocator)
        //track.bad_free_callback = mem.tracking_allocator_bad_free_callback_add_to_array
        context.allocator = mem.tracking_allocator(&track)
    }

    @(fini)
    shutdown :: proc "contextless" ()
    {
        context = runtime.default_context()
        if len(track.allocation_map) > 0
        {
            fmt.eprintf("=== %v allocations not freed: ===\n", len(track.allocation_map))
            total_size : int
            for _, entry in track.allocation_map
            {
                total_size += entry.size
                //fmt.eprintf("- %v bytes @ %v\n", entry.size, entry.location)
            }
            fmt.eprintf("%M bytes", total_size)
        }
        if len(track.bad_free_array) > 0
        {
            fmt.eprintf("=== %v incorrect frees (no allocation): ===\n", len(track.bad_free_array))
            for entry in track.bad_free_array
            {
                fmt.eprintf("- %p @ %v\n", entry.memory, entry.location)
            }
        }
        mem.tracking_allocator_destroy(&track)
    }
    //#+vet !unused-imports
}

// Allowing -vet to run with unused imports, but removing debug-only ones
when !ODIN_DEBUG
{
    //
    _ :: runtime
    _ :: mem
}

file_name :: "day1_input.txt"
MAX_VALUE :: 100

read_file :: proc(file : string) -> [dynamic]string
{
    /*
    Odin does really smart stuff
    Reading the entire file returns [a slice of] the file's contents
    And defer, as expected, will de-allocate & clean up the memory of the file

    But Odin still requires us to be explicit about it
    If we used `context.allocator`, we'd be propagating the pointers related to our
    "self-contained" read file method into the global program.

    So instead, allocate this on the temporary allocator only
    */

    f, _ := os.read_entire_file(file, context.temp_allocator)
    defer delete(f, context.temp_allocator)

    /*
    Additionally, we also need to take into account that
    casting the []byte to string is really just an alias

    So while the code would compile and run,
    Since we're using the contents of f underlyingly, we'd run into 2 issues:
    - 1) extra slowness due to memory access (probably validating bounds and/or allocating extra memory)
    - 2) Unpredictable behaviour, as our program would try to read from wherever we allocate to, which would, when we're reading the input file, result in garbage/stale memory.
    In the best case (2) would result in us just reading from e.g. part 1.
    In the worst, we'd have an illegal memory access and/or crashing the system
    */

    // One way to bypass that, is to instead clone the contents of f
    // and putting it on the temporary allocator
    lines_input := strings.clone(string(f), context.temp_allocator)

    lines : [dynamic]string
    // Since we're iterating over their contents and adding to the dynamic array
    for line in strings.split_lines_iterator(&lines_input)
    {
        // It'd also be equivalent to do the clone here (and instead, putting it on the context.allocator)
        append(&lines, line)
    }

    // By using the temporary allocator for `lines_input`
    // We ensure its pointer + len size is cleared up correctly

    // So all we're left with is instead our dynamic array, and no leftover memory
    // which can be cleaned up as normal with `defer delete(lines)`

    // If we hadn't used the temporary allocator above for `lines_input`
    // We'd instead have to ALSO do `defer for l in lines do delete(l)`
    // As otherwise we'd be leaving open the pointers to the now-closed file contents

    return lines
}

part_one :: proc(lines_input : ^[dynamic]string) -> int
{
    counter : int = 50
    is_zero_times : int
    for line in lines_input
    {
        rotation, _ := strings.substring_to(line, 1)
        rotate_times, _ := strconv.parse_uint(line[1:])

        counter = rotation == "L" ? counter - int(rotate_times) : counter + int(rotate_times)

        if counter % MAX_VALUE == 0
        {
            is_zero_times += 1
        }
    }
    return is_zero_times
}

part_two :: proc(lines_input : ^[dynamic]string) -> int
{
    counter : int = 50
    is_zero_times : int

    for line in lines_input
    {
        rotation, _ := strings.substring_to(line, 1)
        rotate_times, _ := strconv.parse_uint(line[1:])

        previous_counter := counter
        counter = rotation == "L" ? counter - int(rotate_times) : counter + int(rotate_times)

        divider, remainder := math.floor_divmod(counter, MAX_VALUE)
        prev_divider := math.floor_div(previous_counter, MAX_VALUE)


        potential_crossovers := abs(divider - prev_divider)
        if rotation == "L"
        {
            if previous_counter == 0
            {
                potential_crossovers -= 1
            }
             else if (remainder == 0)
            {
                potential_crossovers += 1
            }
        }
        is_zero_times += potential_crossovers
        counter = remainder % MAX_VALUE
    }
    return is_zero_times
}

main :: proc()
{
    lines := read_file(file_name)
    // this will run after the end of program, and clean up the pointer + underlying data
    defer delete(lines)

    part_one_answer := part_one(&lines)
    fmt.println("Part 1:", part_one_answer)
    part_two_answer := part_two(&lines)
    fmt.println("Part 2:", part_two_answer)
}
