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

@(require_results)
read_file_as_lines :: proc(
    file : string,
    allocator := context.allocator,
    loc := #caller_location, // To help with tracking potential missing de-allocations
) -> []string
{
    // Note: this is unnecessary, but here for clarity
    // Reading the entire file returns [a slice of] the file's contents
    f : []byte

    // If we used `context.allocator` instead of the `temp_allocator`
    //We'd be propagating both the pointers and the data, rather than only the lines we want
    // into the global program, which would make this procedure less "self-contained"
    f, _ = os.read_entire_file(file, context.temp_allocator, loc = loc)

    // As we're using the temporary one, we can leave the cleanup to the main program
    // So we don't really need to do `defer delete(f, context.temp_allocator)`

    // `f` is a (slice) []byte, doing `string(f)` will be a no-allocations alias of the data
    // (which ends up being probably equivalent to using transmute)
    f_data := string(f)
    // But we do want to return the lines themselves, not just 1 string, so a clone _will_ need to happen

    // (there's at least) 2 approaches we could take:
    // - 1) `split_lines_iterator` and on each iteration, append a cloned string to the dynamic array, and return as slice of it (basically, what https://odin-lang.org/news/read-a-file-line-by-line/#iterator-approach alludes to)
    // - 2) `split_lines` (what we're doing below)

    // We're taking the 2nd approach, and we'll only clone the entire string (file's contents) one time
    // Rather than cloning each individual line on each iteration (same storage, less allocations)
    file_lines, _ := strings.split_lines(
        s = strings.clone(f_data, allocator = allocator, loc = loc),
        allocator = allocator,
        loc = loc,
    )
    // Sure, we'll still have to incur on the allocations of `split_lines` of each  (new) slices [in practice, pointers+len]
    // But by doing this over the iterator, we never actually have to move the cloned string (nor does it ever get split, we still store the original with the line breaks)

    return file_lines
}

@(require_results)
part_one :: proc(lines_input : []string) -> int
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

@(require_results)
part_two :: proc(lines_input : []string) -> int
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
    lines : []string = read_file_as_lines(file_name)
    // This is not really necessary here (could be deferred), but here to illustrate the self-contained of the procedure above
    // And also for manually debugging
    free_all(context.temp_allocator)
    // this will run after the end of program, and clean up the pointer + underlying data
    defer delete(lines)

    // we don't need to pass in a reference, as Odin will automatically do it for us if the slice is bigger than 16 bytes
    part_one_answer := part_one(lines)
    fmt.println("Part 1:", part_one_answer)
    part_two_answer := part_two(lines)
    fmt.println("Part 2:", part_two_answer)
}
