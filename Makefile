.PHONY: all build run clean help

# Default target
all: build

# Build the ClickShare client
# We must allow unfree packages because the binary is proprietary
build:
	@echo "Building Barco ClickShare client..."
	export NIXPKGS_ALLOW_UNFREE=1 && nix-build default.nix

# Run the built client
run: build
	@echo "Running ClickShare client..."
	./result/bin/clickshare

# Clean up build artifacts
clean:
	@echo "Cleaning up..."
	rm -f result

# Help command to list available targets
help:
	@echo "Available commands:"
	@echo "  make build  - Build the package (requires internet for first run)"
	@echo "  make run    - Build and run the client"
	@echo "  make clean  - Remove the 'result' symlink"
	@echo "  make help   - Show this help message"
