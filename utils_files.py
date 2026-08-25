import typing
import os

FILES_FOLDER : str = "data"
INPUT_FORMAT = "{0}_input"

def setup_directories():
    if not os.path.exists(FILES_FOLDER):
        print(f"'{FILES_FOLDER}' folder doesn't exist, creating...")
        os.mkdir(FILES_FOLDER)

def full_path_to_file(file_name: str, extension: str) -> str:
    return os.path.join(os.getcwd(), FILES_FOLDER, f"{file_name}.{extension}")


def get_file(file_path : str) -> typing.TextIO:
    #print(os.getcwd())
    #print(os.path.abspath(os.path.dirname(__file__)))
    return open(file_path, "r", encoding="utf-8")

def get_exercise_file(day: int, year: int) -> typing.TextIO:
    assert day > 0
    file_path = full_path_to_file(file_name=INPUT_FORMAT.format(day), extension="txt")
    return get_file(file_path)

def get_example_file(day: int, part: int = 1) -> typing.TextIO:
    assert day > 0

    part_prefix = ""
    if part > 1:
        part_prefix = f"_{part}"

    example_format = f"{day}_example{part_prefix}"
    file_path = full_path_to_file(file_name=example_format, extension="txt")

    return get_file(file_path)