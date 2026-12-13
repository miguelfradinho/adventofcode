all: build

build:
	odin build .

debug:
	odin build . -o:debug

release:
	odin build . -o:speed

profile:
	odin build . -o:speed -define:PROFILING=true
