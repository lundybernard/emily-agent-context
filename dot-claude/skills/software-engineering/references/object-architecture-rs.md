# Demand-driven object in Rust

The generic file `object-architecture.md` in this directory holds the
definition. Read it first. This file gives the Rust spelling. The examples
compile and pass their gates in the crate `object-architecture-rs/` in this
directory.

Contents: the spelling, the chain, borrowed and owned values, sibling
properties, methods, the unit test, the collaborator swap, and line length.

In Rust, a property (Meyer's "query") is a function that takes `&self` and
no other argument, and a noun names it. An action is a method (Meyer's
"command"), and a verb names it. `new` stores the raw inputs and computes
nothing. A property computes on every call. A `std::cell::OnceCell` field
caches a property only when nothing that the property reads can change
during the object's life. Where the type must be `Sync`,
`std::sync::OnceLock` replaces `OnceCell`.

Each step of a chain is a property that reads the step before it through
`self.<step>()`. A cached step keeps its cell in a field of the same name:
`self.resource` is the cell, and `self.resource()` is the property.

```rust
pub struct ThingLoader {
    raw: String,                          // the input, unmodified
    resource: OnceCell<Option<Resource>>, // costly; raw never changes
}

impl ThingLoader {
    pub fn new(raw: String) -> Self {
        Self {
            raw,
            resource: OnceCell::new(),
        }
    }

    /// Extracts the name from the resource.
    pub fn name(&self) -> Option<&str> {
        Some(&self.resource()?.name)
    }

    /// Builds the resource on the first read, then lends it.
    fn resource(&self) -> Option<&Resource> {
        self.resource
            .get_or_init(|| self.parsed().map(Resource::from))
            .as_ref()
    }

    /// Validates the raw text: the name, or `None`.
    fn parsed(&self) -> Option<&str> {
        self.raw
            .trim()
            .strip_prefix("thing:")
            .filter(|name| !name.is_empty())
    }
}
```

The empty value of a validating property is `None`. Write `self.parsed()?`,
not `if self.is_valid()`. A property returns a borrow when its value lives
in `self`, in a field or in a filled cell. A step that builds a new value
returns it owned, because a borrow of a temporary does not compile (E0515).

A value that a member computes from the state and then uses is a sibling
property, per Named intermediates in the software-engineering skill. The
code calls `self.<name>()` at each use and does not copy the value into a
`let`. A second call returns `Option` again, so `?`, a closure parameter, or
`if let` binds the unwrapped value once. Each property has its own test.

A method takes `&mut self` only when it changes the object's own state. In
the crate's `ResourceAdapter` (`src/adapter.rs`), `edit` takes `&mut self`
and `post` takes `&self`. A property cannot assign a field (E0594), and a
caller cannot hold a borrowed property value across a `&mut self` method
(E0502). The adapter's `payload` reads `body`, which `edit` replaces, so
`payload` derives on each read. `OnceCell::take` exists, and this pattern
does not use it, because no method clears a cache.

A unit test lives in `mod tests` in the same file. A child module reads the
private fields and calls the private properties of its parent. The test
builds its subject with a struct literal: it assigns the fields of the case,
and a fixture function supplies the rest. `OnceCell::from(<value>)` fills a
cell, so the property skips its computation. `OnceCell::new()` leaves a cell
empty. `unit-test-idioms-rs.md` in this directory holds the shape of the
test.

```rust
#[test]
fn post() {
    let files = Files::default();
    let adapter = ResourceAdapter {
        store: OnceCell::from(Store::sharing(&files)),
        body: String::from("body"),
        ..adapter()
    };

    let outcome = adapter.post();

    assert!(outcome.is_ok());
    assert_eq!(files.borrow().get("alpha"), Some(&"alpha=body".into()));
}
```

Rust cannot replace a property for one test or patch a name at run time. A
test sets the fields that an intermediate property reads, or it fills the
cell of that property. For a collaborator, the `cfg(test)` name swap is the
Rust spelling of a patch: the module under test binds the name to a fake in
the test build. The fake `Store` above shares its map with the test.

```rust
#[cfg(not(test))]
use crate::store::Store;
#[cfg(test)]
use tests::Store;
```

The swap passes the rule that tests never reshape production code, because
the production build is the same with and without it. The swap costs two
`cfg` lines, and an `allow(dead_code)` on a crate-private real module that
the test build does not use. An integration test under `tests/` uses the
real collaborator. A generic parameter or a trait object needs two
production implementations.

`/software-engineering` (Line length) holds the line-length rule. For Rust,
set `max_width = 79` in `rustfmt.toml`, because the default of rustfmt
is 100. `cargo fmt --check` then gates the limit.
