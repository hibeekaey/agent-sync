PREFIX ?= /usr/local
BINDIR := $(PREFIX)/bin
MANDIR := $(PREFIX)/share/man/man1
BASHCOMPDIR := $(PREFIX)/share/bash-completion/completions
ZSHCOMPDIR := $(PREFIX)/share/zsh/site-functions

SCRATCH_HOME ?= /tmp/scratch-agents
SCRATCH_SOURCE ?= /tmp/scratch-canon.md

.DEFAULT_GOAL := help
.PHONY: help install uninstall test man scratch-sync

help: ## List the targets
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z_-]+:.*## / {printf "  %-16s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

install: ## Install agent, the man page and completions under PREFIX
	install -d "$(BINDIR)"
	install -m 0755 bin/agent "$(BINDIR)/agent"
	-install -d "$(MANDIR)" && install -m 0644 docs/agent.1 "$(MANDIR)/agent.1"
	-install -d "$(BASHCOMPDIR)" && install -m 0644 completions/agent.bash "$(BASHCOMPDIR)/agent"
	-install -d "$(ZSHCOMPDIR)" && install -m 0644 completions/_agent "$(ZSHCOMPDIR)/_agent"
	@echo "installed $(BINDIR)/agent (man page and completions best-effort)"

uninstall: ## Remove what install put under PREFIX
	rm -f "$(BINDIR)/agent" "$(MANDIR)/agent.1" "$(BASHCOMPDIR)/agent" "$(ZSHCOMPDIR)/_agent"
	@echo "removed $(BINDIR)/agent"

# Regenerate the committed roff from the scdoc source (contributors only).
man: ## Regenerate docs/agent.1 from the scdoc source
	scdoc < docs/agent.1.scd > docs/agent.1

test: ## Syntax check and run every behavioral suite
	sh -n bin/agent
	sh -n install.sh
	@for s in scripts/*.sh; do sh -n "$$s" || exit 1; done
	@for t in tests/*_test.sh; do \
		sh -n "$$t" || exit 1; \
		sh "$$t" || exit 1; \
	done

# A manual deterministic sync into a scratch agent root; never touches your real config.
scratch-sync: ## Sync into a scratch root: make scratch-sync SCRATCH_HOME=<dir> SCRATCH_SOURCE=<file>
	AGENT_SYNC_HOME=$(SCRATCH_HOME) AGENT_SYNC_SOURCE=$(SCRATCH_SOURCE) bin/agent sync --synthesizer deterministic
