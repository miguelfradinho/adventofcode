import re
from utils_files import get_file

def part_two(ranges_input : list[str] ) -> int:
    invalid_ids_sum : int = 0
    pattern_regex = r'^(\d+)\1+$'

    for id_range in ranges_input:
        start_range, end_range = [int(i) for i in id_range.split("-")]

        # regex attrocity
        for i in range(start_range, end_range+1):
            to_test = str(i)
            match = re.match(pattern_regex, to_test)
            if match:
                invalid_ids_sum += i
    return invalid_ids_sum

def part_one(ranges_input : list[str] ) -> int:
    invalid_ids_sum : int = 0
    pattern_regex = r'^(\d+)\1$'

    for id_range in ranges_input:
        start_range, end_range = [int(i) for i in id_range.split("-")]

        # regex attrocity
        for i in range(start_range, end_range+1):
            to_test = str(i)
            match = re.match(pattern_regex, to_test)
            #print(to_test, match)
            if match:
                #print(i)
                invalid_ids_sum += i
    return invalid_ids_sum

def main():
    file_name = "data/2_input.txt"
    lines = get_file(file_path=file_name)

    # Day 2 is single line input, separated by commas
    ranges_input = lines.readlines()[0].split(",")
    part_one_answer = part_one(ranges_input)
    print("Part 1:", part_one_answer)
    part_two_answer = part_two(ranges_input)
    print("Part 2:", part_two_answer)

if __name__ == "__main__":
    main()