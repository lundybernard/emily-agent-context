//! The production store: one file per name under a root directory.

use std::fs;
use std::io;
use std::path::{Path, PathBuf};

/// Reads and writes payloads by name.
pub struct Store {
    root: PathBuf,
}

impl Store {
    pub fn open(root: &Path) -> Self {
        Self {
            root: root.to_owned(),
        }
    }

    pub fn get(&self, name: &str) -> Option<String> {
        fs::read_to_string(self.root.join(name)).ok()
    }

    pub fn put(&self, name: &str, payload: &str) -> io::Result<()> {
        fs::write(self.root.join(name), payload)
    }
}
