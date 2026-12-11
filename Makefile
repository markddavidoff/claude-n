# claude-n Makefile: one-shot install / uninstall.
#
# `make install` puts claude-n on your PATH (a symlink) and adds the zsh hook.
# `make uninstall` reverses both. Override the install location with PREFIX,
# e.g. `make install PREFIX=/usr/local`.

PREFIX ?= $(HOME)/.local
BINDIR ?= $(PREFIX)/bin

# Absolute path to this repo, so the symlink and uninstall checks work no matter
# where make is invoked from. $(ROOT) carries a trailing slash.
ROOT := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))
CLI  := $(ROOT)bin/claude-n
LINK := $(BINDIR)/claude-n

.PHONY: help install uninstall

help:
	@echo "claude-n targets:"
	@echo "  make install     symlink claude-n onto PATH ($(BINDIR)) and add the zsh hook"
	@echo "  make uninstall   remove the zsh hook and the symlink"
	@echo "  make install PREFIX=/usr/local   install elsewhere (default: ~/.local)"

install:
	@mkdir -p "$(BINDIR)"
	@ln -sfn "$(CLI)" "$(LINK)"
	@echo "claude-n: linked $(LINK) -> $(CLI)"
	@"$(CLI)" install
	@echo
	@case ":$$PATH:" in \
	  *":$(BINDIR):"*) \
	    echo "Done. New shells are ready. To use claude-n in THIS shell now, run:"; \
	    echo ""; \
	    echo "    eval \"\$$(claude-n init zsh)\""; \
	    ;; \
	  *) \
	    echo "NOTE: $(BINDIR) is not on your PATH. Add this above the claude-n hook"; \
	    echo "line in your ~/.zshrc, then open a new shell:"; \
	    echo ""; \
	    echo "    export PATH=\"$(BINDIR):\$$PATH\""; \
	    ;; \
	esac

uninstall:
	@"$(CLI)" uninstall
	@if [ -L "$(LINK)" ] && [ "$$(readlink "$(LINK)")" = "$(CLI)" ]; then \
	  rm -f "$(LINK)"; \
	  echo "claude-n: removed $(LINK)"; \
	else \
	  echo "claude-n: $(LINK) is not our symlink; leaving it in place"; \
	fi
