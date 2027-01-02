# Neovim Configuration Makefile

.PHONY: lint no-utils test format install-deps help test-conflicts test-keymaps export-keymaps export-keymaps-json export-keymaps-md export-keymaps-by-group compile migrate

# Default target
help:
	@echo "Available targets:"
	@echo "  compile               - Compile Fennel to Lua"
	@echo "  migrate FNL=path      - Delete a hand-written Lua target then compile its .fnl (lua->fnl migration)"
	@echo "  lint                  - Run luacheck linter on Lua files"
	@echo "  no-utils              - Check for errant util calls"
	@echo "  test                  - Run all tests"
	@echo "  test-keymaps          - Test keymap conflicts and analysis"
	@echo "  test-conflicts        - Check for keymap conflicts only"
	@echo "  export-keymaps        - Export keymaps to README.md (by mode)"
	@echo "  export-keymaps-by-group - Export keymaps to README.md (by leader group)"
	@echo "  export-keymaps-json   - Export keymaps to JSON"
	@echo "  export-keymaps-md     - Export keymaps to Markdown"
	@echo "  format                - Format code using stylua"
	@echo "  install-deps          - Install development dependencies"
	@echo "  help                  - Show this help message"

# Compile Fennel files to Lua
compile:
	@echo "Compiling Fennel to Lua..."
	@find fnl -name "*.fnl" | while read f; do \
		lua_file="lua/$${f#fnl/}"; \
		lua_file="$${lua_file%.fnl}.lua"; \
		mkdir -p "$$(dirname "$$lua_file")"; \
		echo "  $$f → $$lua_file"; \
		echo "-- [nfnl] $$f" > "$$lua_file"; \
		fennel --compile "$$f" >> "$$lua_file" || exit 1; \
	done
	@if command -v stylua >/dev/null 2>&1; then stylua lua/; fi
	@echo "✅ Compilation complete"

# Migrate a hand-written Lua module to Fennel: remove the stale Lua target
# (which `make compile` would otherwise overwrite silently) then compile the
# matching .fnl. Usage: make migrate FNL=fnl/plugins/surround.fnl
migrate:
	@if [ -z "$(FNL)" ]; then echo "Usage: make migrate FNL=fnl/path/to/file.fnl"; exit 1; fi
	@if [ ! -f "$(FNL)" ]; then echo "❌ No such Fennel file: $(FNL)"; exit 1; fi
	@lua_file="lua/$${FNL#fnl/}"; lua_file="$${lua_file%.fnl}.lua"; \
		if [ -f "$$lua_file" ]; then echo "Removing $$lua_file"; rm -f "$$lua_file"; fi; \
		mkdir -p "$$(dirname "$$lua_file")"; \
		echo "  $(FNL) → $$lua_file"; \
		echo "-- [nfnl] $(FNL)" > "$$lua_file"; \
		fennel --compile "$(FNL)" >> "$$lua_file" || exit 1
	@echo "✅ Migrated $(FNL)"

# Run luacheck on all Lua files
lint:
	@echo "Running luacheck..."
	@if command -v luacheck >/dev/null 2>&1; then \
		luacheck lua/ --config .luacheckrc; \
	else \
		echo "luacheck not found, skipping..."; \
	fi

# Check for errant util calls (placeholder for now)
no-utils:
	@echo "Checking for errant util calls..."
	@# Check for direct vim.fn calls that should use utils
	@if grep -r "vim\.fn\." lua/ --include="*.lua" | grep -v "test" | grep -v "utils" >/dev/null; then \
		echo "Found direct vim.fn calls outside utils:"; \
		grep -r "vim\.fn\." lua/ --include="*.lua" | grep -v "test" | grep -v "utils"; \
		echo "Consider using utility functions instead"; \
	else \
		echo "No errant util calls found"; \
	fi

# Run all tests (includes linting)
test: lint no-utils
	@echo "Running all tests..."
	@echo "=== Plenary Tests ==="
	@nvim --headless \
		-c "Lazy load plenary.nvim" \
		-c "PlenaryBustedFile lua/config/tests/surround/test.lua" \
		-c "PlenaryBustedFile lua/config/tests/tags/test.lua" \
		-c "PlenaryBustedFile lua/config/tests/fences/test.lua" \
		-c "qa"
	@echo "✅ All tests completed"

# Format code using stylua
format:
	@echo "Formatting Lua code..."
	@if command -v stylua >/dev/null 2>&1; then \
		stylua lua/; \
		echo "✅ Code formatted"; \
	else \
		echo "❌ stylua not found. Install with: cargo install stylua"; \
	fi

# Install development dependencies
install-deps:
	@echo "Installing development dependencies..."
	@echo "Installing luacheck..."
	@sudo apt-get update && sudo apt-get install -y lua-check
	@echo "Installing stylua..."
	@if ! command -v stylua >/dev/null 2>&1; then \
		if command -v cargo >/dev/null 2>&1; then \
			cargo install stylua; \
		else \
			echo "Please install Rust/Cargo first, then run: cargo install stylua"; \
		fi \
	fi
	@echo "✅ Dependencies installed"

# Local development test (same as scripts/test-ci.sh)
test-local:
	@echo "🧪 Running local tests..."
	@./scripts/test-ci.sh

# Keymap conflict testing
test-conflicts:
	@echo "=== Testing Keymap Conflicts ==="
	@nvim --headless -c "lua require('utils.test_keymaps').analyze_keymap_conflicts()" -c "qa"

# Full keymap testing suite
test-keymaps:
	@echo "=== Keymap Testing Suite ==="
	@echo "Counting keymaps..."
	@nvim --headless -c "lua local k = require('utils.test_keymaps').get_all_keymaps(); print('Total keymaps:', #k)" -c "qa"
	@echo "Checking for conflicts..."
	@nvim --headless -c "lua require('utils.test_keymaps').analyze_keymap_conflicts()" -c "qa"
	@echo "✅ Keymap tests completed"

# Export keymaps to README.md using keymap-utils inspection
export-keymaps:
	@echo "=== Exporting Keymaps to README.md ==="
	@nvim --headless -c "lua require('config.keymaps'); arg = {'md', 'README.md'}; dofile('scripts/export-keymaps.lua')" -c "qa"

export-keymaps-json:
	@echo "=== Exporting Keymaps to JSON ==="
	@nvim --headless -c "lua require('config.keymaps'); arg = {'json', 'keymaps.json'}; dofile('scripts/export-keymaps.lua')" -c "qa"

export-keymaps-md:
	@echo "=== Exporting Keymaps to Markdown ==="
	@nvim --headless -c "lua require('config.keymaps'); arg = {'md', 'keymaps.md'}; dofile('scripts/export-keymaps.lua')" -c "qa"

export-keymaps-by-group:
	@echo "=== Exporting Keymaps to README.md (by group) ==="
	@nvim --headless -c "lua require('config.keymaps'); arg = {'--by-group', 'md', 'README.md'}; dofile('scripts/export-keymaps.lua')" -c "qa"