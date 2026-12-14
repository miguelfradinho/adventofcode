import re
from utils_files import get_file

def part_one(ranges_input : list[str] ) -> tuple[int, int]:
    invalid_ids_sum_part_1 : int = 0
    invalid_ids_sum_part_2 : int = 0
    pattern_regex_part1 = r'^(\d+)\1$'
    pattern_regex_part2 = r'^(\d+)\1+$'

    for id_range in ranges_input:
        start_range, end_range = [int(i) for i in id_range.split("-")]

        # regex attrocity
        for i in range(start_range, end_range+1):
            to_test = str(i)
            match_1 = re.match(pattern_regex_part1, to_test)
            match_2 = re.match(pattern_regex_part2, to_test)
            if match_1:
                invalid_ids_sum_part_1 += i
            if match_2:
                invalid_ids_sum_part_2 += i
    return (invalid_ids_sum_part_1, invalid_ids_sum_part_2)

def main():
    file_name = "data/2_input.txt"
    lines = get_file(file_path=file_name)

    # Day 2 is single line input, separated by commas
    ranges_input = lines.readlines()[0].split(",")
    part_one_answer, part_two_answer = part_one(ranges_input)
    print("Part 1:", part_one_answer)
    print("Part 2:", part_two_answer)

if __name__ == "__main__":
    main()