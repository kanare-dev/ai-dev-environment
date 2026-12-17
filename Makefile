BREW ?=
OPTIONAL ?=
DRY_RUN ?=
flags = $(if $(BREW),--brew) $(if $(OPTIONAL),--optional) $(if $(DRY_RUN),--dry-run)
scripts = bin/dev lib/*.sh layouts/*.sh scripts/*.sh tests/*.sh

.PHONY: install doctor test lint uninstall

install:
	./scripts/install.sh $(flags)

doctor:
	./scripts/doctor.sh

test:
	./tests/run.sh

lint:
	shellcheck -x $(scripts)
	@if command -v shfmt >/dev/null; then shfmt -d -i 2 -ci $(scripts); else echo "shfmt がないため整形チェックを省略"; fi

uninstall:
	./scripts/uninstall.sh $(if $(DRY_RUN),--dry-run)
