.PHONY: test rust install lint

test:
	./tests/run.sh

rust:
	cargo build --release --manifest-path rust/Cargo.toml

install:
	./install.sh

lint:
	shellcheck bin/busfactor lib/*.sh tests/run.sh install.sh
