SHELL := /bin/sh
PREFIX ?= $(HOME)/.local
TOOL = sensible-revamped
SCRIPTS = $(shell git ls-files --cached --others --exclude-standard -- '*.sh' '*.bash' '*.bats' '*.tmux' 'bin/*' 'test/bin/*')
POSIX_SCRIPTS = $(shell git ls-files --cached --others --exclude-standard -- 'bin/*' '*.tmux' '.github/scripts/*.sh' 'test/*.sh' 'test/bin/*' 'screens/*.sh')
LIB_SCRIPTS = $(shell git ls-files --cached --others --exclude-standard -- 'lib/*.sh')
TEST_SCRIPTS = $(shell git ls-files --cached --others --exclude-standard -- 'test/*.bash' 'test/*.bats')
PYTHON_SCRIPTS = $(shell git ls-files --cached --others --exclude-standard -- '*.py')
RUBY_SCRIPTS = $(shell git ls-files --cached --others --exclude-standard -- '*.rb')
JSON_FILES = $(shell git ls-files --cached --others --exclude-standard -- '*.json')
AWK_SCRIPTS = $(shell git ls-files --cached --others --exclude-standard -- '*.awk')
ZIZMOR = ghcr.io/zizmorcore/zizmor:1.30.1@sha256:a2eb396d886c053073405c7a980f2139ba2248ec172243cfa3841e57196e8101
TAPES = $(shell git ls-files --cached --others --exclude-standard -- 'screens/*.tape')

.PHONY: help fmt lint test test-all test-linux coverage check screens install clean

help:
	@echo "targets:"
	@echo "  fmt         format every script with shfmt -i 2"
	@echo "  lint        shfmt, ShellCheck, mandoc, yamllint, actionlint, ruff, ruby, jq, gawk, vhs and zizmor at zero findings"
	@echo "  test        the bats suites under the system sh"
	@echo "  test-all    the bats suites under every installed shell, both builds of bash and zsh on macOS"
	@echo "  test-linux  the bats suites in an Ubuntu container"
	@echo "  coverage    bashcov on this Mac and in the Ubuntu container, merged, gate 100%"
	@echo "  check       lint and test"
	@echo "  screens     the README screens, recorded from the real tool with VHS, on macOS"
	@echo "  install     the tool, its man page and completions under PREFIX, ~/.local by default"
	@echo "  clean       remove the coverage output"

fmt:
	shfmt -i 2 -w $(SCRIPTS)

lint:
	shfmt -i 2 -d $(SCRIPTS)
	shellcheck -x -a -o all -s sh $(POSIX_SCRIPTS)
	for f in $(LIB_SCRIPTS); do grep -lF "source=SCRIPTDIR/../lib/$${f#lib/}" $(POSIX_SCRIPTS) $(LIB_SCRIPTS) | grep -qvx "$$f" || shellcheck -x -o all -s sh "$$f" || exit 1; done
	shellcheck -x -o all $(TEST_SCRIPTS) completions/$(TOOL).bash
	zsh -n completions/_$(TOOL)
	mandoc -T lint -W warning man/$(TOOL).1
	yamllint -s -c .yamllint.yml .github .yamllint.yml
	actionlint
	ruff check --no-cache $(PYTHON_SCRIPTS)
	ruff format --no-cache --check $(PYTHON_SCRIPTS)
	for f in $(RUBY_SCRIPTS); do found=$$(ruby -wc "$$f" 2>&1 >/dev/null) && [ -z "$$found" ] || { printf '%s\n' "$$f: $$found"; exit 1; }; done
	for f in $(JSON_FILES); do jq empty "$$f" || exit 1; done
	for f in $(AWK_SCRIPTS); do gawk --lint=fatal --pretty-print=/dev/null -f "$$f" || exit 1; done
	cd screens && vhs validate $(notdir $(TAPES))
	docker run --rm -v "$(CURDIR):/w:ro" $(ZIZMOR) --offline --persona=auditor --format=plain /w/.github/workflows

test:
	REVAMPED_TEST_SHELLS=sh sh test/run-matrix.sh

test-all:
	sh test/run-matrix.sh

test-linux:
	sh test/linux-container.sh sh test/run-matrix.sh

coverage:
	sh .github/scripts/coverage.sh && cp -f coverage/.resultset.json coverage-macos.json
	REVAMPED_TEST_PACKAGES=ruby-bundler sh test/linux-container.sh sh .github/scripts/linux-coverage.sh
	python3 .github/scripts/coverage-gate.py '/(lib/[a-z]+\.sh|bin/[a-z-]+)\Z' 100 coverage-macos.json coverage-linux.json

check: lint test

screens:
	sh screens/record.sh

install:
	mkdir -p "$(PREFIX)/share/$(TOOL)" "$(PREFIX)/bin" "$(PREFIX)/share/man/man1" "$(PREFIX)/share/bash-completion/completions" "$(PREFIX)/share/zsh/site-functions" "$(PREFIX)/share/fish/vendor_completions.d"
	rm -rf "$(PREFIX)/share/$(TOOL)/bin" "$(PREFIX)/share/$(TOOL)/lib"
	cp -R bin lib "$(PREFIX)/share/$(TOOL)/"
	cp -f man/$(TOOL).1 "$(PREFIX)/share/man/man1/$(TOOL).1"
	cp -f completions/$(TOOL).bash "$(PREFIX)/share/bash-completion/completions/$(TOOL)"
	cp -f completions/_$(TOOL) "$(PREFIX)/share/zsh/site-functions/_$(TOOL)"
	cp -f completions/$(TOOL).fish "$(PREFIX)/share/fish/vendor_completions.d/$(TOOL).fish"
	printf '#!/bin/sh\nexec "%s/share/$(TOOL)/bin/$(TOOL)" "$$@"\n' "$(PREFIX)" >"$(PREFIX)/bin/$(TOOL)"
	chmod 755 "$(PREFIX)/bin/$(TOOL)"


clean:
	rm -rf coverage coverage-macos.json coverage-linux.json coverage-linux-warnings.log
