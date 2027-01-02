HERMIT ?= hermit
HERMIT_FLAGS ?= -D_POSIX_C_SOURCE=199309L --pkg-config x11

.PHONY: all build check test run screenshot video gif clean

all: build

build: hermit-doom

hermit-doom: $(wildcard src/*.hm src/*/*.hm)
	$(HERMIT) build $(HERMIT_FLAGS) src/main.hm -o hermit-doom

check:
	$(HERMIT) build $(HERMIT_FLAGS) --emit-llvm src/main.hm -o /dev/null
	$(HERMIT) build --emit-llvm src/test_main.hm -o /dev/null

test: hermit-doom-test
	./hermit-doom-test

hermit-doom-test: $(wildcard src/*.hm src/*/*.hm)
	$(HERMIT) build src/test_main.hm -o hermit-doom-test

run: hermit-doom
	./hermit-doom

screenshot: hermit-doom
	./hermit-doom --headless --frames 5 --screenshot e1m1.ppm

video: hermit-doom
	mkdir -p .github/assets
	./hermit-doom --demo --frames 330 --record-rgb demo.rgb
	ffmpeg -y -f rawvideo -pix_fmt rgb24 -s 320x200 -r 35 -i demo.rgb \
		-vf scale=960:600:flags=neighbor -c:v libopenh264 -b:v 2500k \
		-pix_fmt yuv420p -movflags +faststart .github/assets/demo.mp4
	rm -f demo.rgb

gif: hermit-doom
	mkdir -p .github/assets
	./hermit-doom --demo --frames 330 --record-rgb demo.rgb
	ffmpeg -y -f rawvideo -pix_fmt rgb24 -s 320x200 -r 35 -i demo.rgb \
		-vf "fps=20,scale=640:400:flags=neighbor,split[s0][s1];[s0]palettegen[p];[s1][p]paletteuse=dither=none" \
		.github/assets/demo.gif
	rm -f demo.rgb

clean:
	rm -f hermit-doom hermit-doom-test e1m1.ppm demo.rgb
