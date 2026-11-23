//! Two demand-driven objects: a loader and an adapter.

pub mod adapter;
pub mod loader;
// The unit-test build replaces the store with a fake.
#[cfg_attr(test, allow(dead_code))]
mod store;
