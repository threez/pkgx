.PHONY: all clean fmt fmtcheck lint fix docs spec version tag build install uninstall

PREFIX ?= /usr/local
DESTDIR ?=

all: clean fmt lint docs spec

build:
	shards build --release

install: build
	install -d $(DESTDIR)$(PREFIX)/bin
	install -m 755 bin/pkgx $(DESTDIR)$(PREFIX)/bin/pkgx

uninstall:
	rm -f $(DESTDIR)$(PREFIX)/bin/pkgx

fmt:
	crystal tool format

fmtcheck:
	crystal tool format --check

spec:
	crystal spec -D without_mt -v

bin/ameba:
	shards install
	mkdir -p bin
	crystal build lib/ameba/src/cli.cr -o bin/ameba

lint: bin/ameba
	bin/ameba

fix: bin/ameba
	bin/ameba --fix

docs:
	crystal docs

clean:
	rm -rf docs/

# Sync the VERSION constant in src/ to match shard.yml's version field.
# Bump shard.yml's version first, then run `make version`.
version:
	@V=$$(grep '^version:' shard.yml | sed -E 's/^version:[[:space:]]*//'); \
	for f in $$(grep -rl '^[[:space:]]*VERSION[[:space:]]*=[[:space:]]*"[^"]*"' src/ 2>/dev/null); do \
		sed -E "s/^([[:space:]]*VERSION[[:space:]]*=[[:space:]]*)\"[^\"]*\"/\\1\"$$V\"/" "$$f" > "$$f.tmp" && mv "$$f.tmp" "$$f"; \
		echo "updated $$f to $$V"; \
	done

# Create an annotated git tag "vX.Y.Z" from shard.yml's version field.
tag:
	@V=$$(grep '^version:' shard.yml | sed -E 's/^version:[[:space:]]*//'); \
	git tag -a "v$$V" -m "Release v$$V"; \
	echo "tagged v$$V"
