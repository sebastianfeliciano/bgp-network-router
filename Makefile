# Makefile for BGP Router (4700router)
# The router is implemented in Python; this Makefile ensures the executable is ready.

.PHONY: all clean test

all: 4700router
	chmod +x 4700router

4700router:
	@test -f 4700router || (echo "4700router script not found" && exit 1)

clean:
	@echo "No build artifacts to remove for Python implementation"

test: all
	@for f in configs/*.conf; do echo "Running $$f..."; ./run "$$f" || exit 1; done
	@echo "All tests passed."
