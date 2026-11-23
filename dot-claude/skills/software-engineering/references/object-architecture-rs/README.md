# Demand-driven object examples in Rust

This crate holds the examples of the two Rust reference files in the parent
directory: `object-architecture-rs.md` and `unit-test-idioms-rs.md`. It
uses only `std`. Run each gate from this directory with
`CARGO_NET_OFFLINE=true`, so that cargo fails instead of reaching a
registry. Each gate exits 0. The last one checks that every `rust` block of
the two reference files equals the source. Run `cargo clean` after the
gates, so that no `target/` directory stays beside the source.

```bash
cargo build
cargo test
cargo clippy --all-targets -- -D warnings
cargo fmt --check
python3 -I tools/check_blocks.py src \
  ../object-architecture-rs.md ../unit-test-idioms-rs.md
```
