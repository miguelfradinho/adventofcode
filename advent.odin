package adventofcode

import utils "aoc:base"
import "base:runtime"
import "core:debug/trace"
import "core:flags"
import "core:fmt"
import "core:log"
import "core:os"
import "core:prof/spall"
import "core:strings"
import "core:sync"
import "core:time"
import "core:time/datetime"

USE_TRACK_ALLOCATOR :: #config(TRACK_ALLOCATIONS, ODIN_DEBUG)
PROFILING :: #config(PROFILING, false)


// Allowing -vet to run with unused imports, but removing debug-only ones
when !USE_TRACK_ALLOCATOR
{
    _ :: trace
}
when !PROFILING
{
    _ :: sync
    _ :: spall
}

ArgumentParser :: struct
{
    day :   uint `usage:"Day to run. If AoC it's still running this year, defaults to latest day.
    Otherwise, defaults to Day 1 of latest edition"`,
    year :  uint `usage:"Year to run, defaults to latest available year, based on current month.
    December -> current year
    Others -> last year"`,
    setup : bool `usage:"WIP - Setup stuff"`,
}

when PROFILING
{
    spall_ctx : spall.Context
    @(thread_local)
    spall_buffer : spall.Buffer

    @(instrumentation_enter)
    spall_enter :: proc "contextless" (
        proc_address, call_site_return_address : rawptr,
        loc : runtime.Source_Code_Location,
    )
    { spall._buffer_begin(&spall_ctx, &spall_buffer, "", "", loc) }

    @(instrumentation_exit)
    spall_exit :: proc "contextless" (
        proc_address, call_site_return_address : rawptr,
        loc : runtime.Source_Code_Location,
    )
    {
        spall._buffer_end(&spall_ctx, &spall_buffer)
    }
}

main :: proc()
{
    when USE_TRACK_ALLOCATOR
    {
        track : trace.Tracking_Allocator
        trace.tracking_allocator_init(&track, context.allocator)
        context.allocator = trace.tracking_allocator(&track)

        defer trace.tracking_allocator_destroy(&track)
        defer trace.tracking_allocator_print_results(&track)
    }

    context.logger = log.create_console_logger()
    defer log.destroy_console_logger(context.logger)

    args : ArgumentParser
    color_palette := flags.DEFAULT_COLOR_PALETTE
    flags.parse_or_exit(&args, os.args, style = .Unix, palette = color_palette)

    // TODO: setup directories (including cache)

    aoc_session := os.get_env("AOC_COOKIE", context.allocator)
    if aoc_session == ""
    {
        log.error("Could not load the 'AOC_COOKIE' for downloading inputs")
        return
    }

    aoc_now := utils.get_aoc_now()

    day, day_ok := utils.get_advent_day(aoc_now, transmute(int)args.day)
    year, year_ok := utils.get_advent_year(aoc_now, transmute(int)args.year)
    if !day_ok || !year_ok
    {
        fmt.println("Exiting...")
        return
    }

    when PROFILING
    {
        // only after argument parsing so we can create dynamic profiling
        spall_ctx = spall.context_create(fmt.aprintf("%v_day%d_%v.spall", year, day, time.now()))
        defer spall.context_destroy(&spall_ctx)
        buffer_backing := make([]u8, spall.BUFFER_DEFAULT_SIZE)
        defer delete(buffer_backing)
        spall_buffer = spall.buffer_create(buffer_backing, u32(sync.current_thread_id()))
        defer spall.buffer_destroy(&spall_ctx, &spall_buffer)
    }

    // TODO: Make it properly support other years
    if year != 2026 do year = 2026

    fmt.printfln("Advent of Code - %v - Day %v", year, day)
    when USE_TRACK_ALLOCATOR
    {
        fmt.printfln("Total memory allocated - Argument Parsing: {:#.3M}", track.total_memory_allocated)
    }
    // TODO: print headers

    // TODO: Maybe make this enumerated arrays so we can initialize them inline?
    // It'd cost some extra byte with the enum, but it'd definitely be cleaner
    solutions_26 : map[int]proc(_ : []string, _ : runtime.Allocator) -> (utils.solution_answer, utils.solution_answer)
    //solutions_26[1] = aoc26.solution_26_day_1
    //solutions_26[2] = solution_26_day_2
    //solutions_26[3] = solution_26_day_3
    //defer delete(solutions_26)

    solutions : map[int]proc(_ : []string, _ : runtime.Allocator) -> (utils.solution_answer, utils.solution_answer)

    switch year
    {
        case 2026: solutions = solutions_26
        case:
            fmt.eprintln("Year not implemented!")
            return
    }


    // Downloading the session helps us pre-fetch
    // Though ideally, we'd be able to download only as needed ig
    input_file, _ := utils.get_input_file(day, year, session_cookie = aoc_session)
    delete(aoc_session)

    if !(day in solutions)
    {
        fmt.eprintfln("Solution for Day %v %v is not implemented!", day, year)
        return
    }

    when USE_TRACK_ALLOCATOR
    {
        fmt.printfln("Total memory allocated - After getting input: {:#.3M}", track.total_memory_allocated)
    }

    curr_sol := solutions[day]

    lines, _ := utils.read_file_as_lines(input_file, allocator = context.allocator)

    when USE_TRACK_ALLOCATOR
    {
        fmt.printfln("Total memory allocated - After parsing input: {:#.8M}", track.total_memory_allocated)
    }

    // Close the file since we'll no longer need it
    os.close(input_file)

    // Clean up any previous allocations
    free_all(context.temp_allocator)

    // Note: Despite us returning a slice, the backing data is _still allocated
    // We could use arenas from the get go, but since we're working with strings, it's easier to just do this
    defer delete(lines)
    defer delete(lines[0]) // runs before the delete(slice)

    when USE_TRACK_ALLOCATOR
    {
        fmt.printfln("Total memory allocated - Before solution: {:#.8M}", track.total_memory_allocated)
    }

    when PROFILING
    {
        spall.SCOPED_EVENT(&spall_ctx, &spall_buffer, #procedure)
    }

    stopwatch : time.Stopwatch
    time.stopwatch_start(&stopwatch)
    part1_answer, part2_answer := curr_sol(lines, context.allocator)
    time.stopwatch_stop(&stopwatch)
    fmt.println("Part 1:", part1_answer)
    fmt.println("Part 2:", part2_answer)
    fmt.printfln("Time taken: %v", time.stopwatch_duration(stopwatch))

    when USE_TRACK_ALLOCATOR
    {
        fmt.printfln("Total memory allocated - After solution: {:#.8M}", track.total_memory_allocated)
    }
}
