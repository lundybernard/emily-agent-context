# Unit test idioms in Rust

The generic file `unit-test-idioms.md` in this directory holds the rules.
Read it first. This file gives the Rust spelling.
The example tests the `ThingLoader` of `object-architecture-rs.md`.

A unit test lives in a `#[cfg(test)] mod tests` block at the end of the file
that it tests. The test function takes the name of the member under test,
with no `test_` prefix, so the runner reports `tests::<name>`.

The result binding takes the name of the property under test, as in
`let parsed = loader.parsed();`, or a noun for what a method returns, such
as `outcome`. A test that reads twice binds `first` and `second`.

The Rust test harness has no sub-case block. A test with several code paths
loops over a table of cases. Each row starts with the case name, and each
assertion message carries it. The loop body repeats the three phases. The
first failing case stops the test.

```rust
#[test]
fn parsed() {
    for (case, raw, expected) in [
        ("valid", " thing:alpha ", Some("alpha")),
        ("no prefix", "alpha", None),
        ("no name", "thing:", None),
    ] {
        let loader = ThingLoader {
            raw: raw.to_owned(),
            resource: OnceCell::new(),
        };

        let parsed = loader.parsed();

        assert_eq!(parsed, expected, "{case}");
    }
}
```

A method that returns `()` stands alone in the execute phase, because Clippy
rejects a `let` binding of `()` (`let_unit_value`). The assertions read the
state that the method leaves.
