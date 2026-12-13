all: build

build:
	odin build . -collection:aoc=./

debug:
	odin build . -collection:aoc=./ -o:debug

release:
	odin build . -collection:aoc=./ -o:speed

profile:
	odin build . -collection:aoc=./ -o:speed -define:PROFILING=true
