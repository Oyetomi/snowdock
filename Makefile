.PHONY: build universal run toggle quit install uninstall clean

build:
	@./scripts/build.sh

universal:
	@./scripts/build.sh --universal

run: build
	@pkill -f "SnowDock.app/Contents/MacOS/SnowDock" 2>/dev/null || true
	@open -g -a ./build/SnowDock.app

toggle:
	@open -g -n -a ./build/SnowDock.app

quit:
	@./build/SnowDock.app/Contents/MacOS/SnowDock --quit 2>/dev/null || pkill -f "SnowDock.app/Contents/MacOS/SnowDock" 2>/dev/null || true

install:
	@./install.sh

uninstall:
	@./uninstall.sh

clean:
	@rm -rf ./build
